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
        & $rt.Path (Join-Path $PackageRoot 'src\extract-strings.js') --app-dir $AppDir
    } finally {
        if ($null -eq $prev) { Remove-Item Env:\ELECTRON_RUN_AS_NODE -ErrorAction SilentlyContinue } else { $env:ELECTRON_RUN_AS_NODE = $prev }
    }
    Write-Info '请把桌面上的 agy-missing-strings.json 发给维护者，用于补全词典。'
} catch {
    Write-Err2 "提取失败：$($_.Exception.Message)"
    $failed = $true
}
Wait-BeforeClose $NonInteractive $failed
