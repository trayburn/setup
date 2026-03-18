# Developer Setup Scripts

Automated setup scripts for configuring a fresh machine with a complete development environment.

## Quick Start

### macOS

Run this single command in **Terminal**:

```bash
curl -fsSL https://raw.githubusercontent.com/trayburn/setup/main/setup.sh | bash
```

### Windows 11

Run this single command in an **elevated PowerShell** prompt:

```powershell
irm https://raw.githubusercontent.com/trayburn/setup/main/setup.ps1 | iex
```

---

Both scripts will:
- Install a package manager (Homebrew on macOS, Chocolatey on Windows)
- Install development tools (Windsurf, VS Code, Docker, Python, Node.js, etc.)
- Configure git aliases and colors
- Deploy shell profile customizations
- Create workspace directories
- Deploy skill files

## Alternative: Clone and Run

### macOS

```bash
# Clone the repo
git clone https://github.com/trayburn/setup.git ~/source/setup
cd ~/source/setup

# Run the script
bash setup.sh
```

### Windows

```powershell
# Clone the repo
git clone https://github.com/trayburn/setup.git c:\source\setup
cd c:\source\setup

# Run the script
powershell -ExecutionPolicy Bypass -File setup.ps1
```

## Requirements

### macOS
- **macOS** (tested on Sonoma/Ventura)
- **Internet connection** — required for downloading packages
- **Xcode Command Line Tools** — will be prompted to install if missing

### Windows
- **Windows 11** (default install)
- **Administrator elevation** — the script checks and exits if not elevated
- **Internet connection** — required for downloading packages

## What Gets Installed

### Development Tools

| Tool | macOS (Homebrew) | Windows (Chocolatey) |
|------|------------------|----------------------|
| Windsurf | ✓ | ✓ |
| VS Code | ✓ | ✓ |
| Claude Code | ✓ (npm) | ✓ |
| Docker Desktop | ✓ | ✓ |
| Python | ✓ | ✓ |
| uv | ✓ | ✓ |
| Superhuman | ✓ | ✓ |
| Obsidian | ✓ | ✓ |
| 1Password | ✓ | ✓ |
| Synology Drive | ✓ | ✓ |
| Chrome | ✓ | ✓ |
| nvm | ✓ | ✓ (nvm-windows) |
| Node.js LTS | ✓ (via nvm) | ✓ (via nvm) |
| PowerShell Core | — | ✓ |
| Microsoft Graph Module | — | ✓ |

### Configuration
- 17 git aliases (`git s`, `git co`, `git lg`, etc.)
- 13 git color settings
- Shell profile with directory shortcuts (`src` function)

### Workspace Setup
- `~/source` (macOS) or `C:\source` (Windows)
- `~/source/skills` or `C:\source\skills`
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
