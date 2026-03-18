---
stepsCompleted:
  - step-01-init
  - step-02-discovery
  - step-03-success
  - step-04-journeys
  - step-05-domain
  - step-06-innovation
  - step-07-project-type
  - step-08-scoping
  - step-09-functional
  - step-10-nonfunctional
  - step-11-polish
  - step-12-complete
inputDocuments:
  - desired-git-setup.md
documentCounts:
  briefs: 0
  research: 0
  projectContext: 0
  projectDocs: 1
classification:
  projectType: cli_tool
  domain: general
  complexity: low
  projectContext: greenfield
workflowType: 'prd'
---

# Product Requirements Document - setup

**Author:** Tim
**Date:** 2026-02-07

## Executive Summary

**Product:** A single PowerShell script that configures a fresh Windows 11 machine into Tim's fully productive development environment.

**Problem:** Setting up a new Windows box takes hours of manual work — clicking through installers, configuring git, setting up profiles, remembering which tools to install. Tools get forgotten and discovered missing days later.

**Solution:** One script, one elevated PowerShell command, one coffee break. The script uses Chocolatey as its primary package manager, installs all development tools, applies git configuration, deploys a PowerShell profile, and sets up the file system. Every operation is idempotent — safe to re-run at any time with no errors or side effects.

**Target User:** Tim (sole user). This is a personal productivity tool — opinionated, not configurable.

**Differentiator:** Not a general-purpose provisioning framework. This is a ruthlessly efficient, single-purpose script that embodies one developer's exact toolchain.

## Success Criteria

### User Success
- Run a single command on a fresh Windows 11 box and walk away
- Return to a fully productive environment — all tools installed, git aliases configured, PowerShell profile loaded, everything on PATH
- Zero manual clicks, zero installer wizards, zero forgotten tools
- Re-running on a configured box produces no errors and changes nothing

### Business Success
- **Time saved:** Hours of manual setup → one command + coffee break
- **Consistency:** Every box ends up identical
- **Maintainability:** Add a tool by editing one script, not a mental checklist

### Technical Success
- Completes without errors on a clean Windows 11 install
- Idempotent — safe to re-run at any time
- Chocolatey handles all package installs where possible
- Graceful fallback for tools without Chocolatey packages
- Hard stop if not running as admin

### Measurable Outcomes
- Fresh box → fully productive in under 30 minutes (mostly unattended)
- Re-run on configured box completes in seconds with no side effects
- 100% of listed tools installed and functional after single execution

## Project Scoping & Phased Development

### MVP Strategy

**Approach:** The MVP is the product. Small, focused, ships complete in Phase 1.
**Resources:** Solo developer (Tim), building for personal use.

### Phase 1 — MVP (Core Product)

**Chocolatey installs:** Windsurf, VS Code, Claude Code, Docker Desktop, Python, Obsidian, 1Password, Synology Drive, Chrome, PowerShell Core (latest), nvm-windows
**Via nvm:** Latest LTS Node.js
**Python tooling:** uv (package installer + venv manager)
**Manual install:** Superhuman (open download URL in browser — no Choco package)
**Git configuration:** All aliases and colorization from desired-git-setup.md
**PowerShell profile:** Standard profile (Chocolatey module, directory shortcuts)
**PowerShell module:** Microsoft.Graph
**File system:** Ensure C:\source and C:\source\skills exist; deploy improving-pdf.md skill file
**Execution:** Elevation check → Chocolatey bootstrap → installs → config → summary
**Output:** Console progress, timestamped log file, end-of-run summary (installed / skipped / failed)

### Phase 2 — Growth
- Windows settings: Dark mode, taskbar preferences, explorer options, default apps
- Additional tools and skill file deployments as toolset evolves

### Phase 3 — Expansion
- Version-pinning for reproducible setups
- Backup/export current box config to feed back into the script

### Risks
- **Chocolatey packages:** Names change or get deprecated → mitigated by resilient execution (log failure, keep going)
- **Superhuman:** No Choco package, install method may change → mitigated by opening download URL
- **Resources:** None — solo developer, personal use

## User Journeys

### Journey 1: Fresh Box Setup (Happy Path)
Tim gets a new Windows 11 machine. He clones the setup repo, opens an elevated PowerShell, runs the script. Chocolatey bootstraps, tools install one by one. He walks away. Twenty minutes later — `git s` works, `python --version` responds, VS Code launches, Docker runs, PowerShell profile loads his shortcuts. Obsidian, Chrome, 1Password all present. The box is his.

### Journey 2: Re-run / Evolve the Toolkit
Six months later Tim adds a new tool to the script and re-runs it elevated. Every existing tool is detected and silently skipped. Only the new tool installs. Seconds for checks, plus install time for the new item. No errors, no noise.

### Journey 3: Partial Failure
Tim runs the script on bad Wi-Fi. Docker Desktop times out. The script logs the failure, continues with everything else. End-of-run summary: "FAILED: Docker Desktop (network timeout)." He re-runs later on good internet — Docker installs, everything else skips.

### Journey 4: Not Elevated
Tim runs the script from a normal prompt. Immediately: "This script requires elevation. Run as Administrator." Script exits cleanly. No partial state.

## CLI Tool Specific Requirements

### Command Structure
- **Entry point:** Single `.ps1` file, run from elevated PowerShell
- **Execution mode:** Run-and-done, no interactive prompts, no parameters, no config files
- **Elevation check:** First instruction, hard stop if not admin

### Output
- **Console:** Progress messages per task (installing / skipping / failed)
- **Log file:** Timestamped, written alongside the script
- **Summary:** End-of-run status table (installed / already present / failed + reason); reboot advisory if needed

### Execution Model
- **Idempotent:** Every task checks before acting, skips silently if done
- **Resilient:** Failures collected, execution continues, all failures reported at end
- **Self-bootstrapping:** No dependencies at start — Chocolatey installed first, then used for everything

### Implementation Considerations
- **Execution policy:** May need `-ExecutionPolicy Bypass` in launch command
- **PATH refresh:** Refresh environment mid-script after Chocolatey installs (`refreshenv` or equivalent)
- **Reboot handling:** Note reboot requirement in summary (e.g., Docker), never force it

## Functional Requirements

### Execution Control
- **FR1:** Script verifies administrator elevation before any actions
- **FR2:** Script terminates with clear error message if not elevated
- **FR3:** Script continues executing remaining tasks when an individual task fails
- **FR4:** Script collects all failures for end-of-run reporting

### Package Manager Bootstrap
- **FR5:** Script detects whether Chocolatey is installed
- **FR6:** Script installs Chocolatey if not present
- **FR7:** Script refreshes shell environment/PATH after Chocolatey installation

### Tool Installation via Chocolatey
- **FR8:** Script detects whether each Chocolatey package is already installed
- **FR9:** Script installs via Chocolatey: Windsurf, VS Code, Claude Code, Docker Desktop, Python, Obsidian, 1Password, Synology Drive, Chrome, PowerShell Core, nvm-windows
- **FR10:** Script skips already-installed Chocolatey packages silently

### Node.js Management
- **FR11:** Script installs latest LTS Node.js via nvm after nvm-windows is available
- **FR12:** Script detects existing Node.js via nvm and skips if present

### Python Tooling
- **FR13:** Script installs uv (package installer / venv manager)
- **FR14:** Script detects existing uv and skips if present

### Non-Chocolatey Software
- **FR15:** Script opens the Superhuman download URL in the default browser

### Git Configuration
- **FR16:** Script applies all git global aliases from desired-git-setup.md
- **FR17:** Script applies all git global color settings from desired-git-setup.md
- **FR18:** Script applies git config idempotently (re-run overwrites with same values)

### PowerShell Configuration
- **FR19:** Script deploys standard PowerShell profile to the correct profile path
- **FR20:** Script installs the Microsoft Graph PowerShell module
- **FR21:** Script detects existing Graph module and skips if present

### File System Setup
- **FR22:** Script ensures C:\source directory exists
- **FR23:** Script ensures C:\source\skills directory exists
- **FR24:** Script copies improving-pdf skill file to C:\source\skills\improving-pdf.md
- **FR25:** Script skips directory creation and file copy if already in place

### Logging & Reporting
- **FR26:** Script displays progress messages to console as each task executes
- **FR27:** Script writes a timestamped log file alongside the script
- **FR28:** Script displays end-of-run summary with each tool's status (installed / already present / failed + reason)
- **FR29:** Script indicates in summary if a reboot may be required

## Non-Functional Requirements

### Reliability
- Complete all independent tasks even when individual tasks fail
- Re-run on configured system produces no errors and no unintended side effects
- Each task is self-contained — mid-execution termination leaves no broken state

### Maintainability
- Adding a new Chocolatey package requires adding a single line
- Adding a new git alias requires adding a single config command
- Script reads as a plain-English manifest of "what's on Tim's box"

### External Dependencies
- Requires internet connectivity for all package downloads
- Depends on Chocolatey repository, nvm-windows releases, and Superhuman download URL availability
- Any unavailable dependency fails gracefully; other tasks continue
