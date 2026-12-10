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

The `screenshots/` folder is reserved for redacted, genuine evidence captured by the student. Do not include API keys, note contents, email addresses, or personal device identifiers.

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
