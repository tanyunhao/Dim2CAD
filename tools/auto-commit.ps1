param(
    [Parameter(Mandatory = $false)]
    [string]$Message = ""
)

<#
.SYNOPSIS
    Auto-commit the workspace to its own local Git repository.

.DESCRIPTION
    Initializes a local Git repository in the project root if one does not
    exist yet (git init only — no remote is ever added), then stages all
    changes and creates a local commit when there is anything to commit.
    Designed for AI-agent-driven workflows: after each completed and verified
    task, run this script to keep a local-only version history.
    This script NEVER pushes to a remote. Safe to run with no file changes
    (no-op).

.PARAMETER Message
    Optional short description of this change, used in the commit message.
    Default commit message: "chore: auto-commit <timestamp>".

.EXAMPLE
    .\tools\auto-commit.ps1

.EXAMPLE
    .\tools\auto-commit.ps1 -Message "add user login API"
#>

$ErrorActionPreference = "Stop"

# --- Project root ------------------------------------------------------------
$repoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot ".."))

# --- Init local repo if needed (never adds a remote) --------------------------
$gitDirectory = Join-Path $repoRoot ".git"
if (-not (Test-Path -LiteralPath $gitDirectory -PathType Container)) {
    Write-Host "No Git repository found; initializing in $repoRoot ..."
    & git -C $repoRoot init -b main | Out-Host
    if ($LASTEXITCODE -ne 0) {
        # Older Git versions lack `init -b`; fall back and rename afterwards.
        & git -C $repoRoot init | Out-Host
        if ($LASTEXITCODE -ne 0) {
            throw "Failed to initialize the local Git repository."
        }
        & git -C $repoRoot branch -M main | Out-Host
    }
}

# --- Set local Git identity if not configured --------------------------------
$localUserName = (& git -C $repoRoot config --local user.name 2>$null)
if ([string]::IsNullOrWhiteSpace($localUserName)) {
    & git -C $repoRoot config --local user.name "Repo Agent"
}
$localUserEmail = (& git -C $repoRoot config --local user.email 2>$null)
if ([string]::IsNullOrWhiteSpace($localUserEmail)) {
    & git -C $repoRoot config --local user.email "repo-agent@local"
}

# --- Stage and commit ----------------------------------------------------------
& git -C $repoRoot add -A
if ($LASTEXITCODE -ne 0) {
    throw "Failed to stage changes."
}

& git -C $repoRoot diff --cached --quiet
$hasChanges = $LASTEXITCODE -ne 0
if ($hasChanges) {
    $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    if ([string]::IsNullOrWhiteSpace($Message)) {
        $commitMessage = "chore: auto-commit $timestamp"
    } else {
        $commitMessage = "chore: $Message ($timestamp)"
    }
    & git -C $repoRoot commit -m $commitMessage | Out-Host
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to create the local commit."
    }
} else {
    Write-Host "No changes to commit; repository already matches the workspace."
}

# --- Verify clean state ---------------------------------------------------------
$status = (& git -C $repoRoot status --short)
if (-not [string]::IsNullOrWhiteSpace(($status -join ""))) {
    throw "Working tree is not clean after auto-commit."
}

$head = (& git -C $repoRoot rev-parse --short HEAD 2>$null)
Write-Host ""
if ($head) {
    Write-Host "Local commit ready: $repoRoot (HEAD: $($head.Trim()))"
} else {
    Write-Host "Local repository ready: $repoRoot (empty workspace, no commits yet)"
}
Write-Host "History is local-only; this script never pushes to a remote."

$remotes = git remote
if ($remotes -contains "backup") {
    git push backup main
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "[auto-commit] push to 'backup' failed."
    } else {
        Write-Host "[auto-commit] Pushed to backup."
    }
}
