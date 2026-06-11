# iOS App Engineering Governance Skill

A Codex skill for iOS app engineering governance, release risk review, SwiftUI performance triage, and public handoff checks.

This skill helps Codex reason about lifecycle risks before changing iOS code. It is designed for Swift, SwiftUI, Clean Architecture, MVVM, Xcode build settings, TestFlight/App Store release review, StoreKit, analytics, privacy, local storage, simulator validation, and open-source/public handoff workflows.

## What It Covers

- iOS project bootstrap and `AGENTS.md` project facts
- Clean Architecture, MVVM, Swift type boundaries, protocols, and persistence models
- SwiftUI component governance, navigation performance, AttributeGraph triage, large view boundaries, `AnyView`, and type erasure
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

### International

- PayPal: [paypal.me/hachinekooo](https://paypal.me/hachinekooo)
- Email: [hachineko@yeah.net](mailto:hachineko@yeah.net)

### Mainland China

You can support via WeChat Pay or Alipay. You can also scan the WeChat QR code for direct contact.

<table>
  <tr>
    <td align="center">
      <img src="img/wechat-pay.jpg" width="220" alt="WeChat Pay QR code"><br>
      WeChat Pay
    </td>
    <td align="center">
      <img src="img/alipay.jpg" width="220" alt="Alipay QR code"><br>
      Alipay
    </td>
    <td align="center">
      <img src="img/wechat-qr.jpg" width="220" alt="WeChat contact QR code"><br>
      WeChat Contact
    </td>
  </tr>
</table>
