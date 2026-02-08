# Windows 11 Developer Setup Script

Automated setup script for configuring a fresh Windows 11 machine with a complete development environment.

## Quick Start (New Box)

Run this single command in an **elevated PowerShell** prompt:

```powershell
irm https://raw.githubusercontent.com/trayburn/setup/main/setup.ps1 | iex
```

This downloads and executes the setup script directly from GitHub. The script will:
- Install Chocolatey package manager
- Install 11 development tools (Windsurf, VS Code, Docker, Python, Node.js, etc.)
- Configure git aliases and colors
- Deploy PowerShell profile
- Install Microsoft Graph PowerShell module
- Create workspace directories
- Deploy skill files

## Alternative: Clone and Run

If you prefer to clone the repository first:

```powershell
# Clone the repo
git clone https://github.com/trayburn/setup.git c:\source\setup
cd c:\source\setup

# Run the script
powershell -ExecutionPolicy Bypass -File setup.ps1
```

## Requirements

- **Windows 11** (default install)
- **Administrator elevation** — the script checks and exits if not elevated
- **Internet connection** — required for downloading packages

## What Gets Installed

### Development Tools (via Chocolatey)
- Windsurf
- VS Code
- Claude Code
- Docker Desktop
- Python
- Obsidian
- 1Password
- Synology Drive
- Chrome
- PowerShell Core
- nvm-windows

### Additional Tools
- Node.js LTS (via nvm)
- uv (Python package manager)
- Superhuman (email client)

### Configuration
- 17 git aliases (`git s`, `git co`, `git lg`, etc.)
- 13 git color settings
- PowerShell profile with Chocolatey module and directory shortcuts
- Microsoft Graph PowerShell module

### Workspace Setup
- `C:\source` directory
- `C:\source\skills` directory
- `improving-pdf.md` skill file

## Idempotent & Resilient

- **Safe to re-run** — already-installed tools are skipped
- **Continues on failure** — if one tool fails, the rest continue
- **Summary report** — shows what installed, what was skipped, what failed

## Logs

The script creates a timestamped log file alongside the script:
- `setup-log-yyyy-MM-dd-HHmmss.txt`

## Reboot Advisory

Docker Desktop may require a reboot after installation. The summary report will indicate this if Docker was installed.

## Troubleshooting

**"This script requires elevation"**
- Run PowerShell as Administrator (right-click → Run as Administrator)

**"Execution policy"**
- Use: `powershell -ExecutionPolicy Bypass -File setup.ps1`

**Tool installation failed**
- Check the log file for details
- Re-run the script — failed tools will retry, successful tools will skip

## Customization

To add a new tool:
1. Add an `Install-ToolName` function to Section 4
2. Add it to the `$TaskList` array in Section 5
3. Re-run the script

The script is designed for easy maintenance — adding a tool is typically a one-liner in the task list.
