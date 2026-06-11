# AGENTS.md

## Repository Purpose

This repository publishes the `ios-app-engineering-governance` Codex skill. The repository root contains public project files such as `README.md`, `LICENSE`, `.github/FUNDING.yml`, images, and maintenance scripts. The runtime skill package is the `ios-app-engineering-governance/` directory.

## Source Of Truth

- Treat this repository as the durable source of truth.
- Keep the skill package itself limited to `SKILL.md`, `agents/`, and `references/`.
- Do not place repository docs, funding files, screenshots, or maintenance scripts inside the skill package.

## Local Codex Runtime Sync

Codex normally loads skills from:

```bash
${CODEX_HOME:-$HOME/.codex}/skills/ios-app-engineering-governance
```

When edits are made in the local Codex runtime first, sync them back before committing:

```bash
./scripts/sync-from-local.sh
git status
git add .
git commit -m "Update skill"
git push
```

When edits are made in this repository first, install them into the local Codex runtime:

```bash
./scripts/sync-to-local.sh
```

## Platform Notes

- The bundled scripts are POSIX shell scripts intended for macOS, Linux, WSL, or Git Bash.
- Native Windows PowerShell users should either use WSL/Git Bash or manually copy `ios-app-engineering-governance/` into `%USERPROFILE%\.codex\skills\ios-app-engineering-governance`.
- If a custom Codex home is used, set `CODEX_HOME` before running the scripts.

## Public Safety

- Do not commit private endpoints, tokens, API keys, Apple certificates, provisioning profiles, private App Store Connect details, local logs, archives, or one-off incident details.
- QR/payment images are intentionally public only if they are meant for donation/contact use.
- Keep reference files general and reusable; project-specific runtime requirements belong in each consuming project's own `AGENTS.md`.
