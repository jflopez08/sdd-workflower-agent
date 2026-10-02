# install.ps1 — Install or upgrade sdd-workflower-agent skills and agents on Windows
#
# Usage:
#   # Install latest release (token required for SAML-protected GHE)
#   $env:GH_TOKEN = "your-pat"
#   irm -Headers @{ Authorization = "token $env:GH_TOKEN" } `
#     https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.ps1 | iex
#
#   # Install a specific version
#   $env:VERSION = "v1.20.0"; .\install.ps1
#
# Environment variables (set before running):
#   GH_TOKEN     — personal access token for SAML-protected GHE (required)
#   VERSION      — override the release to install (default: latest)
#   SKILLS_DIR   — override skills install directory (default: $HOME\.bob\skills)
#   AGENTS_DIR   — override agents install directory (default: $HOME\.bob\agents)
#   GH_HOST      — GitHub host (default: github.ibm.com)
#   REPO         — repository path (default: jfls/sdd-workflower-agent)
#
# Requirements: PowerShell 5.1+

#Requires -Version 5.1
[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# ---------------------------------------------------------------------------
# Configuration (overridable via environment variables)
# ---------------------------------------------------------------------------
$GheHost   = if ($env:GH_HOST)    { $env:GH_HOST }    else { "github.ibm.com" }
$Repo      = if ($env:REPO)       { $env:REPO }       else { "jfls/sdd-workflower-agent" }
$SkillsDir = if ($env:SKILLS_DIR) { $env:SKILLS_DIR } else { Join-Path $HOME ".bob\skills" }
$AgentsDir = if ($env:AGENTS_DIR) { $env:AGENTS_DIR } else { Join-Path $HOME ".bob\agents" }
$RulesDir  = if ($env:RULES_DIR)  { $env:RULES_DIR }  else { Join-Path $HOME ".bob\rules-sdd-workflower" }
$Version   = if ($env:VERSION)    { $env:VERSION }    else { "" }
$GhToken   = if ($env:GH_TOKEN)   { $env:GH_TOKEN }   else { "" }

# Script-scope temp dir — initialised here so the finally block is safe under Set-StrictMode
$script:TmpDir   = $null
$script:RepoDir  = $null

# ---------------------------------------------------------------------------
# Authoritative skill list (mirrors install.sh §SKILL_DIRS)
# ---------------------------------------------------------------------------
$SkillDirs = @(
    "git-workflows"
    "go-qa"
    "python-qa"
    "quick-commit"
    "release-prepare"
    "release-publish"
    "sdd-rotate-phase"
    "rust-qa"
    "sdd-docs"
    "sdd-populate-tasks"
    "sdd-plan-next-phase"
    "sdd-validate"
    "sdd-status"
    "task-commit"
    "task-implement"
    "task-merge"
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
    # Re-read from env so the function works correctly when the script is piped via iex
    if ($env:VERSION) {
        $v = $env:VERSION
        if (-not $v.StartsWith("v")) { $v = "v$v" }
        $script:Version = $v
        Write-Info "Using specified version: $($script:Version)"
        return
    }

    Write-Info "Fetching latest release from $GheHost..."

    $apiUrl = "https://$GheHost/api/v3/repos/$Repo/releases/latest"
    if ($GheHost -eq "github.com") {
        $apiUrl = "https://api.$GheHost/repos/$Repo/releases/latest"
    }

    $authHeaders = @{}
    if ($GhToken) { $authHeaders["Authorization"] = "token $GhToken" }

    try {
        $release = Invoke-RestMethod -Uri $apiUrl -Headers $authHeaders -UseBasicParsing -ErrorAction Stop
    } catch {
        Write-Err "Failed to fetch latest release from $apiUrl"
        Write-Err $_.Exception.Message
        Write-Err "Check your network access to $GheHost or set `$env:VERSION explicitly."
        exit 1
    }

    $tag = $release.tag_name
    if (-not $tag) {
        Write-Err "Could not determine latest release version."
        Write-Err "Check your network access to $GheHost or set `$env:VERSION explicitly."
        exit 1
    }

    $script:Version = $tag
    Write-Info "Latest release: $($script:Version)"
}

# ---------------------------------------------------------------------------
# Clone or download the repository at the requested tag into a temp directory
# ---------------------------------------------------------------------------
function Clone-Repo {
    $script:TmpDir = Join-Path $env:TEMP "sdd-workflower-agent-install-$(Get-Random)"
    New-Item -ItemType Directory -Path $script:TmpDir -Force | Out-Null

    $authHeaders = @{}
    if ($GhToken) { $authHeaders["Authorization"] = "token $GhToken" }

    $repoDir = Join-Path $script:TmpDir "repo"

    # Try git clone first
    if (Get-Command git -ErrorAction SilentlyContinue) {
        Write-Info "Cloning $Repo at $script:Version..."
        $cloneUrl = "https://$GheHost/$Repo.git"
        if ($GhToken) { $cloneUrl = "https://x-token:${GhToken}@${GheHost}/${Repo}.git" }

        & git clone --quiet --depth 1 --branch $script:Version $cloneUrl $repoDir 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            $script:RepoDir = $repoDir
            Write-Success "Cloned successfully."
            return
        }
        Write-Warn "git clone failed — falling back to tarball download."
    } else {
        Write-Warn "git not found in PATH — using tarball download."
    }

    # Fallback: download source tarball
    $tarballUrl = if ($GheHost -ne "github.com") {
        "https://$GheHost/$Repo/archive/$script:Version.tar.gz"
    } else {
        "https://$GheHost/$Repo/archive/refs/tags/$script:Version.tar.gz"
    }

    Write-Info "Downloading source tarball from $tarballUrl..."
    $tarballPath = Join-Path $script:TmpDir "source.tar.gz"

    try {
        Invoke-WebRequest -Uri $tarballUrl -Headers $authHeaders -OutFile $tarballPath `
            -UseBasicParsing -ErrorAction Stop
    } catch {
        Write-Err "Failed to download source tarball: $($_.Exception.Message)"
        Write-Err "Check your network access and that $script:Version exists as a release."
        if (-not $GhToken) { Write-Err "This host may require authentication — try setting `$env:GH_TOKEN." }
        exit 2
    }

    # Detect SAML / auth-wall redirect — GitHub Enterprise returns an HTML page instead of
    # the tarball when the request lacks a valid token (mirrors the reference installer pattern)
    $tarballBytes = [System.IO.File]::ReadAllBytes($tarballPath)
    # A gzip file starts with magic bytes 0x1F 0x8B; anything else is likely an HTML error page
    if ($tarballBytes.Length -lt 2 -or $tarballBytes[0] -ne 0x1F -or $tarballBytes[1] -ne 0x8B) {
        Write-Err "Download returned an unexpected response — authentication may be required."
        Write-Err "Set `$env:GH_TOKEN to a valid personal access token and retry."
        exit 2
    }

    # Extract tarball — tar is available on Windows 10 build 17063+ and all PowerShell 7 installs
    $extractDir = Join-Path $script:TmpDir "extracted"
    New-Item -ItemType Directory -Path $extractDir -Force | Out-Null

    if (Get-Command tar -ErrorAction SilentlyContinue) {
        & tar xzf $tarballPath -C $extractDir 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Err "tar extraction failed. The downloaded archive may be corrupt."
            exit 2
        }
    } else {
        Write-Err "tar is not available. Please install Git for Windows (which includes tar) and retry."
        exit 2
    }

    # GitHub tarballs extract to <repo>-<version-without-v>/
    $extracted = Get-ChildItem -Path $extractDir -Directory | Select-Object -First 1
    if (-not $extracted) {
        Write-Err "Could not locate extracted repository directory."
        exit 2
    }

    $script:RepoDir = $extracted.FullName
    Write-Success "Downloaded and extracted tarball."
}

# ---------------------------------------------------------------------------
# Check if $HOME\.bob\ exists; warn if not
# ---------------------------------------------------------------------------
function Check-BobInstallation {
    $bobDir = Join-Path $HOME ".bob"
    if (-not (Test-Path $bobDir)) {
        Write-Warn "$bobDir does not exist — Bob AI may not be installed."
        Write-Warn "Skills and agents will be installed and available once Bob is set up."
    }
}

# ---------------------------------------------------------------------------
# Install all skill directories
# ---------------------------------------------------------------------------
function Install-Skills {
    Write-Info "Installing skills to $SkillsDir..."
    if (-not (Test-Path $SkillsDir)) {
        New-Item -ItemType Directory -Path $SkillsDir -Force | Out-Null
    }

    $installed = 0
    $skipped   = 0

    foreach ($skill in $SkillDirs) {
        $src = Join-Path $script:RepoDir "skills/$skill"
        $dst = Join-Path $SkillsDir $skill

        if (-not (Test-Path $src)) {
            Write-Warn "  Skill directory not found in release: $skill (skipped)"
            $skipped++
            continue
        }

        # Remove destination and copy fresh (idempotent overwrite)
        if (Test-Path $dst) { Remove-Item -Recurse -Force $dst }
        Copy-Item -Recurse -Force -Path $src -Destination $dst
        Write-Info "  Installed: $skill → $dst"
        $installed++
    }

    Write-Success "Skills installed: $installed installed, $skipped skipped."
}

# ---------------------------------------------------------------------------
# Install agent persona files
# ---------------------------------------------------------------------------
function Install-Agents {
    $agentsSrc = Join-Path $script:RepoDir "agent_personas"

    if (-not (Test-Path $agentsSrc)) {
        Write-Info "No agent_personas\ directory found in release — skipping agent install."
        return
    }

    $agentFiles = Get-ChildItem -Path $agentsSrc -File -ErrorAction SilentlyContinue
    if (-not $agentFiles -or $agentFiles.Count -eq 0) {
        Write-Info "agent_personas\ directory is empty — no agents to install."
        return
    }

    Write-Info "Installing $($agentFiles.Count) agent file(s) to $AgentsDir..."
    if (-not (Test-Path $AgentsDir)) {
        New-Item -ItemType Directory -Path $AgentsDir -Force | Out-Null
    }

    foreach ($agentFile in $agentFiles) {
        $dest = Join-Path $AgentsDir $agentFile.Name
        Copy-Item -Force -Path $agentFile.FullName -Destination $dest
        Write-Info "  Installed agent: $($agentFile.Name) → $dest"
    }

    Write-Success "Agents installed: $($agentFiles.Count) file(s)."
}

# ---------------------------------------------------------------------------
# Install rule files to $HOME\.bob\rules-sdd-workflower\
# ---------------------------------------------------------------------------
function Install-Rules {
    $rulesSrc = Join-Path $script:RepoDir "rules"

    if (-not (Test-Path $rulesSrc)) {
        Write-Info "No rules\ directory found in release — skipping rules install."
        return
    }

    $ruleFiles = Get-ChildItem -Path $rulesSrc -Filter "*.md" -File -ErrorAction SilentlyContinue
    if (-not $ruleFiles -or $ruleFiles.Count -eq 0) {
        Write-Info "rules\ directory is empty — no rules to install."
        return
    }

    Write-Info "Installing $($ruleFiles.Count) rule file(s) to $RulesDir..."
    if (-not (Test-Path $RulesDir)) {
        New-Item -ItemType Directory -Path $RulesDir -Force | Out-Null
    }

    foreach ($ruleFile in $ruleFiles) {
        $dest = Join-Path $RulesDir $ruleFile.Name
        Copy-Item -Force -Path $ruleFile.FullName -Destination $dest
        Write-Info "  Installed rule: $($ruleFile.Name) → $dest"
    }

    Write-Success "Rules installed: $($ruleFiles.Count) file(s)."
}

# ---------------------------------------------------------------------------
# Print installation summary
# ---------------------------------------------------------------------------
function Print-Summary {
    Write-Host ""
    Write-Success "Installation complete!"
    Write-Host ""
    Write-Host "  Version:    $script:Version"
    Write-Host "  Skills dir: $SkillsDir"
    Write-Host "  Agents dir: $AgentsDir"
    Write-Host "  Rules dir:  $RulesDir"
    Write-Host ""
    Write-Host "Installed skills:"
    foreach ($skill in $SkillDirs) {
        if (Test-Path (Join-Path $SkillsDir $skill)) {
            Write-Host "  [ok] $skill"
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
    Write-Info "sdd-workflower agent for Bob — installer (Windows)"
    Write-Host ""

    try {
        Resolve-Version
        Clone-Repo
        Check-BobInstallation
        Install-Skills
        Install-Agents
        Install-Rules
        Print-Summary
    } finally {
        # $script:TmpDir is initialised to $null at script scope, so this is always safe
        # under Set-StrictMode even if Clone-Repo was never reached
        if ($script:TmpDir -and (Test-Path $script:TmpDir)) {
            Remove-Item -Recurse -Force $script:TmpDir -ErrorAction SilentlyContinue
        }
    }
}

Main
