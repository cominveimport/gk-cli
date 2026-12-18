# Multi-agent CLI setup (Context Mode)

This directory documents and automates the **local Context Mode OSS plugin** for supported coding agents. It does not install software on GitHub-hosted infrastructure or grant model subscriptions, API keys, or paid access.

Upstream: https://github.com/mksglu/context-mode  
Official install guide: https://github.com/mksglu/context-mode/blob/main/install.md

## Windows quick setup

1. Install the coding-agent CLIs you actually use.
2. Open PowerShell in this repository.
3. Run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\multi-ai-cli\install-context-mode.ps1
```

The script checks which agent commands are already installed and configures Context Mode only for those agents. Review the script before running it. It does not request or store API keys.

## Supported agents

| Agent | Official install command |
|---|---|
| Claude Code | `claude plugin marketplace add mksglu/context-mode` then `claude plugin install context-mode@context-mode` |
| Codex | `codex plugin marketplace add mksglu/context-mode` then `codex plugin add context-mode@context-mode`; trust hooks with `npm i -g context-mode` and `context-mode setup --agents codex` |
| Gemini CLI | `gemini extensions install https://github.com/mksglu/context-mode` |
| Qwen Code | `qwen extensions install https://github.com/mksglu/context-mode:context-mode` |
| Pi | `pi install npm:context-mode` |
| OMP | `omp plugin install context-mode` |
| OpenCode | `opencode plugin add context-mode` |
| ZCode | `zcode plugins marketplace add mksglu/context-mode` then `zcode plugins install context-mode@context-mode` |
| GitHub Copilot CLI | `npm i -g context-mode` then `context-mode setup --agents copilot-cli` |
| Kiro | `npm i -g context-mode` then `context-mode setup --agents kiro` |
| VS Code Copilot | `npm i -g context-mode` then `context-mode setup --agents vscode` |

## Important boundaries

- This is the local open-source plugin, not the separate Private AI Gateway.
- Do not run `npx @context-mode/cli` for this setup.
- Never commit API keys, tokens, credentials, local agent settings, or generated indexes.
- Restart each agent after installation and verify using its official Context Mode guide.
- Installing this repository's files in GitHub does not install the plugin on a personal Windows PC. Run the PowerShell script locally to do that.
