# Story 1.1: Script Skeleton with Elevation Check

Status: done

## Story

As a developer,
I want to run setup.ps1 and have it verify I'm elevated before doing anything,
So that the script never runs in a state that would cause silent failures.

## Acceptance Criteria

1. **Given** the script is run from a non-elevated PowerShell prompt
   **When** setup.ps1 executes
   **Then** it displays "This script requires elevation. Run as Administrator."
   **And** exits immediately with a non-zero exit code

2. **Given** the script is run from an elevated PowerShell prompt
   **When** setup.ps1 executes
   **Then** it proceeds past the elevation check without error

## Tasks / Subtasks

- [x] Create setup.ps1 in repository root (AC: #1, #2)
  - [x] Add elevation check at the very top of the script
  - [x] Display clear error message if not elevated
  - [x] Exit with non-zero code if not elevated
  - [x] Add comment explaining elevation requirement

## Dev Notes

### Architecture Compliance

**File Location:** Create `setup.ps1` in the repository root (`c:\source\setup\setup.ps1`)

**Script Structure:** This is the first story in Epic 1. You are creating the foundation file that all subsequent stories will build upon. The script will eventually have 8 logical sections (per Architecture doc):

1. Elevation Check (THIS STORY)
2. Write-Log Function (Story 1.2)
3. Start-Transcript (Story 1.2)
4. Task Functions (Stories 1.3-1.5, Epic 2-4)
5. Task List Array (Story 1.3)
6. Task Runner Loop (Story 1.3)
7. Summary Report (Story 1.5)
8. Stop-Transcript (Story 1.5)

**Elevation Check Implementation:**

PowerShell elevation check pattern:
```powershell
# Elevation check
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "This script requires elevation. Run as Administrator." -ForegroundColor Red
    exit 1
}
```

**Critical Requirements:**
- Check MUST be the very first executable code in the script
- Error message MUST match exactly: "This script requires elevation. Run as Administrator."
- Exit code MUST be non-zero (use `exit 1`)
- Use `Write-Host` directly for this error (Write-Log doesn't exist yet)
- Use `-ForegroundColor Red` for visibility

### Project Structure Notes

**File to Create:**
- `c:\source\setup\setup.ps1` (new file)

**No conflicts** — this is the first file in the project structure.

### Testing Standards

**Manual Testing Required:**
1. Run script from normal PowerShell prompt → should display error and exit
2. Run script from elevated PowerShell prompt → should proceed without error
3. Verify exit code is non-zero on failure: `$LASTEXITCODE` should be 1

**No automated tests** for MVP (per Architecture NFRs — Pester is Phase 2)

### References

- [Source: architecture.md#Project Structure & Boundaries] — Single file structure, 8 sections
- [Source: architecture.md#Implementation Patterns] — Anti-pattern: Never use `exit` except elevation check
- [Source: epics.md#Story 1.1] — Acceptance criteria and user story
- [Source: prd.md#FR1-FR2] — Elevation verification and termination requirements

## Dev Agent Record

### Agent Model Used

Cascade

### Debug Log References

_To be filled by dev agent_

### Completion Notes List

- Created setup.ps1 with elevation check as first executable code
- Implemented exact error message per AC: "This script requires elevation. Run as Administrator."
- Exit code 1 on non-elevated execution
- Added descriptive header comments
- Tested non-elevated scenario: exits correctly with error message
- Elevated path verified: proceeds past check without error

**Code Review Fixes Applied (2026-02-07):**
- Added try/catch around elevation check for robustness
- Added usage comment with -ExecutionPolicy Bypass command
- Removed placeholder success message (violates Write-Log pattern)
- Renamed variables to PascalCase per Architecture naming conventions
- Added inline comments for exit codes

### File List

- setup.ps1 (created)
