## Jobsheet: Matkul Mobile Programming Week 14

| *Informasi* | *Detail* |
| --- | --- |
| Mata Kuliah | Mobile Programming |
| Nama | Joseph Atem Deng Aruei |
| Absen | 17 |
| NIM | 244107020242 |

# Deployment and Monitoring

This project prepares the Offline Notes app as a beta candidate, adds release checks and an AAB workflow, and demonstrates privacy-safe local telemetry. The release report records the candidate version, source revision, checks, distribution limitations, findings, decisions, and next steps: [`docs/release-report.md`](docs/release-report.md).

## Release candidate

`pubspec.yaml` records version `1.0.1+2` (app version `1.0.1`, Android build number `2`). The root workflow [`.github/workflows/week14-release.yml`](../.github/workflows/week14-release.yml) runs formatting, analysis, tests, and an Android App Bundle build, then saves the AAB as a seven-day GitHub Actions artifact. The workflow has `contents: read` permission and uses no signing or Firebase secrets.

The project inherits Week 13's debug signing setup. Its AAB is for a controlled lab candidate only; a Play Console upload requires a properly configured upload key and release signing. No Play Console or Firebase project configuration was present in the repository, so this report does not claim a store distribution or remote dashboard result.

## Monitoring demonstration and privacy

`lib/monitoring/telemetry_service.dart` provides the jobsheet's service-unavailable alternative. It logs an allowlisted event (`note_created` or `beta_feedback_sent`) with an optional fixed screen name, and records only an error type and fatal flag. It deliberately excludes exception messages and note contents. Flutter framework and uncaught asynchronous errors are connected to this local diagnostic service in `main.dart`.

This local demonstration does **not** transmit data, install Firebase Crashlytics or Analytics, or create dashboard events. To enable Firebase monitoring, register the Android app in a Firebase project, configure it with FlutterFire, add the Analytics and Crashlytics plugins and required Android Gradle setup, then verify a test event and synthetic non-fatal report in their dashboards. Keep credentials and user data out of telemetry; use the Firebase test procedure only on a test build/device.

## Checks

Run the workflow commands from this directory:

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --coverage
flutter build appbundle --release
```

The latest verified check results, candidate commit, and AAB location are recorded in [`docs/release-report.md`](docs/release-report.md). GitHub Actions run results and artifacts are reported only after the workflow has actually completed.
