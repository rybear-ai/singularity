# ============================================================================
# VSCode Configuration Script
# ============================================================================
# This script installs VSCode extensions and configures the workspace
# Run this from Windows PowerShell
# ============================================================================

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  Multi-AI Workspace Setup - Part 3  " -ForegroundColor Cyan
Write-Host "  VSCode Configuration               " -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Check if VSCode is installed
$vscodePath = Get-Command code -ErrorAction SilentlyContinue
if (-not $vscodePath) {
    Write-Host "ERROR: VSCode is not installed or not in PATH" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install VSCode from: https://code.visualstudio.com/" -ForegroundColor Yellow
    Write-Host "During installation, make sure to check 'Add to PATH'" -ForegroundColor Yellow
    Write-Host ""

    $install = Read-Host "Open VSCode download page? (y/n)"
    if ($install -eq 'y' -or $install -eq 'Y') {
        Start-Process "https://code.visualstudio.com/download"
    }
    pause
    exit 1
}

Write-Host "VSCode found: $($vscodePath.Source) ✓" -ForegroundColor Green
Write-Host ""

Write-Host "[1/4] Installing essential VSCode extensions..." -ForegroundColor Green
Write-Host ""

# Essential extensions for multi-AI workspace
$extensions = @(
    # WSL Integration
    "ms-vscode-remote.remote-wsl",
    "ms-vscode-remote.remote-containers",

    # AI Tools
    "GitHub.copilot",
    "GitHub.copilot-chat",
    "anthropics.claude-code",

    # Languages & Frameworks
    "ms-python.python",
    "ms-python.vscode-pylance",
    "ms-vscode.node-debug2",
    "dbaeumer.vscode-eslint",
    "esbenp.prettier-vscode",

    # Docker
    "ms-azuretools.vscode-docker",

    # Git
    "eamodio.gitlens",
    "mhutchie.git-graph",

    # Productivity
    "ms-vscode.vscode-typescript-next",
    "Christian-Kohler.path-intellisense",
    "formulahendry.auto-rename-tag",
    "ms-vscode.live-server",

    # Markdown & Documentation
    "yzhang.markdown-all-in-one",
    "DavidAnson.vscode-markdownlint",

    # Themes (optional but nice)
    "GitHub.github-vscode-theme",
    "PKief.material-icon-theme",

    # API Testing
    "humao.rest-client",

    # JSON & YAML
    "redhat.vscode-yaml",

    # Environment files
    "mikestead.dotenv"
)

$installed = 0
$failed = 0

foreach ($ext in $extensions) {
    Write-Host "Installing: $ext" -ForegroundColor Gray

    # Check if already installed
    $check = code --list-extensions | Select-String -Pattern "^$ext$"
    if ($check) {
        Write-Host "  Already installed ✓" -ForegroundColor DarkGray
        $installed++
    } else {
        # Install extension
        $result = code --install-extension $ext --force 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  Installed ✓" -ForegroundColor Green
            $installed++
        } else {
            Write-Host "  Failed ✗" -ForegroundColor Red
            $failed++
        }
    }
}

Write-Host ""
Write-Host "Extensions installed: $installed" -ForegroundColor Green
if ($failed -gt 0) {
    Write-Host "Extensions failed: $failed" -ForegroundColor Red
}

Write-Host ""
Write-Host "[2/4] Creating VSCode workspace configuration..." -ForegroundColor Green
Write-Host ""

$workspaceRoot = "D:\Development"
$workspaceConfig = @{
    folders = @(
        @{
            name = "🚀 Singularity (Hub)"
            path = "$workspaceRoot\Singularity"
        },
        @{
            name = "🏢 Enterprise"
            path = "$workspaceRoot\Projects\Enterprise"
        },
        @{
            name = "🎨 Creative"
            path = "$workspaceRoot\Projects\Creative"
        },
        @{
            name = "🎵 Music"
            path = "$workspaceRoot\Projects\Music"
        },
        @{
            name = "📱 Apps"
            path = "$workspaceRoot\Projects\Apps"
        },
        @{
            name = "🤖 AI-Tools"
            path = "$workspaceRoot\AI-Tools"
        },
        @{
            name = "📚 Resources"
            path = "$workspaceRoot\Resources"
        }
    )
    settings = @{
        "terminal.integrated.defaultProfile.windows" = "WSL"
        "terminal.integrated.defaultProfile.linux" = "bash"
        "remote.WSL.fileWatcher.polling" = $true
        "files.watcherExclude" = @{
            "**/node_modules/**" = $true
            "**/.git/objects/**" = $true
            "**/.git/subtree-cache/**" = $true
            "**/dist/**" = $true
            "**/build/**" = $true
        }
        "files.autoSave" = "afterDelay"
        "files.autoSaveDelay" = 1000
        "editor.formatOnSave" = $true
        "editor.formatOnPaste" = $true
        "editor.tabSize" = 2
        "editor.insertSpaces" = $true
        "editor.detectIndentation" = $true
        "editor.minimap.enabled" = $true
        "editor.suggestSelection" = "first"
        "editor.inlineSuggest.enabled" = $true
        "workbench.colorTheme" = "GitHub Dark Default"
        "workbench.iconTheme" = "material-icon-theme"
        "git.autofetch" = $true
        "git.confirmSync" = $false
        "github.copilot.enable" = @{
            "*" = $true
            "yaml" = $true
            "plaintext" = $true
            "markdown" = $true
        }
        "python.defaultInterpreterPath" = "/usr/bin/python3"
        "python.terminal.activateEnvironment" = $true
        "[python]" = @{
            "editor.defaultFormatter" = "ms-python.python"
            "editor.formatOnSave" = $true
        }
        "[javascript]" = @{
            "editor.defaultFormatter" = "esbenp.prettier-vscode"
        }
        "[typescript]" = @{
            "editor.defaultFormatter" = "esbenp.prettier-vscode"
        }
        "[json]" = @{
            "editor.defaultFormatter" = "esbenp.prettier-vscode"
        }
        "[markdown]" = @{
            "editor.defaultFormatter" = "yzhang.markdown-all-in-one"
        }
        "docker.showStartPage" = $false
        "remote.autoForwardPorts" = $true
    }
    extensions = @{
        recommendations = $extensions
    }
}

$workspaceFile = "$workspaceRoot\Multi-AI-Workspace.code-workspace"
$workspaceConfig | ConvertTo-Json -Depth 10 | Set-Content -Path $workspaceFile

Write-Host "Created: $workspaceFile ✓" -ForegroundColor Gray

Write-Host ""
Write-Host "[3/4] Creating VSCode tasks configuration..." -ForegroundColor Green
Write-Host ""

# Create .vscode directory in Singularity
$vscodeDir = "$workspaceRoot\Singularity\.vscode"
if (-not (Test-Path $vscodeDir)) {
    New-Item -ItemType Directory -Path $vscodeDir -Force | Out-Null
}

# Tasks configuration
$tasksConfig = @{
    version = "2.0.0"
    tasks = @(
        @{
            label = "Start MCP Server"
            type = "shell"
            command = "cd ~/ai-tools/mcp-server && npm run dev"
            problemMatcher = []
            presentation = @{
                reveal = "always"
                panel = "new"
            }
        },
        @{
            label = "Build MCP Server"
            type = "shell"
            command = "cd ~/ai-tools/mcp-server && npm run build"
            problemMatcher = []
        },
        @{
            label = "Docker Compose Up"
            type = "shell"
            command = "cd ~/dev/Docker && docker-compose up -d"
            problemMatcher = []
        },
        @{
            label = "Docker Compose Down"
            type = "shell"
            command = "cd ~/dev/Docker && docker-compose down"
            problemMatcher = []
        },
        @{
            label = "Test AI Connection - Claude"
            type = "shell"
            command = "cd ~/ai-tools/scripts && ./test-claude.sh"
            problemMatcher = []
        },
        @{
            label = "Test AI Connection - Gemini"
            type = "shell"
            command = "cd ~/ai-tools/scripts && ./test-gemini.sh"
            problemMatcher = []
        }
    )
}

$tasksFile = "$vscodeDir\tasks.json"
$tasksConfig | ConvertTo-Json -Depth 10 | Set-Content -Path $tasksFile
Write-Host "Created: tasks.json ✓" -ForegroundColor Gray

# Launch configuration
$launchConfig = @{
    version = "0.2.0"
    configurations = @(
        @{
            type = "node"
            request = "launch"
            name = "Debug MCP Server"
            skipFiles = @("<node_internals>/**")
            program = "`${workspaceFolder}/ai-tools/mcp-server/src/index.ts"
            preLaunchTask = "npm: build"
            outFiles = @("`${workspaceFolder}/ai-tools/mcp-server/dist/**/*.js")
            sourceMaps = $true
        }
    )
}

$launchFile = "$vscodeDir\launch.json"
$launchConfig | ConvertTo-Json -Depth 10 | Set-Content -Path $launchFile
Write-Host "Created: launch.json ✓" -ForegroundColor Gray

Write-Host ""
Write-Host "[4/4] Creating README files for each project category..." -ForegroundColor Green
Write-Host ""

# Enterprise README
$enterpriseReadme = @"
# 🏢 Enterprise Projects

This directory contains all your business-related projects, apps, and automation tools.

## Structure

- **Apps** - Business applications
- **Automation** - Workflow automation scripts
- **Analytics** - Data analysis and reporting tools

## Getting Started

Each project should follow this structure:
\`\`\`
project-name/
├── README.md
├── src/
├── tests/
├── docs/
└── .env.example
\`\`\`

## Best Practices

1. Document all business logic
2. Include test coverage
3. Use environment variables for configuration
4. Keep dependencies up to date
5. Follow security best practices

## AI Tools Integration

Use the MCP server to integrate AI capabilities:
- Document generation
- Code review
- Automated testing
- Data analysis
"@

Set-Content -Path "$workspaceRoot\Projects\Enterprise\README.md" -Value $enterpriseReadme

# Creative README
$creativeReadme = @"
# 🎨 Creative Projects

This directory contains all your creative content projects, media work, and branding materials.

## Structure

- **Content** - Blog posts, articles, scripts
- **Media** - Video projects, graphics
- **Branding** - Logo designs, brand guidelines

## Getting Started

Organize projects by campaign or theme:
\`\`\`
campaign-name/
├── brief.md
├── assets/
├── drafts/
├── final/
└── notes.md
\`\`\`

## AI Tools Integration

Leverage AI for creative work:
- **Claude** - Content writing, editing
- **Gemini** - Image descriptions, ideas
- **ElevenLabs** - Voiceovers, narration
- **Suno** - Background music, jingles
"@

Set-Content -Path "$workspaceRoot\Projects\Creative\README.md" -Value $creativeReadme

# Music README
$musicReadme = @"
# 🎵 Music Production Projects

This directory contains all your music production projects, samples, and exports.

## Structure

- **Productions** - Active and completed projects
- **Samples** - Sample libraries and sound packs
- **Exports** - Final rendered tracks

## Getting Started

Project structure:
\`\`\`
track-name/
├── project-file.als  (Ableton)
├── stems/
├── samples/
├── notes.md
└── exports/
\`\`\`

## Workflow

1. Start projects in Productions/
2. Organize samples by type
3. Export final mixes to Exports/
4. Document your process in notes.md

## AI Integration

- **Suno** - Generate AI music ideas
- **ElevenLabs** - Create vocals or voice samples
- **Claude** - Song lyrics, metadata
"@

Set-Content -Path "$workspaceRoot\Projects\Music\README.md" -Value $musicReadme

# Apps README
$appsReadme = @"
# 📱 Application Development

This directory contains all your application development projects.

## Structure

- **Web** - Web applications and sites
- **Mobile** - Mobile apps (React Native, Flutter, etc.)
- **Desktop** - Desktop applications

## Getting Started

Standard app structure:
\`\`\`
app-name/
├── README.md
├── src/
├── public/
├── tests/
├── docs/
├── .env.example
└── package.json
\`\`\`

## Development Workflow

1. Plan features
2. Write tests
3. Implement features
4. Review with AI tools
5. Deploy

## AI Tools Integration

- **Copilot** - Code completion
- **Claude** - Architecture review, documentation
- **Codex** - Complex implementations
- MCP Server - Multi-AI collaboration
"@

Set-Content -Path "$workspaceRoot\Projects\Apps\README.md" -Value $appsReadme

Write-Host "README files created for all project categories ✓" -ForegroundColor Gray

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  Phase 3 Complete!                  " -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "VSCode is now configured! ✓" -ForegroundColor Green
Write-Host ""
Write-Host "NEXT STEPS:" -ForegroundColor Cyan
Write-Host "1. Open VSCode" -ForegroundColor White
Write-Host "2. File → Open Workspace from File" -ForegroundColor White
Write-Host "3. Navigate to:" -ForegroundColor White
Write-Host "   D:\Development\Multi-AI-Workspace.code-workspace" -ForegroundColor Yellow
Write-Host "4. Install WSL extensions when prompted" -ForegroundColor White
Write-Host "5. Continue with Ubuntu setup (Phase 4)" -ForegroundColor White
Write-Host ""

$openWorkspace = Read-Host "Open VSCode workspace now? (y/n)"

if ($openWorkspace -eq 'y' -or $openWorkspace -eq 'Y') {
    Write-Host ""
    Write-Host "Opening VSCode workspace..." -ForegroundColor Yellow
    code "$workspaceFile"
    Write-Host ""
    Write-Host "VSCode launched! ✓" -ForegroundColor Green
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "You can open the workspace later from:" -ForegroundColor Yellow
    Write-Host "$workspaceFile" -ForegroundColor White
    Write-Host ""
}

pause
