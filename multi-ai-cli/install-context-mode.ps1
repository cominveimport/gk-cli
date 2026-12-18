# Installs the official Context Mode OSS plugin for supported agent CLIs detected on this Windows machine.
# Upstream instructions: https://github.com/mksglu/context-mode/blob/main/install.md
$ErrorActionPreference = "Continue"

function Has-Command([string]$Name) {
  return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

function Run-Step([string]$Label, [scriptblock]$Command) {
  Write-Host ">> $Label"
  & $Command
  if ($LASTEXITCODE -ne 0) {
    Write-Warning "$Label failed (exit $LASTEXITCODE)."
    return $false
  }
  return $true
}

$detected = @()
$npmAgents = @()
$needsContextModeNpm = $false

if (Has-Command "claude") {
  $detected += "Claude Code"
  if (Run-Step "Add Context Mode marketplace to Claude Code" { claude plugin marketplace add mksglu/context-mode }) {
    Run-Step "Install Context Mode in Claude Code" { claude plugin install "context-mode@context-mode" } | Out-Null
  }
}

if (Has-Command "codex") {
  $detected += "Codex"
  $needsContextModeNpm = $true
  if (Run-Step "Add Context Mode marketplace to Codex" { codex plugin marketplace add mksglu/context-mode }) {
    Run-Step "Install Context Mode in Codex" { codex plugin add "context-mode@context-mode" } | Out-Null
  }
  $npmAgents += "codex"
}

if (Has-Command "gemini") {
  $detected += "Gemini CLI"
  Run-Step "Install Context Mode in Gemini CLI" { gemini extensions install "https://github.com/mksglu/context-mode" } | Out-Null
}
if (Has-Command "qwen") {
  $detected += "Qwen Code"
  Run-Step "Install Context Mode in Qwen Code" { qwen extensions install "https://github.com/mksglu/context-mode:context-mode" } | Out-Null
}
if (Has-Command "pi") {
  $detected += "Pi"
  Run-Step "Install Context Mode in Pi" { pi install "npm:context-mode" } | Out-Null
}
if (Has-Command "omp") {
  $detected += "OMP"
  Run-Step "Install Context Mode in OMP" { omp plugin install context-mode } | Out-Null
}

if (Has-Command "opencode") {
  $detected += "OpenCode"
  $needsContextModeNpm = $true
  $versionText = (opencode --version 2>&1 | Out-String).Trim()
  $major = 0
  if ($versionText -match '(?i)(?:v)?(\d+)\.\d+') { $major = [int]$Matches[1] }

  if ($major -eq 1) {
    Write-Host "OpenCode 1.x detected: using the documented 1.19-compatible install route."
    Run-Step "Install Context Mode plugin for OpenCode 1.x" { opencode plugin context-mode --global } | Out-Null
  } elseif ($major -ge 2) {
    Run-Step "Install Context Mode plugin for OpenCode 2.x" { opencode plugin add context-mode } | Out-Null
  } else {
    Write-Warning "Could not identify OpenCode version ('$versionText'). Skipping its version-specific plugin command."
  }
  $npmAgents += "opencode"
}

if (Has-Command "zcode") {
  $detected += "ZCode"
  if (Run-Step "Add Context Mode marketplace to ZCode" { zcode plugins marketplace add mksglu/context-mode }) {
    Run-Step "Install Context Mode in ZCode" { zcode plugins install "context-mode@context-mode" } | Out-Null
  }
}
if (Has-Command "copilot") {
  $detected += "GitHub Copilot CLI"
  $needsContextModeNpm = $true
  $npmAgents += "copilot-cli"
}
if (Has-Command "kiro") {
  $detected += "Kiro"
  $needsContextModeNpm = $true
  $npmAgents += "kiro"
}
if (Has-Command "code") {
  $detected += "VS Code (Copilot)"
  $needsContextModeNpm = $true
  $npmAgents += "vscode"
}

if ($needsContextModeNpm) {
  if (-not (Has-Command "npm")) {
    Write-Warning "npm is required for Codex/OpenCode hooks and some agent setups, but was not found."
  } else {
    if (Run-Step "Install/update the Context Mode CLI package" { npm install --global context-mode }) {
      foreach ($agent in ($npmAgents | Select-Object -Unique)) {
        Run-Step "Configure trusted hooks for $agent" { context-mode setup --agents $agent } | Out-Null
      }
    }
  }
}

if ($detected.Count -eq 0) {
  Write-Host "No supported agent CLI was detected. Install an agent first, then rerun this script."
} else {
  Write-Host ""
  Write-Host "Detected agents: $($detected -join ', ')"
  if (Has-Command "context-mode") {
    foreach ($agent in ($npmAgents | Select-Object -Unique)) {
      Run-Step "Verify Context Mode for $agent" { context-mode doctor --agents $agent } | Out-Null
    }
  }
  Write-Host "Restart the configured agents. For Codex, approve/trust the Context Mode hooks if prompted."
  Write-Host "For OpenCode, verify with: context-mode doctor --agents opencode"
}
