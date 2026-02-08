# Story 2.4: Superhuman Manual Install

Status: done

## Story

As a developer,
I want Superhuman downloaded and installed automatically,
So that I have my email client ready without manual intervention.

## Acceptance Criteria

1. **Given** the script is running
   **When** Install-Superhuman runs
   **Then** the Superhuman installer is downloaded from https://superhuman.com/windows
   **And** the installer is executed silently
   **And** Write-Log reports success

2. **Given** Superhuman is already installed
   **When** Install-Superhuman runs
   **Then** it detects the existing install and logs a skip message

## Tasks / Subtasks

- [x] Implement Install-Superhuman function (AC: #1, #2)
  - [x] Check if Superhuman is already installed (check for executable in Program Files)
  - [x] If already installed: Write-Log -Level Skip and return $STATUS_SKIPPED
  - [x] If not installed: download installer from https://superhuman.com/windows
  - [x] Execute installer with silent install flags
  - [x] Write-Log -Level Success and return $STATUS_INSTALLED
  - [x] Throw on failure

- [x] Add Install-Superhuman to task list (AC: #1)
  - [x] Add to $TaskList at the end of Epic 2 tasks
  - [x] Use task name "Superhuman"

## Dev Notes

### Architecture Compliance

**File Location:** Add to existing `c:\source\setup\setup.ps1` (Section 4)

**Function Naming:** Uses `Install-*` prefix since it actually downloads and installs the executable.

**Install-Superhuman Implementation Pattern:**

```powershell
function Install-Superhuman {
    # Check if Superhuman is already installed
    $SuperhumanPath = "$env:LOCALAPPDATA\Programs\Superhuman\Superhuman.exe"
    
    if (Test-Path $SuperhumanPath) {
        Write-Log -Message "Superhuman already installed, skipping" -Level Skip
        return $STATUS_SKIPPED
    }
    
    # Download and install Superhuman
    Write-Log -Message "Downloading Superhuman installer..." -Level Info
    
    try {
        $InstallerUrl = "https://superhuman.com/windows"
        $InstallerPath = Join-Path $env:TEMP "SuperhumanSetup.exe"
        
        # Download installer
        Invoke-WebRequest -Uri $InstallerUrl -OutFile $InstallerPath -UseBasicParsing
        
        # Run installer silently
        Write-Log -Message "Installing Superhuman..." -Level Info
        Start-Process -FilePath $InstallerPath -ArgumentList "/S" -Wait
        
        # Clean up installer
        Remove-Item $InstallerPath -ErrorAction SilentlyContinue
        
        Write-Log -Message "Superhuman installed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to install Superhuman: $($_.Exception.Message)"
    }
}
```

**Critical Requirements:**
- Check if Superhuman already installed by looking for executable in `$env:LOCALAPPDATA\Programs\Superhuman\Superhuman.exe`
- Return $STATUS_SKIPPED if already present
- Download from `https://superhuman.com/windows` (clean URL, no campaign parameters)
- Save installer to `$env:TEMP\SuperhumanSetup.exe`
- Execute with `/S` flag for silent install (standard NSIS installer flag)
- Clean up installer file after execution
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

**From Story 2.2:**
- Get-Command availability checks
- Output capture and validation

**From Story 2.3:**
- Dependency checks before using tools
- Output validation for errors

**Patterns Established:**
- Success: Write-Log -Level Success, return $STATUS_INSTALLED
- Failure: throw exception
- Inline comments for clarity

### Project Structure Notes

**File to Modify:**
- `c:\source\setup\setup.ps1` (add Open-SuperhumanUrl function to Section 4, add to task list in Section 5)

**Insertion Points:**
- Section 4: Add Open-SuperhumanUrl after Install-Uv
- Section 5: Add to $TaskList after Install-Uv entry

### Testing Standards

**Manual Testing Required:**
1. Run script elevated:
   - Verify default browser opens
   - Verify URL is https://superhuman.com/download
   - Verify Write-Log message matches exactly
   - Verify task appears in summary as "Installed"

**No automated tests** for MVP (per Architecture NFRs — Pester is Phase 2)

### References

- [Source: architecture.md#Task Function Pattern] — One function per tool, throws on failure
- [Source: epics.md#Story 2.4] — Acceptance criteria and user story
- [Source: prd.md#FR15] — Open Superhuman download URL in browser
- [Source: story 2-1] — Output parsing patterns
- [Source: story 2-3] — Dependency checks, output validation

## Dev Agent Record

### Agent Model Used

Cascade

### Debug Log References

_To be filled by dev agent_

### Completion Notes List

- Implemented Install-Superhuman function in Section 4
- Idempotency check using Test-Path for executable at $env:LOCALAPPDATA\Programs\Superhuman\Superhuman.exe
- Returns $STATUS_SKIPPED if Superhuman already present
- Downloads installer from https://superhuman.com/windows (clean URL per user request)
- Saves installer to $env:TEMP\SuperhumanSetup.exe
- Executes installer with /S flag for silent install
- Uses Start-Process with -Wait to ensure install completes
- Cleans up installer file with Remove-Item -ErrorAction SilentlyContinue
- Returns $STATUS_INSTALLED on successful install
- Throws exception on failure with proper error message
- Added Install-Superhuman to task list after Install-Uv
- Task name: "Superhuman"
- Used PascalCase for all variables
- Followed Install-* naming convention per Architecture

**Code Review Fixes Applied (2026-02-07):**
- Added validation after Invoke-WebRequest: checks file exists and has content
- Added comment about /S flag assumption for NSIS installers
- Added 5-minute timeout to Start-Process with process kill on timeout
- Uses -PassThru and WaitForExit pattern for timeout handling

### File List

- setup.ps1 (modified - added Install-Superhuman function, updated task list)
