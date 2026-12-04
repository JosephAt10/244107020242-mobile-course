# Week 14 Beta Release Report

## Candidate record

| Field | Candidate |
| --- | --- |
| App version | `1.0.1` |
| Android build number | `2` |
| `pubspec.yaml` version | `1.0.1+2` |
| Source commit | Recorded in the candidate section after the local source commit. |
| Android App Bundle | No AAB was produced by local verification. The CI workflow is configured to create `build/app/outputs/bundle/release/app-release.aab`. |
| Signing | Inherited debug signing; lab candidate only, not a Play-ready signed release. |

## Verification results

| Check | Result |
| --- | --- |
| Dart formatting | Flutter 3.47.2 formatted 35 Dart files; the check reported zero changes. The local Windows Dart process then exited with `-1073741816` (`0xC0000008`). |
| Static analysis | `dart analyze --fatal-infos` printed `No issues found!`; the analyzer process then exited with `-1073741816`. `flutter analyze --fatal-infos` could not complete because its analyzer server exited with the same code. |
| Flutter tests | Not completed. The Windows test runner stopped before test cases while compiling the `objective_c` native asset hook (`-1073741816`). |
| AAB build | Not completed. Gradle started `bundleRelease` but the local build process exited before producing an AAB. |
| CI result | The Week 14 workflow has not run on GitHub from this workspace. |

The repository workflow is `.github/workflows/week14-release.yml`. Its `beta-candidate-1.0.1-build-2` artifact is retained for seven days after a successful run. The local formatter and analyzer outputs are not treated as full successful verification because the Windows tool processes terminated abnormally. The workflow must complete on GitHub before the candidate has a CI result or downloadable AAB.

## Distribution and device test

No Play Console or Firebase App Distribution project configuration was available in this repository when this candidate was prepared. Therefore, no private rollout, invited tester list, opt-in link, install, or device test is claimed here. The local AAB can be distributed through Play Console Internal testing after configuring a production upload key and app registration. A private alternative is Firebase App Distribution after registering the app and authorized testers; it also requires a valid signing setup and device installation evidence.

For a local device demonstration, build `flutter build apk --release`, install that APK on a test device, and verify note creation, offline behavior, and the version/build shown by Android. This inherited APK signing configuration is for the lab and is not a production signing setup.

## Monitoring demonstration

There is no Firebase app registration or `google-services.json` in the project. The permitted alternative is the privacy-safe local telemetry demonstration in `lib/monitoring/telemetry_service.dart`:

- `note_created` is emitted with the fixed `notes` screen name after a successful note save.
- `beta_feedback_sent` can be recorded with the fixed `settings` screen name by the demonstration service.
- Error records contain the exception type and fatal flag, not the exception message or note text.
- Unit tests verify the event allowlist and that error messages containing private text are not written.

These messages remain local diagnostics. They are not delivered to Crashlytics or Analytics, and no Firebase dashboard event or crash report is claimed. A configured Firebase verification requires sending a planned non-sensitive event, sending a synthetic non-fatal error on a test build/device, waiting for processing, and checking event/version/device/stack details in the Firebase dashboards.

## Findings, impact, and release decision

The release workflow is configured to check formatting, static analysis, automated tests, and AAB packaging before making an artifact available. Telemetry unit tests cover the event allowlist and message redaction, but did not run locally because the Windows test runner stopped before tests began. A successful pipeline alone does not establish beta readiness: device coverage, distribution access, production signing, Firebase ingestion, and tester feedback must be reviewed separately.

**Decision:** keep this as a lab beta candidate. Do not expand a public or production rollout until the AAB has the correct upload signing, the app has been installed and exercised on target devices, crash and analytics ingestion has been verified in the configured dashboards, and no release-blocking tester findings remain.

## Reflection

- **Evidence before expanding a beta:** a traceable version/build and source commit, passing checks for that same commit, installable signed artifact, successful installation and core-flow tests across supported devices, tester feedback, and reviewed crash-free/session and issue data over an adequate observation period.
- **Hold or continue:** hold or stop expansion for reproducible crashes, a severe regression, a privacy/security issue, a broken key flow, or a clear rise in affected users. Continue a limited rollout when checks pass, telemetry is verified and stable, and tester reports contain no release-blocking issue. Reproduce reports against the exact version and stack trace before deciding.
- **Data monitoring does not need:** note titles or contents, AI prompts/responses, API keys, passwords, email addresses, personal identifiers, private URLs, or raw sensitive payloads. Use only allowlisted event names and coarse, non-sensitive parameters.

## AI assistance record

AI assistance was used to interpret the supplied jobsheet and draft the local telemetry implementation and release documentation. Unit tests were added for event allowlisting and omission of exception messages; they have not completed on this Windows runner. No production telemetry credentials or personal log data were supplied to AI.

## References

- [Flutter: build and release an Android app](https://docs.flutter.dev/deployment/android)
- [Firebase: add Firebase to a Flutter project](https://firebase.google.com/docs/flutter/setup)
- [Firebase Crashlytics for Flutter](https://firebase.google.com/docs/crashlytics/flutter/get-started)
- [Firebase Analytics for Flutter](https://firebase.google.com/docs/analytics/flutter/get-started)
