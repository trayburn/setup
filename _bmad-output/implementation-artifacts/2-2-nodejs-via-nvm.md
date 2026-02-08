# Story 2.2: Node.js via nvm

Status: done

## Story

As a developer,
I want the latest LTS Node.js installed via nvm,
So that I can manage Node versions and have npm/npx available.

## Acceptance Criteria

1. **Given** nvm-windows was installed by Chocolatey in Story 2.1
   **When** Install-NodeViaNvm runs
   **Then** it calls `nvm install lts` and `nvm use lts`
   **And** Write-Log reports success

2. **Given** Node.js is already installed via nvm
   **When** Install-NodeViaNvm runs
   **Then** it detects the existing install and logs a skip message

## Tasks / Subtasks

- [x] Implement Install-NodeViaNvm function (AC: #1, #2)
  - [x] Check if Node.js is already installed via nvm (nvm list)
  - [x] If already installed: Write-Log -Level Skip and return $STATUS_SKIPPED
  - [x] If not installed: call `nvm install lts` and `nvm use lts`
  - [x] Write-Log -Level Success and return $STATUS_INSTALLED
  - [x] Throw on failure

- [x] Add Install-NodeViaNvm to task list (AC: #1)
  - [x] Add to $TaskList after Install-NvmWindows
  - [x] Use task name "Node.js LTS"

## Dev Notes

### Architecture Compliance

**File Location:** Add to existing `c:\source\setup\setup.ps1` (Section 4)

**Idempotency Check:**
Use `nvm list` to check if Node.js is already installed. Parse output for "lts" or version numbers.

**Install-NodeViaNvm Implementation Pattern:**

```powershell
function Install-NodeViaNvm {
    # Check if Node.js is already installed via nvm
    try {
        $NvmList = nvm list 2>&1 | Out-String
        
        # If nvm list shows any Node versions, skip
        if ($NvmList -match "v\d+\.\d+\.\d+") {
            Write-Log -Message "Node.js already installed via nvm, skipping" -Level Skip
            return $STATUS_SKIPPED
        }
    } catch {
        # nvm list failed - assume not installed
    }
    
    # Install latest LTS Node.js
    Write-Log -Message "Installing Node.js LTS via nvm..." -Level Info
    
    try {
        nvm install lts
        nvm use lts
        Write-Log -Message "Node.js LTS installed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to install Node.js via nvm: $($_.Exception.Message)"
    }
}
```

**Critical Requirements:**
- Check for existing Node.js using `nvm list`
- Parse output for version pattern `v\d+\.\d+\.\d+`
- Return $STATUS_SKIPPED if Node.js already present
- Call both `nvm install lts` and `nvm use lts`
- Return $STATUS_INSTALLED on successful install
- Throw on failure (task runner catches)
- Follow Install-* naming convention

**Note on nvm availability:**
nvm-windows was installed in Story 2.1, and PATH was refreshed. The `nvm` command should be available when this function runs.

### Previous Story Learnings

**From Epic 1:**
- PascalCase variable naming
- Try/catch for robustness
- PowerShell 5.1 compatibility
- Status constants: $STATUS_INSTALLED, $STATUS_SKIPPED, $STATUS_FAILED
- Section headers with separators

**From Story 2.1:**
- Refresh-EnvironmentPath helper for PATH reloads
- Parse command output to detect "already installed" vs fresh install
- Availability checks before calling commands
- Capture output with `2>&1 | Out-String` pattern

**Patterns Established:**
- Idempotency: check first, skip if done, return $STATUS_SKIPPED
- Success: Write-Log -Level Success, return $STATUS_INSTALLED
- Failure: throw exception (runner catches)
- Output parsing with regex patterns

### Project Structure Notes

**File to Modify:**
- `c:\source\setup\setup.ps1` (add Install-NodeViaNvm function to Section 4, add to task list in Section 5)

**Insertion Points:**
- Section 4: Add Install-NodeViaNvm after Install-NvmWindows
- Section 5: Add to $TaskList after Install-NvmWindows entry

### Testing Standards

**Manual Testing Required:**
1. Run script elevated on a system without Node.js:
   - Verify `nvm install lts` and `nvm use lts` execute
   - Verify `node --version` works after install
   - Verify Write-Log reports success
   - Verify return value is "Installed"
2. Run script elevated on a system with Node.js already installed via nvm:
   - Verify it detects existing install
   - Verify Write-Log reports skip
   - Verify return value is "Skipped"

**No automated tests** for MVP (per Architecture NFRs — Pester is Phase 2)

### References

- [Source: architecture.md#Task Function Pattern] — One function per tool, throws on failure
- [Source: architecture.md#Naming Patterns] — Install-* naming convention
- [Source: epics.md#Story 2.2] — Acceptance criteria and user story
- [Source: prd.md#FR11-FR12] — Install Node.js LTS via nvm, detect existing
- [Source: story 2-1] — Output parsing pattern, availability checks

## Dev Agent Record

### Agent Model Used

Cascade

### Debug Log References

_To be filled by dev agent_

### Completion Notes List

- Implemented Install-NodeViaNvm function in Section 4
- Idempotency check using `nvm list 2>&1 | Out-String`
- Parses output for version pattern v\d+\.\d+\.\d+ to detect existing install
- Returns $STATUS_SKIPPED if Node.js already present
- Calls `nvm install lts` and `nvm use lts` for fresh install
- Returns $STATUS_INSTALLED on successful install
- Throws exception on failure with proper error message
- Added Install-NodeViaNvm to task list after Install-NvmWindows
- Task name: "Node.js LTS"
- Used PascalCase for all variables
- Followed Install-* naming convention per Architecture

**Code Review Fixes Applied (2026-02-07):**
- Added nvm availability check using Get-Command before using nvm commands
- Captured nvm install and nvm use output to detect failures
- Improved version detection: checks for "No installations" message AND version pattern
- Validates nvm command output for "error" keyword

### File List

- setup.ps1 (modified - added Install-NodeViaNvm function, updated task list)
