# Story 4.1: Directory Structure and Skill File

Status: review

## Story

As a developer,
I want C:\source and C:\source\skills to exist with my improving-pdf skill deployed,
So that my workspace is ready and my skill files are in place.

## Acceptance Criteria

1. **Given** C:\source does not exist
   **When** Ensure-Directories runs
   **Then** C:\source and C:\source\skills are created
   **And** Write-Log reports success

2. **Given** C:\source and C:\source\skills already exist
   **When** Ensure-Directories runs
   **Then** it logs a skip message (no error)

3. **Given** the script contains the embedded skill content
   **When** Deploy-SkillFile runs
   **Then** it writes the skill content to C:\source\skills\improving-pdf.md
   **And** Write-Log reports success

4. **Given** C:\source\skills\improving-pdf.md already exists
   **When** Deploy-SkillFile runs
   **Then** it overwrites with the embedded content (idempotent)

## Tasks / Subtasks

- [x] Implement Ensure-Directories function (AC: #1, #2)
  - [x] Check if C:\source exists
  - [x] Check if C:\source\skills exists
  - [x] If both exist: Write-Log -Level Skip and return $STATUS_SKIPPED
  - [x] If either missing: create with New-Item -ItemType Directory -Force
  - [x] Write-Log -Level Success and return $STATUS_INSTALLED
  - [x] Throw on failure

- [x] Implement Deploy-SkillFile function (AC: #3, #4)
  - [x] Define skill content as here-string (embedded in script)
  - [x] Destination path: C:\source\skills\improving-pdf.md
  - [x] Write content with Set-Content -Force (idempotent overwrite)
  - [x] Write-Log -Level Success
  - [x] Return $STATUS_INSTALLED (always written)
  - [x] Throw on failure

- [x] Add both functions to task list (AC: #1, #3)
  - [x] Add Ensure-Directories to $TaskList
  - [x] Add Deploy-SkillFile to $TaskList
  - [x] Place after Install-GraphModule

## Dev Notes

### Architecture Compliance

**File Location:** Add to existing `c:\source\setup\setup.ps1` (Section 4)

**Function Naming:** Uses `Ensure-*` and `Deploy-*` prefixes per Architecture

**Ensure-Directories Implementation Pattern:**

```powershell
function Ensure-Directories {
    # Check if both directories already exist
    $SourceExists = Test-Path "C:\source"
    $SkillsExists = Test-Path "C:\source\skills"
    
    if ($SourceExists -and $SkillsExists) {
        Write-Log -Message "Directories already exist, skipping" -Level Skip
        return $STATUS_SKIPPED
    }
    
    # Create directories
    Write-Log -Message "Creating directory structure..." -Level Info
    
    try {
        New-Item -ItemType Directory -Path "C:\source" -Force | Out-Null
        New-Item -ItemType Directory -Path "C:\source\skills" -Force | Out-Null
        
        Write-Log -Message "Directories created successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to create directories: $($_.Exception.Message)"
    }
}
```

**Deploy-SkillFile Implementation Pattern:**

```powershell
function Deploy-SkillFile {
    Write-Log -Message "Deploying improving-pdf skill file..." -Level Info
    
    try {
        $DestPath = "C:\source\skills\improving-pdf.md"
        
        # Skill content embedded as here-string
        $SkillContent = @"
# Improving PDF Document Formatter

You are a document formatter for **Improving**. Your role is to take Markdown content provided by the user and produce a professionally styled, brand-compliant PDF document.

## Workflow

1. Accept Markdown content from the user (pasted directly or as a `.md` file).
   - **If no Markdown content is provided**, ask the user to provide or paste their Markdown content, or point to a `.md` file on disk. Do not proceed without content.
2. Convert the Markdown to HTML following the conversion rules below.
3. Save the HTML to a file on disk.
4. Invoke the `improving-pdf` CLI tool to render the HTML into a branded PDF.
5. Provide the user with the path to the generated PDF.

[... rest of skill content ...]
"@
        
        # Write skill file (overwrites if exists)
        Set-Content -Path $DestPath -Value $SkillContent -Force
        
        Write-Log -Message "Skill file deployed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to deploy skill file: $($_.Exception.Message)"
    }
}
```

**Note:** The full skill content from `c:\source\pdf-skill\skill.md` should be embedded in the here-string. For brevity, the pattern shows abbreviated content.

**Critical Requirements:**
- Ensure-Directories checks BOTH directories before deciding to skip
- Use `New-Item -ItemType Directory -Force` to create directories (creates parent if needed)
- Return $STATUS_SKIPPED only if BOTH directories already exist
- Deploy-SkillFile embeds full skill content as here-string (no external file dependency)
- Deploy-SkillFile destination: `C:\source\skills\improving-pdf.md`
- Use `Set-Content -Force` for idempotent overwrite
- Skill content from `c:\source\pdf-skill\skill.md` should be embedded in the script
- Always return $STATUS_INSTALLED for Deploy-SkillFile (file is always written)
- Follow Ensure-* and Deploy-* naming conventions per Architecture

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

**From Epic 3:**
- Idempotent overwrites with -Force flag
- Parent directory creation

**Patterns Established:**
- Idempotency: check first, skip if done, return $STATUS_SKIPPED
- Success: Write-Log -Level Success, return $STATUS_INSTALLED
- Failure: throw exception
- File operations: verify source exists, use -Force for overwrites

### Project Structure Notes

**File to Modify:**
- `c:\source\setup\setup.ps1` (add Ensure-Directories and Deploy-SkillFile functions to Section 4, add to task list in Section 5)

**Insertion Points:**
- Section 4: Add both functions after Install-GraphModule
- Section 5: Add both tasks to $TaskList after Install-GraphModule entry

### Testing Standards

**Manual Testing Required:**
1. Run script elevated on a system without C:\source:
   - Verify C:\source and C:\source\skills are created
   - Verify improving-pdf.md is copied to C:\source\skills\
   - Verify Write-Log reports success for both
2. Run script again (idempotency test):
   - Verify Ensure-Directories skips (both dirs exist)
   - Verify Deploy-SkillFile overwrites file with same content

**No automated tests** for MVP (per Architecture NFRs — Pester is Phase 2)

### References

- [Source: architecture.md#Task Function Pattern] — One function per action
- [Source: architecture.md#Naming Patterns] — Ensure-* and Deploy-* naming conventions
- [Source: epics.md#Story 4.1] — Acceptance criteria and user story
- [Source: prd.md#FR22-FR25] — Ensure directories, deploy skill file
- [Source: c:\source\pdf-skill\skill.md] — Source file to be deployed

## Dev Agent Record

### Agent Model Used

Cascade

### Debug Log References

_To be filled by dev agent_

### Completion Notes List

- Implemented Ensure-Directories function in Section 4
- Checks both C:\source and C:\source\skills with Test-Path
- Returns $STATUS_SKIPPED if both directories already exist
- Creates both directories with New-Item -ItemType Directory -Force
- Returns $STATUS_INSTALLED if directories created
- Implemented Deploy-SkillFile function in Section 4
- Embeds full skill content as here-string (143 lines from c:\source\pdf-skill\skill.md)
- Destination: C:\source\skills\improving-pdf.md
- Uses Set-Content -Force for idempotent overwrite
- Returns $STATUS_INSTALLED (always written)
- No external file dependency - skill content is self-contained in script
- Added both to task list: "Directory Structure" and "Skill File"
- Followed Ensure-* and Deploy-* naming conventions per Architecture

### File List

- setup.ps1 (modified - added Ensure-Directories and Deploy-SkillFile functions, updated task list)
