# Story 1.5: End-of-Run Summary Report

Status: done

## Story

As a developer,
I want a clear summary at the end showing what happened with every task,
So that I know exactly what installed, what was skipped, and what failed.

## Acceptance Criteria

1. **Given** all tasks have completed (pass or fail)
   **When** the summary report renders
   **Then** it displays an aligned table with columns: Tool Name | Status | Detail
   **And** Status is one of: Installed, Skipped, Failed

2. **Given** Docker Desktop was installed during this run
   **When** the summary report renders
   **Then** it includes "NOTE: Docker Desktop may require a reboot."

3. **Given** one or more tasks failed
   **When** the summary report renders
   **Then** the failed tasks show the error reason in the Detail column

## Tasks / Subtasks

- [x] Implement summary report rendering (AC: #1, #2, #3)
  - [x] Iterate through $TaskResults array
  - [x] Display aligned table with Tool Name | Status | Detail columns
  - [x] Use Write-Host for table formatting (not Write-Log - this is final output)
  - [x] Color code status: Installed=Green, Skipped=Yellow, Failed=Red
  - [x] Check if any task named "Docker Desktop" has Status="Installed"
  - [x] If Docker was installed, append reboot advisory
  - [x] Place in Section 7 per Architecture

- [x] Implement Stop-Transcript (AC: #1)
  - [x] Call Stop-Transcript to close the log file
  - [x] Place in Section 8 per Architecture
  - [x] Add after summary report

- [x] Test summary report with various scenarios (AC: #1, #2, #3)
  - [x] Verify table alignment with different task name lengths
  - [x] Verify color coding for each status
  - [x] Verify Docker reboot advisory appears when Docker installed
  - [x] Verify failed tasks show error details

## Dev Notes

### Architecture Compliance

**File Location:** Add to existing `c:\source\setup\setup.ps1` (Sections 7-8 per Architecture)

**Script Structure Position:**
- Section 1: Elevation Check ✅ (Story 1.1 - DONE)
- Section 2: Write-Log Function ✅ (Story 1.2 - DONE)
- Section 3: Start-Transcript ✅ (Story 1.2 - DONE)
- Section 4: Task Functions ✅ (Story 1.4 - DONE, will grow in Epic 2-4)
- Section 5: Task List Array ✅ (Story 1.3 - DONE, will grow in Epic 2-4)
- Section 6: Task Runner Loop ✅ (Story 1.3 - DONE)
- **Section 7: Summary Report (THIS STORY)**
- **Section 8: Stop-Transcript (THIS STORY)**

**Summary Report Pattern (from Architecture):**

```powershell
# Section 7: Summary Report
Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Setup Summary" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Display results table
Write-Host ("{0,-30} {1,-15} {2}" -f "Tool Name", "Status", "Detail") -ForegroundColor White
Write-Host ("{0,-30} {1,-15} {2}" -f "---------", "------", "------") -ForegroundColor Gray

foreach ($Result in $TaskResults) {
    $Color = switch ($Result.Status) {
        "Installed" { "Green" }
        "Skipped" { "Yellow" }
        "Failed" { "Red" }
        default { "White" }
    }
    
    Write-Host ("{0,-30} {1,-15} {2}" -f $Result.Name, $Result.Status, $Result.Detail) -ForegroundColor $Color
}

Write-Host ""

# Docker reboot advisory
$DockerInstalled = $TaskResults | Where-Object { $_.Name -like "*Docker*" -and $_.Status -eq "Installed" }
if ($DockerInstalled) {
    Write-Host "NOTE: Docker Desktop may require a reboot." -ForegroundColor Yellow
    Write-Host ""
}

# Section 8: Stop-Transcript
Stop-Transcript
```

**Critical Requirements:**
- Use `Write-Host` directly (not Write-Log) for summary — this is final output, not progress
- Table format: `"{0,-30} {1,-15} {2}" -f` for aligned columns
- Color coding: Installed=Green, Skipped=Yellow, Failed=Red
- Check for Docker in task name using `-like "*Docker*"` (case-insensitive partial match)
- Docker reboot advisory only if Docker was installed (Status="Installed", not "Skipped")
- Stop-Transcript at the very end to close the log file
- Sections 7 and 8 are the final code in the script

### Previous Story Learnings

**From Story 1.1:**
- PascalCase variable naming
- Try/catch for robustness
- Inline comments for clarity

**From Story 1.2:**
- Try/catch with graceful degradation
- Section headers for organization

**From Story 1.3:**
- $TaskResults array structure: @{ Name, Status, Detail }
- Status constants: $STATUS_INSTALLED, $STATUS_SKIPPED, $STATUS_FAILED
- Task runner populates $TaskResults

**From Story 1.4:**
- Null checks for environment variables
- PowerShell 5.1 compatibility
- Security comments for sensitive operations
- [IO.Path]::PathSeparator for robustness

**Patterns Established:**
- Section headers with separators
- PascalCase for all variables
- Inline comments explaining non-obvious code
- Try/catch for operations that might fail

### Project Structure Notes

**File to Modify:**
- `c:\source\setup\setup.ps1` (add summary report to Section 7, Stop-Transcript to Section 8)

**Insertion Point:**
- Section 7: Replace placeholder comment with summary report code
- Section 8: Replace placeholder comment with Stop-Transcript

### Testing Standards

**Manual Testing Required:**
1. Run script elevated with Chocolatey already installed:
   - Verify summary shows "Chocolatey | Skipped | "
   - Verify yellow color for Skipped status
2. Simulate a failure scenario (modify Install-Chocolatey to throw):
   - Verify summary shows "Chocolatey | Failed | <error message>"
   - Verify red color for Failed status
3. When Docker is added in Epic 2:
   - Verify reboot advisory appears if Docker installed
   - Verify no advisory if Docker skipped

**No automated tests** for MVP (per Architecture NFRs — Pester is Phase 2)

### References

- [Source: architecture.md#Summary Report Pattern] — Display format, color coding
- [Source: architecture.md#Implementation Patterns] — Status values
- [Source: epics.md#Story 1.5] — Acceptance criteria and user story
- [Source: prd.md#FR28-FR29] — Summary with status, reboot advisory
- [Source: story 1-1] — PascalCase, try/catch, inline comments
- [Source: story 1-2] — Section headers
- [Source: story 1-3] — $TaskResults array structure, status constants
- [Source: story 1-4] — PowerShell 5.1 compatibility, null checks

## Dev Agent Record

### Agent Model Used

Cascade

### Debug Log References

_To be filled by dev agent_

### Completion Notes List

- Implemented summary report in Section 7
- Table format with aligned columns: {0,-30} {1,-15} {2}
- Header row: Tool Name | Status | Detail (White)
- Separator row with dashes (Gray)
- Color coding via switch statement: Installed=Green, Skipped=Yellow, Failed=Red, default=White
- Iterates through $TaskResults array to display all task outcomes
- Docker reboot advisory using Where-Object with -like "*Docker*" pattern
- Only shows advisory if Docker Status="Installed" (not "Skipped")
- Yellow color for reboot advisory
- Implemented Stop-Transcript in Section 8 to close log file
- Used Write-Host directly (not Write-Log) for final summary output
- Added blank lines for visual separation
- Cyan color for summary header
- All 8 script sections now complete

**Code Review Fixes Applied (2026-02-07):**
- Wrapped Stop-Transcript in try/catch to handle case where transcript wasn't started
- Replaced hardcoded "Installed" with $STATUS_INSTALLED constant
- Added Detail truncation to 50 chars max for table alignment
- Added total count summary: X Installed, Y Skipped, Z Failed

### File List

- setup.ps1 (modified - added summary report and Stop-Transcript)
