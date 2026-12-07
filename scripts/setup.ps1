<#
.SYNOPSIS
    One-command setup for security-audit-skill (security-audit-engineer).
.DESCRIPTION
    1. Installs security-audit-engineer into Antigravity (~/.agents/skills) and detected agents.
    2. Installs required AppSec CLI tools via winget + uv (Trivy, Gitleaks, OSV-Scanner, Semgrep).
    3. Sets up REA (rea-agents) and registers semgrep, chrome-devtools-mcp, and rea MCPs (with backup).
    4. Runs verify-tools.ps1 to confirm readiness.
#>
[CmdletBinding()]
param(
    [switch]$AllClients,
    [switch]$SkipTools,
    [switch]$SkipRea,
    [switch]$DryRun
)

$ErrorActionPreference = "Continue"
$SkillName = "security-audit-engineer"
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path

$nodeDir = Join-Path $env:LOCALAPPDATA "Programs\nodejs"
$npmBin  = Join-Path $env:APPDATA "npm"
$localBin = Join-Path $env:USERPROFILE ".local\bin"
$env:PATH = "$localBin;$npmBin;$nodeDir;" + [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")

function Copy-CleanSkill {
    param([string]$Source, [string]$Dest)
    if ($DryRun) {
        Write-Host "  [DRY-RUN] Would install skill -> $Dest" -ForegroundColor Yellow
        return
    }
    if (Test-Path $Dest) { Remove-Item -Recurse -Force $Dest }
    New-Item -ItemType Directory -Force -Path $Dest | Out-Null
    Get-ChildItem -Path $Source -Force | Where-Object { $_.Name -ne ".git" } | ForEach-Object {
        Copy-Item -Path $_.FullName -Destination (Join-Path $Dest $_.Name) -Recurse -Force
    }
    Write-Host "  [INSTALLED] $Dest" -ForegroundColor Green
}

function Ensure-WingetPackage {
    param([string]$CommandName, [string]$WingetId)
    if (Get-Command $CommandName -ErrorAction SilentlyContinue) {
        Write-Host ("  [OK] $CommandName already installed") -ForegroundColor Green
        return
    }
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Write-Host "  [WARN] $CommandName missing and winget unavailable. Install $WingetId manually." -ForegroundColor Yellow
        return
    }
    if ($DryRun) {
        Write-Host "  [DRY-RUN] Would install $WingetId via winget" -ForegroundColor Yellow
        return
    }
    Write-Host "  Installing $WingetId..." -ForegroundColor Cyan
    winget install -e --id $WingetId --accept-source-agreements --accept-package-agreements
}

Write-Host "=== 1. Installing Skill ($SkillName) ===" -ForegroundColor Cyan
$candidates = @(
    @{ Name = "Antigravity / Universal"; Root = (Join-Path $env:USERPROFILE ".agents"); Always = $true },
    @{ Name = "Claude Code";             Root = (Join-Path $env:USERPROFILE ".claude"); Always = $false },
    @{ Name = "Cursor";                  Root = (Join-Path $env:USERPROFILE ".cursor"); Always = $false },
    @{ Name = "OpenAI Codex";            Root = (Join-Path $env:USERPROFILE ".codex");  Always = $false }
)
foreach ($c in $candidates) {
    if ($AllClients -or $c.Always -or (Test-Path $c.Root)) {
        $dest = Join-Path (Join-Path $c.Root "skills") $SkillName
        Copy-CleanSkill -Source $RepoRoot -Dest $dest
    }
}

if (-not $SkipTools) {
    Write-Host "`n=== 2. Installing AppSec CLI Tools ===" -ForegroundColor Cyan
    Ensure-WingetPackage -CommandName "node"        -WingetId "OpenJS.NodeJS.LTS"
    Ensure-WingetPackage -CommandName "trivy"       -WingetId "AquaSecurity.Trivy"
    Ensure-WingetPackage -CommandName "gitleaks"    -WingetId "Gitleaks.Gitleaks"
    Ensure-WingetPackage -CommandName "osv-scanner" -WingetId "Google.OSVScanner"
    Ensure-WingetPackage -CommandName "uv"          -WingetId "astral-sh.uv"

    # Refresh PATH after potential installs
    $env:PATH = "$localBin;$npmBin;$nodeDir;" + [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")

    if (-not (Get-Command semgrep -ErrorAction SilentlyContinue)) {
        if (Get-Command uv -ErrorAction SilentlyContinue) {
            if ($DryRun) {
                Write-Host "  [DRY-RUN] Would run: uv tool install semgrep" -ForegroundColor Yellow
            } else {
                Write-Host "  Installing Semgrep via uv..." -ForegroundColor Cyan
                uv tool install semgrep
            }
        }
    } else {
        Write-Host "  [OK] semgrep already installed" -ForegroundColor Green
    }

    if (-not $SkipRea) {
        Write-Host "`n=== 3. Installing & Configuring REA (rea-agents) ===" -ForegroundColor Cyan
        if (-not (Get-Command rea -ErrorAction SilentlyContinue)) {
            if (Get-Command npm -ErrorAction SilentlyContinue) {
                if ($DryRun) {
                    Write-Host "  [DRY-RUN] Would run: npm install -g rea-agents@latest && rea setup --yes" -ForegroundColor Yellow
                } else {
                    Write-Host "  Installing rea-agents globally via npm..." -ForegroundColor Cyan
                    npm install -g rea-agents@latest
                    $env:PATH = "$npmBin;$env:PATH"
                }
            } else {
                Write-Host "  [WARN] npm not found; skipping rea-agents install." -ForegroundColor Yellow
            }
        } else {
            Write-Host "  [OK] rea CLI already installed" -ForegroundColor Green
        }

        if (-not $DryRun -and (Get-Command rea -ErrorAction SilentlyContinue)) {
            rea setup --yes
        }
    }

    Write-Host "`n=== 4. Registering MCP Servers (Antigravity) ===" -ForegroundColor Cyan
    $mcpPath = Join-Path $env:USERPROFILE ".gemini\config\mcp_config.json"
    if (-not $DryRun) {
        New-Item -ItemType Directory -Force -Path (Split-Path $mcpPath -Parent) | Out-Null
        if (Test-Path $mcpPath) {
            Copy-Item -Path $mcpPath -Destination "$mcpPath.bak" -Force
            $cfg = Get-Content $mcpPath -Raw | ConvertFrom-Json
        } else {
            $cfg = [pscustomobject]@{ mcpServers = [pscustomobject]@{} }
        }
        if (-not $cfg.mcpServers) { $cfg | Add-Member -NotePropertyName mcpServers -NotePropertyValue ([pscustomobject]@{}) -Force }

        $semgrepExe = (Get-Command semgrep -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -ErrorAction SilentlyContinue)
        if (-not $semgrepExe) { $semgrepExe = "semgrep" }

        $desired = @{
            "semgrep"             = [pscustomobject]@{ command = $semgrepExe; args = @("mcp", "-t", "stdio") }
            "chrome-devtools-mcp" = [pscustomobject]@{ command = "npx"; args = @("-y", "chrome-devtools-mcp@latest") }
        }
        if (-not $SkipRea -and -not ($cfg.mcpServers.PSObject.Properties.Name -contains "rea")) {
            $desired["rea"] = [pscustomobject]@{ command = "npx"; args = @("-y", "rea-agents@latest", "mcp") }
        }

        $changed = $false
        foreach ($k in $desired.Keys) {
            if (-not ($cfg.mcpServers.PSObject.Properties.Name -contains $k)) {
                $cfg.mcpServers | Add-Member -NotePropertyName $k -NotePropertyValue $desired[$k] -Force
                Write-Host "  [ADDED] MCP $k -> $mcpPath" -ForegroundColor Green
                $changed = $true
            } else {
                Write-Host "  [OK] MCP $k already configured" -ForegroundColor Green
            }
        }
        if ($changed) {
            $cfg | ConvertTo-Json -Depth 10 | Set-Content -Path $mcpPath -Encoding UTF8
        }
    } else {
        Write-Host "  [DRY-RUN] Would merge semgrep, chrome-devtools-mcp (and rea if needed) into $mcpPath" -ForegroundColor Yellow
    }

    Write-Host "`n=== 5. Verifying Tools ===" -ForegroundColor Cyan
    if (-not $DryRun) {
        & (Join-Path $PSScriptRoot "verify-tools.ps1")
    }
}

Write-Host "`nSetup complete! Activate by asking your agent to use 'security-audit-engineer'." -ForegroundColor Cyan
