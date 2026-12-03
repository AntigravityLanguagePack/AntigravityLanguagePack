# Export English UI text from the local Antigravity that the dictionary does not cover yet (read-only).
# The result is saved to the Desktop as agy-missing-strings.json.
param([string]$AppDir, [switch]$NonInteractive)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'common.ps1')
$PackageRoot = Split-Path -Parent $PSScriptRoot
$script:AgyUiLang = Get-AgyDefaultLang $script:AgyDataDir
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
    Write-Info (T 'extractSend' $out)
} catch {
    Write-Err2 (T 'extractFailed' $_.Exception.Message)
    $failed = $true
}
Wait-BeforeClose $NonInteractive $failed
