# Installs the official Context Mode v2 OSS plugin for supported agent CLIs on Windows.
# Upstream: https://github.com/mksglu/context-mode/blob/main/docs/install/README.md
$ErrorActionPreference = "Continue"

$MinimumNodeMajor = 24
$MinimumNodeMinor = 15

function Has-Command([string]$Name) {
  return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

function Run-Step([string]$Label, [scriptblock]$Command) {
  Write-Host ">> $Label"
  $global:LASTEXITCODE = 0
  & $Command
  $code = $LASTEXITCODE
  if ($code -ne 0) {
    Write-Warning "$Label failed (exit $code)."
    return $false
  }
  return $true
}

function Get-CommandVersion([string]$CommandName) {
  try { return ((& $CommandName --version 2>&1 | Out-String).Trim()) }
  catch { return "" }
}

$detected = [System.Collections.Generic.List[string]]::new()
$npmAgents = [System.Collections.Generic.List[string]]::new()
$needsNpmHelper = $false
$openCodeVerifyMode = ""

# Context Mode v2 requires Node.js >= 24.15.0. Windows shell tools also require Git for Windows.
$nodeReady = $false
if (Has-Command "node") {
  $nodeVersion = Get-CommandVersion "node"
  if ($nodeVersion -match 'v?(\d+)\.(\d+)\.(\d+)') {
    $nodeMajor = [int]$Matches[1]
    $nodeMinor = [int]$Matches[2]
    $nodeReady = ($nodeMajor -gt $MinimumNodeMajor) -or
      ($nodeMajor -eq $MinimumNodeMajor -and $nodeMinor -ge $MinimumNodeMinor)
  }
  if (-not $nodeReady) {
    Write-Warning "Context Mode v2 requires Node.js 24.15.0 or later. Detected: $nodeVersion. Update Node.js before installing or running Context Mode."
  }
} else {
  Write-Warning "Node.js was not found. Context Mode v2 requires Node.js 24.15.0 or later."
}

$gitBashReady = $false
if (Has-Command "git") {
  $gitBash = (& git --exec-path 2>$null | Select-Object -First 1)
  if ($gitBash) {
    $candidate = Join-Path (Split-Path $gitBash -Parent) "bin\bash.exe"
    $gitBashReady = (Test-Path $candidate)
  }
}
if (-not $gitBashReady) {
  Write-Warning "Git for Windows with Git Bash was not detected. Context Mode shell tools may fail on Windows."
}

# Native plugin/extension installs.
if (Has-Command "claude") {
  $detected.Add("Claude Code")
  if (Run-Step "Add Context Mode marketplace to Claude Code" { claude plugin marketplace add mksglu/context-mode }) {
    Run-Step "Install Context Mode in Claude Code" { claude plugin install "context-mode@context-mode" } | Out-Null
  }
}

if (Has-Command "codex") {
  $detected.Add("Codex CLI")
  $needsNpmHelper = $true
  $npmAgents.Add("codex")
  if (Run-Step "Add Context Mode marketplace to Codex" { codex plugin marketplace add mksglu/context-mode }) {
    Run-Step "Install Context Mode in Codex" { codex plugin add "context-mode@context-mode" } | Out-Null
  }
}

if (Has-Command "gemini") {
  $detected.Add("Gemini CLI")
  Run-Step "Install Context Mode in Gemini CLI" { gemini extensions install "https://github.com/mksglu/context-mode" } | Out-Null
}

if (Has-Command "qwen") {
  $detected.Add("Qwen Code")
  Run-Step "Install Context Mode in Qwen Code" { qwen extensions install "https://github.com/mksglu/context-mode:context-mode" } | Out-Null
}

if (Has-Command "pi") {
  $detected.Add("Pi")
  Run-Step "Install Context Mode in Pi" { pi install "npm:context-mode" } | Out-Null
}

if (Has-Command "omp") {
  $detected.Add("OMP")
  Run-Step "Install Context Mode in OMP" { omp plugin install context-mode } | Out-Null
}

if (Has-Command "opencode") {
  $detected.Add("OpenCode")
  $openCodeVersion = Get-CommandVersion "opencode"
  $openCodeMajor = -1
  $openCodeMinor = -1
  if ($openCodeVersion -match 'v?(\d+)\.(\d+)\.(\d+)') {
    $openCodeMajor = [int]$Matches[1]
    $openCodeMinor = [int]$Matches[2]
  }

  if ($openCodeMajor -ge 2) {
    Run-Step "Install Context Mode in OpenCode 2.x" { opencode plugin add context-mode } | Out-Null
    $openCodeVerifyMode = "standalone"
  } elseif ($openCodeMajor -eq 1 -and $openCodeMinor -eq 19) {
    Run-Step "Install Context Mode in OpenCode 1.19" { opencode plugin context-mode --global } | Out-Null
    $openCodeVerifyMode = "pure"
  } else {
    Write-Warning "OpenCode version '$openCodeVersion' is not covered by the upstream install instructions (2.x or 1.19). No version-specific install command was run."
  }
}

if (Has-Command "copilot") {
  $detected.Add("GitHub Copilot CLI")
  $needsNpmHelper = $true
  $npmAgents.Add("copilot-cli")
}

if (Has-Command "kiro") {
  $detected.Add("Kiro")
  $needsNpmHelper = $true
  $npmAgents.Add("kiro")
}

if (Has-Command "code") {
  $detected.Add("VS Code (Copilot)")
  $needsNpmHelper = $true
  $npmAgents.Add("vscode")
}

if (Has-Command "zcode") {
  $detected.Add("ZCode")
  if (Run-Step "Add Context Mode marketplace to ZCode" { zcode plugins marketplace add mksglu/context-mode }) {
    Run-Step "Install Context Mode in ZCode" { zcode plugins install "context-mode@context-mode" } | Out-Null
  }
}

# The npm helper is required for Codex hook trust and for Copilot CLI, Kiro and VS Code setup.
# OpenCode owns its hooks inside the native plugin; do not run the generic setup route for it.
if ($needsNpmHelper) {
  if (-not (Has-Command "npm")) {
    Write-Warning "npm is required for Codex/Copilot/Kiro/VS Code setup, but was not found."
  } elseif (-not $nodeReady) {
    Write-Warning "Skipped npm helper and hook setup because Node.js 24.15.0+ is required."
  } else {
    if (Run-Step "Install/update the Context Mode CLI package" { npm install --global context-mode }) {
      foreach ($agent in ($npmAgents | Select-Object -Unique)) {
        Run-Step "Configure Context Mode for $agent" { context-mode setup --agents $agent } | Out-Null
      }
    }
  }
}

Write-Host ""
if ($detected.Count -eq 0) {
  Write-Host "No supported agent CLI was detected. Install an agent first, then rerun this script."
} else {
  Write-Host "Detected agents: $($detected -join ', ')"

  if (Has-Command "context-mode" -and $nodeReady) {
    foreach ($agent in ($npmAgents | Select-Object -Unique)) {
      Run-Step "Verify Context Mode for $agent" { context-mode doctor --agents $agent } | Out-Null
    }
  }

  if ($detected.Contains("OpenCode") -and $openCodeVerifyMode -eq "standalone") {
    Run-Step "Verify Context Mode in OpenCode 2.x" { opencode mcp list --standalone } | Out-Null
  } elseif ($detected.Contains("OpenCode") -and $openCodeVerifyMode -eq "pure") {
    Run-Step "Verify Context Mode in OpenCode 1.19" { opencode mcp list --pure } | Out-Null
  }

  Write-Host "Restart each configured agent after installation or update."
  Write-Host "In Codex, approve/trust the Context Mode hooks when prompted."
  Write-Host "In supported agents, run /ctx-doctor for the in-agent diagnostic."
}

Write-Host ""
Write-Host "No credentials or API keys are requested or written by this installer."
