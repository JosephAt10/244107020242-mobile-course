# Threat model

**System:** Offline Notes, with local SQLite notes, local preferences, a public JSONPlaceholder posts feed, and an optional direct Gemini study assistant. The mobile app is treated as attacker-controlled. Only this application and its own emulator/device are in scope.

## Assets, threat actors, and controls

| Asset | Threat actor / misuse | Attack path | Existing control | Initial risk |
| --- | --- | --- | --- | --- |
| User notes in SQLite | Person with device access extracts private content | Local database, device backup, debug access | App works offline; Android backup disabled in this build | Medium likelihood / High impact |
| Gemini API key | Device owner, malware, or attacker with runtime access reuses key | Secure-storage access, process memory, instrumented client | `flutter_secure_storage`; masked settings input; remove-key action; no key logging | Medium / High |
| Gemini conversation text | Third-party service receives sensitive prompt text | User submits text to direct Gemini request | In-app warning; no chat persistence; request history limited to recent turns | Medium / Medium |
| Network responses and requests | Network attacker alters or observes traffic | Wi-Fi / proxy / cleartext transport | HTTPS clients, Android cleartext disabled, system CA validation, host allowlist | Low / High |
| Signing key and local config | Contributor or build process exposes signing material | Git history, local files, CI logs | Ignore rules; release build has no debug-key signing fallback | Low / High |
| Dependencies and build artifacts | Compromised/outdated package or workflow dependency | Pub packages, GitHub Actions, release build | Lockfile, Flutter checks, OSV scan in CI; manual provenance review | Medium / High |
| Analytics and diagnostic data | Log reader or service receives unnecessary content | Debug logs / telemetry | Week 14 telemetry logs only fixed event names and error type/fatal flag | Low / Medium |

## Decisions

The highest-priority risks are reuse of a client-held Gemini key and exposure of locally stored notes on a compromised or physically accessed device. The current project is a student demo with no production backend or personal-data processing requirement. The Gemini key risk is accepted only for this demo and not for production release. Notes remain in local SQLite for the app's offline behavior; Android backup is disabled, but a rooted or compromised runtime can still read app data. The app does not claim device compromise resistance.

TLS certificate pinning was considered but not applied. The app does not operate the Gemini or JSONPlaceholder domains, so it cannot control their certificate rotation or publish a reliable backup pin. Android system trust and HTTPS-only host policy are used. If an owned production API is added, assess pinning with certificate ownership, backup pins, rotation, and recovery procedures first.
