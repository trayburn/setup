# Story 1.3: Task Runner and Status Tracking

Status: done

## Story

As a developer,
I want a task runner that executes functions with try/catch and tracks results,
So that failures don't halt the script and I get a complete summary at the end.

## Acceptance Criteria

1. **Given** a task list array containing function references
   **When** the task runner iterates through the list
   **Then** each function is called inside a try/catch block
   **And** successful tasks are recorded with status "Installed" or "Skipped"
   **And** failed tasks are recorded with status "Failed" and the error message

2. **Given** a task function throws an exception
   **When** the runner catches the error
   **Then** it logs the failure via Write-Log -Level Error
   **And** continues to the next task in the list

## Tasks / Subtasks

- [x] Create task list array structure (AC: #1)
  - [x] Define empty task list array to hold task definitions
  - [x] Add comment explaining task list format
  - [x] Place in Section 5 per Architecture

- [x] Create task result tracking array (AC: #1)
  - [x] Define $TaskResults array to track status per task
  - [x] Each entry: @{ Name, Status, Detail }
  - [x] Initialize as empty array

- [x] Implement task runner loop (AC: #1, #2)
  - [x] Iterate through task list array
  - [x] Wrap each task function call in try/catch
  - [x] On success: record to $TaskResults with status "Installed" or "Skipped"
  - [x] On failure: log via Write-Log -Level Error, record to $TaskResults with status "Failed" and error message
  - [x] Continue to next task regardless of success/failure
  - [x] Place in Section 6 per Architecture

- [x] Add placeholder task function for testing (AC: #1, #2)
  - [x] Create simple test function that succeeds
  - [x] Create simple test function that fails
  - [x] Add both to task list
  - [x] Verify runner handles both correctly

## Dev Notes

### Architecture Compliance

**File Location:** Add to existing `c:\source\setup\setup.ps1` (Sections 5-6 per Architecture)

**Script Structure Position:**
- Section 1: Elevation Check ✅ (Story 1.1 - DONE)
- Section 2: Write-Log Function ✅ (Story 1.2 - DONE)
- Section 3: Start-Transcript ✅ (Story 1.2 - DONE)
- Section 4: Task Functions (Stories 1.4-1.5, Epic 2-4)
- **Section 5: Task List Array (THIS STORY)**
- **Section 6: Task Runner Loop (THIS STORY)**
- Section 7: Summary Report (Story 1.5)
- Section 8: Stop-Transcript (Story 1.5)

**Task Runner Pattern (from Architecture):**

```powershell
# Section 5: Task List Array
$TaskList = @(
    # Task functions will be added here by future stories
    # Example: { Name = "Chocolatey"; Function = ${function:Install-Chocolatey} }
)

# Section 6: Task Runner Loop
$TaskResults = @()

foreach ($Task in $TaskList) {
    try {
        Write-Log -Message "Running task: $($Task.Name)" -Level Info
        & $Task.Function
        # Task functions use Write-Log internally to report success/skip
        $TaskResults += @{
            Name = $Task.Name
            Status = "Installed"  # Or "Skipped" - task function determines
            Detail = ""
        }
    } catch {
        Write-Log -Message "Failed: $($Task.Name) - $_" -Level Error
        $TaskResults += @{
            Name = $Task.Name
            Status = "Failed"
            Detail = $_.Exception.Message
        }
    }
}
```

**Critical Requirements:**
- Task list is an array of hashtables with `Name` and `Function` keys
- Task runner MUST use try/catch per iteration
- Failed tasks MUST be logged via Write-Log -Level Error
- Script MUST continue to next task after failure (no exit, no break)
- $TaskResults array tracks every task outcome for summary report (Story 1.5)
- Status values: "Installed", "Skipped", "Failed" (per Architecture)

**Note on Status Detection:**
The runner records "Installed" by default on success. Task functions that detect "already present" should use Write-Log -Level Skip internally, but the runner still records "Installed" (meaning "task completed successfully"). The distinction between fresh install vs skip is in the console/log output, not the $TaskResults array. This simplifies the runner logic.

**Alternative approach:** Task functions could return a status object, and the runner could record it. But that's more complex. For MVP, keep it simple: success = "Installed", failure = "Failed". The Write-Log Skip messages provide the "already present" visibility.

### Previous Story Learnings

**From Story 1.1:**
- PascalCase variable naming
- Try/catch for robustness
- Inline comments for clarity
- Exit codes documented

**From Story 1.2:**
- Try/catch with graceful degradation
- Section headers for organization
- Meaningful messages
- `$PSScriptRoot` validation pattern

**Patterns Established:**
- Robust error handling with try/catch
- Inline documentation
- PascalCase for all variables
- Section headers with separators

### Project Structure Notes

**File to Modify:**
- `c:\source\setup\setup.ps1` (add task list array and runner loop)

**Insertion Point:**
- After line 74 (after Write-Log initialization message)
- Before "Script continues here" comment

### Testing Standards

**Manual Testing Required:**
1. Create two test functions: one that succeeds, one that throws
2. Add both to task list
3. Run script elevated
4. Verify:
   - Both functions are called
   - Success is logged
   - Failure is logged via Write-Log -Level Error
   - Script continues after failure
   - $TaskResults contains both entries

**No automated tests** for MVP (per Architecture NFRs — Pester is Phase 2)

### References

- [Source: architecture.md#Core Architectural Decisions] — Task runner pattern with try/catch
- [Source: architecture.md#Error Handling Pattern] — Runner wraps every function call
- [Source: architecture.md#Implementation Patterns] — Anti-pattern: Never exit early except elevation
- [Source: epics.md#Story 1.3] — Acceptance criteria and user story
- [Source: prd.md#FR3-FR4] — Continue on failure, collect failures for reporting
- [Source: story 1-1] — PascalCase, try/catch, inline comments
- [Source: story 1-2] — Try/catch with graceful degradation, section headers

## Dev Agent Record

### Agent Model Used

Cascade

### Debug Log References

_To be filled by dev agent_

### Completion Notes List

- Created task list array in Section 5 with hashtable format: @{ Name, Function }
- Initialized $TaskResults array for status tracking
- Implemented task runner loop in Section 6 with foreach iteration
- Each task wrapped in try/catch per Architecture error handling pattern
- Success path: records "Installed" status to $TaskResults
- Failure path: logs via Write-Log -Level Error, records "Failed" with exception message, continues to next task
- Created Test-SuccessTask and Test-FailureTask for validation
- Added both test functions to task list
- Added Section 4 placeholder for future task functions
- Added Section 7 and 8 placeholders for future stories
- Used PascalCase for all variables per established patterns
- Added comprehensive inline comments

**Code Review Fixes Applied (2026-02-07):**
- Added TODO comment marking test functions as scaffolding to be removed
- Modified task runner to capture return value from task functions
- Task runner now distinguishes "Installed" vs "Skipped" based on function return value
- Added task list validation loop before execution (validates ScriptBlock references)
- Added status constants: $STATUS_INSTALLED, $STATUS_SKIPPED, $STATUS_FAILED
- Added inline comment explaining empty Detail field on success

### File List

- setup.ps1 (modified - added task list array, task runner loop, test functions, section placeholders)
