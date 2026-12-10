# AI security review record

## Redacted prompt

> Act as a mobile application security reviewer. Context: this Flutter project has an optional Gemini chat client, a secure-storage wrapper for a user-supplied API key, Dio networking for a public posts feed, Android manifests, and a release Gradle configuration. Map only verifiable code/configuration facts to OWASP Mobile Top 10 (2024). For every hypothesis, state evidence to inspect, impact, and a safe verification method. Mark uncertainty. Do not invent endpoints, APIs, or package behavior. Do not include credentials, user notes, private URLs, or personal data.

## AI hypotheses and manual verification

- **Transport policy may rely only on URL convention.** Verified: source uses HTTPS literals, but Android had no explicit cleartext/network trust config and no reusable host check. Fixed via Android config and `HttpsEndpointPolicy`.
- **The Gemini key may be stored in ordinary preferences.** Rejected: source uses `SecureApiKeyStore` backed by `flutter_secure_storage`, not `SharedPreferences`. The remaining client-runtime exposure is documented separately.
- **The release build may use a development signing key.** Verified: Week 14 Gradle configured `signingConfigs.getByName("debug")` for release. Removed this fallback; no real release signing is configured.
- **Certificate pinning should be added immediately.** Rejected: the app does not own or control either remote service's certificate rotation. System TLS validation and HTTPS endpoint allowlisting are retained; pinning remains a future owned-backend decision.

## Verification and decision

Every accepted finding was checked in the Week 14 source/configuration before documenting it. New endpoint-policy tests cover expected host and scheme behavior. No security claim is based only on AI output. Commands, test results, and the limitations of static review are recorded in [`security-review.md`](security-review.md). No real secret or user data was sent to AI.
