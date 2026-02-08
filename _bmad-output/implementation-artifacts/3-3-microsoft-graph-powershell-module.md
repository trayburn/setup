# Story 3.3: Microsoft Graph PowerShell Module

Status: done

## Story

As a developer,
I want the Microsoft Graph PowerShell module installed,
So that I can script against Microsoft 365 APIs.

## Acceptance Criteria

1. **Given** PowerShell is available
   **When** Install-GraphModule runs
   **Then** it installs Microsoft.Graph via `Install-Module Microsoft.Graph -Scope CurrentUser -Force`
   **And** Write-Log reports success

2. **Given** Microsoft.Graph module is already installed
   **When** Install-GraphModule runs
   **Then** it detects via `Get-Module -ListAvailable Microsoft.Graph` and logs a skip message

## Tasks / Subtasks

- [x] Implement Install-GraphModule function (AC: #1, #2)
  - [x] Check if Microsoft.Graph is already installed (Get-Module -ListAvailable)
  - [x] If already installed: Write-Log -Level Skip and return $STATUS_SKIPPED
  - [x] If not installed: Install-Module Microsoft.Graph -Scope CurrentUser -Force
  - [x] Write-Log -Level Success and return $STATUS_INSTALLED
  - [x] Throw on failure

- [x] Add Install-GraphModule to task list (AC: #1)
  - [x] Add to $TaskList after Deploy-PsProfile
  - [x] Use task name "Microsoft Graph Module"

## Dev Notes

### Architecture Compliance

**File Location:** Add to existing `c:\source\setup\setup.ps1` (Section 4)

**Function Naming:** Uses `Install-*` prefix per Architecture

**Install-GraphModule Implementation Pattern:**

```powershell
function Install-GraphModule {
    # Check if Microsoft.Graph module is already installed
    $GraphModule = Get-Module -ListAvailable Microsoft.Graph -ErrorAction SilentlyContinue
    
    if ($GraphModule) {
        Write-Log -Message "Microsoft Graph module already installed, skipping" -Level Skip
        return $STATUS_SKIPPED
    }
    
    # Install Microsoft Graph module
    Write-Log -Message "Installing Microsoft Graph PowerShell module..." -Level Info
    
    try {
        Install-Module Microsoft.Graph -Scope CurrentUser -Force
        Write-Log -Message "Microsoft Graph module installed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to install Microsoft Graph module: $($_.Exception.Message)"
    }
}
```

**Critical Requirements:**
- Check if module already installed using `Get-Module -ListAvailable Microsoft.Graph`
- Return $STATUS_SKIPPED if already present
- Install with `Install-Module Microsoft.Graph -Scope CurrentUser -Force`
- Use `-Scope CurrentUser` (no admin required for user scope)
- Use `-Force` to skip confirmation prompts
- Return $STATUS_INSTALLED on successful install
- Throw on failure (task runner catches)
- Follow Install-* naming convention per Architecture

### Previous Story Learnings

**From Epic 1:**
- PascalCase variable naming
- Try/catch for robustness
- PowerShell 5.1 compatibility
- Status constants

**From Epic 2:**
- Availability checks
- Output validation
- Dependency checks

**From Story 3.1:**
- Availability checks before using commands
- Comments include counts for clarity

**From Story 3.2:**
- Here-string pattern for multi-line content
- Parent directory creation with -Force

**Patterns Established:**
- Idempotency: check first, skip if found, return $STATUS_SKIPPED
- Success: Write-Log -Level Success, return $STATUS_INSTALLED
- Failure: throw exception

### Project Structure Notes

**File to Modify:**
- `c:\source\setup\setup.ps1` (add Install-GraphModule function to Section 4, add to task list in Section 5)

**Insertion Points:**
- Section 4: Add Install-GraphModule after Deploy-PsProfile
- Section 5: Add to $TaskList after Deploy-PsProfile entry

### Testing Standards

**Manual Testing Required:**
1. Run script elevated on a system without Microsoft.Graph:
   - Verify `Install-Module Microsoft.Graph -Scope CurrentUser -Force` executes
   - Verify module is available: `Get-Module -ListAvailable Microsoft.Graph`
   - Verify Write-Log reports success
2. Run script again (idempotency test):
   - Verify it detects existing module and skips

**No automated tests** for MVP (per Architecture NFRs — Pester is Phase 2)

### References

- [Source: architecture.md#Task Function Pattern] — One function per tool, throws on failure
- [Source: architecture.md#Naming Patterns] — Install-* naming convention
- [Source: epics.md#Story 3.3] — Acceptance criteria and user story
- [Source: prd.md#FR20-FR21] — Install Graph module, detect existing

## Dev Agent Record

### Agent Model Used

Cascade

### Debug Log References

_To be filled by dev agent_

### Completion Notes List

- Implemented Install-GraphModule function in Section 4
- Idempotency check using Get-Module -ListAvailable Microsoft.Graph
- Returns $STATUS_SKIPPED if module already present
- Installs via Install-Module Microsoft.Graph -Scope CurrentUser -Force
- Uses -Scope CurrentUser for user-level install
- Uses -Force to skip confirmation prompts
- Returns $STATUS_INSTALLED on successful install
- Added to task list as "Microsoft Graph Module" after Deploy-PsProfile
- Followed Install-* naming convention per Architecture

**Code Review (2026-02-07):**
- No issues found - implementation is clean and follows all patterns
- Approved without changes

### File List

- setup.ps1 (modified - added Install-GraphModule function, updated task list)
