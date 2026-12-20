# Patches

> Generated from `patches-list.json` — **v1.1.0-dev.1** (`dev`) · **5 patches** across **2 apps** · back to [README](README.md)

---

## HD Streamz (topic.election.sector)

**Supported versions:** `3.19-a`

| Patch | Details |
|---|---|
| **Optimize** | Disables debug-only Compose tooling components that are exported and unused in release builds. |
| **Remove ad permissions** | Removes advertising-ID, Privacy Sandbox ad-services permissions and the adservices uses-library from the manifest. |
| **Remove telemetry** | Disables Firebase Analytics, Crashlytics, Remote Config, Sessions, Installations, Messaging and datatransport manifest components, and removes the install-referrer permission. |

---

## QuickEdit Text Editor (com.rhmsoft.edit)

**Supported versions:** `1.12.13`

| Patch | Details |
|---|---|
| **Remove ads** | Disables Google Mobile Ads initialization, UMP consent, and banner, interstitial, native and app-open ads; removes ad-related permissions and metadata. |
| **Remove telemetry** | Disables Firebase Analytics, Crashlytics, Remote Config, Sessions and Installations, and Facebook Audience Network initialization. |

---
