# Installs the official Context Mode OSS plugin only for agent CLIs detected on this Windows machine.
# Review upstream instructions: https://github.com/mksglu/context-mode/blob/main/install.md
$ErrorActionPreference = "Continue"

function Has-Command([string]$Name) {
  return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

$installed = @()
$npmNeeded = $false

if (Has-Command "claude") {
  Write-Host "Configuring Claude Code..."
  claude plugin marketplace add mksglu/context-mode
  if ($LASTEXITCODE -eq 0) { claude plugin install "context-mode@context-mode" }
  $installed += "Claude Code"
}
if (Has-Command "codex") {
  Write-Host "Configuring Codex..."
  codex plugin marketplace add mksglu/context-mode
  if ($LASTEXITCODE -eq 0) { codex plugin add "context-mode@context-mode" }
  $npmNeeded = $true
  $installed += "Codex"
}
if (Has-Command "gemini") {
  Write-Host "Configuring Gemini CLI..."
  gemini extensions install "https://github.com/mksglu/context-mode"
  $installed += "Gemini CLI"
}
if (Has-Command "qwen") {
  Write-Host "Configuring Qwen Code..."
  qwen extensions install "https://github.com/mksglu/context-mode:context-mode"
  $installed += "Qwen Code"
}
if (Has-Command "pi") {
  Write-Host "Configuring Pi..."
  pi install "npm:context-mode"
  $installed += "Pi"
}
if (Has-Command "omp") {
  Write-Host "Configuring OMP..."
  omp plugin install context-mode
  $installed += "OMP"
}
if (Has-Command "opencode") {
  Write-Host "Configuring OpenCode..."
  opencode plugin add context-mode
  $installed += "OpenCode"
}
if (Has-Command "zcode") {
  Write-Host "Configuring ZCode..."
  zcode plugins marketplace add mksglu/context-mode
  if ($LASTEXITCODE -eq 0) { zcode plugins install "context-mode@context-mode" }
  $installed += "ZCode"
}
if (Has-Command "copilot") {
  $npmNeeded = $true
  $installed += "GitHub Copilot CLI"
}
if (Has-Command "kiro") {
  $npmNeeded = $true
  $installed += "Kiro"
}
if (Has-Command "code") {
  $npmNeeded = $true
  $installed += "VS Code (Copilot)"
}

if ($npmNeeded) {
  if (-not (Has-Command "npm")) {
    Write-Warning "npm is required for Codex hooks, Copilot CLI, Kiro, or VS Code setup, but was not found."
  } else {
    npm install --global context-mode
    if ($LASTEXITCODE -eq 0) {
      if (Has-Command "codex") { context-mode setup --agents codex }
      if (Has-Command "copilot") { context-mode setup --agents copilot-cli }
      if (Has-Command "kiro") { context-mode setup --agents kiro }
      if (Has-Command "code") { context-mode setup --agents vscode }
    }
  }
}

if ($installed.Count -eq 0) {
  Write-Host "No supported agent CLI was detected. Install an agent first, then rerun this script."
} else {
  Write-Host ""
  Write-Host "Detected/configured targets: $($installed -join ', ')"
  Write-Host "Restart the relevant agents and verify each installation against the upstream guide."
}
