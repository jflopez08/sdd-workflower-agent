# install.ps1 — Install or upgrade sdd-workflow skills and agents on Windows
#
# Usage:
#   # Install latest release
#   irm https://raw.githubusercontent.com/<org>/sdd-workflow/main/install.ps1 | iex
#
#   # Install a specific version
#   $env:VERSION = "v1.2.0"; irm .../install.ps1 | iex
#
# Environment variables (set before running):
#   $env:VERSION      — override the release to install (default: latest)
#   $env:SKILLS_DIR   — override skills install directory
#                       (default: $HOME\.bob\skills)
#   $env:AGENTS_DIR   — override agents install directory
#                       (default: $HOME\.bob\agents)
#   $env:GH_HOST      — GitHub host (default: github.com)
#   $env:REPO         — repository path (default: <org>/sdd-workflow)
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
$GheHost   = if ($env:GH_HOST)    { $env:GH_HOST }    else { "github.com" }
$Repo      = if ($env:REPO)       { $env:REPO }       else { "jfls/sdd-workflow" }
$SkillsDir = if ($env:SKILLS_DIR) { $env:SKILLS_DIR } else { Join-Path $HOME ".bob\skills" }
$AgentsDir = if ($env:AGENTS_DIR) { $env:AGENTS_DIR } else { Join-Path $HOME ".bob\agents" }
$Version   = if ($env:VERSION)    { $env:VERSION }    else { "" }

# ---------------------------------------------------------------------------
# Skills to install (authoritative list from constitution §7.5)
# ---------------------------------------------------------------------------
$SkillDirs = @(
    "git-workflows",
    "go-qa",
    "python-qa",
    "quick-commit",
    "release-notes",
    "release-prepare",
    "release-publish",
    "release-run",
    "rotate-phase-sdd",
    "rust-qa",
    "sdd-docs",
    "status-sdd",
    "task-commit",
    "task-implement",
    "task-merge",
    "task-run",
    "task-verify"
)

# ---------------------------------------------------------------------------
# Logging helpers
# ---------------------------------------------------------------------------
function Write-Info    { param([string]$Msg) Write-Host "[INFO]    $Msg" -ForegroundColor Cyan }
function Write-Success { param([string]$Msg) Write-Host "[SUCCESS] $Msg" -ForegroundColor Green }
function Write-Warn    { param([string]$Msg) Write-Host "[WARN]    $Msg" -ForegroundColor Yellow }
function Write-Err     { param([string]$Msg) Write-Host "[ERROR]   $Msg" -ForegroundColor Red }

# ---------------------------------------------------------------------------
# Resolve the version to install (latest if not specified)
# ---------------------------------------------------------------------------
function Resolve-Version {
    if ($Version) {
        # Normalise: ensure the tag has a leading v
        if (-not $Version.StartsWith("v")) { $script:Version = "v$Version" }
        Write-Info "Using specified version: $Version"
        return $Version
    }

    Write-Info "Fetching latest release from $GheHost..."

    $apiUrl = if ($GheHost -eq "github.com") {
        "https://api.$GheHost/repos/$Repo/releases/latest"
    } else {
        "https://$GheHost/api/v3/repos/$Repo/releases/latest"
    }

    try {
        $release = Invoke-RestMethod -Uri $apiUrl -UseBasicParsing
    } catch {
        Write-Err "Failed to fetch latest release from $apiUrl"
        Write-Err $_.Exception.Message
        Write-Err "Check your network access to $GheHost or set `$env:VERSION` explicitly."
        exit 1
    }

    $tag = $release.tag_name
    if (-not $tag) {
        Write-Err "Could not determine latest release version."
        exit 1
    }

    Write-Info "Latest release: $tag"
    return $tag
}

# ---------------------------------------------------------------------------
# Clone or download the repository at the requested tag
# ---------------------------------------------------------------------------
function Get-Repo {
    param([string]$ResolvedVersion)

    $tmpDir = Join-Path $env:TEMP "sdd-workflow-install-$(Get-Random)"
    New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null

    # Try git clone first
    $gitPath = Get-Command git -ErrorAction SilentlyContinue
    if ($gitPath) {
        $cloneUrl = "https://$GheHost/$Repo.git"
        Write-Info "Cloning $Repo at $ResolvedVersion..."
        try {
            & git clone --quiet --depth 1 --branch $ResolvedVersion $cloneUrl (Join-Path $tmpDir "repo") 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) {
                Write-Success "Cloned successfully."
                return (Join-Path $tmpDir "repo"), $tmpDir
            }
        } catch {}
        Write-Warn "git clone failed — falling back to tarball download."
    } else {
        Write-Warn "git not found in PATH — using tarball download."
    }

    # Fallback: download source tarball
    $tarUrl = if ($GheHost -eq "github.com") {
        "https://$GheHost/$Repo/archive/refs/tags/$ResolvedVersion.tar.gz"
    } else {
        "https://$GheHost/$Repo/archive/$ResolvedVersion.tar.gz"
    }

    Write-Info "Downloading source tarball from $tarUrl..."
    $tarPath = Join-Path $tmpDir "source.tar.gz"

    try {
        Invoke-WebRequest -Uri $tarUrl -OutFile $tarPath -UseBasicParsing
    } catch {
        Write-Err "Failed to download source tarball: $($_.Exception.Message)"
        Remove-Item -Recurse -Force $tmpDir -ErrorAction SilentlyContinue
        exit 2
    }

    # Extract using tar (available in Windows 10+) or Expand-Archive for zip
    $extractDir = Join-Path $tmpDir "extracted"
    New-Item -ItemType Directory -Path $extractDir -Force | Out-Null

    try {
        & tar -xzf $tarPath -C $extractDir 2>&1 | Out-Null
    } catch {
        Write-Err "Failed to extract tarball. Ensure tar is available (Windows 10+ build 17063+)."
        Remove-Item -Recurse -Force $tmpDir -ErrorAction SilentlyContinue
        exit 2
    }

    # GitHub tarballs extract to <repo>-<version-without-v>/
    $repoDir = Get-ChildItem -Path $extractDir -Directory | Select-Object -First 1
    if (-not $repoDir) {
        Write-Err "Could not locate extracted repository directory."
        Remove-Item -Recurse -Force $tmpDir -ErrorAction SilentlyContinue
        exit 2
    }

    Write-Success "Downloaded and extracted tarball."
    return $repoDir.FullName, $tmpDir
}

# ---------------------------------------------------------------------------
# Check if ~/.bob/ exists; warn if not (DEC-009)
# ---------------------------------------------------------------------------
function Test-BobInstallation {
    $bobDir = Join-Path $HOME ".bob"
    if (-not (Test-Path $bobDir)) {
        Write-Warn "~\.bob\ does not exist — Bob AI may not be installed."
        Write-Warn "Skills and agents will be installed and available once Bob is set up."
    }
}

# ---------------------------------------------------------------------------
# Install all skill directories
# ---------------------------------------------------------------------------
function Install-Skills {
    param([string]$RepoDir)

    Write-Info "Installing skills to $SkillsDir..."

    if (-not (Test-Path $SkillsDir)) {
        New-Item -ItemType Directory -Path $SkillsDir -Force | Out-Null
    }

    $installed = 0
    $skipped   = 0

    foreach ($skill in $SkillDirs) {
        $src = Join-Path $RepoDir $skill
        $dst = Join-Path $SkillsDir $skill

        if (-not (Test-Path $src)) {
            Write-Warn "  Skill directory not found in release: $skill (skipped)"
            $skipped++
            continue
        }

        # Remove destination and copy fresh (idempotent overwrite)
        if (Test-Path $dst) {
            Remove-Item -Recurse -Force $dst
        }
        Copy-Item -Recurse -Path $src -Destination $dst -Force
        Write-Info "  Installed: $skill → $dst"
        $installed++
    }

    Write-Success "Skills installed: $installed installed, $skipped skipped."
}

# ---------------------------------------------------------------------------
# Install agent persona files
# ---------------------------------------------------------------------------
function Install-Agents {
    param([string]$RepoDir)

    $agentsSrc = Join-Path $RepoDir "agents"

    if (-not (Test-Path $agentsSrc)) {
        Write-Info "No agents\ directory found in release — skipping agent install."
        return
    }

    $agentFiles = Get-ChildItem -Path $agentsSrc -File -ErrorAction SilentlyContinue
    if (-not $agentFiles -or $agentFiles.Count -eq 0) {
        Write-Info "agents\ directory is empty — no agents to install."
        return
    }

    Write-Info "Installing $($agentFiles.Count) agent file(s) to $AgentsDir..."

    if (-not (Test-Path $AgentsDir)) {
        New-Item -ItemType Directory -Path $AgentsDir -Force | Out-Null
    }

    foreach ($agentFile in $agentFiles) {
        $dst = Join-Path $AgentsDir $agentFile.Name
        Copy-Item -Path $agentFile.FullName -Destination $dst -Force
        Write-Info "  Installed agent: $($agentFile.Name) → $dst"
    }

    Write-Success "Agents installed: $($agentFiles.Count) file(s)."
}

# ---------------------------------------------------------------------------
# Print installation summary
# ---------------------------------------------------------------------------
function Print-Summary {
    param([string]$ResolvedVersion)

    Write-Host ""
    Write-Success "Installation complete!"
    Write-Host ""
    Write-Host "  Version:    $ResolvedVersion"
    Write-Host "  Skills dir: $SkillsDir"
    Write-Host "  Agents dir: $AgentsDir"
    Write-Host ""
    Write-Host "Installed skills:"
    foreach ($skill in $SkillDirs) {
        $dst = Join-Path $SkillsDir $skill
        if (Test-Path $dst) {
            Write-Host "  + $skill"
        }
    }
    Write-Host ""
    Write-Info "Documentation: https://$GheHost/$Repo"
    Write-Host ""
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
function Main {
    Write-Host ""
    Write-Info "sdd-workflow skill installer for Windows"
    Write-Host ""

    $resolvedVersion = Resolve-Version
    $script:Version  = $resolvedVersion

    $repoDir, $tmpDir = Get-Repo -ResolvedVersion $resolvedVersion

    try {
        Test-BobInstallation
        Install-Skills  -RepoDir $repoDir
        Install-Agents  -RepoDir $repoDir
        Print-Summary   -ResolvedVersion $resolvedVersion
    } finally {
        if (Test-Path $tmpDir) {
            Remove-Item -Recurse -Force $tmpDir -ErrorAction SilentlyContinue
        }
    }
}

Main
