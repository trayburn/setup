# Story 3.1: Git Configuration

Status: done

## Story

As a developer,
I want all my git aliases and color settings applied globally,
So that `git s`, `git co`, `git lg`, and all my shortcuts work immediately.

## Acceptance Criteria

1. **Given** git is available on the system
   **When** Configure-GitAliases and Configure-GitColors run
   **Then** all aliases from desired-git-setup.md are applied via `git config --global`
   **And** all color settings from desired-git-setup.md are applied via `git config --global`
   **And** re-running overwrites with the same values (idempotent, no errors)

## Tasks / Subtasks

- [x] Implement Configure-GitAliases function (AC: #1)
  - [x] Execute all alias commands from desired-git-setup.md
  - [x] Use git config --global for each alias
  - [x] Write-Log -Level Success when complete
  - [x] Return $STATUS_INSTALLED (config is always applied)

- [x] Implement Configure-GitColors function (AC: #1)
  - [x] Execute all color commands from desired-git-setup.md
  - [x] Use git config --global for each color setting
  - [x] Write-Log -Level Success when complete
  - [x] Return $STATUS_INSTALLED (config is always applied)

- [x] Add both functions to task list (AC: #1)
  - [x] Add Configure-GitAliases to $TaskList
  - [x] Add Configure-GitColors to $TaskList
  - [x] Place after all Epic 2 tasks

## Dev Notes

### Architecture Compliance

**File Location:** Add to existing `c:\source\setup\setup.ps1` (Section 4)

**Function Naming:** Uses `Configure-*` prefix per Architecture (not Install-*)

**Git Configuration from desired-git-setup.md:**

**Aliases (17 total):**
```powershell
git config --global alias.a 'add -A'
git config --global alias.b 'branch'
git config --global alias.c 'checkout'
git config --global alias.cb 'checkout -b'
git config --global alias.f 'fetch'
git config --global alias.l 'log --pretty=oneline --abbrev-commit'
git config --global alias.r 'rebase --interactive HEAD~10'
git config --global alias.s '-p status'
git config --global alias.pr 'pull --rebase'
git config --global alias.pom 'push origin main'
git config --global alias.pos 'push origin source'
git config --global alias.rc 'rebase --continue'
git config --global alias.ra 'rebase --abort'
git config --global alias.ss '-p status -s'
git config --global alias.lg "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative"
git config --global alias.lga "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative --all"
git config --global alias.ll "log --pretty=oneline --abbrev-commit --max-count=15"
git config --global alias.lc "log --stat --summary"
git config --global alias.branches 'branch -rav'
git config --global alias.remotes 'remote -v show'
git config --global alias.stats 'diff --stat'
```

**Color Settings (13 total):**
```powershell
git config --global color.branch "auto"
git config --global color.diff "auto"
git config --global color.status "auto"
git config --global color.branch.current "yellow reverse"
git config --global color.branch.local "yellow"
git config --global color.branch.remote "green"
git config --global color.diff.meta "yellow bold"
git config --global color.diff.frag "magenta bold"
git config --global color.diff.old "red bold"
git config --global color.diff.new "green bold"
git config --global color.status.added "yellow"
git config --global color.status.changed "green"
git config --global color.status.untracked "cyan"
```

**Implementation Pattern:**

```powershell
function Configure-GitAliases {
    Write-Log -Message "Configuring git aliases..." -Level Info
    
    try {
        # All alias commands from desired-git-setup.md
        git config --global alias.a 'add -A'
        git config --global alias.b 'branch'
        # ... (all 17 aliases)
        
        Write-Log -Message "Git aliases configured successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to configure git aliases: $($_.Exception.Message)"
    }
}

function Configure-GitColors {
    Write-Log -Message "Configuring git colors..." -Level Info
    
    try {
        # All color commands from desired-git-setup.md
        git config --global color.branch "auto"
        # ... (all 13 color settings)
        
        Write-Log -Message "Git colors configured successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to configure git colors: $($_.Exception.Message)"
    }
}
```

**Critical Requirements:**
- Execute ALL git config commands from desired-git-setup.md
- Use `git config --global` for each setting
- Git config is idempotent by nature (overwrites with same values, no errors)
- Always return $STATUS_INSTALLED (no skip detection — config is always applied)
- Throw on failure (task runner catches)
- Follow Configure-* naming convention per Architecture
- Two separate functions for organization (aliases vs colors)

**Note on idempotency:**
Git config doesn't need a "skip if already set" check. Running `git config --global alias.s '-p status'` multiple times is safe — it just overwrites with the same value. This is idempotent by nature.

### Previous Story Learnings

**From Epic 1:**
- PascalCase variable naming
- Try/catch for robustness
- PowerShell 5.1 compatibility
- Status constants
- Section headers

**From Epic 2:**
- Availability checks before using commands
- Output capture and validation
- Dependency checks

**Patterns Established:**
- Success: Write-Log -Level Success, return $STATUS_INSTALLED
- Failure: throw exception
- Inline comments for clarity

### Project Structure Notes

**File to Modify:**
- `c:\source\setup\setup.ps1` (add Configure-GitAliases and Configure-GitColors functions to Section 4, add to task list in Section 5)

**Insertion Points:**
- Section 4: Add both functions after Install-Superhuman
- Section 5: Add both tasks to $TaskList after all Epic 2 tasks

### Testing Standards

**Manual Testing Required:**
1. Run script elevated:
   - Verify `git s` works (status alias)
   - Verify `git lg` works (log graph alias)
   - Verify `git status` shows colors
2. Run script again (idempotency test):
   - Verify no errors when re-applying same config

**No automated tests** for MVP (per Architecture NFRs — Pester is Phase 2)

### References

- [Source: architecture.md#Task Function Pattern] — One function per config action
- [Source: architecture.md#Naming Patterns] — Configure-* naming convention
- [Source: epics.md#Story 3.1] — Acceptance criteria and user story
- [Source: prd.md#FR16-FR18] — Apply git aliases and colors, idempotent
- [Source: desired-git-setup.md] — Complete list of aliases and color settings

## Dev Agent Record

### Agent Model Used

Cascade

### Debug Log References

_To be filled by dev agent_

### Completion Notes List

- Implemented Configure-GitAliases with all 17 aliases from desired-git-setup.md
- Implemented Configure-GitColors with all 13 color settings from desired-git-setup.md
- Both functions use git config --global per Architecture
- Returns $STATUS_INSTALLED (idempotent by nature)
- Added both to task list after Epic 2 tasks
- Followed Configure-* naming convention per Architecture

**Code Review Fixes Applied (2026-02-07):**
- Added git availability check to both functions using Get-Command
- Updated comments to include counts: 17 aliases, 13 color settings

### File List

- setup.ps1 (modified - added Configure-GitAliases and Configure-GitColors functions, updated task list)
