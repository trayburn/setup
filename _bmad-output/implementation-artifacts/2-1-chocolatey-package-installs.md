# Story 2.1: Chocolatey Package Installs

Status: done

## Story

As a developer,
I want all my core tools installed via Chocolatey,
So that I have my full development environment without clicking through installers.

## Acceptance Criteria

1. **Given** Chocolatey is available (from Epic 1)
   **When** the Chocolatey package task functions run
   **Then** the following packages are installed: windsurf, vscode, claude-code, docker-desktop, python, obsidian, 1password, synology-drive, googlechrome, powershell-core, nvm-windows
   **And** each uses `choco install <package> -y`
   **And** already-installed packages are skipped silently by Chocolatey
   **And** PATH is refreshed after all Chocolatey installs complete

## Tasks / Subtasks

- [x] Create Install-ChocoPackage helper function (AC: #1)
  - [x] Accept package name as parameter
  - [x] Call `choco install <package> -y`
  - [x] Chocolatey handles idempotency (no manual check needed)
  - [x] Return $STATUS_INSTALLED (Chocolatey output indicates skip, but we treat as success)
  - [x] Throw on failure

- [x] Create individual install functions for each package (AC: #1)
  - [x] Install-Windsurf calls Install-ChocoPackage "windsurf"
  - [x] Install-VSCode calls Install-ChocoPackage "vscode"
  - [x] Install-ClaudeCode calls Install-ChocoPackage "claude-code"
  - [x] Install-DockerDesktop calls Install-ChocoPackage "docker-desktop"
  - [x] Install-Python calls Install-ChocoPackage "python"
  - [x] Install-Obsidian calls Install-ChocoPackage "obsidian"
  - [x] Install-1Password calls Install-ChocoPackage "1password"
  - [x] Install-SynologyDrive calls Install-ChocoPackage "synology-drive"
  - [x] Install-Chrome calls Install-ChocoPackage "googlechrome"
  - [x] Install-PowerShellCore calls Install-ChocoPackage "powershell-core"
  - [x] Install-NvmWindows calls Install-ChocoPackage "nvm"

- [x] Add all package install functions to task list (AC: #1)
  - [x] Add all 11 functions to $TaskList in order
  - [x] Place after Install-Chocolatey

- [x] Add PATH refresh after Chocolatey installs (AC: #1)
  - [x] Add after task runner loop completes
  - [x] Use same pattern as Install-Chocolatey: reload Machine + User PATH
  - [x] Log the refresh action

## Dev Notes

### Architecture Compliance

**File Location:** Add to existing `c:\source\setup\setup.ps1` (Section 4 for functions, Section 5 for task list)

**Idempotency Strategy (from Architecture):**
"Lean on Chocolatey's built-in idempotency for choco packages; custom checks only for non-choco items."

This means:
- NO manual `Get-Command` checks for Chocolatey packages
- Just call `choco install <package> -y` directly
- Chocolatey outputs "already installed" messages but doesn't error
- We always return $STATUS_INSTALLED (success) — Chocolatey's console output shows the skip

**Install-ChocoPackage Helper Pattern:**

```powershell
function Install-ChocoPackage {
    param(
        [Parameter(Mandatory=$true)]
        [string]$PackageName
    )
    
    Write-Log -Message "Installing $PackageName..." -Level Info
    
    try {
        choco install $PackageName -y
        Write-Log -Message "$PackageName installed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to install $PackageName: $_"
    }
}
```

**Individual Install Functions:**

```powershell
function Install-Windsurf {
    return Install-ChocoPackage "windsurf"
}

function Install-VSCode {
    return Install-ChocoPackage "vscode"
}

# ... repeat for all 11 packages
```

**Package Names (Chocolatey):**
- windsurf
- vscode
- claude-code (verify this exists in Chocolatey)
- docker-desktop
- python
- obsidian
- 1password
- synology-drive
- googlechrome
- powershell-core
- nvm (for nvm-windows)

**PATH Refresh After All Installs:**

```powershell
# Refresh PATH after all Chocolatey installs
Write-Log -Message "Refreshing PATH after package installs..." -Level Info
$MachinePath = [System.Environment]::GetEnvironmentVariable("Path","Machine")
$UserPath = [System.Environment]::GetEnvironmentVariable("Path","User")
if (-not $MachinePath) { $MachinePath = "" }
if (-not $UserPath) { $UserPath = "" }
$env:Path = $MachinePath + [IO.Path]::PathSeparator + $UserPath
Write-Log -Message "PATH refreshed" -Level Success
```

Place this AFTER the task runner loop (after "All tasks completed" message), BEFORE the summary report.

### Previous Story Learnings

**From Epic 1:**
- PascalCase variable naming
- Try/catch for robustness
- PowerShell 5.1 compatibility
- Null checks for environment variables
- Status constants: $STATUS_INSTALLED, $STATUS_SKIPPED, $STATUS_FAILED
- Task functions return status
- Section headers with separators
- Inline comments for clarity

**Key Pattern from Story 1.4:**
- PATH refresh pattern with null checks
- Use [IO.Path]::PathSeparator

**Key Pattern from Story 1.3:**
- Helper functions that other functions call
- Return status from helper

### Project Structure Notes

**File to Modify:**
- `c:\source\setup\setup.ps1` (add 12 functions to Section 4, add 11 tasks to Section 5, add PATH refresh after Section 6)

**Insertion Points:**
- Section 4: Add Install-ChocoPackage helper, then 11 individual install functions
- Section 5: Add 11 tasks to $TaskList after Install-Chocolatey
- After Section 6: Add PATH refresh before Section 7

### Testing Standards

**Manual Testing Required:**
1. Run script elevated on a system without any tools:
   - Verify all 11 packages install
   - Verify PATH is refreshed
   - Verify tools are available after install
2. Run script elevated on a system with some tools already installed:
   - Verify Chocolatey skips already-installed packages
   - Verify summary shows all as "Installed" (even if skipped — per idempotency strategy)

**No automated tests** for MVP (per Architecture NFRs — Pester is Phase 2)

### References

- [Source: architecture.md#Idempotency Strategy] — Lean on Chocolatey's built-in idempotency
- [Source: architecture.md#Task Function Pattern] — One function per tool
- [Source: architecture.md#Naming Patterns] — Install-* naming convention
- [Source: epics.md#Story 2.1] — Acceptance criteria and user story
- [Source: prd.md#FR8-FR10] — Detect, install, skip Chocolatey packages
- [Source: story 1-4] — PATH refresh pattern with null checks
- [Source: story 1-3] — Helper function pattern, return status

## Dev Agent Record

### Agent Model Used

Cascade

### Debug Log References

_To be filled by dev agent_

### Completion Notes List

- Created Install-ChocoPackage helper function with package name parameter
- Helper calls `choco install <package> -y` and returns $STATUS_INSTALLED
- Created 11 individual install functions: Windsurf, VSCode, ClaudeCode, DockerDesktop, Python, Obsidian, 1Password, SynologyDrive, Chrome, PowerShellCore, NvmWindows
- Each individual function calls Install-ChocoPackage with appropriate package name
- Added all 11 functions to $TaskList after Install-Chocolatey
- Task names use friendly display names (e.g., "VS Code", "Docker Desktop")
- Added PATH refresh after task runner loop completes
- PATH refresh uses Story 1.4 pattern: null checks, [IO.Path]::PathSeparator
- Logs PATH refresh action with Info and Success levels
- Fixed lint error: used ${PackageName} and $($_.Exception.Message) for proper interpolation
- Used PascalCase for all variables
- Followed Install-* naming convention per Architecture

**Code Review Fixes Applied (2026-02-07):**
- Modified Install-ChocoPackage to parse Chocolatey output and detect "already installed" message
- Returns $STATUS_SKIPPED when package already present, $STATUS_INSTALLED when freshly installed
- Added choco availability check at start of Install-ChocoPackage
- Extracted PATH refresh to Refresh-EnvironmentPath helper function
- Updated Install-Chocolatey to use Refresh-EnvironmentPath helper
- Updated post-install PATH refresh to use Refresh-EnvironmentPath helper

### File List

- setup.ps1 (modified - added Install-ChocoPackage helper, 11 package install functions, updated task list, added PATH refresh)
