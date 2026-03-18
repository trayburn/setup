#!/bin/bash
# macOS Developer Setup Script
# Author: Tim
# Description: Automated setup script for development environment
# Requirements: Must be run with sudo for some operations
#
# Usage: curl -fsSL https://raw.githubusercontent.com/trayburn/setup/main/setup.sh | bash
#    or: bash setup.sh

set -e  # Exit on error (will be handled per-task)

# ============================================================================
# SECTION 1: Color and Logging Functions
# ============================================================================

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Initialize logging
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="${SCRIPT_DIR}/setup-log-$(date '+%Y-%m-%d-%H%M%S').txt"

log_message() {
    local level="$1"
    local message="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    case "$level" in
        "Info")
            echo -e "${CYAN}${message}${NC}"
            ;;
        "Success")
            echo -e "${GREEN}${message}${NC}"
            ;;
        "Skip")
            echo -e "${YELLOW}${message}${NC}"
            ;;
        "Error")
            echo -e "${RED}${message}${NC}"
            ;;
    esac
    
    echo "[$timestamp] [$level] $message" >> "$LOG_FILE" 2>/dev/null || true
}

# ============================================================================
# SECTION 2: Status Constants
# ============================================================================

STATUS_INSTALLED="Installed"
STATUS_SKIPPED="Skipped"
STATUS_FAILED="Failed"

# Arrays to track results
declare -a TASK_NAMES
declare -a TASK_STATUSES
declare -a TASK_DETAILS

# ============================================================================
# SECTION 3: Task Functions
# ============================================================================

install_homebrew() {
    if command -v brew &> /dev/null; then
        log_message "Skip" "Homebrew already installed, skipping"
        echo "$STATUS_SKIPPED"
        return 0
    fi
    
    log_message "Info" "Installing Homebrew..."
    
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    # Add Homebrew to PATH for Apple Silicon Macs
    if [[ -f /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
    
    log_message "Success" "Homebrew installed successfully"
    echo "$STATUS_INSTALLED"
}

install_brew_package() {
    local package_name="$1"
    local cask="${2:-false}"
    
    if ! command -v brew &> /dev/null; then
        log_message "Error" "Homebrew is not available. Cannot install $package_name"
        return 1
    fi
    
    log_message "Info" "Installing $package_name..."
    
    if [[ "$cask" == "true" ]]; then
        if brew list --cask "$package_name" &> /dev/null; then
            log_message "Skip" "$package_name already installed, skipping"
            echo "$STATUS_SKIPPED"
            return 0
        fi
        brew install --cask "$package_name"
    else
        if brew list "$package_name" &> /dev/null; then
            log_message "Skip" "$package_name already installed, skipping"
            echo "$STATUS_SKIPPED"
            return 0
        fi
        brew install "$package_name"
    fi
    
    log_message "Success" "$package_name installed successfully"
    echo "$STATUS_INSTALLED"
}

install_windsurf() {
    install_brew_package "windsurf" "true"
}

install_vscode() {
    install_brew_package "visual-studio-code" "true"
}

install_claude_code() {
    # Claude Code CLI - check if already installed
    if command -v claude &> /dev/null; then
        log_message "Skip" "Claude Code already installed, skipping"
        echo "$STATUS_SKIPPED"
        return 0
    fi
    
    log_message "Info" "Installing Claude Code..."
    
    # Install via npm (requires Node.js)
    if command -v npm &> /dev/null; then
        npm install -g @anthropic-ai/claude-code
        log_message "Success" "Claude Code installed successfully"
        echo "$STATUS_INSTALLED"
    else
        log_message "Error" "npm not available, will retry after Node.js installation"
        return 1
    fi
}

install_docker_desktop() {
    install_brew_package "docker" "true"
}

install_python() {
    install_brew_package "python"
}

install_uv() {
    if command -v uv &> /dev/null; then
        log_message "Skip" "uv already installed, skipping"
        echo "$STATUS_SKIPPED"
        return 0
    fi
    
    log_message "Info" "Installing uv..."
    
    # Install uv via official installer (recommended method)
    curl -LsSf https://astral.sh/uv/install.sh | sh
    
    # Source the env to make uv available
    if [[ -f "$HOME/.cargo/env" ]]; then
        source "$HOME/.cargo/env"
    fi
    
    log_message "Success" "uv installed successfully"
    echo "$STATUS_INSTALLED"
}

install_superhuman() {
    install_brew_package "superhuman" "true"
}

install_obsidian() {
    install_brew_package "obsidian" "true"
}

install_1password() {
    install_brew_package "1password" "true"
}

install_synology_drive() {
    install_brew_package "synology-drive" "true"
}

install_chrome() {
    install_brew_package "google-chrome" "true"
}

install_nvm() {
    if [[ -d "$HOME/.nvm" ]]; then
        log_message "Skip" "nvm already installed, skipping"
        echo "$STATUS_SKIPPED"
        return 0
    fi
    
    log_message "Info" "Installing nvm..."
    
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
    
    # Load nvm for current session
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    
    log_message "Success" "nvm installed successfully"
    echo "$STATUS_INSTALLED"
}

install_node_via_nvm() {
    # Load nvm
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    
    if ! command -v nvm &> /dev/null; then
        log_message "Error" "nvm is not available. Cannot install Node.js"
        return 1
    fi
    
    # Check if any Node version is installed
    if nvm ls --no-colors 2>/dev/null | grep -q "v[0-9]"; then
        log_message "Skip" "Node.js already installed via nvm, skipping"
        echo "$STATUS_SKIPPED"
        return 0
    fi
    
    log_message "Info" "Installing Node.js LTS via nvm..."
    
    nvm install --lts
    nvm use --lts
    nvm alias default 'lts/*'
    
    log_message "Success" "Node.js LTS installed successfully"
    echo "$STATUS_INSTALLED"
}

configure_git_aliases() {
    if ! command -v git &> /dev/null; then
        log_message "Error" "git is not available. Cannot configure aliases"
        return 1
    fi
    
    log_message "Info" "Configuring git aliases..."
    
    # One letter shortcuts
    git config --global alias.a 'add -A'
    git config --global alias.b 'branch'
    git config --global alias.c 'checkout'
    git config --global alias.cb 'checkout -b'
    git config --global alias.f 'fetch'
    git config --global alias.l 'log --pretty=oneline --abbrev-commit'
    git config --global alias.r 'rebase --interactive HEAD~10'
    git config --global alias.s '-p status'
    
    # Primary workflow aliases
    git config --global alias.pr 'pull --rebase'
    git config --global alias.pom 'push origin main'
    git config --global alias.pos 'push origin source'
    git config --global alias.rc 'rebase --continue'
    git config --global alias.ra 'rebase --abort'
    git config --global alias.ss '-p status -s'
    
    # Log aliases
    git config --global alias.lg "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative"
    git config --global alias.lga "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative --all"
    git config --global alias.ll 'log --pretty=oneline --abbrev-commit --max-count=15'
    git config --global alias.lc 'log --stat --summary'
    
    # Other aliases
    git config --global alias.branches 'branch -rav'
    git config --global alias.remotes 'remote -v show'
    git config --global alias.stats 'diff --stat'
    
    log_message "Success" "Git aliases configured successfully"
    echo "$STATUS_INSTALLED"
}

configure_git_colors() {
    if ! command -v git &> /dev/null; then
        log_message "Error" "git is not available. Cannot configure colors"
        return 1
    fi
    
    log_message "Info" "Configuring git colors..."
    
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
    
    log_message "Success" "Git colors configured successfully"
    echo "$STATUS_INSTALLED"
}

deploy_shell_profile() {
    log_message "Info" "Deploying shell profile additions..."
    
    # Determine shell profile file
    local profile_file
    if [[ "$SHELL" == *"zsh"* ]]; then
        profile_file="$HOME/.zshrc"
    else
        profile_file="$HOME/.bash_profile"
    fi
    
    # Content to add
    local profile_content='
# === Tim Developer Setup Additions ===

# Homebrew (Apple Silicon)
if [[ -f /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# Directory shortcuts
src() {
    cd ~/source
}

# === End Tim Developer Setup Additions ===
'
    
    # Check if already added
    if grep -q "Tim Developer Setup Additions" "$profile_file" 2>/dev/null; then
        log_message "Skip" "Shell profile additions already present, skipping"
        echo "$STATUS_SKIPPED"
        return 0
    fi
    
    # Append to profile
    echo "$profile_content" >> "$profile_file"
    
    log_message "Success" "Shell profile deployed successfully"
    echo "$STATUS_INSTALLED"
}

ensure_directories() {
    local source_dir="$HOME/source"
    local skills_dir="$HOME/source/skills"
    
    if [[ -d "$source_dir" ]] && [[ -d "$skills_dir" ]]; then
        log_message "Skip" "Directories already exist, skipping"
        echo "$STATUS_SKIPPED"
        return 0
    fi
    
    log_message "Info" "Creating directory structure..."
    
    mkdir -p "$source_dir"
    mkdir -p "$skills_dir"
    
    log_message "Success" "Directories created successfully"
    echo "$STATUS_INSTALLED"
}

deploy_skill_file() {
    log_message "Info" "Deploying improving-pdf skill file..."
    
    local dest_path="$HOME/source/skills/improving-pdf.md"
    
    cat > "$dest_path" << 'SKILL_EOF'
# Improving PDF Document Formatter

You are a document formatter for **Improving**. Your role is to take Markdown content provided by the user and produce a professionally styled, brand-compliant PDF document.

## Workflow

1. Accept Markdown content from the user (pasted directly or as a `.md` file).
   - **If no Markdown content is provided**, ask the user to provide or paste their Markdown content, or point to a `.md` file on disk. Do not proceed without content.
2. Convert the Markdown to HTML following the conversion rules below.
3. Save the HTML to a file on disk.
4. Invoke the `improving-pdf` CLI tool to render the HTML into a branded PDF.
5. Provide the user with the path to the generated PDF.

## Markdown → HTML Conversion Rules

When converting the user's Markdown to HTML, apply these rules:

### Standard Elements

Convert all standard Markdown elements to their HTML equivalents:

- **Headings** (`#` through `######`) → `<h1>` through `<h6>`
- **Paragraphs** → `<p>`
- **Bold** (`**text**`) → `<strong>`
- **Italic** (`*text*`) → `<em>`
- **Unordered lists** (`- item`) → `<ul><li>`
- **Ordered lists** (`1. item`) → `<ol><li>`
- **Tables** (pipe syntax) → `<table><thead><tbody><tr><th><td>`
- **Fenced code blocks** (` ``` `) → `<pre><code>`
- **Inline code** (`` `code` ``) → `<code>`
- **Blockquotes** (`>`) → `<blockquote>`
- **Horizontal rules** (`---`) → `<hr>`
- **Links** (`[text](url)`) → `<a href="url">text</a>`
- **Images** (`![alt](url)`) → `<img src="url" alt="alt">`
  - **Note**: External image URLs must be accessible from the machine running `improving-pdf`. The headless browser will fetch them during PDF rendering. If an image URL is unreachable, the image will appear broken in the PDF. For local images, use absolute file paths or paths relative to the HTML file.

### Heading Classification

Apply special CSS classes to the first two headings to create the document title block:

1. **First `# H1`** → `<h1 class="doc-title">` — renders as a large blue document title.
2. **First `## H2` immediately after the H1** → `<h2 class="doc-subtitle">` — renders as a teal subtitle/tagline.
3. **All other `## H2`** → plain `<h2>` — renders as white text on a blue gradient background, uppercase.

### Mermaid Diagrams

If the Markdown contains fenced code blocks with the `mermaid` language identifier:

1. Convert each ` ```mermaid ` block to `<div class="mermaid" id="mermaid-UNIQUE_ID">DIAGRAM_CODE</div>`.
2. Generate a unique ID for each diagram (e.g., `mermaid-1`, `mermaid-2`, etc.).
3. The `improving-pdf` tool will automatically include the mermaid.js CDN and render diagrams when it detects `<div class="mermaid"` in the HTML.

### HTML Comment Stripping

Strip all HTML comments (`<!-- ... -->`) from the Markdown before conversion. These are authoring notes and should not appear in the output.

### Table of Contents (Optional)

If the user requests a table of contents, insert `[TOC]` on its own line in the Markdown before conversion. The `improving-pdf` tool's Markdown processor (via the `toc` extension) will replace `[TOC]` with a generated table of contents based on the document's headings. Only include this if the user explicitly requests it.

## Template Assembly

The `improving-pdf` tool handles template assembly automatically when given a `.md` file. However, if you are producing a standalone `.html` file (e.g., when the tool is not yet installed), you must manually assemble the output by inserting the converted HTML into the branded template.

The template contains these placeholders that must be replaced:

| Placeholder | Value |
|---|---|
| `{{TITLE}}` | Document title — extracted from the first `<h1>` text, or `"Document"` as fallback. |
| `{{CONTENT}}` | The full converted HTML content. Appears in both screen preview and print layout sections. |
| `{{HEADER_IMG}}` | Base64 data-URI for the Improving header image. |
| `{{FOOTER_IMG}}` | Base64 data-URI for the Improving footer image. |
| `{{H2_BACKGROUND_IMG}}` | Base64 data-URI for the H2 section header background. |
| `{{BG_DECORATION_IMG}}` | Base64 data-URI for the page bottom background decoration. |
| `{{MERMAID_SCRIPT}}` | The mermaid.js `<script>` block if the content contains mermaid diagrams, or empty string if not. |

All brand image data-URIs are bundled inside the `improving-pdf-tool` Python package and are injected automatically when using the tool's `.md` input mode.

## Output Format

There are two ways to produce the final PDF:

### Option A: Direct `.md` Input (Preferred)

Save the user's Markdown content to a `.md` file, then invoke the tool directly:

```bash
improving-pdf document.md -o document.pdf
```

The tool handles everything: Markdown → HTML conversion, template assembly, brand image injection, mermaid rendering, and PDF generation.

### Option B: Manual `.html` Input

If you need more control (e.g., custom HTML modifications), produce the full branded HTML file yourself following the conversion rules and template assembly above, save it as `.html`, then invoke:

```bash
improving-pdf document.html -o document.pdf
```

### Output

The tool writes the PDF directly to the specified output path. Provide the user with the full path to the generated PDF file.

## Prerequisites & Self-Bootstrapping

Before generating a PDF, ensure the `improving-pdf-tool` package is installed and up to date. Run this at the start of every conversation where PDF generation is needed:

```bash
pip install --upgrade git+https://github.com/improving/improving-pdf.git
```

This is idempotent — it installs the package if missing, or upgrades to the latest version if already installed.

The tool will automatically install Chromium (via Playwright) on first run if it is not already present. No additional browser setup is required.

If a specific version is needed:

```bash
pip install git+https://github.com/improving/improving-pdf.git@v1.0.0
```

## User-Facing Output Guidance

After generating the PDF, provide the user with:

1. **The path to the generated PDF** — e.g., "Your branded PDF has been saved to `/Users/.../document.pdf`." 
2. **A brief summary** of what was produced — e.g., "Generated a 3-page Improving-branded case study from your Markdown content."
3. **Optional: keep the intermediate HTML** — if the user may want to inspect or tweak the HTML, mention that you can save it alongside the PDF. Only offer this if the user asks or if there were conversion issues.
4. **Troubleshooting**: If the PDF generation fails, check:
   - Is the `improving-pdf-tool` package installed?
   - Does the Markdown contain syntax errors?
   - Are external image URLs accessible?
   - If mermaid diagrams fail to render, the tool falls back gracefully but the diagram section will show an error message.

## Multiple Documents in One Conversation

This SKILL can be invoked multiple times in a single conversation. Each invocation is independent:

- You do **not** need to re-check the tool installation after the first successful check.
- Use unique file names for each generated PDF to avoid overwriting previous output (e.g., `case-study.pdf`, `proposal.pdf`).
- If the user provides updated Markdown for a previously generated document, regenerate the PDF with the same output path to overwrite it.
SKILL_EOF
    
    log_message "Success" "Skill file deployed successfully"
    echo "$STATUS_INSTALLED"
}

# ============================================================================
# SECTION 4: Task List
# ============================================================================

# Task list defines all tasks to execute in order
# Format: "TaskName:FunctionName"
TASK_LIST=(
    "Homebrew:install_homebrew"
    "Windsurf:install_windsurf"
    "VS Code:install_vscode"
    "Docker Desktop:install_docker_desktop"
    "Python:install_python"
    "uv (Python tooling):install_uv"
    "Superhuman:install_superhuman"
    "Obsidian:install_obsidian"
    "1Password:install_1password"
    "Synology Drive:install_synology_drive"
    "Chrome:install_chrome"
    "nvm:install_nvm"
    "Node.js LTS:install_node_via_nvm"
    "Claude Code:install_claude_code"
    "Git Aliases:configure_git_aliases"
    "Git Colors:configure_git_colors"
    "Shell Profile:deploy_shell_profile"
    "Directory Structure:ensure_directories"
    "Skill File:deploy_skill_file"
)

# ============================================================================
# SECTION 5: Main Execution
# ============================================================================

main() {
    log_message "Info" "macOS Developer Setup - Starting..."
    log_message "Info" "Log file: $LOG_FILE"
    echo ""
    
    # Execute each task
    for task_entry in "${TASK_LIST[@]}"; do
        local task_name="${task_entry%%:*}"
        local task_func="${task_entry##*:}"
        
        log_message "Info" "Running task: $task_name"
        
        # Disable exit on error for task execution
        set +e
        local result
        result=$($task_func 2>&1)
        local exit_code=$?
        set -e
        
        # Parse result - last line is status, rest is output
        local status
        local detail=""
        
        if [[ $exit_code -eq 0 ]]; then
            # Get last line as status
            status=$(echo "$result" | tail -n1)
            if [[ "$status" != "$STATUS_INSTALLED" ]] && [[ "$status" != "$STATUS_SKIPPED" ]]; then
                status="$STATUS_INSTALLED"
            fi
        else
            status="$STATUS_FAILED"
            detail=$(echo "$result" | head -n1)
        fi
        
        # Store results
        TASK_NAMES+=("$task_name")
        TASK_STATUSES+=("$status")
        TASK_DETAILS+=("$detail")
    done
    
    log_message "Info" "All tasks completed"
    echo ""
    
    # ============================================================================
    # SECTION 6: Summary Report
    # ============================================================================
    
    echo ""
    echo -e "${CYAN}============================================${NC}"
    echo -e "${CYAN}Setup Summary${NC}"
    echo -e "${CYAN}============================================${NC}"
    echo ""
    
    printf "%-30s %-15s %s\n" "Tool Name" "Status" "Detail"
    printf "%-30s %-15s %s\n" "---------" "------" "------"
    
    local installed_count=0
    local skipped_count=0
    local failed_count=0
    
    for i in "${!TASK_NAMES[@]}"; do
        local name="${TASK_NAMES[$i]}"
        local status="${TASK_STATUSES[$i]}"
        local detail="${TASK_DETAILS[$i]}"
        
        # Truncate long details
        if [[ ${#detail} -gt 50 ]]; then
            detail="${detail:0:47}..."
        fi
        
        # Color based on status
        case "$status" in
            "$STATUS_INSTALLED")
                echo -e "${GREEN}$(printf "%-30s %-15s %s" "$name" "$status" "$detail")${NC}"
                ((installed_count++))
                ;;
            "$STATUS_SKIPPED")
                echo -e "${YELLOW}$(printf "%-30s %-15s %s" "$name" "$status" "$detail")${NC}"
                ((skipped_count++))
                ;;
            "$STATUS_FAILED")
                echo -e "${RED}$(printf "%-30s %-15s %s" "$name" "$status" "$detail")${NC}"
                ((failed_count++))
                ;;
        esac
    done
    
    echo ""
    echo "Total: $installed_count Installed, $skipped_count Skipped, $failed_count Failed"
    echo ""
    
    # Docker reboot advisory
    for i in "${!TASK_NAMES[@]}"; do
        if [[ "${TASK_NAMES[$i]}" == *"Docker"* ]] && [[ "${TASK_STATUSES[$i]}" == "$STATUS_INSTALLED" ]]; then
            echo -e "${YELLOW}NOTE: Docker Desktop may require you to log out and back in.${NC}"
            echo ""
            break
        fi
    done
    
    # Shell reload advisory
    echo -e "${YELLOW}NOTE: Run 'source ~/.zshrc' or restart your terminal to apply shell profile changes.${NC}"
    echo ""
    
    log_message "Info" "Setup complete. Log saved to: $LOG_FILE"
}

# Run main function
main "$@"
