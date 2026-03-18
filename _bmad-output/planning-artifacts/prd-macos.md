---
stepsCompleted:
  - step-01-init
  - step-02-discovery
  - step-02b-vision
  - step-02c-executive-summary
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
  - prd-windows.md
  - setup.sh
  - setup.ps1
documentCounts:
  briefs: 0
  research: 0
  projectContext: 0
  projectDocs: 3
classification:
  projectType: cli_tool
  domain: general
  complexity: low
  projectContext: brownfield
workflowType: 'prd'
---

# Product Requirements Document - setup (macOS)

**Author:** Tim
**Date:** 2026-03-18

## Executive Summary

**Product:** A single bash script that configures a fresh macOS machine into Tim's fully productive development environment, built from macOS-native patterns and idioms rather than ported from Windows.

**Problem:** The existing `setup.sh` was mechanically translated from `setup.ps1` — it works, but it carries Windows assumptions into macOS. Homebrew's own idempotency is double-wrapped in manual checks. Shell profile management mimics PowerShell conventions instead of following zsh norms. The script needs to be rebuilt from requirements, not from a line-by-line port.

**Solution:** One script, built for macOS from the ground up. Homebrew as the package manager (leveraging its native idempotency), zsh-native profile management, macOS directory conventions. Same philosophy as the Windows version — one command, walk away, come back productive — but achieved through platform-native patterns.

**Target User:** Tim (sole user). Personal productivity tool — opinionated, not configurable.

**Differentiator:** The *requirements* are shared with Windows (Tim's tools, Tim's git config, Tim's environment), but the *implementation* is native to macOS. Homebrew's built-in idempotency replaces manual checks. zsh conventions replace PowerShell profile deployment. The result reads as a natural macOS setup — not a bash accent on a PowerShell script.

## Project Classification

- **Project Type:** CLI tool — single `.sh` file, run-and-done, no interactive prompts
- **Domain:** General — personal developer productivity
- **Complexity:** Low — single user, well-understood toolchain
- **Project Context:** Brownfield — working implementation exists but needs to be rebuilt from requirements

## Success Criteria

### User Success
- Run a single command (`bash setup.sh`) on a fresh macOS machine from a regular terminal — no elevation, no sudo prompt
- Return to a fully productive environment — all tools installed, git aliases configured, zsh profile loaded, everything on PATH
- Zero manual clicks, zero installer wizards, zero forgotten tools
- Re-running on a configured box produces no errors and changes nothing

### Business Success
- **Time saved:** Hours of manual setup → one command + coffee break
- **Consistency:** Every Mac ends up identical
- **Maintainability:** Add a tool by editing one script, not a mental checklist
- **Platform parity:** Mac and Windows machines arrive at the same productive state through platform-native paths

### Technical Success
- Completes without errors on a clean macOS install
- Idempotent — Homebrew handles package idempotency natively; non-Homebrew tasks overwrite with same values
- Graceful failure handling — individual task failures don't stop the rest

### Measurable Outcomes
- Fresh Mac → fully productive in under 30 minutes (mostly unattended)
- Re-run on configured Mac completes in seconds with no side effects
- 100% of listed tools installed and functional after single execution

## Project Scoping & Phased Development

### MVP Strategy

**Approach:** The MVP is the product. Small, focused, ships complete in Phase 1.
**Resources:** Solo developer (Tim), building for personal use.

### Phase 1 — MVP (Core Product)

**Homebrew installs (cask):** Windsurf, VS Code, Docker Desktop, Obsidian, 1Password, Synology Drive, Chrome, Superhuman
**Homebrew installs (formula):** Python
**Via nvm:** Latest LTS Node.js
**Via npm:** Claude Code
**Python tooling:** uv (package installer + venv manager)
**Git configuration:** All aliases and colorization from desired-git-setup.md
**Shell profile:** zsh-native profile additions (Homebrew PATH, nvm, directory shortcuts)
**File system:** Ensure ~/source and ~/source/skills exist; deploy improving-pdf.md skill file
**Execution:** Homebrew bootstrap → installs → config → summary
**Output:** Console progress with color, timestamped log file, end-of-run summary (installed / skipped / failed)

### Phase 2 — Growth
- macOS system preferences: dark mode automation
- Additional tools and skill file deployments as toolset evolves

### Phase 3 — Expansion
- Version-pinning for reproducible setups via Brewfile
- Backup/export current Mac config to feed back into the script

### Risks
- **Homebrew packages:** Names change or get deprecated → mitigated by resilient execution (log failure, keep going)
- **Resources:** None — solo developer, personal use

## User Journeys

### Journey 1: Fresh Mac Setup (Happy Path)
Tim gets a new MacBook. He clones the setup repo, opens Terminal, runs `bash setup.sh`. Homebrew bootstraps itself (no sudo needed on Apple Silicon — it installs to `/opt/homebrew`). Brew casks and formulas install one by one — VS Code, Docker, Chrome, the works. nvm installs, pulls down Node LTS. Git aliases land. His `.zshrc` gets the right additions. He walks away. Twenty minutes later — `git s` works, `python --version` responds, VS Code launches, Docker runs, `src` jumps him to `~/source`. The Mac is his.

### Journey 2: Re-run / Evolve the Toolkit
Six months later Tim adds a new cask to the script and re-runs it. `brew install` sees every existing package and does nothing — no wrapper logic needed, Homebrew handles it. Git config overwrites with the same values. The shell profile section detects its marker comment and skips. Only the new tool installs. Fast, quiet, zero noise.

### Journey 3: Partial Failure
Tim runs the script on airport Wi-Fi. Docker Desktop times out mid-download. The script logs the failure, continues with everything else. End-of-run summary: "FAILED: Docker Desktop (network timeout)." He re-runs later at home — Docker installs, everything else skips.

### Journey 4: Already Configured
Tim re-runs the script just to make sure nothing drifted. Every Homebrew package: already installed. Every git alias: overwritten with same value. Shell profile: marker found, skipped. Directories: exist, skipped. Summary: all green, all skipped. Seconds.

### Journey Requirements Summary
- **Journey 1** reveals: Homebrew bootstrap, full install chain, PATH management, shell profile deployment, directory creation
- **Journey 2** reveals: native Homebrew idempotency (no manual checks), marker-based shell profile idempotency, git config overwrite pattern
- **Journey 3** reveals: per-task error isolation, failure collection, summary reporting, safe re-run after failure
- **Journey 4** reveals: full idempotency validation — every task must be safe to re-execute with zero side effects

## CLI Tool Specific Requirements

### Command Structure
- **Entry point:** Single `.sh` file, run from Terminal via `bash setup.sh`
- **Execution mode:** Run-and-done, no interactive prompts, no parameters, no config files
- **No elevation required:** Homebrew runs as the current user on macOS — no sudo needed for package management

### Output
- **Console:** Color-coded progress messages per task (installing / skipping / failed)
- **Log file:** Timestamped, written alongside the script
- **Summary:** End-of-run status table (installed / already present / failed + reason); reboot/re-login advisory if needed

### Execution Model
- **Idempotent:** Homebrew commands are natively idempotent; non-Homebrew tasks check before acting or overwrite with same values
- **Resilient:** Failures collected, execution continues, all failures reported at end
- **Self-bootstrapping:** No dependencies at start — Homebrew installed first, then used for everything

### Implementation Considerations
- **Apple Silicon PATH:** Homebrew installs to `/opt/homebrew` on Apple Silicon — script must handle PATH setup for current session
- **Shell environment:** After installing tools via Homebrew/nvm, environment may need sourcing mid-script to make new commands available
- **zsh default:** macOS defaults to zsh — all profile work targets `~/.zshrc`
- **No reboot forcing:** Note reboot/re-login requirement in summary (e.g., Docker), never force it

## Functional Requirements

### Package Manager Bootstrap
- **FR1:** Script detects whether Homebrew is installed
- **FR2:** Script installs Homebrew if not present
- **FR3:** Script configures Homebrew PATH for the current session (Apple Silicon `/opt/homebrew`)

### Tool Installation via Homebrew
- **FR4:** Script installs via Homebrew cask: Windsurf, VS Code, Docker Desktop, Obsidian, 1Password, Synology Drive, Chrome, Superhuman
- **FR5:** Script installs via Homebrew formula: Python
- **FR6:** Script relies on Homebrew's native idempotency — no manual "already installed?" checks wrapping brew commands

### Node.js Management
- **FR7:** Script installs nvm via its official install script
- **FR8:** Script installs latest LTS Node.js via nvm after nvm is available
- **FR9:** Script sets nvm default alias to LTS
- **FR10:** Script detects existing nvm/Node.js and skips if present

### Claude Code
- **FR11:** Script installs Claude Code via npm after Node.js is available
- **FR12:** Script detects existing Claude Code and skips if present

### Python Tooling
- **FR13:** Script installs uv via its official installer
- **FR14:** Script detects existing uv and skips if present

### Git Configuration
- **FR15:** Script applies all git global aliases from desired-git-setup.md
- **FR16:** Script applies all git global color settings from desired-git-setup.md
- **FR17:** Script applies git config idempotently (re-run overwrites with same values)

### Shell Profile Configuration
- **FR18:** Script adds zsh profile additions to `~/.zshrc` (Homebrew PATH, nvm loading, directory shortcuts)
- **FR19:** Script uses a marker comment to detect whether profile additions already exist
- **FR20:** Script skips profile additions if marker is already present

### File System Setup
- **FR21:** Script ensures ~/source directory exists
- **FR22:** Script ensures ~/source/skills directory exists
- **FR23:** Script deploys improving-pdf.md skill file to ~/source/skills/
- **FR24:** Script skips directory creation and file deployment if already in place

### Logging & Reporting
- **FR25:** Script displays color-coded progress messages to console as each task executes
- **FR26:** Script writes a timestamped log file alongside the script
- **FR27:** Script displays end-of-run summary with each task's status (installed / skipped / failed + reason)
- **FR28:** Script indicates in summary if a reboot or re-login may be required

### Error Handling
- **FR29:** Script continues executing remaining tasks when an individual task fails
- **FR30:** Script collects all failures for end-of-run reporting

## Non-Functional Requirements

### Reliability
- Complete all independent tasks even when individual tasks fail
- Re-run on configured system produces no errors and no unintended side effects
- Each task is self-contained — mid-execution termination leaves no broken state

### Maintainability
- Adding a new Homebrew package requires adding a single line
- Adding a new git alias requires adding a single config command
- Script reads as a plain-English manifest of "what's on Tim's Mac"

### External Dependencies
- Requires internet connectivity for all package downloads
- Depends on Homebrew repository, nvm releases, uv installer, and npm registry availability
- Any unavailable dependency fails gracefully; other tasks continue
