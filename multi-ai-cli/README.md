# Multi-agent CLI setup (Context Mode v2)

This folder contains a Windows PowerShell installer for the official, local Context Mode plugin across supported coding-agent CLIs. It does not install software on GitHub-hosted infrastructure, create API keys, grant model subscriptions, or copy credentials.

- Upstream project: https://github.com/mksglu/context-mode
- Current install guide: https://github.com/mksglu/context-mode/blob/main/docs/install/README.md

## Requirements

- Windows 10/11 with PowerShell.
- Node.js **24.15.0 or later**.
- Git for Windows (Git Bash is required by Context Mode shell tools).
- At least one supported agent CLI installed and available on `PATH`.

Check prerequisites first:

```powershell
node --version
npm --version
git --version
```

## Install

From the root of this repository, run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\multi-ai-cli\install-context-mode.ps1
```

The script detects installed agents, uses their native install commands, applies the npm setup only to agents that need it, and runs available diagnostics. It does not install or update the agent CLIs themselves. Review the script before running it.

## Supported agents

| Agent | Installation route |
|---|---|
| Claude Code | Native Context Mode marketplace/plugin |
| Codex CLI | Native marketplace/plugin + npm helper + trusted hook setup |
| OpenCode 2.x | Native plugin command; plugin owns its hooks |
| OpenCode 1.19 | Legacy documented global plugin command |
| Gemini CLI | Native extension |
| Qwen Code | Native extension |
| Pi | Native npm plugin |
| OMP | Native plugin |
| GitHub Copilot CLI | npm helper + agent setup |
| Kiro | npm helper + agent setup |
| VS Code Copilot | npm helper + agent setup |
| ZCode | Native marketplace/plugin |

OpenCode versions outside the upstream-documented routes (2.x and 1.19) are detected but skipped rather than receiving a guessed command.

## Verify

Codex:

```powershell
context-mode doctor --agents codex
codex plugin list
codex mcp list
```

OpenCode 2.x:

```powershell
opencode mcp list --standalone
```

OpenCode 1.19:

```powershell
opencode mcp list --pure
```

For the other supported agents, use:

```powershell
context-mode doctor
```

Restart each agent after installation or update. In Codex, approve/trust the Context Mode hooks when prompted. Inside supported agents, run `/ctx-doctor` for the in-agent diagnostic.

## Security and scope

- This installs the open-source local plugin, not the separate hosted Context Mode Gateway.
- Do not run `npx @context-mode/cli` for this setup.
- Never commit API keys, access tokens, credentials, local agent settings, or generated indexes.
- The installer does not read, export, or modify login tokens.
- The installer runs on the Windows machine where it is launched. A GitHub commit does not install anything on that machine.
- Context Mode setup backs up files it changes under its own backup directory. Do not delete `~/.context-mode`; it can contain indexes and backups.
- Inspect prompts and diagnostic output before trusting new hooks.
