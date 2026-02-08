# Story 1.4: Chocolatey Bootstrap

Status: done

## Story

As a developer,
I want Chocolatey installed automatically if it's missing,
So that all subsequent package installs can use it.

## Acceptance Criteria

1. **Given** Chocolatey is not installed on the system
   **When** the Install-Chocolatey task function runs
   **Then** Chocolatey is installed using the official install script
   **And** the shell environment/PATH is refreshed so `choco` is available
   **And** Write-Log reports success

2. **Given** Chocolatey is already installed
   **When** the Install-Chocolatey task function runs
   **Then** it detects Chocolatey is present and logs a skip message

## Tasks / Subtasks

- [x] Implement Install-Chocolatey function (AC: #1, #2)
  - [x] Check if Chocolatey is already installed (Get-Command choco)
  - [x] If already installed: Write-Log -Level Skip and return $STATUS_SKIPPED
  - [x] If not installed: download and execute official Chocolatey install script
  - [x] Refresh environment/PATH after install (refreshenv or equivalent)
  - [x] Verify choco is available after install
  - [x] Write-Log -Level Success and return $STATUS_INSTALLED

- [x] Add Install-Chocolatey to task list (AC: #1)
  - [x] Add to $TaskList array in Section 5
  - [x] Place before test functions (Chocolatey should be first real task)

- [x] Remove test functions from task list (AC: #1)
  - [x] Remove Test-SuccessTask and Test-FailureTask from $TaskList
  - [x] Keep the function definitions (with TODO comment) for reference

## Dev Notes

### Architecture Compliance

**File Location:** Add to existing `c:\source\setup\setup.ps1` (Section 4)

**Script Structure Position:**
- Section 1: Elevation Check ✅ (Story 1.1 - DONE)
- Section 2: Write-Log Function ✅ (Story 1.2 - DONE)
- Section 3: Start-Transcript ✅ (Story 1.2 - DONE)
- **Section 4: Task Functions — Install-Chocolatey (THIS STORY)**
- Section 5: Task List Array ✅ (Story 1.3 - DONE, will be modified)
- Section 6: Task Runner Loop ✅ (Story 1.3 - DONE)
- Section 7: Summary Report (Story 1.5)
- Section 8: Stop-Transcript (Story 1.5)

**Install-Chocolatey Implementation Pattern:**

```powershell
function Install-Chocolatey {
    # Check if Chocolatey is already installed
    $ChocoCmd = Get-Command choco -ErrorAction SilentlyContinue
    
    if ($ChocoCmd) {
        Write-Log -Message "Chocolatey already installed, skipping" -Level Skip
        return $STATUS_SKIPPED
    }
    
    # Install Chocolatey using official script
    Write-Log -Message "Installing Chocolatey..." -Level Info
    
    try {
        Set-ExecutionPolicy Bypass -Scope Process -Force
        [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
        Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
        
        # Refresh environment to make choco available
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
        
        # Verify installation
        $ChocoCmd = Get-Command choco -ErrorAction SilentlyContinue
        if (-not $ChocoCmd) {
            throw "Chocolatey installation completed but choco command not found in PATH"
        }
        
        Write-Log -Message "Chocolatey installed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to install Chocolatey: $_"
    }
}
```

**Critical Requirements:**
- Use `Get-Command choco -ErrorAction SilentlyContinue` for idempotency check
- Return `$STATUS_SKIPPED` if already installed (enables "already present" in summary)
- Return `$STATUS_INSTALLED` if freshly installed
- Use official Chocolatey install script from https://community.chocolatey.org/install.ps1
- Refresh PATH after install using environment variable reload
- Verify `choco` command is available after install
- Throw exception on failure (task runner will catch and continue)
- Follow Install-* naming convention per Architecture

**PATH Refresh Pattern:**
```powershell
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
```

This reloads PATH from registry without requiring a new shell. Critical for making `choco` available to subsequent tasks in the same script execution.

### Previous Story Learnings

**From Story 1.1:**
- PascalCase variable naming
- Try/catch for robustness
- Inline comments for clarity

**From Story 1.2:**
- Try/catch with graceful degradation
- Section headers for organization
- `$PSScriptRoot` validation pattern

**From Story 1.3:**
- Task functions return status: $STATUS_INSTALLED or $STATUS_SKIPPED
- Task runner captures return value
- Status constants already defined
- Task list validation before execution
- TODO comments for temporary scaffolding

**Patterns Established:**
- Idempotency: check first, skip if done, return $STATUS_SKIPPED
- Success: Write-Log -Level Success, return $STATUS_INSTALLED
- Failure: throw exception (runner catches)
- Section headers with separators

### Project Structure Notes

**File to Modify:**
- `c:\source\setup\setup.ps1` (add Install-Chocolatey function to Section 4, modify task list in Section 5)

**Insertion Point:**
- Section 4: Add Install-Chocolatey function after comment, before test functions
- Section 5: Modify $TaskList to include Install-Chocolatey, remove test functions

### Testing Standards

**Manual Testing Required:**
1. Run script elevated on a system WITHOUT Chocolatey:
   - Verify Chocolatey installs
   - Verify `choco` command works after install
   - Verify Write-Log reports success
   - Verify return value is "Installed"
2. Run script elevated on a system WITH Chocolatey:
   - Verify it skips install
   - Verify Write-Log reports skip
   - Verify return value is "Skipped"
3. Verify task appears in $TaskResults with correct status

**No automated tests** for MVP (per Architecture NFRs — Pester is Phase 2)

### References

- [Source: architecture.md#Idempotency Strategy] — Lean on Chocolatey's built-in idempotency
- [Source: architecture.md#Task Function Pattern] — One function per tool, throws on failure
- [Source: architecture.md#Naming Patterns] — Install-* naming convention
- [Source: epics.md#Story 1.4] — Acceptance criteria and user story
- [Source: prd.md#FR5-FR7] — Detect, install, refresh PATH
- [Source: story 1-1] — PascalCase, try/catch, inline comments
- [Source: story 1-2] — Try/catch with graceful degradation, section headers
- [Source: story 1-3] — Return status pattern, status constants

## Dev Agent Record

### Agent Model Used

Cascade

### Debug Log References

_To be filled by dev agent_

### Completion Notes List

- Implemented Install-Chocolatey function in Section 4
- Idempotency check using Get-Command choco -ErrorAction SilentlyContinue
- Returns $STATUS_SKIPPED if already installed with Write-Log -Level Skip
- Uses official Chocolatey install script from https://community.chocolatey.org/install.ps1
- Sets TLS 1.2 security protocol for download
- Refreshes PATH by reloading Machine + User environment variables
- Verifies choco command is available after install
- Returns $STATUS_INSTALLED on successful install with Write-Log -Level Success
- Throws exception on failure (task runner catches)
- Added Install-Chocolatey to task list as first real task
- Removed Test-SuccessTask and Test-FailureTask from task list
- Kept test function definitions with TODO comment for reference
- Used PascalCase for all variables
- Added inline comments explaining each step

**Code Review Fixes Applied (2026-02-07):**
- Added security comment explaining Invoke-Expression is official Chocolatey method
- Added null checks for PATH environment variables (PowerShell 5.1 compatible)
- Replaced hardcoded semicolon with [IO.Path]::PathSeparator for robustness
- Added inline comment explaining TLS 1.2 security protocol (3072)
- Fixed lint errors: replaced ?? operator with traditional if checks

### File List

- setup.ps1 (modified - added Install-Chocolatey function, updated task list)
