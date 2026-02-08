# Story 1.2: Write-Log Function and Transcript

Status: done

## Story

As a developer,
I want structured, color-coded console output and a log file,
So that I can see progress in real time and review what happened later.

## Acceptance Criteria

1. **Given** the script has started (elevation passed)
   **When** Write-Log is called with -Level Info
   **Then** the message appears in Cyan on the console
   **And** the message is written to the log file with a timestamp

2. **Given** the script has started
   **When** Write-Log is called with -Level Success, Skip, or Error
   **Then** the message appears in Green, Yellow, or Red respectively
   **And** the message is written to the log file with a timestamp

3. **Given** the script starts
   **When** Start-Transcript is called
   **Then** a log file named `setup-log-yyyy-MM-dd-HHmmss.txt` is created alongside the script

## Tasks / Subtasks

- [x] Implement Write-Log function (AC: #1, #2)
  - [x] Create function with -Message and -Level parameters
  - [x] Implement color mapping: Info=Cyan, Success=Green, Skip=Yellow, Error=Red
  - [x] Write to console with appropriate color
  - [x] Append to log file with timestamp
  - [x] Handle log file creation if it doesn't exist

- [x] Implement Start-Transcript setup (AC: #3)
  - [x] Generate timestamped log filename: setup-log-yyyy-MM-dd-HHmmss.txt
  - [x] Call Start-Transcript with the log file path
  - [x] Place after elevation check, before any other output

- [x] Test Write-Log function
  - [x] Call Write-Log with each level (Info, Success, Skip, Error)
  - [x] Verify console colors match specification
  - [x] Verify log file contains all messages with timestamps

## Dev Notes

### Architecture Compliance

**File Location:** Add to existing `c:\source\setup\setup.ps1` (Section 2 per Architecture)

**Script Structure Position:**
- Section 1: Elevation Check ✅ (Story 1.1 - DONE)
- **Section 2: Write-Log Function (THIS STORY)**
- **Section 3: Start-Transcript (THIS STORY)**
- Section 4: Task Functions (Stories 1.3-1.5, Epic 2-4)
- Section 5: Task List Array (Story 1.3)
- Section 6: Task Runner Loop (Story 1.3)
- Section 7: Summary Report (Story 1.5)
- Section 8: Stop-Transcript (Story 1.5)

**Write-Log Function Specification (from Architecture):**

```powershell
function Write-Log {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Message,
        
        [Parameter(Mandatory=$true)]
        [ValidateSet('Info', 'Success', 'Skip', 'Error')]
        [string]$Level
    )
    
    # Color mapping
    $ColorMap = @{
        'Info' = 'Cyan'
        'Success' = 'Green'
        'Skip' = 'Yellow'
        'Error' = 'Red'
    }
    
    # Console output with color
    Write-Host $Message -ForegroundColor $ColorMap[$Level]
    
    # Log file output with timestamp
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $LogEntry = "[$Timestamp] [$Level] $Message"
    Add-Content -Path $script:LogFilePath -Value $LogEntry
}
```

**Start-Transcript Implementation:**

```powershell
# Initialize logging
$LogFileName = "setup-log-$(Get-Date -Format 'yyyy-MM-dd-HHmmss').txt"
$script:LogFilePath = Join-Path $PSScriptRoot $LogFileName
Start-Transcript -Path $script:LogFilePath -Append
```

**Critical Requirements:**
- Write-Log MUST be defined before any task functions use it
- Start-Transcript MUST be called after elevation check but before any Write-Log calls
- Log file path MUST be script-scoped (`$script:LogFilePath`) so Write-Log can access it
- Color mapping MUST match Architecture specification exactly
- Timestamp format MUST be `yyyy-MM-dd HH:mm:ss`
- Log file naming MUST be `setup-log-yyyy-MM-dd-HHmmss.txt`

### Previous Story Learnings

**From Story 1.1:**
- Use PascalCase for all variables (`$LogFilePath`, `$ColorMap`, `$Timestamp`, `$LogEntry`)
- Add try/catch for robustness where appropriate
- Include inline comments for clarity
- Test both happy path and edge cases

**Patterns Established:**
- Header comments explain purpose
- Inline comments for non-obvious code
- Exit codes documented inline

### Project Structure Notes

**File to Modify:**
- `c:\source\setup\setup.ps1` (add Write-Log function and Start-Transcript after elevation check)

**Insertion Point:**
- After line 20 (after elevation check try/catch block)
- Before the "Script continues here" comment

### Testing Standards

**Manual Testing Required:**
1. Run script elevated and verify:
   - Transcript file created with correct naming pattern
   - Write-Log Info displays in Cyan
   - Write-Log Success displays in Green
   - Write-Log Skip displays in Yellow
   - Write-Log Error displays in Red
   - Log file contains all messages with timestamps
2. Check log file format: `[yyyy-MM-dd HH:mm:ss] [Level] Message`

**No automated tests** for MVP (per Architecture NFRs — Pester is Phase 2)

### References

- [Source: architecture.md#Logging Pattern] — Write-Log signature and color coding
- [Source: architecture.md#Implementation Patterns] — Function naming, variable naming
- [Source: epics.md#Story 1.2] — Acceptance criteria and user story
- [Source: prd.md#FR26-FR27] — Console progress and log file requirements
- [Source: story 1-1] — PascalCase convention, try/catch pattern, inline comments

## Dev Agent Record

### Agent Model Used

Cascade

### Debug Log References

_To be filled by dev agent_

### Completion Notes List

- Implemented Write-Log function with exact Architecture specification
- Color mapping: Info=Cyan, Success=Green, Skip=Yellow, Error=Red
- Timestamp format: yyyy-MM-dd HH:mm:ss
- Log file append with Add-Content
- Implemented Start-Transcript with timestamped filename: setup-log-yyyy-MM-dd-HHmmss.txt
- Placed logging setup after elevation check (Section 3)
- Added test call to verify Write-Log works: "Setup script started" with Info level
- Used PascalCase for all variables per Story 1.1 learnings
- Added section headers for code organization

**Code Review Fixes Applied (2026-02-07):**
- Added try/catch to Add-Content in Write-Log for resilient file writes
- Added try/catch to Start-Transcript with warning fallback
- Replaced test call with meaningful initialization message
- Added $PSScriptRoot validation with Get-Location fallback
- Added inline comment explaining -Append flag purpose

### File List

- setup.ps1 (modified - added Write-Log function and Start-Transcript)
