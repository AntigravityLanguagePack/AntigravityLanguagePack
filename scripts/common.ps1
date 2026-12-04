# agy-i18n 公共函数（Windows PowerShell 5.1 / PowerShell 7 均可）
# 注意：本文件必须保存为 UTF-8 with BOM，否则中文 Windows 的 PowerShell 5.1 会按 GBK 读取导致乱码。

Set-StrictMode -Version 2.0
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$script:AgyDataDir = Join-Path $env:LOCALAPPDATA 'agy-i18n'

# ---------- 多语言提示 ----------
$script:AgyLangs = @(
    @{ c = 'en'; n = 'English' }, @{ c = 'zh-CN'; n = '简体中文' }, @{ c = 'zh-TW'; n = '繁體中文' },
    @{ c = 'ja'; n = '日本語' }, @{ c = 'ko'; n = '한국어' }, @{ c = 'es'; n = 'Español' },
    @{ c = 'fr'; n = 'Français' }, @{ c = 'de'; n = 'Deutsch' }, @{ c = 'pt-BR'; n = 'Português (Brasil)' },
    @{ c = 'ru'; n = 'Русский' }
)
$script:AgyUiLang = 'en'
$script:AgyMessages = $null
try {
    $script:AgyMessages = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'messages.json') -Raw -Encoding UTF8 | ConvertFrom-Json
} catch { $script:AgyMessages = $null }

function Test-AgyLang([string]$Code) { return [bool]($script:AgyLangs | Where-Object { $_.c -eq $Code }) }

# 取当前界面语言的提示文字；缺失时回退英文
function T([string]$Key) {
    $text = $null
    if ($script:AgyMessages) {
        foreach ($lang in @($script:AgyUiLang, 'en')) {
            $set = $script:AgyMessages.PSObject.Properties[$lang]
            if ($set -and $set.Value.PSObject.Properties[$Key]) { $text = $set.Value.PSObject.Properties[$Key].Value; break }
        }
    }
    if (-not $text) { $text = $Key }
    if ($args.Count -gt 0) { return ($text -f $args) }
    return $text
}

# 默认语言：上次的选择 > 系统界面语言 > English
function Get-AgyDefaultLang([string]$DataDir) {
    try {
        $sf = Join-Path $DataDir 'settings.json'
        if (Test-Path -LiteralPath $sf) {
            $saved = Get-Content -LiteralPath $sf -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($saved.PSObject.Properties['uiLang'] -and (Test-AgyLang $saved.uiLang)) { return $saved.uiLang }
        }
    } catch { }
    $name = [System.Globalization.CultureInfo]::CurrentUICulture.Name
    if (Test-AgyLang $name) { return $name }
    if ($name -match '^zh-(Hant|TW|HK|MO)') { return 'zh-TW' }
    if ($name -match '^zh') { return 'zh-CN' }
    if ($name -match '^pt') { return 'pt-BR' }
    $base = ($name -split '-')[0]
    if (Test-AgyLang $base) { return $base }
    return 'en'
}

# 上下键选择语言，回车确认（控制台被重定向时直接返回默认值）
function Select-AgyLanguage([string]$Default) {
    $items = $script:AgyLangs
    $n = $items.Count
    $i = 0
    for ($k = 0; $k -lt $n; $k++) { if ($items[$k].c -eq $Default) { $i = $k } }
    try { if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected) { return $Default } } catch { return $Default }

    $prev = $script:AgyUiLang
    $script:AgyUiLang = $Default
    Write-Host (T 'selectLanguage')
    if ($Default -ne 'en') { $script:AgyUiLang = 'en'; Write-Host (T 'selectLanguage') -ForegroundColor DarkGray }
    $script:AgyUiLang = $prev
    for ($k = 0; $k -lt $n; $k++) { Write-Host '' }
    $top = [Console]::CursorTop - $n
    $cursorWas = $true
    try { $cursorWas = [Console]::CursorVisible; [Console]::CursorVisible = $false } catch { }
    $render = {
        for ($k = 0; $k -lt $n; $k++) {
            [Console]::SetCursorPosition(0, $top + $k)
            if ($k -eq $i) { Write-Host ('  > ' + $items[$k].n + '   ') -ForegroundColor Black -BackgroundColor Cyan -NoNewline; Write-Host '          ' -NoNewline }
            else { Write-Host ('    ' + $items[$k].n + '             ') -NoNewline }
        }
    }
    try {
        & $render
        while ($true) {
            $key = [Console]::ReadKey($true)
            if ($key.Key -eq 'Enter') { break }
            switch ($key.Key) {
                'UpArrow' { $i = ($i - 1 + $n) % $n }
                'DownArrow' { $i = ($i + 1) % $n }
                'Home' { $i = 0 }
                'End' { $i = $n - 1 }
            }
            & $render
        }
    } finally {
        [Console]::SetCursorPosition(0, $top + $n)
        try { [Console]::CursorVisible = $cursorWas } catch { }
    }
    Write-Host ''
    return $items[$i].c
}

# 补丁程序返回的错误码 → 当前语言的说明
function Get-AgyErrorText($Result) {
    $code = Get-Prop $Result 'error'
    switch ($code) {
        'APP_RUNNING' { return (T 'errAppRunning') }
        'ASAR_INTEGRITY_ON' { return (T 'errIntegrity') }
        'RESTORE_FAILED' { return (T 'errRestore') }
        'ORIGINAL_MISMATCH' { return (T 'errMismatch') }
        'MAC_PERMISSION' { return (T 'errMacPermission') }
        'NO_ASAR' { return (T 'badDir' (Get-Prop $Result 'appDir')) }
    }
    return (Get-Prop $Result 'message')
}

function Write-Info([string]$Text) { Write-Host $Text }
function Write-Ok([string]$Text) { Write-Host $Text -ForegroundColor Green }
function Write-Warn2([string]$Text) { Write-Host $Text -ForegroundColor Yellow }
function Write-Err2([string]$Text) { Write-Host $Text -ForegroundColor Red }

function Test-AntigravityDir([string]$Dir) {
    if (-not $Dir) { return $false }
    return (Test-Path -LiteralPath (Join-Path $Dir 'resources\app.asar') -PathType Leaf)
}

# 查找 Antigravity 桌面端安装目录：参数 → 默认路径 → 注册表卸载信息
function Find-AntigravityDir([string]$Override) {
    if ($Override) {
        if (Test-AntigravityDir $Override) { return (Resolve-Path -LiteralPath $Override).Path }
        throw (T 'badDir' $Override)
    }
    $candidates = New-Object System.Collections.Generic.List[string]
    if ($env:LOCALAPPDATA) { $candidates.Add((Join-Path $env:LOCALAPPDATA 'Programs\antigravity')) }
    $roots = @(
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    foreach ($r in $roots) {
        try {
            Get-ItemProperty -Path $r -ErrorAction SilentlyContinue |
                Where-Object { $_.PSObject.Properties['DisplayName'] -and $_.DisplayName -like '*Antigravity*' -and $_.PSObject.Properties['InstallLocation'] -and $_.InstallLocation } |
                ForEach-Object { $candidates.Add($_.InstallLocation.Trim('"')) }
        } catch { }
    }
    foreach ($c in $candidates) {
        # Antigravity IDE（VS Code 分支）用的是 resources\app 目录，不是 app.asar，会被自然排除
        if (Test-AntigravityDir $c) { return (Resolve-Path -LiteralPath $c).Path }
    }
    throw (T 'notFoundWin')
}

function Get-AntigravityExe([string]$AppDir) {
    $exe = Join-Path $AppDir 'Antigravity.exe'
    if (Test-Path -LiteralPath $exe) { return $exe }
    $found = Get-ChildItem -LiteralPath $AppDir -Filter '*.exe' -File |
        Where-Object { $_.Name -notmatch '^(uninstall|elevate)' } | Select-Object -First 1
    if ($found) { return $found.FullName }
    return $null
}

# 以 Node 模式运行脚本的辅助进程（Antigravity 的 sidecar、本语言包的 cli.js）和崩溃上报进程：
# 不加载 app.asar，Antigravity 退出后也可能残留，不算"Antigravity 正在运行"
function Test-AgyHelperCommandLine([string]$CommandLine) {
    if (-not $CommandLine) { return $false }
    return ($CommandLine -match '\s--(import|require|loader|experimental-loader)[=\s]' -or
        $CommandLine -match '--type=crashpad-handler' -or
        $CommandLine -match '\.(mjs|cjs|js)"?(\s|$)')
}

function Get-AgyCommandLine($Proc) {
    try { if ($Proc.PSObject.Properties['CommandLine'] -and $Proc.CommandLine) { return [string]$Proc.CommandLine } } catch { }
    try { return [string](Get-CimInstance Win32_Process -Filter "ProcessId=$($Proc.Id)" -ErrorAction Stop).CommandLine } catch { return $null }
}

# 正在运行的、来自该安装目录的 Antigravity 进程
function Get-AppProcesses([string]$AppDir) {
    $sep = [System.IO.Path]::DirectorySeparatorChar
    $prefix = $AppDir.TrimEnd('\', '/') + $sep
    @(Get-Process -ErrorAction SilentlyContinue | Where-Object {
        try { $_.Path -and $_.Path.StartsWith($prefix, [System.StringComparison]::OrdinalIgnoreCase) } catch { $false }
    } | Where-Object { -not (Test-AgyHelperCommandLine (Get-AgyCommandLine $_)) })
}

# 等用户自己退出 Antigravity——绝不强制结束进程
function Wait-AppClosed([string]$AppDir, [switch]$NonInteractive) {
    while (@(Get-AppProcesses $AppDir).Count -gt 0) {
        if ($NonInteractive) { return $false }
        Write-Warn2 (T 'appRunningWin')
        $answer = Read-Host
        if ($answer -eq 'q') { return $false }
    }
    return $true
}

# 读取 Electron fuse：RunAsNode 是否可用（$true / $false / $null=无 fuse 区块）
function Get-RunAsNodeFuse([string]$Exe) {
    $sentinel = [System.Text.Encoding]::ASCII.GetBytes('dL7pKGdnNz796PbbjQWNKmHXBZaB9tsX')
    $fs = [System.IO.File]::Open($Exe, 'Open', 'Read', 'ReadWrite')
    try {
        $chunk = 16MB
        $buf = New-Object byte[] ($chunk + 64)
        $carry = 0
        $enc = [System.Text.Encoding]::GetEncoding(28591)  # Latin-1：字节与字符一一对应
        $needle = $enc.GetString($sentinel)
        while ($true) {
            $n = $fs.Read($buf, $carry, $chunk)
            if ($n -le 0) { return $null }
            $len = $carry + $n
            $text = $enc.GetString($buf, 0, $len)
            $idx = $text.IndexOf($needle, [System.StringComparison]::Ordinal)
            if ($idx -ge 0 -and ($idx + $sentinel.Length + 2) -lt $len) {
                $at = $idx + $sentinel.Length
                $first = [char]$buf[$at + 2]   # [版本][数量][fuse0=RunAsNode]...
                if ($first -eq '1') { return $true }
                if ($first -eq '0') { return $false }
                return $null
            }
            $carry = [Math]::Min(64, $len)
            [Array]::Copy($buf, $len - $carry, $buf, 0, $carry)
        }
    } finally { $fs.Dispose() }
}

# 选择运行 cli.js 的 JavaScript 运行时：优先用 Antigravity 自带的 Electron（无需安装 Node.js）
function Get-JsRuntime([string]$AppDir) {
    $exe = Get-AntigravityExe $AppDir
    if ($exe) {
        $fuse = $null
        try { $fuse = Get-RunAsNodeFuse $exe } catch { $fuse = $null }
        if ($fuse -ne $false) { return @{ Path = $exe; RunAsNode = $true } }
    }
    $node = Get-Command node -ErrorAction SilentlyContinue
    if ($node) { return @{ Path = $node.Source; RunAsNode = $false } }
    throw (T 'errNoRuntime')
}

function Quote-Arg([string]$a) {
    if ($a -match '[\s"]') { return '"' + ($a -replace '"', '\"') + '"' }
    return $a
}

# 运行 cli.js，返回解析后的 JSON 结果
function Invoke-AgyCli([string]$DataDir, [string]$AppDir, [string[]]$CliArgs) {
    $rt = Get-JsRuntime $AppDir
    $cli = Join-Path $DataDir 'cli.js'
    $allArgs = @($cli) + $CliArgs + @('--app-dir', $AppDir, '--data-dir', $DataDir, '--json')
    $argLine = ($allArgs | ForEach-Object { Quote-Arg $_ }) -join ' '
    $out = [System.IO.Path]::GetTempFileName()
    $err = [System.IO.Path]::GetTempFileName()
    $prev = $env:ELECTRON_RUN_AS_NODE
    try {
        if ($rt.RunAsNode) { $env:ELECTRON_RUN_AS_NODE = '1' }
        $p = Start-Process -FilePath $rt.Path -ArgumentList $argLine -Wait -NoNewWindow -PassThru `
            -RedirectStandardOutput $out -RedirectStandardError $err
        $text = (Get-Content -LiteralPath $out -Raw -Encoding UTF8)
        $line = $null
        if ($text) { $line = ($text -split "`r?`n" | Where-Object { $_.StartsWith('{') } | Select-Object -Last 1) }
        if (-not $line) {
            $e = Get-Content -LiteralPath $err -Raw -Encoding UTF8
            throw "The patcher returned no result (exit code $($p.ExitCode)): $e"
        }
        return ($line | ConvertFrom-Json)
    } finally {
        if ($null -eq $prev) { Remove-Item Env:\ELECTRON_RUN_AS_NODE -ErrorAction SilentlyContinue } else { $env:ELECTRON_RUN_AS_NODE = $prev }
        Remove-Item -LiteralPath $out, $err -ErrorAction SilentlyContinue
    }
}

# 快速判断 app.asar 是否带有语言包：只读文件头（几十 KB～几 MB），不读整个文件
function Test-AsarPatched([string]$Asar) {
    $fs = [System.IO.File]::Open($Asar, 'Open', 'Read', 'ReadWrite')
    try {
        $b = New-Object byte[] 16
        if ($fs.Read($b, 0, 16) -ne 16) { return $false }
        $len = [BitConverter]::ToUInt32($b, 12)
        if ($len -le 0 -or $len -gt 64MB) { return $false }
        $hb = New-Object byte[] $len
        $fs.Position = 16
        $read = 0
        while ($read -lt $len) { $n = $fs.Read($hb, $read, $len - $read); if ($n -le 0) { break }; $read += $n }
        $json = [System.Text.Encoding]::UTF8.GetString($hb, 0, $read)
        return $json.Contains('"agy-i18n":{') -and $json.Contains('"marker.json"')
    } finally { $fs.Dispose() }
}

# 不打扰的系统通知（Windows PowerShell 5.1 的 WinRT；失败则静默）
function Show-AgyToast([string]$Title, [string]$Text) {
    try {
        [void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
        [void][Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime]
        $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
        $esc = { param($s) [System.Security.SecurityElement]::Escape($s) }
        $xml.LoadXml("<toast><visual><binding template='ToastGeneric'><text>$(& $esc $Title)</text><text>$(& $esc $Text)</text></binding></visual></toast>")
        $appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
        [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show([Windows.UI.Notifications.ToastNotification]::new($xml))
    } catch { }
}

$script:AgyTaskPath = '\agy-i18n\'
$script:AgyTaskName = 'AutoHeal'

# 注册"自动修复"计划任务：登录时 + 每 5 分钟；仅当前用户、无需管理员权限、隐藏运行
function Register-AgyAutoHeal([string]$DataDir) {
    if (-not (Get-Command Register-ScheduledTask -ErrorAction SilentlyContinue)) { return $false }
    $script = Join-Path $DataDir 'scripts\auto-heal.ps1'
    $ps = "powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$script`""
    # conhost --headless：不弹出控制台窗口
    $action = New-ScheduledTaskAction -Execute 'conhost.exe' -Argument "--headless $ps"
    $user = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
    $logon = New-ScheduledTaskTrigger -AtLogOn -User $user
    $repeat = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) -RepetitionInterval (New-TimeSpan -Minutes 5)
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable `
        -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Hours 5) -Hidden
    $principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Limited
    Register-ScheduledTask -TaskPath $script:AgyTaskPath -TaskName $script:AgyTaskName -Action $action `
        -Trigger @($logon, $repeat) -Settings $settings -Principal $principal `
        -Description 'Antigravity Language Pack: re-applies the language pack after Antigravity updates (never kills Antigravity).' -Force | Out-Null
    return $true
}

function Unregister-AgyAutoHeal {
    if (-not (Get-Command Unregister-ScheduledTask -ErrorAction SilentlyContinue)) { return }
    Get-ScheduledTask -TaskPath $script:AgyTaskPath -ErrorAction SilentlyContinue |
        Unregister-ScheduledTask -Confirm:$false -ErrorAction SilentlyContinue
}

# 以"双击打开"的方式启动 Antigravity：不继承本窗口，日志不会刷到这里
# 安装结束时问一次要不要给项目点 Star（默认点，按 n 取消）。已登录 gh 时直接用用户的账号点，否则打开 GitHub 页面。
# 只问一次（DataDir 里留标记）；控制台被重定向（无人值守）时不问。
$script:AgyRepo = 'AntigravityLanguagePack/AntigravityLanguagePack'
function Invoke-AgyStarPrompt([string]$DataDir) {
    $mark = Join-Path $DataDir 'star-asked'
    if (Test-Path -LiteralPath $mark) { return }
    try { if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected) { return } } catch { return }
    $url = "https://github.com/$($script:AgyRepo)"
    $gh = $null
    try {
        $cmd = Get-Command gh -ErrorAction SilentlyContinue
        if ($cmd) {
            & $cmd.Source auth status *> $null
            if ($LASTEXITCODE -eq 0) { $gh = $cmd.Source }
        }
    } catch { $gh = $null }
    Write-Host ''
    $a = Read-Host (T $(if ($gh) { 'starAskGh' } else { 'starAskWeb' }))
    try { Set-Content -LiteralPath $mark -Value (Get-Date -Format o) -Encoding ASCII } catch { }
    if ($a -eq 'n' -or $a -eq 'N') { return }
    if ($gh) {
        & $gh api -X PUT "/user/starred/$($script:AgyRepo)" --silent *> $null
        if ($LASTEXITCODE -eq 0) { Write-Ok (T 'starDone'); return }
        Write-Info (T 'starFailed' $url)
        return
    }
    try { Start-Process $url } catch { Write-Info (T 'starFailed' $url) }
}

function Start-AntigravityDetached([string]$AppDir) {
    $exe = Get-AntigravityExe $AppDir
    if (-not $exe) { return }
    if ([System.Environment]::OSVersion.Platform -eq 'Win32NT') { Start-Process -FilePath 'explorer.exe' -ArgumentList "`"$exe`"" }
    else { Start-Process -FilePath $exe }
}

# 结束前询问是否关闭窗口；出错时总是停下来让用户看清提示
function Wait-BeforeClose([bool]$NonInteractive, [bool]$Failed) {
    if ($NonInteractive) { return }
    Write-Host ''
    if ($Failed) { [void](Read-Host (T 'pressEnterClose')); return }
    $a = Read-Host (T 'closePrompt')
    if ($a -eq 'n' -or $a -eq 'N') { [void](Read-Host (T 'pressEnterClose')) }
}

# 安全读取 JSON 结果中可能不存在的字段（StrictMode 下直接访问会抛异常）
function Get-Prop($Obj, [string]$Name) {
    if ($null -ne $Obj -and $Obj.PSObject.Properties[$Name]) { return $Obj.$Name }
    return $null
}

function Write-AgyLog([string]$DataDir, [string]$Name, [string]$Text) {
    try {
        $dir = Join-Path $DataDir 'logs'
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        $line = '[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Text
        Add-Content -LiteralPath (Join-Path $dir $Name) -Value $line -Encoding UTF8
    } catch { }
}

# ---------- 自动更新（由自动修复计划任务调用） ----------
# 每 12 小时最多查一次 GitHub 最新版本；有新版本就下载、按 Release 公布的 SHA-256 校验、解压到 updates\，
# 等 Antigravity 关闭后用新版本的安装脚本安装。settings.json 中 "autoUpdate": false 可关闭。
$script:AgyUpdateApi = 'https://api.github.com/repos/AntigravityLanguagePack/AntigravityLanguagePack/releases/latest'
$script:AgyUpdateHours = 12

function Get-AgyPackageVersion([string]$Dir) {
    try { return [string](Get-Content -LiteralPath (Join-Path $Dir 'package.json') -Raw -Encoding UTF8 | ConvertFrom-Json).version } catch { return $null }
}

function Test-AgyNewerVersion([string]$A, [string]$B) {
    try { return ([version]$A) -gt ([version]$B) } catch { return $false }
}

function Get-AgySetting([string]$DataDir, [string]$Name) {
    try {
        $s = Get-Content -LiteralPath (Join-Path $DataDir 'settings.json') -Raw -Encoding UTF8 | ConvertFrom-Json
        return (Get-Prop $s $Name)
    } catch { return $null }
}

# 下载文件：使用系统代理（Windows PowerShell 默认读取"Internet 选项"里的代理设置）
function Invoke-AgyDownload([string]$Url, [string]$OutFile, [int]$TimeoutSec, [switch]$Api) {
    $ProgressPreference = 'SilentlyContinue'   # 进度条会让 Windows PowerShell 5.1 下载慢几十倍
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
    try { [Net.WebRequest]::DefaultWebProxy.Credentials = [Net.CredentialCache]::DefaultNetworkCredentials } catch { }
    $headers = @{ 'User-Agent' = 'agy-i18n-updater' }
    if ($Api) { $headers['Accept'] = 'application/vnd.github+json' }
    Invoke-WebRequest -Uri $Url -OutFile $OutFile -UseBasicParsing -TimeoutSec $TimeoutSec -Headers $headers
}

function Write-AgyUpdateLog([string]$DataDir, [string]$Text) { Write-AgyLog $DataDir 'self-update.log' $Text }

# 查询并下载新版本；返回解压后、已校验的目录，没有新版本时返回 $null
function Save-AgyUpdate([string]$DataDir, [string]$AppDir, [string]$Updates) {
    $api = if ($env:AGY_I18N_UPDATE_API) { $env:AGY_I18N_UPDATE_API } else { $script:AgyUpdateApi }
    $json = Join-Path $Updates 'latest.json'
    try { Invoke-AgyDownload $api $json 60 -Api } catch { Write-AgyUpdateLog $DataDir "check failed: $($_.Exception.Message)"; return $null }
    $r = Invoke-AgyCli $DataDir $AppDir @('release-info', '--file', $json, '--platform', 'windows')
    Remove-Item -LiteralPath $json -Force -ErrorAction SilentlyContinue
    if (-not (Get-Prop $r 'ok')) { Write-AgyUpdateLog $DataDir "check failed: $(Get-Prop $r 'message')"; return $null }
    if (-not (Get-Prop $r 'update')) {
        $why = Get-Prop $r 'reason'
        Write-AgyUpdateLog $DataDir ("up to date (installed v{0}, latest v{1}){2}" -f $r.version, (Get-Prop $r 'latest'), $(if ($why) { " $why" } else { '' }))
        return $null
    }
    $latest = [string]$r.latest
    Write-AgyUpdateLog $DataDir "downloading v$latest"
    $zip = Join-Path $Updates $r.asset
    $part = "$zip.part"
    $tmp = Join-Path $Updates 'extract'
    $dest = Join-Path $Updates "agy-i18n-$latest"
    try {
        Invoke-AgyDownload $r.url $part 900
        $hash = (Get-FileHash -LiteralPath $part -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($hash -ne $r.sha256) { throw "SHA-256 mismatch for $($r.asset): expected $($r.sha256), got $hash" }
        Move-Item -LiteralPath $part -Destination $zip -Force   # Expand-Archive 只认 .zip 扩展名
        foreach ($p in @($tmp, $dest)) { if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Recurse -Force } }
        Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force
        Move-Item -LiteralPath (Join-Path $tmp "agy-i18n-$latest") -Destination $dest
        foreach ($f in @('cli.js', 'scripts\install.ps1', 'dist\payload\boot.js')) {
            if (-not (Test-Path -LiteralPath (Join-Path $dest $f))) { throw "the downloaded package is missing $f" }
        }
        if ((Get-AgyPackageVersion $dest) -ne $latest) { throw "the downloaded package is not v$latest" }
        Set-Content -LiteralPath (Join-Path $dest '.verified') -Value $r.sha256 -Encoding ASCII
        Write-AgyUpdateLog $DataDir "v$latest downloaded and verified"
        return $dest
    } catch {
        Write-AgyUpdateLog $DataDir "download failed: $($_.Exception.Message)"
        if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force -ErrorAction SilentlyContinue }
        return $null
    } finally {
        foreach ($p in @($part, $zip, $tmp)) { if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Recurse -Force -ErrorAction SilentlyContinue } }
    }
}

# 返回 $true 表示刚刚装好了新版本
function Invoke-AgySelfUpdate([string]$DataDir, [string]$AppDir, [string]$Locale) {
    if ((Get-AgySetting $DataDir 'autoUpdate') -eq $false) { return $false }
    $updates = Join-Path $DataDir 'updates'
    $current = Get-AgyPackageVersion $DataDir
    $staged = $null
    foreach ($d in @(Get-ChildItem -LiteralPath $updates -Directory -Filter 'agy-i18n-*' -ErrorAction SilentlyContinue)) {
        $v = Get-AgyPackageVersion $d.FullName
        if ((Test-Path -LiteralPath (Join-Path $d.FullName '.verified')) -and (Test-AgyNewerVersion $v $current)) { $staged = $d.FullName }
        else { Remove-Item -LiteralPath $d.FullName -Recurse -Force -ErrorAction SilentlyContinue }   # 已过时或不完整
    }
    if (-not $staged) {
        $stamp = Join-Path $updates 'last-check'
        if ((Test-Path -LiteralPath $stamp) -and ((Get-Date) - (Get-Item -LiteralPath $stamp).LastWriteTime).TotalHours -lt $script:AgyUpdateHours) { return $false }
        New-Item -ItemType Directory -Force -Path $updates | Out-Null
        Set-Content -LiteralPath $stamp -Value (Get-Date -Format 'o') -Encoding ASCII
        $staged = Save-AgyUpdate $DataDir $AppDir $updates
        if (-not $staged) { return $false }
    }
    # Antigravity 运行时 app.asar 被占用：下次（5 分钟后）再试，绝不结束进程
    if (@(Get-AppProcesses $AppDir).Count -gt 0) { return $false }

    $version = Get-AgyPackageVersion $staged
    Write-AgyUpdateLog $DataDir "installing v$version"
    $ps = (Get-Process -Id $PID).Path
    $installArgs = @('-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path (Join-Path $staged 'scripts') 'install.ps1'),
        '-AppDir', $AppDir, '-Locale', $Locale, '-NonInteractive', '-FromUpdater')
    $ErrorActionPreference = 'Continue'   # 子进程写 stderr 时不要抛异常
    $out = & $ps @installArgs 2>&1 | Out-String
    $code = $LASTEXITCODE
    Remove-Item -LiteralPath $staged -Recurse -Force -ErrorAction SilentlyContinue
    if ($code -eq 0) {
        Write-AgyUpdateLog $DataDir "updated to v$version"
        Show-AgyToast (T 'toastTitle') (T 'updatedTo' $version)
        return $true
    }
    Write-AgyUpdateLog $DataDir ("install of v{0} failed (exit {1}): {2}" -f $version, $code, $out.Trim())
    return $false
}

# ---------- 安装后清理下载的安装包 ----------
$script:AgyPkgPattern = '^agy-i18n-\d+\.\d+\.\d+'

# 是否是本项目解压出来的安装包文件夹（或"全部解压缩"多套的一层同名文件夹）
function Test-AgyPackageDir([string]$Dir, [int]$Depth = 0) {
    if (Test-Path -LiteralPath (Join-Path $Dir '.git')) { return $false }
    if ((Test-Path -LiteralPath (Join-Path $Dir 'cli.js')) -and (Test-Path -LiteralPath (Join-Path $Dir 'scripts'))) { return $true }
    if ($Depth -gt 0) { return $false }
    $kids = @(Get-ChildItem -LiteralPath $Dir -Force -ErrorAction SilentlyContinue)
    return ($kids.Count -eq 1 -and $kids[0].PSIsContainer -and $kids[0].Name -match $script:AgyPkgPattern -and (Test-AgyPackageDir $kids[0].FullName 1))
}

# 找出要清理的内容：Self = 正在运行的安装包文件夹（窗口关闭后再删），Now = 旧的 zip 和旧版本文件夹（立即删除）
function Get-AgyCleanupTargets([string]$PackageRoot) {
    $pkg = (Resolve-Path -LiteralPath $PackageRoot).Path.TrimEnd('\', '/')
    if ((Split-Path -Leaf $pkg) -notmatch $script:AgyPkgPattern) { return $null }   # 源码目录等：不动
    if (-not (Test-AgyPackageDir $pkg 1)) { return $null }
    $self = $pkg
    $parent = Split-Path -Parent $pkg
    if (-not $parent) { return $null }
    # Windows"全部解压缩"会多套一层以 zip 命名的文件夹
    if ((Split-Path -Leaf $parent) -match ($script:AgyPkgPattern + '-(windows|macos)( \(\d+\))?$') -and @(Get-ChildItem -LiteralPath $parent -Force).Count -eq 1) {
        $self = $parent
        $parent = Split-Path -Parent $parent
        if (-not $parent) { return $null }
    }
    $now = @()
    foreach ($item in @(Get-ChildItem -LiteralPath $parent -Force -ErrorAction SilentlyContinue)) {
        if ($item.FullName.TrimEnd('\', '/') -eq $self) { continue }
        if ($item.Name -notmatch $script:AgyPkgPattern) { continue }
        if ($item.PSIsContainer) { if (Test-AgyPackageDir $item.FullName) { $now += $item.FullName } }
        elseif ($item.Name -match ($script:AgyPkgPattern + '-(windows|macos)( \(\d+\))?\.zip$')) { $now += $item.FullName }
    }
    return @{ Self = $self; Now = $now }
}

# 安装窗口关闭后再删除安装包文件夹（cmd 和本进程还在用它）
function Start-AgyDeferredDelete([string]$Path) {
    $wait = @($PID)
    try {
        $parentId = (Get-CimInstance Win32_Process -Filter "ProcessId=$PID" -ErrorAction Stop).ParentProcessId
        $parent = Get-Process -Id $parentId -ErrorAction Stop
        if ($parent.ProcessName -eq 'cmd') { $wait += $parentId }
    } catch { }
    $lit = $Path.Replace("'", "''")
    $cmd = "foreach (`$i in @($($wait -join ','))) { try { Wait-Process -Id `$i -Timeout 3600 -ErrorAction SilentlyContinue } catch { } }; " +
        "Start-Sleep -Seconds 1; for (`$n = 0; `$n -lt 10 -and (Test-Path -LiteralPath '$lit'); `$n++) { Remove-Item -LiteralPath '$lit' -Recurse -Force -ErrorAction SilentlyContinue; Start-Sleep -Seconds 2 }"
    $enc = [Convert]::ToBase64String([System.Text.Encoding]::Unicode.GetBytes($cmd))
    $ps = (Get-Process -Id $PID).Path
    $psArgs = "-NoProfile -NonInteractive -ExecutionPolicy Bypass -EncodedCommand $enc"
    $cwd = [System.IO.Path]::GetTempPath()
    if ([System.Environment]::OSVersion.Platform -eq 'Win32NT') {
        # conhost --headless：不弹出窗口（Windows Terminal 是默认终端时 -WindowStyle Hidden 不起作用）
        Start-Process -FilePath 'conhost.exe' -ArgumentList "--headless `"$ps`" $psArgs" -WorkingDirectory $cwd -WindowStyle Hidden
    } else {
        Start-Process -FilePath $ps -ArgumentList $psArgs -WorkingDirectory $cwd
    }
}

# 安装成功后清理：返回 @{ Removed = 已删除的名称; Deferred = $true/$false }
function Invoke-AgyCleanup([string]$PackageRoot) {
    $t = Get-AgyCleanupTargets $PackageRoot
    if (-not $t) { return $null }
    $removed = @()
    foreach ($p in $t.Now) {
        try { Remove-Item -LiteralPath $p -Recurse -Force -ErrorAction Stop; $removed += (Split-Path -Leaf $p) } catch { }
    }
    $deferred = $false
    try { Start-AgyDeferredDelete $t.Self; $deferred = $true } catch { }
    return @{ Removed = $removed; Deferred = $deferred }
}

# ---------- "设置 > 应用"中的卸载入口（仅当前用户，无需管理员权限） ----------
$script:AgyUninstallKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\agy-i18n'

function Register-AgyUninstallEntry([string]$DataDir, [string]$AppDir) {
    if ([System.Environment]::OSVersion.Platform -ne 'Win32NT') { return $false }
    $k = $script:AgyUninstallKey
    $cmd = Join-Path $DataDir 'uninstall.cmd'
    $shell = Join-Path $env:SystemRoot 'System32\cmd.exe'
    $exe = Get-AntigravityExe $AppDir
    $size = 0
    try { $size = [int]((Get-ChildItem -LiteralPath $DataDir -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1KB) } catch { }
    New-Item -Path $k -Force | Out-Null
    $strings = [ordered]@{
        DisplayName     = (T 'toastTitle')
        DisplayVersion  = (Get-AgyPackageVersion $DataDir)
        Publisher       = 'Antigravity Language Pack'
        UninstallString = "`"$shell`" /c `"`"$cmd`"`""
        InstallLocation = $DataDir
        DisplayIcon     = $(if ($exe) { "$exe,0" } else { $null })
        URLInfoAbout    = 'https://github.com/AntigravityLanguagePack/AntigravityLanguagePack'
        HelpLink        = 'https://github.com/AntigravityLanguagePack/AntigravityLanguagePack/issues'
        InstallDate     = (Get-Date -Format 'yyyyMMdd')
    }
    foreach ($n in $strings.Keys) {
        if ($strings[$n]) { New-ItemProperty -Path $k -Name $n -Value ([string]$strings[$n]) -PropertyType String -Force | Out-Null }
    }
    foreach ($n in @('NoModify', 'NoRepair')) { New-ItemProperty -Path $k -Name $n -Value 1 -PropertyType DWord -Force | Out-Null }
    if ($size -gt 0) { New-ItemProperty -Path $k -Name 'EstimatedSize' -Value $size -PropertyType DWord -Force | Out-Null }
    return $true
}

function Unregister-AgyUninstallEntry {
    if ([System.Environment]::OSVersion.Platform -ne 'Win32NT') { return }
    Remove-Item -Path $script:AgyUninstallKey -Recurse -Force -ErrorAction SilentlyContinue
}
