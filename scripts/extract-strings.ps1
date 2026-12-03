# 提取本机 Antigravity 界面里词典还没有的英文文案（只读），结果保存到桌面 agy-missing-strings.json
param([string]$AppDir, [switch]$NonInteractive)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'common.ps1')
$PackageRoot = Split-Path -Parent $PSScriptRoot
$failed = $false
try {
    $AppDir = Find-AntigravityDir $AppDir
    $rt = Get-JsRuntime $AppDir
    $prev = $env:ELECTRON_RUN_AS_NODE
    try {
        if ($rt.RunAsNode) { $env:ELECTRON_RUN_AS_NODE = '1' }
        # 用系统报告的真实桌面路径（桌面可能被 OneDrive 重定向）
        $out = Join-Path ([Environment]::GetFolderPath('Desktop')) 'agy-missing-strings.json'
        # 通过管道输出：等待提取程序结束后再继续（Antigravity.exe 是图形程序，直接调用不会等待）
        & $rt.Path (Join-Path $PackageRoot 'src\extract-strings.js') --app-dir $AppDir --out $out 2>&1 | Out-Host
    } finally {
        if ($null -eq $prev) { Remove-Item Env:\ELECTRON_RUN_AS_NODE -ErrorAction SilentlyContinue } else { $env:ELECTRON_RUN_AS_NODE = $prev }
    }
    Write-Info ''
    Write-Info "请把 $out 发给维护者，用于补全词典。"
} catch {
    Write-Err2 "提取失败：$($_.Exception.Message)"
    $failed = $true
}
Wait-BeforeClose $NonInteractive $failed
