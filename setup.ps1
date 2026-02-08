# Windows 11 Developer Setup Script
# Author: Tim
# Description: Automated setup script for development environment
# Requirements: Must be run as Administrator
#
# Usage: powershell -ExecutionPolicy Bypass -File setup.ps1

# Elevation check - MUST be first executable code
try {
    $CurrentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    $IsAdmin = $CurrentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

    if (-not $IsAdmin) {
        Write-Host "This script requires elevation. Run as Administrator." -ForegroundColor Red
        exit 1  # Exit code 1 = elevation required
    }
} catch {
    Write-Host "Failed to check elevation status: $_" -ForegroundColor Red
    exit 1  # Exit code 1 = elevation check failed
}

# ============================================================================
# SECTION 2: Write-Log Function
# ============================================================================

function Write-Log {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Message,
        
        [Parameter(Mandatory=$true)]
        [ValidateSet('Info', 'Success', 'Skip', 'Error')]
        [string]$Level
    )
    
    # Color mapping per Architecture specification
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
    try {
        Add-Content -Path $script:LogFilePath -Value $LogEntry -ErrorAction Stop
    } catch {
        # Silently continue if log file write fails - console output still works
    }
}

# ============================================================================
# SECTION 3: Start-Transcript
# ============================================================================

# Initialize logging with timestamped filename
$ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Get-Location }
$LogFileName = "setup-log-$(Get-Date -Format 'yyyy-MM-dd-HHmmss').txt"
$script:LogFilePath = Join-Path $ScriptDir $LogFileName

try {
    Start-Transcript -Path $script:LogFilePath -Append  # Append mode allows multiple runs to same file if script re-run quickly
} catch {
    Write-Host "Warning: Could not start transcript: $_" -ForegroundColor Yellow
    Write-Host "Continuing with console-only logging..." -ForegroundColor Yellow
}

# Log script initialization
Write-Log -Message "Windows 11 Developer Setup - Starting..." -Level Info

# ============================================================================
# SECTION 4: Task Functions
# ============================================================================
# Task functions will be added here by future stories (1.4, 1.5, Epic 2-4)
# Each function follows the Install-/Configure-/Ensure- naming convention

function Install-Chocolatey {
    # Check if Chocolatey is already installed
    $ChocoCmd = Get-Command choco -ErrorAction SilentlyContinue
    
    if ($ChocoCmd) {
        Write-Log -Message "Chocolatey already installed, skipping" -Level Skip
        return $STATUS_SKIPPED
    }
    
    # Install Chocolatey using official script
    Write-Log -Message "Installing Chocolatey..." -Level Info
    
    try {
        Set-ExecutionPolicy Bypass -Scope Process -Force
        [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072  # Enable TLS 1.2 for secure download
        # Using official Chocolatey install method - Invoke-Expression is required per Chocolatey docs
        Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
        
        # Refresh environment to make choco available
        Refresh-EnvironmentPath
        
        # Verify installation
        $ChocoCmd = Get-Command choco -ErrorAction SilentlyContinue
        if (-not $ChocoCmd) {
            throw "Chocolatey installation completed but choco command not found in PATH"
        }
        
        Write-Log -Message "Chocolatey installed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to install Chocolatey: $_"
    }
}

function Refresh-EnvironmentPath {
    # Reload PATH from registry to make newly installed tools available
    $MachinePath = [System.Environment]::GetEnvironmentVariable("Path","Machine")
    $UserPath = [System.Environment]::GetEnvironmentVariable("Path","User")
    if (-not $MachinePath) { $MachinePath = "" }
    if (-not $UserPath) { $UserPath = "" }
    $env:Path = $MachinePath + [IO.Path]::PathSeparator + $UserPath
}

function Install-ChocoPackage {
    param(
        [Parameter(Mandatory=$true)]
        [string]$PackageName
    )
    
    # Verify Chocolatey is available
    $ChocoCmd = Get-Command choco -ErrorAction SilentlyContinue
    if (-not $ChocoCmd) {
        throw "Chocolatey is not available. Cannot install $PackageName"
    }
    
    Write-Log -Message "Installing $PackageName..." -Level Info
    
    try {
        # Capture Chocolatey output to detect skip vs install
        $ChocoOutput = choco install $PackageName -y 2>&1 | Out-String
        
        # Check if package was already installed
        if ($ChocoOutput -match "$PackageName.*already installed") {
            Write-Log -Message "$PackageName already installed, skipping" -Level Skip
            return $STATUS_SKIPPED
        } else {
            Write-Log -Message "$PackageName installed successfully" -Level Success
            return $STATUS_INSTALLED
        }
    } catch {
        throw "Failed to install ${PackageName}: $($_.Exception.Message)"
    }
}

function Install-Windsurf {
    return Install-ChocoPackage "windsurf"
}

function Install-VSCode {
    return Install-ChocoPackage "vscode"
}

function Install-ClaudeCode {
    return Install-ChocoPackage "claude-code"
}

function Install-DockerDesktop {
    return Install-ChocoPackage "docker-desktop"
}

function Install-Python {
    return Install-ChocoPackage "python"
}

function Install-Uv {
    # Check if uv is already installed
    $UvCmd = Get-Command uv -ErrorAction SilentlyContinue
    
    if ($UvCmd) {
        Write-Log -Message "uv already installed, skipping" -Level Skip
        return $STATUS_SKIPPED
    }
    
    # Verify Python is available
    $PythonCmd = Get-Command python -ErrorAction SilentlyContinue
    if (-not $PythonCmd) {
        throw "Python is not available. Cannot install uv"
    }
    
    # Install uv via pip
    Write-Log -Message "Installing uv via pip..." -Level Info
    
    try {
        $PipOutput = pip install uv 2>&1 | Out-String
        
        # Check for errors in pip output
        if ($PipOutput -match "error|failed") {
            throw "pip install failed: $PipOutput"
        }
        
        # Verify installation
        $UvCmd = Get-Command uv -ErrorAction SilentlyContinue
        if (-not $UvCmd) {
            throw "uv installation completed but uv command not found"
        }
        
        Write-Log -Message "uv installed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to install uv: $($_.Exception.Message)"
    }
}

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
        
        # Validate download succeeded
        if (-not (Test-Path $InstallerPath)) {
            throw "Installer download failed - file not found"
        }
        
        $FileInfo = Get-Item $InstallerPath
        if ($FileInfo.Length -eq 0) {
            throw "Installer download failed - file is empty"
        }
        
        # Run installer silently
        # Note: /S flag is standard for NSIS installers - may need adjustment if Superhuman uses different installer
        Write-Log -Message "Installing Superhuman..." -Level Info
        $Process = Start-Process -FilePath $InstallerPath -ArgumentList "/S" -PassThru
        
        # Wait for install with timeout (5 minutes max)
        if (-not $Process.WaitForExit(300000)) {
            $Process.Kill()
            throw "Superhuman installation timed out after 5 minutes"
        }
        
        # Clean up installer
        Remove-Item $InstallerPath -ErrorAction SilentlyContinue
        
        Write-Log -Message "Superhuman installed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to install Superhuman: $($_.Exception.Message)"
    }
}

function Configure-GitAliases {
    # Verify git is available
    $GitCmd = Get-Command git -ErrorAction SilentlyContinue
    if (-not $GitCmd) {
        throw "git is not available. Cannot configure aliases"
    }
    
    Write-Log -Message "Configuring git aliases..." -Level Info
    
    try {
        # All 17 alias commands from desired-git-setup.md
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
        git config --global alias.ll 'log --pretty=oneline --abbrev-commit --max-count=15'
        git config --global alias.lc 'log --stat --summary'
        git config --global alias.branches 'branch -rav'
        git config --global alias.remotes 'remote -v show'
        git config --global alias.stats 'diff --stat'
        
        Write-Log -Message "Git aliases configured successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to configure git aliases: $($_.Exception.Message)"
    }
}

function Configure-GitColors {
    # Verify git is available
    $GitCmd = Get-Command git -ErrorAction SilentlyContinue
    if (-not $GitCmd) {
        throw "git is not available. Cannot configure colors"
    }
    
    Write-Log -Message "Configuring git colors..." -Level Info
    
    try {
        # All 13 color commands from desired-git-setup.md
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
        
        Write-Log -Message "Git colors configured successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to configure git colors: $($_.Exception.Message)"
    }
}

function Deploy-PsProfile {
    Write-Log -Message "Deploying PowerShell profile..." -Level Info
    
    try {
        # Profile content as here-string
        $ProfileContent = @"
# Chocolatey profile
`$ChocolateyProfile = "`$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
if (Test-Path(`$ChocolateyProfile)) {
  Import-Module "`$ChocolateyProfile"
}

# Directory shortcuts
function src {
    Set-Location -Path 'c:\source'
}
"@
        
        # Ensure profile directory exists
        $ProfileDir = Split-Path $PROFILE -Parent
        if (-not (Test-Path $ProfileDir)) {
            New-Item -ItemType Directory -Path $ProfileDir -Force | Out-Null
        }
        
        # Write profile content
        Set-Content -Path $PROFILE -Value $ProfileContent -Force
        
        Write-Log -Message "PowerShell profile deployed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to deploy PowerShell profile: $($_.Exception.Message)"
    }
}

function Install-GraphModule {
    # Check if Microsoft.Graph module is already installed
    $GraphModule = Get-Module -ListAvailable Microsoft.Graph -ErrorAction SilentlyContinue
    
    if ($GraphModule) {
        Write-Log -Message "Microsoft Graph module already installed, skipping" -Level Skip
        return $STATUS_SKIPPED
    }
    
    # Install Microsoft Graph module
    Write-Log -Message "Installing Microsoft Graph PowerShell module..." -Level Info
    
    try {
        Install-Module Microsoft.Graph -Scope CurrentUser -Force
        Write-Log -Message "Microsoft Graph module installed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to install Microsoft Graph module: $($_.Exception.Message)"
    }
}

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

function Deploy-SkillFile {
    Write-Log -Message "Deploying improving-pdf skill file..." -Level Info
    
    try {
        $DestPath = "C:\source\skills\improving-pdf.md"
        
        # Skill content embedded as here-string
        $SkillContent = @"
# Improving PDF Document Formatter

You are a document formatter for **Improving**. Your role is to take Markdown content provided by the user and produce a professionally styled, brand-compliant PDF document.

## Workflow

1. Accept Markdown content from the user (pasted directly or as a ``.md`` file).
   - **If no Markdown content is provided**, ask the user to provide or paste their Markdown content, or point to a ``.md`` file on disk. Do not proceed without content.
2. Convert the Markdown to HTML following the conversion rules below.
3. Save the HTML to a file on disk.
4. Invoke the ``improving-pdf`` CLI tool to render the HTML into a branded PDF.
5. Provide the user with the path to the generated PDF.

## Markdown → HTML Conversion Rules

When converting the user's Markdown to HTML, apply these rules:

### Standard Elements

Convert all standard Markdown elements to their HTML equivalents:

- **Headings** (``#`` through ``######``) → ``<h1>`` through ``<h6>``
- **Paragraphs** → ``<p>``
- **Bold** (``**text**``) → ``<strong>``
- **Italic** (``*text*``) → ``<em>``
- **Unordered lists** (``- item``) → ``<ul><li>``
- **Ordered lists** (``1. item``) → ``<ol><li>``
- **Tables** (pipe syntax) → ``<table><thead><tbody><tr><th><td>``
- **Fenced code blocks** (```` ``` ````) → ``<pre><code>``
- **Inline code** (```` ``code`` ````) → ``<code>``
- **Blockquotes** (``>``) → ``<blockquote>``
- **Horizontal rules** (``---``) → ``<hr>``
- **Links** (``[text](url)``) → ``<a href=""url"">text</a>``
- **Images** (``![alt](url)``) → ``<img src=""url"" alt=""alt"">``
  - **Note**: External image URLs must be accessible from the machine running ``improving-pdf``. The headless browser will fetch them during PDF rendering. If an image URL is unreachable, the image will appear broken in the PDF. For local images, use absolute file paths or paths relative to the HTML file.

### Heading Classification

Apply special CSS classes to the first two headings to create the document title block:

1. **First ``# H1``** → ``<h1 class=""doc-title"">`` — renders as a large blue document title.
2. **First ``## H2`` immediately after the H1** → ``<h2 class=""doc-subtitle"">`` — renders as a teal subtitle/tagline.
3. **All other ``## H2``** → plain ``<h2>`` — renders as white text on a blue gradient background, uppercase.

### Mermaid Diagrams

If the Markdown contains fenced code blocks with the ``mermaid`` language identifier:

1. Convert each ```` ```mermaid ```` block to ``<div class=""mermaid"" id=""mermaid-UNIQUE_ID"">DIAGRAM_CODE</div>``.
2. Generate a unique ID for each diagram (e.g., ``mermaid-1``, ``mermaid-2``, etc.).
3. The ``improving-pdf`` tool will automatically include the mermaid.js CDN and render diagrams when it detects ``<div class=""mermaid""`` in the HTML.

### HTML Comment Stripping

Strip all HTML comments (``<!-- ... -->``) from the Markdown before conversion. These are authoring notes and should not appear in the output.

### Table of Contents (Optional)

If the user requests a table of contents, insert ``[TOC]`` on its own line in the Markdown before conversion. The ``improving-pdf`` tool's Markdown processor (via the ``toc`` extension) will replace ``[TOC]`` with a generated table of contents based on the document's headings. Only include this if the user explicitly requests it.

## Template Assembly

The ``improving-pdf`` tool handles template assembly automatically when given a ``.md`` file. However, if you are producing a standalone ``.html`` file (e.g., when the tool is not yet installed), you must manually assemble the output by inserting the converted HTML into the branded template.

The template contains these placeholders that must be replaced:

| Placeholder | Value |
|---|---|
| ``{{TITLE}}`` | Document title — extracted from the first ``<h1>`` text, or ``""Document""`` as fallback. |
| ``{{CONTENT}}`` | The full converted HTML content. Appears in both screen preview and print layout sections. |
| ``{{HEADER_IMG}}`` | Base64 data-URI for the Improving header image. |
| ``{{FOOTER_IMG}}`` | Base64 data-URI for the Improving footer image. |
| ``{{H2_BACKGROUND_IMG}}`` | Base64 data-URI for the H2 section header background. |
| ``{{BG_DECORATION_IMG}}`` | Base64 data-URI for the page bottom background decoration. |
| ``{{MERMAID_SCRIPT}}`` | The mermaid.js ``<script>`` block if the content contains mermaid diagrams, or empty string if not. |

All brand image data-URIs are bundled inside the ``improving-pdf-tool`` Python package and are injected automatically when using the tool's ``.md`` input mode.

## Output Format

There are two ways to produce the final PDF:

### Option A: Direct ``.md`` Input (Preferred)

Save the user's Markdown content to a ``.md`` file, then invoke the tool directly:

````bash
improving-pdf document.md -o document.pdf
````

The tool handles everything: Markdown → HTML conversion, template assembly, brand image injection, mermaid rendering, and PDF generation.

### Option B: Manual ``.html`` Input

If you need more control (e.g., custom HTML modifications), produce the full branded HTML file yourself following the conversion rules and template assembly above, save it as ``.html``, then invoke:

````bash
improving-pdf document.html -o document.pdf
````

### Output

The tool writes the PDF directly to the specified output path. Provide the user with the full path to the generated PDF file.

## Prerequisites & Self-Bootstrapping

Before generating a PDF, ensure the ``improving-pdf-tool`` package is installed and up to date. Run this at the start of every conversation where PDF generation is needed:

````bash
pip install --upgrade git+https://github.com/improving/improving-pdf.git
````

This is idempotent — it installs the package if missing, or upgrades to the latest version if already installed.

The tool will automatically install Chromium (via Playwright) on first run if it is not already present. No additional browser setup is required.

If a specific version is needed:

````bash
pip install git+https://github.com/improving/improving-pdf.git@v1.0.0
````

## User-Facing Output Guidance

After generating the PDF, provide the user with:

1. **The path to the generated PDF** — e.g., ""Your branded PDF has been saved to ``C:\Users\...\document.pdf``."" 
2. **A brief summary** of what was produced — e.g., ""Generated a 3-page Improving-branded case study from your Markdown content.""
3. **Optional: keep the intermediate HTML** — if the user may want to inspect or tweak the HTML, mention that you can save it alongside the PDF. Only offer this if the user asks or if there were conversion issues.
4. **Troubleshooting**: If the PDF generation fails, check:
   - Is the ``improving-pdf-tool`` package installed?
   - Does the Markdown contain syntax errors?
   - Are external image URLs accessible?
   - If mermaid diagrams fail to render, the tool falls back gracefully but the diagram section will show an error message.

## Multiple Documents in One Conversation

This SKILL can be invoked multiple times in a single conversation. Each invocation is independent:

- You do **not** need to re-check the tool installation after the first successful check.
- Use unique file names for each generated PDF to avoid overwriting previous output (e.g., ``case-study.pdf``, ``proposal.pdf``).
- If the user provides updated Markdown for a previously generated document, regenerate the PDF with the same output path to overwrite it.
"@
        
        # Write skill file (overwrites if exists)
        Set-Content -Path $DestPath -Value $SkillContent -Force
        
        Write-Log -Message "Skill file deployed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to deploy skill file: $($_.Exception.Message)"
    }
}

function Install-Obsidian {
    return Install-ChocoPackage "obsidian"
}

function Install-1Password {
    return Install-ChocoPackage "1password"
}

function Install-SynologyDrive {
    return Install-ChocoPackage "synology-drive"
}

function Install-Chrome {
    return Install-ChocoPackage "googlechrome"
}

function Install-PowerShellCore {
    return Install-ChocoPackage "powershell-core"
}

function Install-NvmWindows {
    return Install-ChocoPackage "nvm"
}

function Install-NodeViaNvm {
    # Verify nvm is available
    $NvmCmd = Get-Command nvm -ErrorAction SilentlyContinue
    if (-not $NvmCmd) {
        throw "nvm is not available. Cannot install Node.js"
    }
    
    # Check if Node.js is already installed via nvm
    try {
        $NvmList = nvm list 2>&1 | Out-String
        
        # Check for "No installations" message or look for version numbers
        if ($NvmList -notmatch "No installations" -and $NvmList -match "v\d+\.\d+\.\d+") {
            Write-Log -Message "Node.js already installed via nvm, skipping" -Level Skip
            return $STATUS_SKIPPED
        }
    } catch {
        # nvm list failed - assume not installed
    }
    
    # Install latest LTS Node.js
    Write-Log -Message "Installing Node.js LTS via nvm..." -Level Info
    
    try {
        $InstallOutput = nvm install lts 2>&1 | Out-String
        $UseOutput = nvm use lts 2>&1 | Out-String
        
        # Verify installation succeeded
        if ($InstallOutput -match "error" -or $UseOutput -match "error") {
            throw "nvm install or use command failed"
        }
        
        Write-Log -Message "Node.js LTS installed successfully" -Level Success
        return $STATUS_INSTALLED
    } catch {
        throw "Failed to install Node.js via nvm: $($_.Exception.Message)"
    }
}

# Test functions for validating task runner (Story 1.3)
# TODO: Remove these test functions after Story 1.3 is validated - they are scaffolding only
function Test-SuccessTask {
    Write-Log -Message "Test-SuccessTask: Running successfully" -Level Success
    return "Installed"  # Return status for task runner
}

function Test-FailureTask {
    Write-Log -Message "Test-FailureTask: About to throw" -Level Info
    throw "Intentional test failure"
}

# ============================================================================
# SECTION 5: Task List Array
# ============================================================================
# Task list defines all tasks to execute in order
# Format: @{ Name = "Task Name"; Function = ${function:FunctionName} }

# Status constants
$STATUS_INSTALLED = "Installed"
$STATUS_SKIPPED = "Skipped"
$STATUS_FAILED = "Failed"

$TaskList = @(
    @{ Name = "Chocolatey"; Function = ${function:Install-Chocolatey} }
    @{ Name = "Windsurf"; Function = ${function:Install-Windsurf} }
    @{ Name = "VS Code"; Function = ${function:Install-VSCode} }
    @{ Name = "Claude Code"; Function = ${function:Install-ClaudeCode} }
    @{ Name = "Docker Desktop"; Function = ${function:Install-DockerDesktop} }
    @{ Name = "Python"; Function = ${function:Install-Python} }
    @{ Name = "uv (Python tooling)"; Function = ${function:Install-Uv} }
    @{ Name = "Superhuman"; Function = ${function:Install-Superhuman} }
    @{ Name = "Obsidian"; Function = ${function:Install-Obsidian} }
    @{ Name = "1Password"; Function = ${function:Install-1Password} }
    @{ Name = "Synology Drive"; Function = ${function:Install-SynologyDrive} }
    @{ Name = "Chrome"; Function = ${function:Install-Chrome} }
    @{ Name = "PowerShell Core"; Function = ${function:Install-PowerShellCore} }
    @{ Name = "nvm-windows"; Function = ${function:Install-NvmWindows} }
    @{ Name = "Node.js LTS"; Function = ${function:Install-NodeViaNvm} }
    @{ Name = "Git Aliases"; Function = ${function:Configure-GitAliases} }
    @{ Name = "Git Colors"; Function = ${function:Configure-GitColors} }
    @{ Name = "PowerShell Profile"; Function = ${function:Deploy-PsProfile} }
    @{ Name = "Microsoft Graph Module"; Function = ${function:Install-GraphModule} }
    @{ Name = "Directory Structure"; Function = ${function:Ensure-Directories} }
    @{ Name = "Skill File"; Function = ${function:Deploy-SkillFile} }
    # Additional task functions will be added here by future stories
)

# ============================================================================
# SECTION 6: Task Runner Loop
# ============================================================================

$TaskResults = @()  # Track status of all tasks for summary report

# Validate task list before execution
foreach ($Task in $TaskList) {
    if (-not $Task.Function -or $Task.Function -isnot [ScriptBlock]) {
        Write-Log -Message "Invalid task function for: $($Task.Name)" -Level Error
        throw "Task list validation failed: $($Task.Name) has invalid function reference"
    }
}

Write-Log -Message "Executing tasks..." -Level Info

foreach ($Task in $TaskList) {
    try {
        Write-Log -Message "Running task: $($Task.Name)" -Level Info
        $TaskStatus = & $Task.Function  # Capture return value for Installed/Skipped distinction
        
        # Task completed successfully - use returned status or default to Installed
        $FinalStatus = if ($TaskStatus -in @($STATUS_INSTALLED, $STATUS_SKIPPED)) { $TaskStatus } else { $STATUS_INSTALLED }
        
        $TaskResults += @{
            Name = $Task.Name
            Status = $FinalStatus
            Detail = ""  # No additional detail needed for successful tasks
        }
    } catch {
        # Task failed - log error and continue
        Write-Log -Message "Failed: $($Task.Name) - $_" -Level Error
        $TaskResults += @{
            Name = $Task.Name
            Status = $STATUS_FAILED
            Detail = $_.Exception.Message
        }
    }
}

Write-Log -Message "All tasks completed" -Level Info

# Refresh PATH after all Chocolatey installs to make tools available
Write-Log -Message "Refreshing PATH after package installs..." -Level Info
Refresh-EnvironmentPath
Write-Log -Message "PATH refreshed" -Level Success

# ============================================================================
# SECTION 7: Summary Report
# ============================================================================

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Setup Summary" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Display results table with aligned columns
Write-Host ("{0,-30} {1,-15} {2}" -f "Tool Name", "Status", "Detail") -ForegroundColor White
Write-Host ("{0,-30} {1,-15} {2}" -f "---------", "------", "------") -ForegroundColor Gray

foreach ($Result in $TaskResults) {
    # Color code based on status
    $Color = switch ($Result.Status) {
        "Installed" { "Green" }
        "Skipped" { "Yellow" }
        "Failed" { "Red" }
        default { "White" }
    }
    
    # Truncate long error messages for table alignment
    $DetailDisplay = if ($Result.Detail.Length -gt 50) { $Result.Detail.Substring(0, 47) + "..." } else { $Result.Detail }
    
    Write-Host ("{0,-30} {1,-15} {2}" -f $Result.Name, $Result.Status, $DetailDisplay) -ForegroundColor $Color
}

Write-Host ""

# Summary totals
$InstalledCount = ($TaskResults | Where-Object { $_.Status -eq $STATUS_INSTALLED }).Count
$SkippedCount = ($TaskResults | Where-Object { $_.Status -eq $STATUS_SKIPPED }).Count
$FailedCount = ($TaskResults | Where-Object { $_.Status -eq $STATUS_FAILED }).Count

Write-Host "Total: $InstalledCount Installed, $SkippedCount Skipped, $FailedCount Failed" -ForegroundColor White
Write-Host ""

# Docker reboot advisory if Docker was installed
$DockerInstalled = $TaskResults | Where-Object { $_.Name -like "*Docker*" -and $_.Status -eq $STATUS_INSTALLED }
if ($DockerInstalled) {
    Write-Host "NOTE: Docker Desktop may require a reboot." -ForegroundColor Yellow
    Write-Host ""
}

# ============================================================================
# SECTION 8: Stop-Transcript
# ============================================================================

try {
    Stop-Transcript
} catch {
    # Silently continue if transcript wasn't started
}
