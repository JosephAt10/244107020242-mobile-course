# Week 15: Secure Mobile Development

## Objectives and scope

This week reviews the Offline Notes Flutter application against the OWASP Mobile Top 10 (2024), models threats, hardens Android network and release settings, verifies endpoint policy, and records privacy and residual risks. The work is scoped to the Week 15 app in this folder; no third-party service was scanned or tested.

## Threat model and review

- [Threat model](docs/threat-model.md): assets, threats, current controls, and initial risk levels.
- [Security review](docs/security-review.md): findings, evidence, impact, fixes, and verification methods.
- [Risk register](docs/risk-register.md): residual risks and explicit acceptance decisions.
- [AI review record](docs/ai-review.md): redacted prompt, findings checked against source, rejected suggestions, and decisions.

## Implemented hardening

- Android disables backup and cleartext traffic, and trusts only system certificate authorities.
- The network helper accepts HTTPS only for explicitly allowed hosts and rejects user information in endpoint URLs. The app applies it to the JSONPlaceholder posts endpoint and the Gemini endpoint.
- Local `.env` and Android signing files are ignored by Git. The Android release build no longer uses the debug signing key.
- Gemini API keys continue to be held by `flutter_secure_storage`; the settings screen masks key entry and the AI screen warns users not to submit sensitive information.

## Scope and limits

The app calls Gemini directly with a user-provided API key. Secure storage protects the saved value at rest using the platform storage mechanism, but a key used by a mobile client can still be recovered from a compromised device or runtime. This is suitable only as a controlled learning demo. A production deployment needs a backend proxy, scoped server-side credentials, quotas, and key rotation. No certificate pins were added because the app does not own either remote service or its certificate lifecycle; system TLS validation remains enabled. No claim is made that this review proves the app or backend secure.

## Verification

The endpoint allowlist has unit tests for accepted HTTPS and rejected HTTP, unknown hosts, and user information. Android XML settings and Git ignore rules were checked in source. The exact local command results and any environment limitation are recorded in [Security review](docs/security-review.md).

Run from this folder:

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
flutter pub deps --style=compact
```

Dependency findings must be reviewed against package provenance, maintenance, license, and advisory data before upgrading. Do not upload real keys, user data, or unredacted logs to AI services. The workflow under `.github/workflows/week15-security.yml` runs the project checks and OSV dependency scan on Week 15 changes.

## Evidence screenshots

The images below were captured from the actual project files, terminal output, and GitHub Actions run. No check result was fabricated, and the images contain no API keys, credentials, note contents, personal data, or device identifiers.

### 1. Project structure

VS Code Explorer with the Week 15 folder, `docs/` files, tests, and `screenshots/` folder.

![VS Code Explorer showing the Week 15 project structure](screenshots/01-project-tree.png)

### 2. Threat model

The threat model table lists assets, threat actors and misuse, attack paths, existing controls, and initial risk.

![Threat model table with assets, threats, controls, and initial risks](screenshots/02-threat-model.png)

### 3. Security review

The security review records findings, evidence, impact, mitigations, and verification status.

![Security review findings table with impact, mitigations, and status](screenshots/03-security-review.png)

### 4. Residual risk register

The register records accepted residual risks and the reasons and review triggers for each decision.

![Residual risk register with accepted risks and justifications](screenshots/04-risk-register.png)

### 5. Code evidence

Android backup and cleartext settings, the HTTPS endpoint policy, the release signing change, and the secret ignore rules.

![Code evidence for Android networking, HTTPS policy, release signing, and .gitignore](screenshots/05-code-evidence.png)

### 6. Local Flutter verification

Formatting, analysis, and the full test suite completed with exit code 0; all 27 tests passed.

![Terminal showing successful Flutter format, analyze, and test checks](screenshots/06-terminal-checks.png)

### 7. GitHub Actions

The Week 15 workflow reports the Flutter checks and the OSV dependency scan.

![GitHub Actions results for the Week 15 Flutter checks and OSV scan](screenshots/07-github-actions.png)

### 8. AI review record

The AI review record shows the redacted prompt, the hypotheses checked against source, and the decision to reject certificate pinning for third-party services.

![AI security review record with verification notes and rejected certificate pinning](screenshots/08-ai-review.png)

## References

- Course material: Week 15 slides, *Secure Mobile Development* (English).
- [OWASP Mobile Top 10 (2024)](https://owasp.org/projects/mobile-top-10/)
- [OWASP MASVS](https://mas.owasp.org/MASVS/) and [OWASP MASTG](https://mas.owasp.org/MASTG/)
- [Flutter security guidance](https://docs.flutter.dev/security)
- [`flutter_secure_storage` package documentation](https://pub.dev/packages/flutter_secure_storage)
- [Android Network Security Configuration](https://developer.android.com/privacy-and-security/security-config)
- [Indonesia Law No. 27 of 2022 on Personal Data Protection](https://peraturan.bpk.go.id/Details/229798/uu-no-27-tahun-2022)
- [MobSF project](https://github.com/MobSF/Mobile-Security-Framework-MobSF) (optional; not run for this review)
- [OSV Scanner](https://github.com/google/osv-scanner) (configured in CI; no scan result is claimed until the workflow runs)
