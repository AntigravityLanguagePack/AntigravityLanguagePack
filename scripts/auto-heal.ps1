# 自动修复：发现 Antigravity 更新后语言包丢失，就自动装回去；顺带检查语言包本身的新版本（见 Invoke-AgySelfUpdate）。
# 由任务计划"agy-i18n\自动修复"在登录时和每 5 分钟触发一次（隐藏运行，几十毫秒后退出）。
#   - 补丁还在：立即退出
#   - 补丁没了且 Antigravity 未运行：直接重新安装
#   - 补丁没了但 Antigravity 正在运行（文件被占用）：发一条通知，等它退出后再装；绝不结束进程
param(
    [string]$DataDir = (Join-Path $env:LOCALAPPDATA 'agy-i18n'),
    [int]$MaxWaitMinutes = 240,
    [int]$PollSeconds = 10
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'common.ps1')

# 同一时间只运行一份（任务每 5 分钟触发，上一份可能还在等 Antigravity 退出）
$mutex = New-Object System.Threading.Mutex($false, 'Local\agy-i18n-auto-heal')
if (-not $mutex.WaitOne(0)) { exit 0 }
try {
    $settingsFile = Join-Path $DataDir 'settings.json'
    if (-not (Test-Path -LiteralPath $settingsFile)) { exit 0 }
    $settings = Get-Content -LiteralPath $settingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
    $AppDir = Get-Prop $settings 'appDir'
    $locale = Get-Prop $settings 'locale'; if (-not $locale) { $locale = 'zh-CN' }
    $script:AgyUiLang = Get-AgyDefaultLang $DataDir
    if (-not $AppDir -or -not (Test-AntigravityDir $AppDir)) {
        try { $AppDir = Find-AntigravityDir $null } catch { exit 0 }   # Antigravity 被卸载或移动
    }
    $asar = Join-Path $AppDir 'resources\app.asar'

    # 自动更新：GitHub 发布新版本后，在 Antigravity 关闭时安装（每 12 小时最多联网检查一次）
    try { [void](Invoke-AgySelfUpdate $DataDir $AppDir $locale) } catch { Write-AgyLog $DataDir 'self-update.log' "error: $($_.Exception.Message)" }

    # 快速路径：补丁还在
    if (Test-AsarPatched $asar) { exit 0 }

    Write-AgyLog $DataDir 'heal.log' 'language pack missing (Antigravity updated or reinstalled)'

    # 等 Antigravity 退出（只提醒一次）
    $deadline = (Get-Date).AddMinutes($MaxWaitMinutes)
    $notified = $false
    while (@(Get-AppProcesses $AppDir).Count -gt 0) {
        if (-not $notified) {
            Show-AgyToast (T 'toastTitle') (T 'healWaitingWin')
            Write-AgyLog $DataDir 'heal.log' 'waiting for Antigravity to exit'
            $notified = $true
        }
        if ((Get-Date) -gt $deadline) { Write-AgyLog $DataDir 'heal.log' 'gave up waiting; will retry next run'; exit 0 }
        Start-Sleep -Seconds $PollSeconds
    }

    # 等文件稳定且可独占打开（安装器可能还在写）
    $last = $null; $since = Get-Date
    for ($i = 0; $i -lt 60; $i++) {
        $item = Get-Item -LiteralPath $asar
        $sig = '{0}|{1}' -f $item.Length, $item.LastWriteTimeUtc.Ticks
        if ($sig -ne $last) { $last = $sig; $since = Get-Date }
        elseif (((Get-Date) - $since).TotalSeconds -ge 4) {
            try { $h = [System.IO.File]::Open($asar, 'Open', 'ReadWrite', 'None'); $h.Dispose(); break } catch { }
        }
        Start-Sleep -Seconds 1
    }
    if (Test-AsarPatched $asar) { exit 0 }   # 期间可能已被更新衔接脚本补好

    $r = Invoke-AgyCli $DataDir $AppDir @('apply', '--locale', $locale)
    Write-AgyLog $DataDir 'heal.log' ("repatch: ok={0} status={1} {2}" -f (Get-Prop $r 'ok'), (Get-Prop $r 'status'), (Get-Prop $r 'message'))
    if ((Get-Prop $r 'ok') -and $notified) { Show-AgyToast (T 'toastTitle') (T 'healDone') }
} catch {
    Write-AgyLog $DataDir 'heal.log' "error: $($_.Exception.Message)"
} finally {
    try { $mutex.ReleaseMutex() } catch { }
    $mutex.Dispose()
}
