# Uninstall the language pack: restore the original app.asar byte for byte and remove %LOCALAPPDATA%\agy-i18n
#   powershell -ExecutionPolicy Bypass -File uninstall.ps1 [-AppDir <folder>] [-KeepFiles] [-NonInteractive]
[CmdletBinding()]
param(
    [string]$AppDir,
    [switch]$KeepFiles,
    [switch]$NonInteractive
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'common.ps1')

$PackageRoot = Split-Path -Parent $PSScriptRoot
$DataDir = $script:AgyDataDir
if (-not (Test-Path -LiteralPath (Join-Path $DataDir 'cli.js'))) { $DataDir = $PackageRoot }
$script:AgyUiLang = Get-AgyDefaultLang $script:AgyDataDir
$failed = $false

try {
    Write-Info (T 'uninstallTitle')
    if (-not $AppDir) {
        $settings = Join-Path $DataDir 'settings.json'
        if (Test-Path -LiteralPath $settings) {
            try { $AppDir = (Get-Content -LiteralPath $settings -Raw -Encoding UTF8 | ConvertFrom-Json).appDir } catch { }
        }
    }
    $AppDir = Find-AntigravityDir $AppDir
    Write-Info (T 'appDir' $AppDir)

    if (-not (Wait-AppClosed $AppDir -NonInteractive:$NonInteractive)) {
        Write-Warn2 (T 'cancelled')
        Wait-BeforeClose $NonInteractive $true
        exit 3
    }

    $r = Invoke-AgyCli $DataDir $AppDir @('remove')
    if (-not $r.ok) { throw (Get-AgyErrorText $r) }
    if ($r.status -eq 'not-patched') { Write-Ok (T 'notPatched') } else { Write-Ok (T 'restored') }

    Unregister-AgyAutoHeal
    Unregister-AgyUninstallEntry
    if (-not $KeepFiles -and (Test-Path -LiteralPath $script:AgyDataDir)) {
        Set-Location -LiteralPath ([System.IO.Path]::GetTempPath())
        Remove-Item -LiteralPath $script:AgyDataDir -Recurse -Force -ErrorAction SilentlyContinue
        # What is still in use (this window's uninstall.cmd, its working folder) goes once the window closes
        if (Test-Path -LiteralPath $script:AgyDataDir) { try { Start-AgyDeferredDelete $script:AgyDataDir } catch { } }
        Write-Ok (T 'deleted' $script:AgyDataDir)
    }
    Write-Info (T 'configNote')
} catch {
    Write-Err2 (T 'uninstallFailed' $_.Exception.Message)
    Write-Info (T 'fallback')
    $failed = $true
}
Wait-BeforeClose $NonInteractive $failed
if ($failed) { exit 1 }
exit 0
