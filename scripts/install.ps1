# Install or update the Antigravity Language Pack
#   powershell -ExecutionPolicy Bypass -File install.ps1 [-AppDir <folder>] [-Locale <code>|system] [-NoAutoHeal] [-NonInteractive]
# Without -Locale, an arrow-key menu asks for the language (used for these messages and as Antigravity's display language).
[CmdletBinding()]
param(
    [string]$AppDir,
    [string]$Locale,
    [switch]$NoAutoHeal,
    [switch]$NonInteractive
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'common.ps1')

$PackageRoot = Split-Path -Parent $PSScriptRoot
$DataDir = $script:AgyDataDir
$failed = $false

# 0) Language: -Locale > menu > last choice / system language
$default = Get-AgyDefaultLang $DataDir
if ($Locale) {
    if ($Locale -ne 'system' -and -not (Test-AgyLang $Locale)) { Write-Err2 "Unknown -Locale: $Locale"; exit 2 }
    $uiLang = if ($Locale -eq 'system') { $default } else { $Locale }
} elseif ($NonInteractive) {
    $uiLang = $default
    $Locale = $default
} else {
    $uiLang = Select-AgyLanguage $default
    $Locale = $uiLang
}
$script:AgyUiLang = $uiLang

try {
    Write-Info (T 'installTitle')
    $AppDir = Find-AntigravityDir $AppDir
    Write-Info (T 'appDir' $AppDir)

    if (-not (Test-Path -LiteralPath (Join-Path $PackageRoot 'dist\payload\boot.js'))) { throw (T 'incomplete') }

    # 1) Copy the pack to %LOCALAPPDATA%\agy-i18n (needed by the update bridge; backups and logs live here)
    $samePlace = [string]::Equals((Resolve-Path -LiteralPath $PackageRoot).Path.TrimEnd('\'), $DataDir.TrimEnd('\'), [System.StringComparison]::OrdinalIgnoreCase)
    if (-not $samePlace) {
        New-Item -ItemType Directory -Force -Path $DataDir | Out-Null
        foreach ($d in @('src', 'dist', 'locales', 'scripts')) {
            $target = Join-Path $DataDir $d
            if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Recurse -Force }
            Copy-Item -LiteralPath (Join-Path $PackageRoot $d) -Destination $target -Recurse -Force
        }
        foreach ($old in @('安装.cmd', '卸载.cmd')) { Remove-Item -LiteralPath (Join-Path $DataDir $old) -ErrorAction SilentlyContinue }
        foreach ($f in @('cli.js', 'package.json', 'README.md', 'LICENSE', 'install.cmd', 'uninstall.cmd', 'extract-strings.cmd')) {
            foreach ($p in @((Join-Path $PackageRoot $f), (Join-Path (Join-Path $PackageRoot 'launchers') $f))) {
                if (Test-Path -LiteralPath $p) { Copy-Item -LiteralPath $p -Destination (Join-Path $DataDir $f) -Force; break }
            }
        }
    }
    # Clear the Mark of the Web so Smart App Control / execution policy do not block the background scripts
    if ([System.Environment]::OSVersion.Platform -eq 'Win32NT') {
        try { Get-ChildItem -LiteralPath $DataDir -Recurse -File -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue } catch { }
    }
    @{ locale = $Locale; uiLang = $uiLang; appDir = $AppDir } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $DataDir 'settings.json') -Encoding UTF8

    # 2) Antigravity must be closed (it is never killed)
    if (-not (Wait-AppClosed $AppDir -NonInteractive:$NonInteractive)) {
        Write-Warn2 (T 'cancelled')
        Wait-BeforeClose $NonInteractive $true
        exit 3
    }

    # 3) Patch
    $r = Invoke-AgyCli $DataDir $AppDir @('apply', '--locale', $Locale)
    if (-not $r.ok) { throw (Get-AgyErrorText $r) }
    if ($r.status -eq 'already') { Write-Ok (T 'already' $r.version) } else { Write-Ok (T 'installed' $r.version) }
    Write-Info ''
    Write-Info (T 'howToSwitch')
    Write-Info (T 'howToUninstall' (Join-Path $DataDir 'uninstall.cmd'))
    Write-AgyLog $DataDir 'install.log' "installed v$($r.version) locale=$Locale ui=$uiLang app=$AppDir"

    # Auto-heal: restore the pack after any kind of Antigravity update
    if ($NoAutoHeal) {
        Unregister-AgyAutoHeal
        Write-Info (T 'healOff')
    } else {
        try { if (Register-AgyAutoHeal $DataDir) { Write-Ok (T 'healOn') } } catch { Write-Warn2 (T 'healFailed' $_.Exception.Message) }
    }

    if (-not $NonInteractive) {
        $ans = Read-Host (T 'launchPrompt')
        if ($ans -ne 'n' -and $ans -ne 'N') { Start-AntigravityDetached $AppDir }
    }
} catch {
    Write-Err2 (T 'installFailed' $_.Exception.Message)
    Write-Info (T 'noChange')
    $failed = $true
}
Wait-BeforeClose $NonInteractive $failed
if ($failed) { exit 1 }
exit 0
