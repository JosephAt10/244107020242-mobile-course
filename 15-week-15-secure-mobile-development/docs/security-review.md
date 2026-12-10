# Security review and hardening report

## Review method and scope

Reviewed the Week 14 Flutter source, dependency manifest/lockfile, Android manifest and Gradle build file, Git ignore rules, and Week 15 changes. Tests target only the project's helper code. No third-party API, Firebase project, Play Console, rooted device, MobSF, or production backend was scanned or tested.

## Findings and fixes

| ID | Finding and evidence | Impact / initial severity | Mitigation and status | Verification |
| --- | --- | --- | --- | --- |
| SEC-001 | Android manifest did not declare a network security policy. The app uses fixed HTTPS URLs, but a future regression could enable cleartext or trust an unsafe CA. | Traffic interception or modification / Medium | **Fixed:** manifest sets `usesCleartextTraffic=false` and references a network security config that trusts system CAs only. | Inspect merged manifest; endpoint policy tests reject HTTP. Confirm with Android build/device if available. |
| SEC-002 | The app had no HTTPS host allowlist at the request boundary. Gemini and JSONPlaceholder URLs were HTTPS literals in separate clients. | Accidental insecure or unapproved endpoint change / Medium | **Fixed:** `HttpsEndpointPolicy` requires HTTPS, no URL user information, port 443, and an explicitly approved host; both clients apply it. | Unit tests cover valid HTTPS, HTTP rejection, unknown host, and embedded user information. |
| SEC-003 | Android release build inherited Week 14's debug signing configuration. A debug key must not sign an uploaded release. | Build provenance and release trust / High | **Fixed:** removed debug signing from the release build. A proper protected upload key is intentionally not added to source control. | Review `android/app/build.gradle.kts`; verify a release build cannot use a debug key before distribution. No distributable release is claimed. |
| SEC-004 | Local environment and Android signing files were not explicitly excluded by the Week 14 project ignore rules. | Secret exposure in source control / High | **Fixed:** ignore `.env*` except `.env.example`, keystore files, and `key.properties`. | Inspect `.gitignore`; verify with `git check-ignore` for representative filenames. This does not remove secrets already committed in history. |
| SEC-005 | Gemini key is supplied to a mobile client and sent in a request header. Secure storage protects it at rest but cannot hide it from a rooted device, instrumentation, or the running process. | Unauthorized quota use / High | **Open / accepted for the learning demo only:** no production key is embedded; users supply their own key. Use a backend proxy, scoped key, quotas, and rotation before production. | Source review of `SecureApiKeyStore` and request creation. No key value was used in tests or included in this report. |
| SEC-006 | No certificate pins are configured. | A compromised system trust store could permit interception / Low likelihood, High impact | **Accepted:** default TLS validation and Android system trust remain enabled. Pinning an externally operated service without control of certificate rotation risks locking users out. Reassess for an owned API. | Source/config review only; no dynamic TLS interception test was performed. |
| SEC-007 | Notes are stored in SQLite as required for offline notes. App-private storage and disabled Android backup reduce exposure but do not protect data from a compromised/rooted runtime. | Disclosure of notes / Medium | **Accepted for this demo:** no real sensitive data should be used. Production needs a data classification, retention/deletion policy, and a considered encrypted database or server-side design. | Static review only; no database extraction experiment performed. |

## Checks

- Endpoint policy: Dart analyzer reported **No issues found** for `lib/security/https_endpoint_policy.dart`. The `flutter_test` suite in `test/security/https_endpoint_policy_test.dart` covers approved HTTPS, HTTP rejection, unknown-host rejection, and user-info rejection; it passed as part of the full test run.
- Dart formatting: `dart format --output=none --set-exit-if-changed .` processed 37 files and reported **0 changed**; exit code 0.
- Flutter checks: `flutter pub get` succeeded, `flutter analyze --fatal-infos` reported **No issues found!**, and `flutter test` reported **All tests passed!** with 27 tests; all commands exited 0 on 2026-12-10.
- Android XML: both manifest and network security configuration parse successfully; `allowBackup=false`, `usesCleartextTraffic=false`, system trust anchors only.
- Git ignore: verified with `git check-ignore`; `.env`, `.env.local`, `android/key.properties`, and `android/app/upload.jks` are excluded.
- Dependency review: inspect `flutter pub deps --style=compact`, `flutter pub outdated`, and OSV workflow results. An advisory scan is not proof that dependencies are safe.
- Device/network verification, release build and MobSF: not run in this review. No distribution evidence is claimed.

## Finding prioritization and impact

SEC-003 and SEC-004 were fixed first because a debug signing key or committed local signing material directly weakens release trust. SEC-001 and SEC-002 reduce accidental insecure transport and endpoint drift. SEC-005 remains the primary residual risk: a client-held Gemini key cannot be made secret by obfuscation or local secure storage. The app is a controlled classroom demo and is not ready for production distribution.

## AI-assisted review record

See [`ai-review.md`](ai-review.md) for the redacted prompt, hypotheses, manual source verification, rejected suggestion, and final decisions. No token, user content, private URL, or real credential was provided to AI.




- GitHub Actions: `.github/workflows/week15-security.yml` is configured for Flutter checks and OSV scanning; this local review did not push a commit or produce a GitHub Actions run.
