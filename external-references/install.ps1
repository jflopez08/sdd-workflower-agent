# install.ps1 — Install or upgrade jira-mcp on Windows
#
# Usage:
#   # Install latest release (requires a GHE personal access token in $env:GHE_TOKEN)
#   $headers = @{ Authorization = "token $env:GHE_TOKEN" }
#   irm -Headers $headers https://raw.github.ibm.com/jfls/jira-mcp/main/install.ps1 | iex
#
#   # Upgrade to a specific version
#   $env:VERSION = "v1.17.0"; irm .../install.ps1 | iex
#
# Environment variables (set before piping):
#   $env:VERSION     — override the release to install (default: latest)
#   $env:INSTALL_DIR — override the install directory
#                      (default: %LOCALAPPDATA%\Programs\jira-mcp)
#   $env:GHE_HOST    — GitHub Enterprise host (default: github.ibm.com)
#   $env:REPO        — repository path (default: jfls/jira-mcp)
#
# Requirements: PowerShell 5.1+ or PowerShell 7+

#Requires -Version 5.1
[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# ---------------------------------------------------------------------------
# Configuration (overridable via environment variables)
# ---------------------------------------------------------------------------
$GheHost    = if ($env:GHE_HOST)    { $env:GHE_HOST }    else { "github.ibm.com" }
$Repo       = if ($env:REPO)        { $env:REPO }        else { "jfls/jira-mcp" }
$InstallDir = if ($env:INSTALL_DIR) { $env:INSTALL_DIR } else {
    Join-Path $env:LOCALAPPDATA "Programs\jira-mcp"
}
$BinaryName = "jira-mcp.exe"
$GheToken   = if ($env:GHE_TOKEN) { $env:GHE_TOKEN } else { "" }

# ---------------------------------------------------------------------------
# Logging helpers
# ---------------------------------------------------------------------------
function Write-Info    { param([string]$Msg) Write-Host "[INFO]    $Msg" -ForegroundColor Cyan }
function Write-Success { param([string]$Msg) Write-Host "[SUCCESS] $Msg" -ForegroundColor Green }
function Write-Warn    { param([string]$Msg) Write-Host "[WARN]    $Msg" -ForegroundColor Yellow }
function Write-Err     { param([string]$Msg) Write-Host "[ERROR]   $Msg" -ForegroundColor Red }

# ---------------------------------------------------------------------------
# Detect Windows architecture
# ---------------------------------------------------------------------------
function Get-Architecture {
    # Check for ARM64 first (Get-CimInstance is preferred; fall back to WMI)
    try {
        $cpu = (Get-CimInstance -ClassName Win32_Processor -ErrorAction Stop).Description
    } catch {
        $cpu = (Get-WmiObject Win32_Processor).Description
    }

    if ($cpu -match "ARM64|Qualcomm|Apple") {
        return "arm64"
    }

    if ([Environment]::Is64BitOperatingSystem) {
        return "amd64"
    }

    return "386"
}

# ---------------------------------------------------------------------------
# Resolve the version to install (latest if not specified)
# ---------------------------------------------------------------------------
function Resolve-Version {
    if ($env:VERSION) {
        Write-Info "Using specified version: $($env:VERSION)"
        return $env:VERSION
    }

    Write-Info "Fetching latest release from $GheHost..."
    $apiUrl = "https://$GheHost/api/v3/repos/$Repo/releases/latest"

    $authHeaders = @{}
    if ($GheToken) { $authHeaders["Authorization"] = "token $GheToken" }

    try {
        $release = Invoke-RestMethod -Uri $apiUrl -Headers $authHeaders -UseBasicParsing
    } catch {
        Write-Err "Failed to fetch latest release from $apiUrl"
        Write-Err $_.Exception.Message
        Write-Err "Check your network access to $GheHost or set `$env:VERSION` explicitly."
        exit 1
    }

    $tag = $release.tag_name
    if (-not $tag) {
        Write-Err "Could not determine latest release version."
        Write-Err "Check your network access to $GheHost or set `$env:VERSION` explicitly."
        exit 1
    }

    Write-Info "Latest release: $tag"
    return $tag
}

# ---------------------------------------------------------------------------
# Download release archive and verify checksum
# ---------------------------------------------------------------------------
function Invoke-DownloadAndVerify {
    param(
        [string]$Version,
        [string]$Arch
    )

    $archiveName = "jira-mcp-${Version}-windows-${Arch}.zip"
    $tmpDir      = Join-Path $env:TEMP "jira-mcp-install-$(Get-Random)"

    New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null

    $authHeaders = @{}
    if ($GheToken) { $authHeaders["Authorization"] = "token $GheToken" }

    try {
        # --- Resolve asset URLs via API to avoid SAML redirect on direct download URLs ---
        $releaseApi = "https://$GheHost/api/v3/repos/$Repo/releases/tags/$Version"
        $releaseJson = Invoke-RestMethod -Uri $releaseApi -Headers $authHeaders -UseBasicParsing
        $assetHeaders = $authHeaders + @{ Accept = "application/octet-stream" }

        $archiveAsset = $releaseJson.assets | Where-Object { $_.name -eq $archiveName } | Select-Object -First 1
        $sumsAsset    = $releaseJson.assets | Where-Object { $_.name -eq "SHA256SUMS.txt" } | Select-Object -First 1

        if (-not $archiveAsset -or -not $sumsAsset) {
            Write-Err "Could not find release assets for $Version."
            Write-Err "Check that the release exists: https://$GheHost/$Repo/releases/tag/$Version"
            exit 1
        }

        # --- Download archive ---
        Write-Info "Downloading $archiveName..."
        $archivePath = Join-Path $tmpDir $archiveName
        Invoke-WebRequest -Uri $archiveAsset.url -Headers $assetHeaders -OutFile $archivePath -UseBasicParsing

        # --- Download checksums ---
        Write-Info "Verifying checksum..."
        $sumsPath = Join-Path $tmpDir "SHA256SUMS.txt"
        Invoke-WebRequest -Uri $sumsAsset.url -Headers $assetHeaders -OutFile $sumsPath -UseBasicParsing

        # --- Detect HTML redirect (SAML auth wall) ---
        $sumsContent = Get-Content $sumsPath -Raw
        if ($sumsContent -match "<!DOCTYPE html>") {
            Write-Err "Download returned an HTML page — authentication may be required."
            Write-Err "Set `$env:GHE_TOKEN to a valid personal access token and retry."
            Remove-Item -Recurse -Force $tmpDir
            exit 1
        }

        # --- Locate expected hash ---
        $expectedLine = $sumsContent -split "`n" | Where-Object { $_ -match [regex]::Escape($archiveName) } | Select-Object -First 1
        if (-not $expectedLine) {
            Write-Warn "No checksum entry found for $archiveName in SHA256SUMS.txt — skipping verification."
        } else {
            $expectedHash = ($expectedLine -split '\s+')[0].ToUpper()
            $actualHash   = (Get-FileHash -Path $archivePath -Algorithm SHA256).Hash.ToUpper()

            if ($actualHash -ne $expectedHash) {
                Write-Err "Checksum mismatch!"
                Write-Err "  Expected : $expectedHash"
                Write-Err "  Got      : $actualHash"
                Remove-Item -Recurse -Force $tmpDir
                exit 1
            }
            Write-Success "Checksum verified."
        }

        # --- Extract archive ---
        Write-Info "Extracting binary..."
        Expand-Archive -Path $archivePath -DestinationPath $tmpDir -Force

        # Archive structure: jira-mcp/jira-mcp.exe (mirrors install.sh convention)
        $candidates = @(
            (Join-Path $tmpDir "jira-mcp\jira-mcp.exe"),
            (Join-Path $tmpDir "jira-mcp.exe")
        )
        $extracted = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
        if (-not $extracted) {
            Write-Err "Binary not found after extraction."
            Write-Err "Searched: $($candidates -join ', ')"
            Remove-Item -Recurse -Force $tmpDir
            exit 1
        }

        return @{ Binary = $extracted; TmpDir = $tmpDir }

    } catch {
        if (Test-Path $tmpDir) { Remove-Item -Recurse -Force $tmpDir -ErrorAction SilentlyContinue }
        Write-Err "Download failed: $($_.Exception.Message)"
        exit 1
    }
}

# ---------------------------------------------------------------------------
# Install binary to InstallDir
# ---------------------------------------------------------------------------
function Install-Binary {
    param(
        [string]$SourcePath,
        [string]$Version
    )

    if (-not (Test-Path $InstallDir)) {
        New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    }

    $dest = Join-Path $InstallDir $BinaryName
    Copy-Item -Path $SourcePath -Destination $dest -Force
    Write-Success "Installed jira-mcp $Version → $dest"
}

# ---------------------------------------------------------------------------
# Ensure InstallDir is on the user PATH
# ---------------------------------------------------------------------------
function Ensure-Path {
    $userPath = [Environment]::GetEnvironmentVariable("PATH", "User")
    $pathParts = $userPath -split ";" | Where-Object { $_ -ne "" }

    if ($pathParts -contains $InstallDir) {
        return  # already on PATH
    }

    $newPath = ($pathParts + $InstallDir) -join ";"
    [Environment]::SetEnvironmentVariable("PATH", $newPath, "User")

    # Also update the current session so the binary is usable immediately
    $env:PATH = "$InstallDir;$env:PATH"

    Write-Warn "$InstallDir added to your user PATH."
    Write-Warn "Restart your terminal (or open a new session) to use jira-mcp from any directory."
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
function Main {
    Write-Host ""
    Write-Info "jira-mcp installer for Windows"
    Write-Host ""

    $arch = Get-Architecture
    Write-Info "Detected architecture: $arch"

    $version = Resolve-Version

    $result = Invoke-DownloadAndVerify -Version $version -Arch $arch

    try {
        Install-Binary -SourcePath $result.Binary -Version $version
        Ensure-Path
    } finally {
        if (Test-Path $result.TmpDir) {
            Remove-Item -Recurse -Force $result.TmpDir -ErrorAction SilentlyContinue
        }
    }

    Write-Host ""
    Write-Success "Installation complete!"
    Write-Host ""

    $binaryPath = Join-Path $InstallDir $BinaryName
    & $binaryPath --version

    Write-Host ""
    Write-Info "Documentation: https://$GheHost/$Repo"
    Write-Host ""
}

Main
