# iOS App Engineering Governance Skill

A Codex skill for iOS app engineering governance, user-facing copy and feedback, release risk review, SwiftUI performance triage, and public handoff checks.

[中文说明](README.zh-CN.md)

This skill helps Codex reason about lifecycle risks before changing iOS code. It is designed for Swift, SwiftUI, Clean Architecture, MVVM, Xcode build settings, TestFlight/App Store release review, StoreKit, analytics, privacy, local storage, simulator validation, and open-source/public handoff workflows.

## What It Covers

- iOS project bootstrap and `AGENTS.md` project facts
- Clean Architecture, MVVM, Swift type boundaries, protocols, and persistence models
- SwiftUI component governance, navigation performance, AttributeGraph triage, large view boundaries, `AnyView`, and type erasure
- User-facing copy, localization, locale/formatting boundaries, time-zone semantics, error recovery, and accessibility language
- Canvas transform gestures, recognizer coordination, hit-testing, responder-chain behavior, and text-input focus across iOS versions
- Risk-based TDD, test layering, Swift Testing tags, shared Test Plans, XCUITest smoke tests, and release-critical interaction matrices
- iOS version compatibility adapters and simulator runtime validation strategy
- StoreKit, backend API, analytics, push notifications, cloud identity, privacy, and release gates
- TestFlight/App Store release review and public/open-source cleanup checks

## Install

Clone this repository and copy the skill folder into your Codex skills directory:

```bash
git clone git@github.com:hachinekooo/ios-app-engineering-governance.git
mkdir -p ~/.codex/skills
cp -R ios-app-engineering-governance/ios-app-engineering-governance ~/.codex/skills/
```

Restart Codex or reload skills if your environment requires it.

You can also use the bundled sync script:

```bash
./scripts/sync-to-local.sh
```

The sync scripts use `${CODEX_HOME:-$HOME/.codex}` as the Codex home directory. They are POSIX shell scripts for macOS, Linux, WSL, or Git Bash. Native Windows PowerShell users can use WSL/Git Bash, or manually copy the skill folder into `%USERPROFILE%\.codex\skills\ios-app-engineering-governance`.

## Usage

Ask Codex to use the skill when reviewing or changing an iOS project:

```text
Use $ios-app-engineering-governance to review this iOS app before release.
```

```text
Use $ios-app-engineering-governance to check SwiftUI navigation performance and simulator validation risk.
```

```text
Use $ios-app-engineering-governance to prepare this iOS repository for public handoff.
```

## Skill Layout

```text
ios-app-engineering-governance/
├── SKILL.md
├── agents/openai.yaml
└── references/*.md
```

`SKILL.md` stays concise and routes Codex to focused reference files only when needed. The references are intentionally topic-sized, so agents can load the minimum context required for a task.

## Optional SwiftUI Pro Review

This skill can coordinate with [SwiftUI Pro](https://github.com/twostraws/SwiftUI-Agent-Skill) when the user explicitly requests an external SwiftUI-focused second opinion. The governance skill remains authoritative for project facts, business contracts, architecture, compatibility, persistence, testing, and release risk; SwiftUI Pro contributes only specialist API, view, state-flow, performance, and accessibility guidance.

For Codex, set the installed SwiftUI Pro runtime manifest at
`${CODEX_HOME:-$HOME/.codex}/skills/swiftui-pro/agents/openai.yaml` to explicit-only:

```yaml
policy:
  allow_implicit_invocation: false
```

After installation or upgrade, verify that Codex registers exactly one `swiftui-pro` entry, that its `SKILL.md` matches
the reviewed version, and that its declared references are real readable files rather than stale nested placeholders.
The reviewed upstream baseline is SwiftUI Pro `1.1.0`. See
[`swiftui-specialist-review-orchestration.md`](ios-app-engineering-governance/references/swiftui-specialist-review-orchestration.md)
for precedence, applicability filters, and upgrade checks.

## Optional Independent Review Governance

For release-critical changes, production incidents, cross-domain governance, or explicitly requested multi-agent review chains,
this skill can coordinate with
[`agent-review-governance`](https://github.com/hachinekooo/agent-review-governance). The external skill owns reviewer
independence, closure, fresh-review, and arbitration mechanics; this iOS skill remains authoritative for project facts,
business contracts, Apple platform rules, persistence compatibility, testing, and release evidence. See
[`agent-review-governance-orchestration.md`](ios-app-engineering-governance/references/agent-review-governance-orchestration.md).

## Maintenance Workflow

Treat this repository as the long-term source of truth. If you edit the skill in this repository first, sync it into your local Codex runtime:

```bash
./scripts/sync-to-local.sh
```

If Codex edits the runtime copy first, pull it back into this repository before committing and pushing:

```bash
./scripts/sync-from-local.sh
git status
git add .
git commit -m "Update skill"
git push
```

See [AGENTS.md](AGENTS.md) for the full maintenance policy.

## Public Safety

The skill is written as reusable governance guidance. It should not contain private endpoints, tokens, project IDs, internal repository names, App Store Connect private details, or one-off project incident notes.

Before publishing a fork or modified copy, scan for private terms and secrets:

```bash
rg -n "token|secret|password|private key|endpoint|project ID|App Store Connect|internal repo" .
```

## License

MIT License. See [LICENSE](LICENSE).

## Support

If this skill helps your iOS engineering workflow, you can support its maintenance.

- PayPal: [paypal.me/hachinekooo](https://paypal.me/hachinekooo)
- Email: [hachineko@yeah.net](mailto:hachineko@yeah.net)
