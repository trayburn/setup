---
stepsCompleted:
  - step-01-validate-prerequisites
  - step-02-design-epics
  - step-03-create-stories
  - step-04-final-validation
status: 'complete'
inputDocuments:
  - prd.md
  - architecture.md
  - desired-git-setup.md
---

# setup - Epic Breakdown

## Overview

This document provides the complete epic and story breakdown for setup, decomposing the requirements from the PRD and Architecture into implementable stories.

## Requirements Inventory

### Functional Requirements

- FR1: Script verifies administrator elevation before any actions
- FR2: Script terminates with clear error message if not elevated
- FR3: Script continues executing remaining tasks when individual task fails
- FR4: Script collects all failures for end-of-run reporting
- FR5: Script detects whether Chocolatey is installed
- FR6: Script installs Chocolatey if not present
- FR7: Script refreshes shell environment/PATH after Chocolatey installation
- FR8: Script detects whether each Chocolatey package is already installed
- FR9: Script installs via Chocolatey: Windsurf, VS Code, Claude Code, Docker Desktop, Python, Obsidian, 1Password, Synology Drive, Chrome, PowerShell Core, nvm-windows
- FR10: Script skips already-installed Chocolatey packages silently
- FR11: Script installs latest LTS Node.js via nvm after nvm-windows is available
- FR12: Script detects existing Node.js via nvm and skips if present
- FR13: Script installs uv (package installer / venv manager)
- FR14: Script detects existing uv and skips if present
- FR15: Script opens the Superhuman download URL in the default browser
- FR16: Script applies all git global aliases from desired-git-setup.md
- FR17: Script applies all git global color settings from desired-git-setup.md
- FR18: Script applies git config idempotently (re-run overwrites with same values)
- FR19: Script deploys standard PowerShell profile to the correct profile path
- FR20: Script installs the Microsoft Graph PowerShell module
- FR21: Script detects existing Graph module and skips if present
- FR22: Script ensures C:\source directory exists
- FR23: Script ensures C:\source\skills directory exists
- FR24: Script copies improving-pdf skill file to C:\source\skills\improving-pdf.md
- FR25: Script skips directory creation and file copy if already in place
- FR26: Script displays progress messages to console as each task executes
- FR27: Script writes a timestamped log file alongside the script
- FR28: Script displays end-of-run summary with each tool's status
- FR29: Script indicates in summary if a reboot may be required

### NonFunctional Requirements

- NFR1: Complete all independent tasks even when individual tasks fail
- NFR2: Re-run on configured system produces no errors and no unintended side effects
- NFR3: Each task is self-contained — mid-execution termination leaves no broken state
- NFR4: Adding a new Chocolatey package requires adding a single line
- NFR5: Adding a new git alias requires adding a single config command
- NFR6: Script reads as a plain-English manifest of "what's on Tim's box"
- NFR7: Requires internet connectivity for all package downloads
- NFR8: Any unavailable dependency fails gracefully; other tasks continue

### Additional Requirements

- Architecture specifies raw .ps1 file — no starter template. First story = create setup.ps1 skeleton with elevation check, Write-Log, and task runner
- Function-per-task pattern with common runner (Install-/Configure-/Ensure- naming)
- Write-Log function with color-coded levels (Info/Success/Skip/Error)
- Start-Transcript as log file backup
- refreshenv calls needed between Chocolatey installs and dependent tools
- Summary report with aligned columns: Tool Name | Status | Detail

### FR Coverage Map

- FR1: Epic 1 - Elevation check
- FR2: Epic 1 - Exit if not elevated
- FR3: Epic 1 - Continue on task failure
- FR4: Epic 1 - Collect failures for summary
- FR5: Epic 1 - Detect Chocolatey installed
- FR6: Epic 1 - Install Chocolatey
- FR7: Epic 1 - Refresh PATH after Chocolatey
- FR8: Epic 2 - Detect choco packages installed
- FR9: Epic 2 - Install 11 choco packages
- FR10: Epic 2 - Skip installed packages silently
- FR11: Epic 2 - Install Node.js LTS via nvm
- FR12: Epic 2 - Detect existing Node via nvm
- FR13: Epic 2 - Install uv
- FR14: Epic 2 - Detect existing uv
- FR15: Epic 2 - Open Superhuman URL
- FR16: Epic 3 - Apply git aliases
- FR17: Epic 3 - Apply git color settings
- FR18: Epic 3 - Git config idempotent
- FR19: Epic 3 - Deploy PS profile
- FR20: Epic 3 - Install Graph module
- FR21: Epic 3 - Detect existing Graph module
- FR22: Epic 4 - Ensure C:\source exists
- FR23: Epic 4 - Ensure C:\source\skills exists
- FR24: Epic 4 - Copy skill file
- FR25: Epic 4 - Skip if already in place
- FR26: Epic 1 - Console progress messages
- FR27: Epic 1 - Timestamped log file
- FR28: Epic 1 - End-of-run summary
- FR29: Epic 1 - Reboot advisory in summary

## Epic List

### Epic 1: Script Foundation & Logging Infrastructure
Tim can run setup.ps1 elevated and see structured progress output with a log file and end-of-run summary. Chocolatey is bootstrapped and ready for package installs.
**FRs covered:** FR1, FR2, FR3, FR4, FR5, FR6, FR7, FR26, FR27, FR28, FR29

### Epic 2: Development Tool Installation
Tim's full development toolchain is installed — editors, Docker, browser, password manager, note-taking, cloud sync, Node.js, Python tooling, and Superhuman link opened.
**FRs covered:** FR8, FR9, FR10, FR11, FR12, FR13, FR14, FR15

### Epic 3: Environment Configuration
Tim's git aliases and colors are set, PowerShell profile is deployed with shortcuts, and Microsoft Graph module is available.
**FRs covered:** FR16, FR17, FR18, FR19, FR20, FR21

### Epic 4: Workspace & File Deployment
Tim's C:\source directory structure exists and the improving-pdf skill file is deployed and ready to use.
**FRs covered:** FR22, FR23, FR24, FR25

## Epic 1: Script Foundation & Logging Infrastructure

Tim can run setup.ps1 elevated and see structured progress output with a log file and end-of-run summary. Chocolatey is bootstrapped and ready for package installs.

### Story 1.1: Script Skeleton with Elevation Check

As a developer,
I want to run setup.ps1 and have it verify I'm elevated before doing anything,
So that the script never runs in a state that would cause silent failures.

**Acceptance Criteria:**

**Given** the script is run from a non-elevated PowerShell prompt
**When** setup.ps1 executes
**Then** it displays "This script requires elevation. Run as Administrator."
**And** exits immediately with a non-zero exit code

**Given** the script is run from an elevated PowerShell prompt
**When** setup.ps1 executes
**Then** it proceeds past the elevation check without error

### Story 1.2: Write-Log Function and Transcript

As a developer,
I want structured, color-coded console output and a log file,
So that I can see progress in real time and review what happened later.

**Acceptance Criteria:**

**Given** the script has started (elevation passed)
**When** Write-Log is called with -Level Info
**Then** the message appears in Cyan on the console
**And** the message is written to the log file with a timestamp

**Given** the script has started
**When** Write-Log is called with -Level Success, Skip, or Error
**Then** the message appears in Green, Yellow, or Red respectively
**And** the message is written to the log file with a timestamp

**Given** the script starts
**When** Start-Transcript is called
**Then** a log file named `setup-log-yyyy-MM-dd-HHmmss.txt` is created alongside the script

### Story 1.3: Task Runner and Status Tracking

As a developer,
I want a task runner that executes functions with try/catch and tracks results,
So that failures don't halt the script and I get a complete summary at the end.

**Acceptance Criteria:**

**Given** a task list array containing function references
**When** the task runner iterates through the list
**Then** each function is called inside a try/catch block
**And** successful tasks are recorded with status "Installed" or "Skipped"
**And** failed tasks are recorded with status "Failed" and the error message

**Given** a task function throws an exception
**When** the runner catches the error
**Then** it logs the failure via Write-Log -Level Error
**And** continues to the next task in the list

### Story 1.4: Chocolatey Bootstrap

As a developer,
I want Chocolatey installed automatically if it's missing,
So that all subsequent package installs can use it.

**Acceptance Criteria:**

**Given** Chocolatey is not installed on the system
**When** the Install-Chocolatey task function runs
**Then** Chocolatey is installed using the official install script
**And** the shell environment/PATH is refreshed so `choco` is available
**And** Write-Log reports success

**Given** Chocolatey is already installed
**When** the Install-Chocolatey task function runs
**Then** it detects Chocolatey is present and logs a skip message

### Story 1.5: End-of-Run Summary Report

As a developer,
I want a clear summary at the end showing what happened with every task,
So that I know exactly what installed, what was skipped, and what failed.

**Acceptance Criteria:**

**Given** all tasks have completed (pass or fail)
**When** the summary report renders
**Then** it displays an aligned table with columns: Tool Name | Status | Detail
**And** Status is one of: Installed, Skipped, Failed

**Given** Docker Desktop was installed during this run
**When** the summary report renders
**Then** it includes "NOTE: Docker Desktop may require a reboot."

**Given** one or more tasks failed
**When** the summary report renders
**Then** the failed tasks show the error reason in the Detail column

## Epic 2: Development Tool Installation

Tim's full development toolchain is installed — editors, Docker, browser, password manager, note-taking, cloud sync, Node.js, Python tooling, and Superhuman link opened.

### Story 2.1: Chocolatey Package Installs

As a developer,
I want all my core tools installed via Chocolatey,
So that I have my full development environment without clicking through installers.

**Acceptance Criteria:**

**Given** Chocolatey is available (from Epic 1)
**When** the Chocolatey package task functions run
**Then** the following packages are installed: windsurf, vscode, claude-code, docker-desktop, python, obsidian, 1password, synology-drive, googlechrome, powershell-core, nvm-windows
**And** each uses `choco install <package> -y`
**And** already-installed packages are skipped silently by Chocolatey
**And** PATH is refreshed after all Chocolatey installs complete

### Story 2.2: Node.js via nvm

As a developer,
I want the latest LTS Node.js installed via nvm,
So that I can manage Node versions and have npm/npx available.

**Acceptance Criteria:**

**Given** nvm-windows was installed by Chocolatey in Story 2.1
**When** Install-NodeViaNvm runs
**Then** it calls `nvm install lts` and `nvm use lts`
**And** Write-Log reports success

**Given** Node.js is already installed via nvm
**When** Install-NodeViaNvm runs
**Then** it detects the existing install and logs a skip message

### Story 2.3: Python Tooling (uv)

As a developer,
I want uv installed for Python package management and virtual environments,
So that I can manage Python projects efficiently.

**Acceptance Criteria:**

**Given** Python is available (from Chocolatey install)
**When** Install-Uv runs
**Then** uv is installed (via pip or standalone installer)
**And** Write-Log reports success

**Given** uv is already installed
**When** Install-Uv runs
**Then** it detects uv via `Get-Command uv` and logs a skip message

### Story 2.4: Superhuman Manual Install

As a developer,
I want the Superhuman download page opened in my browser,
So that I can manually install the one tool that has no Chocolatey package.

**Acceptance Criteria:**

**Given** the script is running
**When** Open-SuperhumanUrl runs
**Then** the default browser opens to the Superhuman download URL
**And** Write-Log reports "Superhuman download page opened — install manually"

## Epic 3: Environment Configuration

Tim's git aliases and colors are set, PowerShell profile is deployed with shortcuts, and Microsoft Graph module is available.

### Story 3.1: Git Configuration

As a developer,
I want all my git aliases and color settings applied globally,
So that `git s`, `git co`, `git lg`, and all my shortcuts work immediately.

**Acceptance Criteria:**

**Given** git is available on the system
**When** Configure-GitAliases and Configure-GitColors run
**Then** all aliases from desired-git-setup.md are applied via `git config --global`
**And** all color settings from desired-git-setup.md are applied via `git config --global`
**And** re-running overwrites with the same values (idempotent, no errors)

### Story 3.2: PowerShell Profile Deployment

As a developer,
I want my PowerShell profile deployed with Chocolatey module loading and directory shortcuts,
So that my terminal is ready with my custom functions on every new session.

**Acceptance Criteria:**

**Given** the script contains the standard profile content
**When** Deploy-PsProfile runs
**Then** the profile is written to `$PROFILE` path (creating parent directories if needed)
**And** Write-Log reports success

**Given** a profile already exists at the target path
**When** Deploy-PsProfile runs
**Then** it overwrites with the standard content (idempotent)

### Story 3.3: Microsoft Graph PowerShell Module

As a developer,
I want the Microsoft Graph PowerShell module installed,
So that I can script against Microsoft 365 APIs.

**Acceptance Criteria:**

**Given** PowerShell is available
**When** Install-GraphModule runs
**Then** it installs Microsoft.Graph via `Install-Module Microsoft.Graph -Scope CurrentUser -Force`
**And** Write-Log reports success

**Given** Microsoft.Graph module is already installed
**When** Install-GraphModule runs
**Then** it detects via `Get-Module -ListAvailable Microsoft.Graph` and logs a skip message

## Epic 4: Workspace & File Deployment

Tim's C:\source directory structure exists and the improving-pdf skill file is deployed and ready to use.

### Story 4.1: Directory Structure and Skill File

As a developer,
I want C:\source and C:\source\skills to exist with my improving-pdf skill deployed,
So that my workspace is ready and my skill files are in place.

**Acceptance Criteria:**

**Given** C:\source does not exist
**When** Ensure-Directories runs
**Then** C:\source and C:\source\skills are created
**And** Write-Log reports success

**Given** C:\source and C:\source\skills already exist
**When** Ensure-Directories runs
**Then** it logs a skip message (no error)

**Given** the skill file source exists in the repo
**When** Deploy-SkillFile runs
**Then** it copies skill.md to C:\source\skills\improving-pdf.md
**And** Write-Log reports success

**Given** C:\source\skills\improving-pdf.md already exists
**When** Deploy-SkillFile runs
**Then** it overwrites with the latest version (idempotent)
