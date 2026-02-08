# Story 2.3: Python Tooling (uv)

Status: done

## Story

As a developer,
I want uv installed for Python package management and virtual environments,
So that I can manage Python projects efficiently.

## Acceptance Criteria

1. **Given** Python is available (from Chocolatey install)
   **When** Install-Uv runs
   **Then** uv is installed (via pip or standalone installer)
   **And** Write-Log reports success

2. **Given** uv is already installed
   **When** Install-Uv runs
   **Then** it detects uv via `Get-Command uv` and logs a skip message

## Tasks / Subtasks

- [x] Implement Install-Uv function (AC: #1, #2)
  - [x] Check if uv is already installed (Get-Command uv)
  - [x] If already installed: Write-Log -Level Skip and return $STATUS_SKIPPED
  - [x] If not installed: install via pip (pip install uv)
  - [x] Verify uv command is available after install
  - [x] Write-Log -Level Success and return $STATUS_INSTALLED
  - [x] Throw on failure

- [x] Add Install-Uv to task list (AC: #1)
  - [x] Add to $TaskList after Install-Python
  - [x] Use task name "uv (Python tooling)"

## Dev Notes

### Architecture Compliance

**File Location:** Add to existing `c:\source\setup\setup.ps1` (Section 4)

**Idempotency Check:**
Use `Get-Command uv -ErrorAction SilentlyContinue` to check if uv is already installed.

**Install-Uv Implementation Pattern:**

```powershell
function Install-Uv {
    # Check if uv is already installed
    $UvCmd = Get-Command uv -ErrorAction SilentlyContinue
    
    if ($UvCmd) {
        Write-Log -Message "uv already installed, skipping" -Level Skip
        return $STATUS_SKIPPED
    }
    
    # Verify Python is available
    $PythonCmd = Get-Command python -ErrorAction SilentlyContinue
    if (-not $PythonCmd) {
        throw "Python is not available. Cannot install uv"
    }
    
    # Install uv via pip
    Write-Log -Message "Installing uv via pip..." -Level Info
    
    try {
        $PipOutput = pip install uv 2>&1 | Out-String
        
        # Verify installation
        $UvCmd = Get-Command uv -ErrorAction SilentlyContinue
        if (-not $UvCmd) {
            throw "uv installation completed but uv command not found"
        }
        
        Write-Log -Message "uv installed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to install uv: $($_.Exception.Message)"
    }
}
```

**Critical Requirements:**
- Check if uv already installed using `Get-Command uv`
- Return $STATUS_SKIPPED if already present
- Verify Python is available before attempting pip install
- Install via `pip install uv`
- Verify uv command is available after install
- Return $STATUS_INSTALLED on successful install
- Throw on failure (task runner catches)
- Follow Install-* naming convention

### Previous Story Learnings

**From Epic 1:**
- PascalCase variable naming
- Try/catch for robustness
- PowerShell 5.1 compatibility
- Status constants
- Section headers

**From Story 2.1:**
- Refresh-EnvironmentPath helper
- Output parsing patterns
- Availability checks

**From Story 2.2:**
- Get-Command availability checks before using tools
- Output capture and validation
- Improved detection patterns

**Patterns Established:**
- Idempotency: Get-Command check first, skip if found
- Dependency check: verify prerequisite tools are available
- Success: Write-Log -Level Success, return $STATUS_INSTALLED
- Skip: Write-Log -Level Skip, return $STATUS_SKIPPED
- Failure: throw exception

### Project Structure Notes

**File to Modify:**
- `c:\source\setup\setup.ps1` (add Install-Uv function to Section 4, add to task list in Section 5)

**Insertion Points:**
- Section 4: Add Install-Uv after Install-Python
- Section 5: Add to $TaskList after Install-Python entry

### Testing Standards

**Manual Testing Required:**
1. Run script elevated on a system without uv:
   - Verify `pip install uv` executes
   - Verify `uv --version` works after install
   - Verify Write-Log reports success
2. Run script elevated on a system with uv already installed:
   - Verify it detects existing install
   - Verify Write-Log reports skip

**No automated tests** for MVP (per Architecture NFRs — Pester is Phase 2)

### References

- [Source: architecture.md#Task Function Pattern] — One function per tool, throws on failure
- [Source: architecture.md#Naming Patterns] — Install-* naming convention
- [Source: epics.md#Story 2.3] — Acceptance criteria and user story
- [Source: prd.md#FR13-FR14] — Install uv, detect existing
- [Source: story 2-1] — Output parsing, availability checks
- [Source: story 2-2] — Get-Command pattern, output validation

## Dev Agent Record

### Agent Model Used

Cascade

### Debug Log References

_To be filled by dev agent_

### Completion Notes List

- Implemented Install-Uv function in Section 4
- Idempotency check using Get-Command uv -ErrorAction SilentlyContinue
- Returns $STATUS_SKIPPED if uv already present
- Python availability check using Get-Command python before pip install
- Installs via `pip install uv 2>&1 | Out-String`
- Verifies uv command is available after install
- Returns $STATUS_INSTALLED on successful install
- Throws exception on failure with proper error message
- Added Install-Uv to task list after Install-Python
- Task name: "uv (Python tooling)"
- Used PascalCase for all variables
- Followed Install-* naming convention per Architecture

**Code Review Fixes Applied (2026-02-07):**
- Added validation for pip install output - checks for "error|failed" keywords
- $PipOutput now used for error detection

### File List

- setup.ps1 (modified - added Install-Uv function, updated task list)
