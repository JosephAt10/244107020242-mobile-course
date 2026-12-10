# Residual risk register

| ID | Residual risk | Likelihood | Impact | Decision | Justification / owner / review trigger |
| --- | --- | --- | --- | --- | --- |
| R-01 | Gemini API key used by a mobile client can be recovered from a compromised device or instrumented runtime. | Medium | High | Accepted for the classroom demo only | The app has no backend. Product owner must add a proxy, scoped credentials, quotas, and rotation before any production use. Reopen before public release or if a shared key is introduced. |
| R-02 | Local note database can be extracted from a rooted/compromised device. | Medium | High | Accepted for this demo; use synthetic/non-sensitive notes | Offline notes require local persistence; app-private storage and backup exclusion are not root protection. Reopen if confidential/personal data is allowed. |
| R-03 | System trust store compromise can undermine TLS because there are no service pins. | Low | High | Accepted | Remote hosts are third-party services whose certificate lifecycle the app owner cannot control. Reassess only for an owned API with backup pins and rotation/recovery plan. |
| R-04 | Flutter/Dart package advisory or unmaintained dependency may be discovered after the initial scan. | Medium | High | Monitor | OSV CI scan plus manual version, provenance, maintenance, and license review. Reopen on new advisory, major dependency update, or release. |
| R-05 | Release cannot be distributed until a protected upload key and store configuration are provisioned. | Low | High | Intentionally blocked from distribution | No signing key is kept in source. Release owner must configure restricted CI secrets and verify signing separately. |

No accepted risk means the control is unnecessary; acceptance is limited to the documented classroom scope and must be revisited when that scope changes.
