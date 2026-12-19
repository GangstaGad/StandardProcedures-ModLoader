[CmdletBinding()]
param(
    [string]$GameDir = ""
)

$ErrorActionPreference = "Stop"

function Write-Step([string]$Message) {
    Write-Host "[*] $Message" -ForegroundColor Cyan
}

function Write-Ok([string]$Message) {
    Write-Host "[+] $Message" -ForegroundColor Green
}

function Resolve-GameDir([string]$RequestedDir) {
    $candidates = @()
    if ($RequestedDir) { $candidates += $RequestedDir }
    $candidates += "C:\Games\Standard Procedures"
    if ($env:ProgramFiles) { $candidates += (Join-Path $env:ProgramFiles "Standard Procedures") }
    if (${env:ProgramFiles(x86)}) { $candidates += (Join-Path ${env:ProgramFiles(x86)} "Standard Procedures") }
    $candidates += (Join-Path $PSScriptRoot "Standard Procedures")

    foreach ($candidate in $candidates) {
        if (-not $candidate) { continue }
        $pck = Join-Path $candidate "Standard_Procedures.pck"
        $exe = Join-Path $candidate "Standard_Procedures.exe"
        if ((Test-Path -LiteralPath $pck) -and (Test-Path -LiteralPath $exe)) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }
    throw "Standard Procedures not found. Pass -GameDir '<path to the game folder>'."
}

try {
    $resolvedGameDir = Resolve-GameDir $GameDir
    Write-Ok "Game folder: $resolvedGameDir"

    $modPck = Join-Path $resolvedGameDir "mods\rgb_colors.pck"
    if (Test-Path -LiteralPath $modPck) {
        Remove-Item -LiteralPath $modPck -Force
        Write-Ok "Removed mods\rgb_colors.pck"
    } else {
        Write-Step "mods\rgb_colors.pck not found (already removed)."
    }

    $gamePck = Join-Path $resolvedGameDir "Standard_Procedures.pck"
    $backupPck = Join-Path $resolvedGameDir "Standard_Procedures.pck.modloader-backup"
    $tempPck = Join-Path $resolvedGameDir "Standard_Procedures.pck.modloader-tmp"

    if (Test-Path -LiteralPath $backupPck) {
        Write-Step "Restoring original Standard_Procedures.pck..."
        Copy-Item -LiteralPath $backupPck -Destination $tempPck -Force
        Move-Item -LiteralPath $tempPck -Destination $gamePck -Force
        Remove-Item -LiteralPath $backupPck -Force
        Write-Ok "Original PCK restored."
    } else {
        Write-Host "[!] Backup PCK not found: $backupPck" -ForegroundColor Yellow
        Write-Host "    Mod loads from mods\rgb_colors.pck remains removed; the embedded loader stays in PCK." -ForegroundColor Yellow
    }

    Write-Host ""
    Write-Host "Uninstall complete." -ForegroundColor Green
} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
