# Multi-agent CLI setup (Context Mode)

This directory installs the **official local Context Mode OSS plugin** for supported coding-agent CLIs detected on your Windows machine. It does not install software on GitHub-hosted infrastructure, grant model subscriptions, or create API keys.

- Upstream project: https://github.com/mksglu/context-mode
- Official install guide: https://github.com/mksglu/context-mode/blob/main/install.md

## Windows setup

1. Install the agent CLIs you want to use (for example, OpenCode and Codex).
2. Open PowerShell at the root of this repository.
3. Run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\multi-ai-cli\install-context-mode.ps1
```

The script detects installed agent commands, selects the documented OpenCode install path by major version, installs the Context Mode npm helper where required, configures Codex/OpenCode hooks, and runs the available doctor checks. Review the script before running it.

## Supported agents

| Agent | Setup performed by the script |
|---|---|
| Claude Code | Context Mode marketplace + plugin |
| Codex CLI | Marketplace + plugin; npm helper; trusted hooks via `context-mode setup --agents codex` |
| OpenCode 1.x (including 1.19) | `opencode plugin context-mode --global`; npm helper and agent setup |
| OpenCode 2.x | `opencode plugin add context-mode`; npm helper and agent setup |
| Gemini CLI | Context Mode extension |
| Qwen Code | Context Mode extension |
| Pi | npm plugin |
| OMP | plugin |
| ZCode | marketplace + plugin |
| GitHub Copilot CLI | npm helper + agent setup |
| Kiro | npm helper + agent setup |
| VS Code Copilot | npm helper + agent setup |

## Verify

For Codex:

```powershell
context-mode doctor --agents codex
codex mcp list
```

For OpenCode:

```powershell
context-mode doctor --agents opencode
```

Restart the agents after setup. Codex may ask you to trust/approve the Context Mode hooks. OpenCode's documented install command differs between 1.x and 2.x; do not interchange them.

## Security and scope

- This is the local open-source plugin, not the separate Private AI Gateway.
- Do not run `npx @context-mode/cli` for this setup.
- Never commit API keys, tokens, credentials, local agent settings, or generated indexes.
- The script runs on the Windows PC where it is launched. Committing these files to GitHub does not install anything on that PC.
- The upstream guide documents backups for setup changes; inspect prompts and doctor output before relying on the installation.
