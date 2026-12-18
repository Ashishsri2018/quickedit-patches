# Known Issues & Caveats

Project-specific caveats and Morphe patcher gotchas. Keep all caveats here rather than in `AGENTS.md`.

## Morphe patcher

- `Compatibility.appIconColor` must be `0xRRGGBB` (currently `0x4C60DC`); don't use ARGB/`toInt()`.
- Early return: `returnEarly()` for `V`, `returnEarly(null)` for object returns, `returnEarly(false)` for `Z`.
- `returnEarly` inserts an early return and leaves the original body as dead code; this is expected and passes DEX verification.
- `resourceXml("AndroidManifest.xml")`: materialize `.elements(...).toList()` before removing in a loop; remove permissions/meta-data with `it.remove()`, disable providers/services/receivers with `it.setAttribute("android:enabled", "false")`.
- `PatcherConfig(..., validate = true)` validates fingerprints; the default verifier is a no-op, and `SdkDexVerifier(File("/opt/android-sdk"))` enables DEX validation.
- `writeApk(File)` triggers dex/resource compilation; call it after collecting the patch Flow.

## Target APK / fingerprints

- Obfuscated QuickEdit classes live in the default package; fingerprints must use raw smali descriptors (`LQ3;`, `LaK;`, `LDX;`, etc.), not jadx's `defpackage.*`.
- Fingerprints target exact obfuscated members; changing them requires re-analyzing the target APK (see `notes.md`).
- The base APK also has nested `assets/audience_network/classes*.dex`; patches do not inspect/modify those.
- Base APK resources/dex may exist only at `/tmp/qe/*`; those paths and the jadx extraction under `/tmp` can disappear on reset.

## Build / environment

- `extensions/proguard-rules.pro` is referenced by `settings.gradle.kts`; keep it even though there is no extension module.
- Java 21 and Android SDK at `/opt/android-sdk` (`local.properties`) are required; offline builds work with `--offline`.
- `kotlinx-coroutines` is runtime-only in the template, so the smoke-test harness needs it added temporarily.
- No Android device/emulator is available; verification is DEX/manifest-based. Test APKs are unsigned and need signing for install.
