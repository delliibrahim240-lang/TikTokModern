<#
.SYNOPSIS
    Helper for Windows users to patch a decrypted TikTok .ipa with TikTokModern via WSL + Cyan,
    or guide direct Sideloadly injection without WSL.

.EXAMPLE
    .\scripts\patch-ipa.ps1 -InputIpa "C:\path\to\TikTok_decrypted.ipa" -TweakFile ".\dist\TikTokModern.deb"
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$InputIpa,

    [string]$TweakFile = ".\dist\TikTokModern.deb",

    [string]$OutputIpa = ".\TikTokModern.ipa",

    [string]$AppName = "",

    [string]$BundleId = ""
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $InputIpa)) {
    throw "Input IPA not found: $InputIpa"
}
if (-not (Test-Path -LiteralPath $TweakFile)) {
    throw "Tweak file not found: $TweakFile. Download TikTokModern.deb / TikTokModern.dylib from your GitHub Actions build first."
}

$wslCmd = Get-Command wsl.exe -ErrorAction SilentlyContinue
if (-not $wslCmd) {
    Write-Warning "WSL is not installed on this Windows machine."
    Write-Host ""
    Write-Host "You have two zero-WSL options on Windows:" -ForegroundColor Cyan
    Write-Host "  1. Sideloadly Direct Injection (fastest):"
    Write-Host "     - Open Sideloadly, drag '$InputIpa' into the IPA box"
    Write-Host "     - Click 'Advanced Options' -> 'Inject dylibs/frameworks'"
    Write-Host "     - Add 'TikTokModern.dylib' (or 'TikTokModern.deb') and click Start"
    Write-Host "  2. GitHub Actions Cloud Patcher:"
    Write-Host "     - Run the 'Build TikTokModern' workflow in GitHub -> Actions -> Run workflow"
    Write-Host "     - Provide your decrypted IPA URL in 'ipa_url' (or secret TIKTOK_IPA_URL)"
    Write-Host "     - Download the pre-patched 'TikTokModern.ipa' artifact for AltStore / SideStore / Sideloadly"
    exit 1
}

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$resolvedInput = (Resolve-Path -LiteralPath $InputIpa).Path
$resolvedTweak = (Resolve-Path -LiteralPath $TweakFile).Path
$resolvedOutDir = Split-Path -Parent (Join-Path (Get-Location).Path $OutputIpa)
if (-not (Test-Path -LiteralPath $resolvedOutDir)) {
    New-Item -ItemType Directory -Path $resolvedOutDir -Force | Out-Null
}
$resolvedOutput = Join-Path (Resolve-Path -LiteralPath $resolvedOutDir).Path (Split-Path -Leaf $OutputIpa)

function Convert-ToWslPath([string]$WinPath) {
    $escaped = $WinPath -replace '\\', '/'
    $out = & wsl.exe wslpath -a "$escaped"
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to convert path to WSL path: $WinPath"
    }
    return ($out | Select-Object -First 1).Trim()
}

$wslRepo   = Convert-ToWslPath $repoRoot
$wslInput  = Convert-ToWslPath $resolvedInput
$wslTweak  = Convert-ToWslPath $resolvedTweak
$wslOutput = Convert-ToWslPath $resolvedOutput

$envPrefix = ""
if ($AppName)  { $envPrefix += "APP_NAME='$($AppName -replace "'","'\''")' " }
if ($BundleId) { $envPrefix += "BUNDLE_ID='$($BundleId -replace "'","'\''")' " }

$bashCmd = "cd '$wslRepo' && ${envPrefix}bash ./scripts/patch-ipa.sh '$wslInput' '$wslTweak' '$wslOutput'"
Write-Host "Invoking WSL Cyan patcher..." -ForegroundColor Cyan
& wsl.exe bash -lc $bashCmd
if ($LASTEXITCODE -ne 0) {
    throw "WSL patch-ipa.sh failed with exit code $LASTEXITCODE"
}

Write-Host "Patched IPA ready: $resolvedOutput" -ForegroundColor Green
