---
stepsCompleted:
  - step-01-init
  - step-02-context
  - step-03-starter
  - step-04-decisions
  - step-05-patterns
  - step-06-structure
  - step-07-validation
  - step-08-complete
status: 'complete'
completedAt: '2026-02-07'
inputDocuments:
  - prd.md
  - desired-git-setup.md
workflowType: 'architecture'
project_name: 'setup'
user_name: 'Tim'
date: '2026-02-07'
---

# Architecture Decision Document

_This document builds collaboratively through step-by-step discovery. Sections are appended as we work through each architectural decision together._

## Project Context Analysis

### Requirements Overview

**Functional Requirements:**
29 FRs across 9 capability areas. The script follows a linear pipeline: elevation check → Chocolatey bootstrap → package installs (Chocolatey, nvm, uv, Superhuman) → configuration (git, PowerShell profile, Graph module) → file system setup → summary report. Each stage may depend on outputs of previous stages.

**Non-Functional Requirements:**
- **Reliability:** Resilient execution — failures don't halt the pipeline; all failures collected and reported at end
- **Maintainability:** Adding a tool = adding a single line. Script reads as a manifest.
- **External Dependencies:** Internet connectivity required; graceful degradation when individual sources are unavailable

**Scale & Complexity:**
- Primary domain: PowerShell CLI automation
- Complexity level: Low
- Estimated architectural components: 1 script with ~10 logical sections

### Technical Constraints & Dependencies

- **Platform:** Windows 11, PowerShell (ships with OS)
- **Elevation:** Requires admin rights for Chocolatey and package installs
- **Execution policy:** May require `-ExecutionPolicy Bypass`
- **Dependency chain:** Chocolatey must install before choco packages; nvm must install before Node.js; Python must install before uv
- **Environment refresh:** PATH must be refreshed mid-script after Chocolatey and package installs for downstream tools to be discoverable

### Cross-Cutting Concerns

- **Idempotency pattern:** Every task needs a consistent "already done?" check before acting
- **Error handling pattern:** Try/catch per task, collect failures, never halt pipeline
- **Logging pattern:** Dual output — console progress + log file — applied uniformly to every task
- **Summary reporting:** Track status per task (installed / skipped / failed) for end-of-run display

## Starter Template Evaluation

### Primary Technology Domain

PowerShell CLI automation — single-script architecture on Windows 11.

### Starter Options Considered

No starter template or scaffolding tool applies. This is a single `.ps1` file with no framework dependencies, no build pipeline, and no package management for the script itself. The script is self-contained and self-bootstrapping.

### Selected Approach: Raw PowerShell Script

**Rationale:** The project is a single file with no compilation, no dependencies at authoring time, and no need for project scaffolding. Any framework or abstraction layer would add complexity without value.

**Initialization:** Create `setup.ps1` in the repository root.

### Architectural Decisions (Established by Project Context)

- **Language & Runtime:** PowerShell (ships with Windows 11)
- **Styling/UI:** Console output only — Write-Host for progress, formatted summary table at end
- **Build Tooling:** None — script runs directly
- **Testing:** None in MVP (Pester available for future if desired)
- **Code Organization:** Single file, logically sectioned with comments
- **Development Experience:** Edit in Windsurf/VS Code, run in elevated PowerShell

## Core Architectural Decisions

### Decision Priority Analysis

**Critical Decisions (Block Implementation):**
1. Script execution model (how tasks are structured and run)
2. Idempotency check strategy (how "already done" is detected)
3. Logging implementation (how dual output works)

**Deferred Decisions (Post-MVP):**
- Testing framework (Pester — Phase 2 if desired)
- Version pinning strategy (Phase 3)

**Not Applicable:**
- Data Architecture — no database, no persistent state
- Authentication & Security — local script, admin elevation only
- API & Communication — no APIs, no network services
- Frontend Architecture — console output only
- Infrastructure & Deployment — no cloud, no CI/CD

### Script Execution Model

**Decision:** Function-per-task with a common runner
**Rationale:** Each tool/config is a self-contained function. A runner iterates through a task list, wrapping each call in try/catch, logging, and status tracking. This enforces the idempotency/error/logging cross-cutting concerns uniformly and makes adding a new tool a one-liner addition to the task list.
**Affects:** All FRs — this is the script's core structure

### Idempotency Strategy

**Decision:** Lean on Chocolatey's built-in idempotency for choco packages; custom checks only for non-choco items
**Rationale:** `choco install X -y` already handles "already installed" gracefully. Writing redundant pre-checks for every choco package adds code with no benefit. Custom idempotency checks needed only for: nvm/Node.js (`nvm list`), uv (`Get-Command uv`), Microsoft.Graph module (`Get-Module -ListAvailable`), file system (`Test-Path`), and git config (overwrite is idempotent by nature).
**Affects:** FR5-FR14, FR16-FR25

### Logging Implementation

**Decision:** Custom `Write-Log` function + `Start-Transcript` as backup
**Rationale:** `Write-Log` provides structured, colored console output (green for success, yellow for skip, red for fail) while simultaneously appending to the log file. `Start-Transcript` captures anything that might slip through. The `Write-Log` function is the single point of control for all script output.
**Affects:** FR26-FR29

### Decision Impact Analysis

**Implementation Sequence:**
1. Create `setup.ps1` with elevation check
2. Implement `Write-Log` function and transcript setup
3. Implement task runner (invoke function + try/catch + status tracking)
4. Implement task functions (one per tool/config)
5. Implement summary report
6. Add task functions to the task list

**Cross-Component Dependencies:**
- Task runner depends on Write-Log
- All task functions depend on task runner pattern
- Summary report depends on status tracking array populated by task runner

## Implementation Patterns & Consistency Rules

### Conflict Points for This Project

The main risk is inconsistency in how individual task functions are written. If an AI agent adds a new tool later, it needs to follow the exact same patterns as existing tasks. 3 areas need rules:

1. Task function structure (naming, parameters, return behavior)
2. Logging and status reporting (message format, color coding)
3. Error handling (what to catch, how to report)

### Naming Patterns

**Function naming:** `Install-<ToolName>` for package installs, `Configure-<ToolName>` for configuration tasks, `Ensure-<Resource>` for file system setup
- Examples: `Install-DockerDesktop`, `Configure-GitAliases`, `Ensure-SourceDirectory`

**Variable naming:** PascalCase per PowerShell convention
- `$TaskResults`, `$LogFilePath`, `$ChocoPackages`

**Log file naming:** `setup-log-yyyy-MM-dd-HHmmss.txt`

### Task Function Pattern

Every task function follows this exact structure:

```powershell
function Install-ExampleTool {
    # Idempotency check (if not handled by choco)
    # Action (install/configure/copy)
    # Return nothing — runner handles status via try/catch
}
```

**Rules:**
- One function per tool or config action
- Function does ONE thing — no bundling multiple installs
- Function throws on failure (runner catches)
- Function calls `Write-Log` for progress messages
- Chocolatey installs use `choco install <package> -y` directly (choco handles idempotency)
- Non-choco tasks include their own idempotency check at the top

### Logging Pattern

**Write-Log function signature:** `Write-Log -Message <string> -Level <Info|Success|Skip|Error>`

**Color coding:**
- **Info** (Cyan): Starting a task — `"Installing Docker Desktop..."`
- **Success** (Green): Task completed — `"Docker Desktop installed successfully"`
- **Skip** (Yellow): Already present — `"Docker Desktop already installed, skipping"`
- **Error** (Red): Task failed — `"Failed to install Docker Desktop: <error>"`

**Message format:** Always start with the tool/config name for scanability.

### Error Handling Pattern

**Task runner wraps every function call:**
```powershell
try {
    & $TaskFunction
    # Record success
} catch {
    # Record failure with error message
    # Continue to next task
}
```

**Rules:**
- Never use `$ErrorActionPreference = 'Stop'` globally — only within task functions if needed
- Task functions may throw; the runner always catches
- Failed tasks are added to `$FailedTasks` array with error detail
- Script NEVER exits early (except elevation check)

### Summary Report Pattern

**Status values:** `Installed`, `Skipped`, `Failed`
**Display format:** Aligned columns — Tool Name | Status | Detail
**Reboot advisory:** If Docker was installed, append "NOTE: Docker Desktop may require a reboot."

### Enforcement Guidelines

**All AI agents adding tasks MUST:**
- Follow the `Install-`/`Configure-`/`Ensure-` naming convention
- Use `Write-Log` for all output (never raw `Write-Host`)
- Add the new function to the task list array (single line addition)
- Include idempotency check for non-Chocolatey tasks
- Let exceptions propagate to the runner (no internal try/catch that swallows errors)

**Anti-Patterns:**
- Writing to console without `Write-Log`
- Catching and silencing errors inside a task function
- Combining multiple tools in one function
- Adding interactive prompts (`Read-Host`)
- Using `exit` or `return` to stop the script on failure

## Project Structure & Boundaries

### Complete Project Directory Structure

```
C:\source\setup\
├── setup.ps1                          # The script (entire product)
├── desired-git-setup.md               # Git config reference (input doc)
├── README.md                          # How to run the script
├── _bmad-output/
│   └── planning-artifacts/
│       ├── prd.md                     # Product requirements
│       └── architecture.md            # This document
└── (log files generated at runtime)
    └── setup-log-yyyy-MM-dd-HHmmss.txt
```

### Script Internal Structure (setup.ps1)

The single file is organized into logical sections, top to bottom:

```
1. Elevation Check          → FR1-FR2
2. Write-Log Function       → FR26-FR27 (logging infrastructure)
3. Start-Transcript         → FR27 (log file backup)
4. Task Functions
   ├── Install-Chocolatey   → FR5-FR7
   ├── Install-ChocoPackage → FR8-FR10 (called per package)
   ├── Install-NodeViaNvm   → FR11-FR12
   ├── Install-Uv           → FR13-FR14
   ├── Open-SuperhumanUrl   → FR15
   ├── Configure-GitAliases → FR16-FR18
   ├── Configure-GitColors  → FR16-FR18
   ├── Deploy-PsProfile     → FR19
   ├── Install-GraphModule  → FR20-FR21
   ├── Ensure-Directories   → FR22-FR23, FR25
   ├── Deploy-SkillFile     → FR24-FR25
   └── (future tasks added here)
5. Task List Array           → All tasks registered here
6. Task Runner Loop          → FR3-FR4 (try/catch, status tracking)
7. Summary Report            → FR28-FR29
8. Stop-Transcript
```

### Architectural Boundaries

No API, service, or data boundaries exist. This is a single script with no external interfaces beyond invoking installers.

**Internal boundary:** Task functions are isolated from each other. Each function is self-contained — it doesn't call other task functions or depend on their return values. The only shared state is the `Write-Log` function and the implicit PATH environment.

### Requirements to Structure Mapping

| FR Category | Script Section | Functions |
|---|---|---|
| Execution Control (FR1-4) | Sections 1, 6 | Elevation check, task runner |
| Package Manager (FR5-7) | Section 4 | `Install-Chocolatey` |
| Choco Installs (FR8-10) | Section 4 | `Install-ChocoPackage` × 11 |
| Node.js (FR11-12) | Section 4 | `Install-NodeViaNvm` |
| Python Tooling (FR13-14) | Section 4 | `Install-Uv` |
| Non-Choco (FR15) | Section 4 | `Open-SuperhumanUrl` |
| Git Config (FR16-18) | Section 4 | `Configure-GitAliases`, `Configure-GitColors` |
| PS Config (FR19-21) | Section 4 | `Deploy-PsProfile`, `Install-GraphModule` |
| File System (FR22-25) | Section 4 | `Ensure-Directories`, `Deploy-SkillFile` |
| Logging (FR26-29) | Sections 2, 3, 7 | `Write-Log`, transcript, summary |

### Data Flow

```
Elevation Check → Pass/Fail (exit if fail)
       ↓
Install-Chocolatey → refreshenv → PATH now has choco
       ↓
Choco Packages → refreshenv → PATH now has installed tools
       ↓
nvm install → PATH now has node/npm
       ↓
All remaining tasks (git, PS profile, uv, directories, files)
       ↓
Summary Report (reads $TaskResults array)
```

## Architecture Validation Results

### Coherence Validation ✅

All decisions are compatible. PowerShell + Chocolatey + function-per-task runner work together cleanly. Patterns (naming, logging, error handling) are consistent with each other and with PowerShell conventions. Script structure supports the chosen execution model.

### Requirements Coverage ✅

All 29 functional requirements are mapped to specific task functions. All 3 NFR categories (reliability, maintainability, external dependencies) are addressed by architectural patterns (task runner, single-function-per-tool, graceful failure).

### Implementation Readiness ✅

AI agents have sufficient guidance to implement consistently: function naming convention, task function template, logging pattern with color codes, error handling rules, anti-patterns to avoid, and complete FR-to-function mapping.

### Gap Analysis

No critical or important gaps. One minor note: `refreshenv` placement between Chocolatey installs and dependent tools should be handled explicitly during implementation (not a separate task function, but placed between task runner stages).

### Architecture Completeness Checklist

- [x] Project context analyzed — low complexity, PowerShell CLI
- [x] Starter evaluated — raw .ps1, no framework needed
- [x] Critical decisions made — execution model, idempotency, logging
- [x] Patterns defined — naming, task function structure, error handling, logging
- [x] Project structure defined — single file, 8 logical sections
- [x] FR mapping complete — 29 FRs → specific functions
- [x] NFR coverage confirmed — reliability, maintainability, dependencies

### Architecture Readiness Assessment

**Overall Status:** READY FOR IMPLEMENTATION
**Confidence Level:** High

**Key Strengths:**
- Extreme simplicity — single file, clear patterns
- Complete FR traceability — every requirement has a home
- Maintainability by design — adding a tool is a one-liner

**First Implementation Priority:** Create `setup.ps1` with elevation check, Write-Log function, and task runner skeleton. Then add task functions one by one.
