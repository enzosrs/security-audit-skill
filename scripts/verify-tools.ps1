# Portable Tool & MCP Preflight Check (PowerShell)
$ErrorActionPreference = "Continue"

$nodeDir = Join-Path $env:LOCALAPPDATA "Programs\nodejs"
$npmBin = Join-Path $env:APPDATA "npm"
$localBin = Join-Path $env:USERPROFILE ".local\bin"
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$machinePath = [Environment]::GetEnvironmentVariable("Path", "Machine")
$env:PATH = "$localBin;$npmBin;$nodeDir;$machinePath;$userPath"

Write-Host "=== 1. CLI Scanners & Runtimes ===" -ForegroundColor Cyan
@("node", "npm", "git", "trivy", "gitleaks", "osv-scanner", "uv", "semgrep", "rea") | ForEach-Object {
    $cmd = Get-Command $_ -ErrorAction SilentlyContinue
    if ($cmd) {
        Write-Host ("  [OK] {0,-12} -> {1}" -f $_, $cmd.Source) -ForegroundColor Green
    } else {
        Write-Host ("  [MISSING] {0}" -f $_) -ForegroundColor Yellow
    }
}

Write-Host "`n=== 2. REA Readiness Check ===" -ForegroundColor Cyan
$reaCmd = Get-Command rea -ErrorAction SilentlyContinue
if ($reaCmd) {
    & rea doctor --json
} elseif (Get-Command npx -ErrorAction SilentlyContinue) {
    Write-Host "  Running: npx -y rea-agents@latest doctor --json" -ForegroundColor Gray
    & npx -y rea-agents@latest doctor --json
} else {
    Write-Host "  [MISSING] Node.js / npx required for rea-agents" -ForegroundColor Red
}
