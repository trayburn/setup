# Story 3.2: PowerShell Profile Deployment

Status: done

## Story

As a developer,
I want my PowerShell profile deployed with Chocolatey module loading and directory shortcuts,
So that my terminal is ready with my custom functions on every new session.

## Acceptance Criteria

1. **Given** the script contains the standard profile content
   **When** Deploy-PsProfile runs
   **Then** the profile is written to `$PROFILE` path (creating parent directories if needed)
   **And** Write-Log reports success

2. **Given** a profile already exists at the target path
   **When** Deploy-PsProfile runs
   **Then** it overwrites with the standard content (idempotent)

## Tasks / Subtasks

- [x] Implement Deploy-PsProfile function (AC: #1, #2)
  - [x] Define profile content as here-string with Chocolatey module loading and directory shortcuts
  - [x] Create parent directory if it doesn't exist (New-Item -ItemType Directory -Force)
  - [x] Write profile content to $PROFILE path
  - [x] Write-Log -Level Success when complete
  - [x] Return $STATUS_INSTALLED (always applied, idempotent)
  - [x] Throw on failure

- [x] Add Deploy-PsProfile to task list (AC: #1)
  - [x] Add to $TaskList after Configure-GitColors
  - [x] Use task name "PowerShell Profile"

## Dev Notes

### Architecture Compliance

**File Location:** Add to existing `c:\source\setup\setup.ps1` (Section 4)

**Function Naming:** Uses `Deploy-*` prefix per Architecture (not Install-* or Configure-*)

**PowerShell Profile Content (from existing profile):**

```powershell
# Chocolatey profile
$ChocolateyProfile = "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
if (Test-Path($ChocolateyProfile)) {
  Import-Module "$ChocolateyProfile"
}

# Directory shortcuts
function src {
    Set-Location -Path 'c:\source'
}
```

**Deploy-PsProfile Implementation Pattern:**

```powershell
function Deploy-PsProfile {
    Write-Log -Message "Deploying PowerShell profile..." -Level Info
    
    try {
        # Profile content as here-string
        $ProfileContent = @"
# Chocolatey profile
`$ChocolateyProfile = "`$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
if (Test-Path(`$ChocolateyProfile)) {
  Import-Module "`$ChocolateyProfile"
}

# Directory shortcuts
function src {
    Set-Location -Path 'c:\source'
}
"@
        
        # Ensure profile directory exists
        $ProfileDir = Split-Path $PROFILE -Parent
        if (-not (Test-Path $ProfileDir)) {
            New-Item -ItemType Directory -Path $ProfileDir -Force | Out-Null
        }
        
        # Write profile content
        Set-Content -Path $PROFILE -Value $ProfileContent -Force
        
        Write-Log -Message "PowerShell profile deployed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to deploy PowerShell profile: $($_.Exception.Message)"
    }
}
```

**Critical Requirements:**
- Use here-string (@"..."@) for multi-line profile content
- Escape `$` variables in here-string with backtick: `` `$env:ChocolateyInstall ``
- Create parent directory if it doesn't exist using `New-Item -ItemType Directory -Force`
- Write to `$PROFILE` automatic variable (PowerShell's profile path)
- Use `Set-Content -Force` to overwrite existing profile (idempotent)
- Always return $STATUS_INSTALLED (no skip detection — profile is always deployed)
- Throw on failure (task runner catches)
- Follow Deploy-* naming convention per Architecture

**Note on idempotency:**
This function always overwrites the profile with the standard content. No "skip if already exists" check — the profile is the source of truth and should be deployed every time.

**Profile Content Notes:**
- Includes Chocolatey module loading (from existing profile)
- Includes `src` directory shortcut function (from existing profile)
- Removed `abb` and `svc-host` functions (project-specific, not general setup)
- Removed commented-out posh-git import (not needed for MVP)

### Previous Story Learnings

**From Epic 1:**
- PascalCase variable naming
- Try/catch for robustness
- PowerShell 5.1 compatibility
- Status constants

**From Epic 2:**
- Availability checks
- Output validation

**From Story 3.1:**
- Availability checks before using commands
- Comments include counts for clarity

**Patterns Established:**
- Success: Write-Log -Level Success, return $STATUS_INSTALLED
- Failure: throw exception
- Create parent directories with -Force flag

### Project Structure Notes

**File to Modify:**
- `c:\source\setup\setup.ps1` (add Deploy-PsProfile function to Section 4, add to task list in Section 5)

**Insertion Points:**
- Section 4: Add Deploy-PsProfile after Configure-GitColors
- Section 5: Add to $TaskList after Configure-GitColors entry

### Testing Standards

**Manual Testing Required:**
1. Run script elevated:
   - Verify profile file created at $PROFILE path
   - Verify parent directory created if it didn't exist
   - Open new PowerShell session and verify `src` function works
   - Verify Chocolatey module loads (if Chocolatey installed)
2. Run script again (idempotency test):
   - Verify profile is overwritten with same content, no errors

**No automated tests** for MVP (per Architecture NFRs — Pester is Phase 2)

### References

- [Source: architecture.md#Task Function Pattern] — One function per config action
- [Source: architecture.md#Naming Patterns] — Deploy-* naming convention
- [Source: epics.md#Story 3.2] — Acceptance criteria and user story
- [Source: prd.md#FR19] — Deploy PowerShell profile
- [Source: existing profile] — Chocolatey module loading, directory shortcuts

## Dev Agent Record

### Agent Model Used

Cascade

### Debug Log References

_To be filled by dev agent_

### Completion Notes List

- Implemented Deploy-PsProfile function in Section 4
- Profile content defined as here-string with escaped variables
- Includes Chocolatey module loading from existing profile
- Includes src directory shortcut function
- Creates parent directory if needed with New-Item -ItemType Directory -Force
- Writes to $PROFILE automatic variable
- Uses Set-Content -Force for idempotent overwrite
- Returns $STATUS_INSTALLED (always deployed)
- Added to task list as "PowerShell Profile" after Configure-GitColors
- Followed Deploy-* naming convention per Architecture

**Code Review (2026-02-07):**
- No issues found - implementation is clean and follows all patterns
- Approved without changes

### File List

- setup.ps1 (modified - added Deploy-PsProfile function, updated task list)
