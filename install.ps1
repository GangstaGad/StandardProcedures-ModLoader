[CmdletBinding()]
param(
    [string]$GameDir = "",
    [string]$RepoUrl = "https://github.com/GangstaGad/StandardProcedures-ModLoader.git",
    [string]$Branch = ""
)

$ErrorActionPreference = "Stop"
$script:RepoUrl = $RepoUrl
$script:Branch = $Branch

function Write-Step([string]$Message) {
    Write-Host "[*] $Message" -ForegroundColor Cyan
}

function Write-Ok([string]$Message) {
    Write-Host "[+] $Message" -ForegroundColor Green
}

function Write-Warn([string]$Message) {
    Write-Host "[!] $Message" -ForegroundColor Yellow
}

function Get-GitExe {
    $cmd = Get-Command git.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }

    $candidates = @()
    if ($env:ProgramFiles) {
        $candidates += (Join-Path $env:ProgramFiles "Git\cmd\git.exe")
    }
    if (${env:ProgramFiles(x86)}) {
        $candidates += (Join-Path ${env:ProgramFiles(x86)} "Git\cmd\git.exe")
    }
    if ($env:LOCALAPPDATA) {
        $candidates += (Join-Path $env:LOCALAPPDATA "Programs\Git\cmd\git.exe")
    }
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) {
            return $candidate
        }
    }
    return $null
}

function Ensure-Git {
    $git = Get-GitExe
    if ($git) {
        return $git
    }

    Write-Warn "Git not found. Installing Git via winget..."
    $winget = Get-Command winget.exe -ErrorAction SilentlyContinue
    if (-not $winget) {
        throw "Neither git nor winget was found. Install Git manually or install App Installer (winget)."
    }

    & $winget.Source install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements --silent 2>&1 | Out-Host
    $wingetExit = $LASTEXITCODE

    $machinePath = [Environment]::GetEnvironmentVariable("Path", "Machine")
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $env:Path = (($machinePath, $userPath) | Where-Object { $_ }) -join ";"

    $git = Get-GitExe
    if (-not $git) {
        if ($wingetExit -ne 0) {
            throw "winget failed to install Git (exit code $wingetExit)."
        }
        throw "Git was installed but git.exe was not found. Restart PowerShell and run install.ps1 again."
    }
    return $git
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

function Get-RepoDir {
    $cacheRoot = Join-Path $env:LOCALAPPDATA "StandardProceduresModLoader"
    return (Join-Path $cacheRoot "repo")
}

function Update-ModRepo([string]$GitExe) {
    $repoDir = Get-RepoDir
    $cacheRoot = Split-Path -Parent $repoDir

    if (Test-Path -LiteralPath (Join-Path $repoDir ".git")) {
        Write-Step "Updating mod repository via git..."
        & $GitExe -C $repoDir pull --ff-only 2>&1 | Out-Host
        if ($LASTEXITCODE -ne 0) {
            throw "git pull failed with exit code $LASTEXITCODE. Delete '$repoDir' and run the installer again."
        }
    } else {
        if (Test-Path -LiteralPath $repoDir) {
            Remove-Item -LiteralPath $repoDir -Recurse -Force
        }
        New-Item -ItemType Directory -Force -Path $cacheRoot | Out-Null
        Write-Step "Cloning mod repository via git..."
        $cloneArgs = @("clone", "--depth", "1")
        if ($script:Branch) { $cloneArgs += @("--branch", $script:Branch) }
        $cloneArgs += @($script:RepoUrl, $repoDir)
        & $GitExe @cloneArgs 2>&1 | Out-Host
        if ($LASTEXITCODE -ne 0) {
            throw "git clone failed with exit code $LASTEXITCODE. Repo: $($script:RepoUrl)"
        }
    }
    return $repoDir
}

function Read-Base64Bytes([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Payload file not found: $Path"
    }
    $text = [IO.File]::ReadAllText($Path)
    $text = $text -replace "\s+", ""
    return [Convert]::FromBase64String($text)
}

function Update-PckWithLoader([string]$SourcePck, [string]$TargetPck, [byte[]]$NewNetworkGdc) {
    $sourceLength = (Get-Item -LiteralPath $SourcePck).Length
    if ($sourceLength -lt 1024) {
        throw "Source PCK is too small or corrupted: $SourcePck"
    }

    $fs = [IO.File]::Open($SourcePck, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read)
    try {
        $br = New-Object IO.BinaryReader($fs)
        $magic = $br.ReadUInt32()
        if ($magic -ne 0x43504447) {
            throw "Unsupported PCK: bad magic (expected GDPC)."
        }
        $packVersion = $br.ReadUInt32()
        if ($packVersion -ne 4) {
            throw "Unsupported PCK format version: $packVersion (expected 4)."
        }
        $null = $br.ReadUInt32() # major
        $null = $br.ReadUInt32() # minor
        $null = $br.ReadUInt32() # patch
        $null = $br.ReadUInt32() # flags
        $fileBase = $br.ReadUInt64()
        $dirOffset = $br.ReadUInt64()

        if ($dirOffset -eq 0 -or $dirOffset -ge [uint64]$sourceLength) {
            throw "Invalid PCK directory offset."
        }

        $dirLength = [int]($sourceLength - [long]$dirOffset)
        $fs.Position = [long]$dirOffset
        $dirBytes = $br.ReadBytes($dirLength)
        if ($dirBytes.Length -ne $dirLength) {
            throw "Failed to read PCK directory."
        }

        $fileCount = [BitConverter]::ToUInt32($dirBytes, 0)
        $pos = 4
        $targetFieldsPos = -1
        for ($i = 0; $i -lt $fileCount; $i++) {
            if (($pos + 4) -gt $dirBytes.Length) { throw "Corrupted PCK directory." }
            $pathLength = [BitConverter]::ToUInt32($dirBytes, $pos)
            $pathStart = $pos + 4
            $fieldsPos = $pathStart + $pathLength
            if (($fieldsPos + 36) -gt $dirBytes.Length) { throw "Corrupted PCK directory entry." }
            $entryPath = [Text.Encoding]::UTF8.GetString($dirBytes, $pathStart, $pathLength).TrimEnd([char]0)
            if ($entryPath -eq "multiplayer/network.gdc") {
                $targetFieldsPos = $fieldsPos
            }
            $pos = $fieldsPos + 36
        }
        if ($targetFieldsPos -lt 0) {
            throw "File multiplayer/network.gdc was not found in the PCK."
        }

        $md5 = [Security.Cryptography.MD5]::Create()
        try {
            $hash = $md5.ComputeHash($NewNetworkGdc)
        } finally {
            $md5.Dispose()
        }

        $absPayloadOffset = [long]$dirOffset
        $relPayloadOffset = [uint64]($absPayloadOffset - [long]$fileBase)
        $padding = (16 - ($NewNetworkGdc.Length % 16)) % 16
        $newDirOffset = [uint64]($absPayloadOffset + $NewNetworkGdc.Length + $padding)

        if (Test-Path -LiteralPath $TargetPck) {
            Remove-Item -LiteralPath $TargetPck -Force
        }
        Copy-Item -LiteralPath $SourcePck -Destination $TargetPck -Force

        $outFs = [IO.File]::Open($TargetPck, [IO.FileMode]::Open, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
        try {
            $outFs.Position = $absPayloadOffset
            $outFs.Write($NewNetworkGdc, 0, $NewNetworkGdc.Length)
            if ($padding -gt 0) {
                $zeroPad = New-Object byte[] $padding
                $outFs.Write($zeroPad, 0, $padding)
            }

            [BitConverter]::GetBytes([uint64]$relPayloadOffset).CopyTo($dirBytes, $targetFieldsPos)
            [BitConverter]::GetBytes([uint64]$NewNetworkGdc.Length).CopyTo($dirBytes, $targetFieldsPos + 8)
            $hash.CopyTo($dirBytes, $targetFieldsPos + 16)

            $outFs.Position = [long]$newDirOffset
            $outFs.Write($dirBytes, 0, $dirBytes.Length)
            $outFs.SetLength([long]$newDirOffset + $dirBytes.Length)

            $outFs.Position = 0x20
            $outFs.Write([BitConverter]::GetBytes([uint64]$newDirOffset), 0, 8)
            $outFs.Flush()
        } finally {
            $outFs.Dispose()
        }

        # Quick verification of the written header.
        $verifyFs = [IO.File]::Open($TargetPck, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read)
        try {
            $verifyFs.Position = 0x20
            $headerDirBytes = New-Object byte[] 8
            $read = $verifyFs.Read($headerDirBytes, 0, 8)
            if ($read -ne 8 -or [BitConverter]::ToUInt64($headerDirBytes, 0) -ne $newDirOffset) {
                throw "Failed to verify patched PCK header."
            }
        } finally {
            $verifyFs.Dispose()
        }
    } finally {
        $fs.Dispose()
    }
}

function Main {
    Write-Step "Checking Git..."
    $git = Ensure-Git
    Write-Ok "Using Git: $git"

    $resolvedGameDir = Resolve-GameDir $GameDir
    Write-Ok "Game folder: $resolvedGameDir"

    $repoDir = Update-ModRepo $git
    Write-Ok "Mod repository: $repoDir"

    $networkPayloadPath = Join-Path $repoDir "payload\network.gdc.b64"
    $modPayloadPath = Join-Path $repoDir "payload\rgb_colors.pck.b64"
    $networkBytes = Read-Base64Bytes $networkPayloadPath
    $modBytes = Read-Base64Bytes $modPayloadPath

    $gamePck = Join-Path $resolvedGameDir "Standard_Procedures.pck"
    $backupPck = Join-Path $resolvedGameDir "Standard_Procedures.pck.modloader-backup"
    $tempPck = Join-Path $resolvedGameDir "Standard_Procedures.pck.modloader-tmp"

    if (-not (Test-Path -LiteralPath $backupPck)) {
        Write-Step "Backing up original PCK..."
        try {
            Copy-Item -LiteralPath $gamePck -Destination $backupPck -Force
        } catch {
            throw "Could not create backup. Close the game and run the installer again. Error: $($_.Exception.Message)"
        }
    } else {
        Write-Step "Using existing clean backup: $backupPck"
    }

    Write-Step "Patching PCK with mod loader..."
    try {
        Update-PckWithLoader -SourcePck $backupPck -TargetPck $tempPck -NewNetworkGdc $networkBytes
        if (Test-Path -LiteralPath $tempPck) {
            Move-Item -LiteralPath $tempPck -Destination $gamePck -Force
        } else {
            throw "Patched PCK was not created."
        }
    } catch {
        if (Test-Path -LiteralPath $tempPck) {
            Remove-Item -LiteralPath $tempPck -Force -ErrorAction SilentlyContinue
        }
        throw "PCK patch failed. Close the game and try again. Error: $($_.Exception.Message)"
    }

    $modsDir = Join-Path $resolvedGameDir "mods"
    New-Item -ItemType Directory -Force -Path $modsDir | Out-Null
    $modPck = Join-Path $modsDir "rgb_colors.pck"
    [IO.File]::WriteAllBytes($modPck, $modBytes)

    Write-Ok "Mod loader installed into Standard_Procedures.pck"
    Write-Ok "RGB palette mod installed into mods\rgb_colors.pck"
    Write-Host ""
    Write-Host "Done. Launch Standard_Procedures.exe from:" -ForegroundColor Green
    Write-Host "  $resolvedGameDir"
    Write-Host ""
    Write-Host "Note: other players need this mod too to see RGB clothing colors." -ForegroundColor Yellow
}

try {
    Main
} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
