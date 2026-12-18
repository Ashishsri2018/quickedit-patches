# QuickEdit Patches

Patches for [QuickEdit Text Editor](https://www.apkmirror.com/apk/rhythm-software/quickedit-text-editor/) for use with Morphe Manager.

## About

This patch bundle targets QuickEdit Text Editor **1.12.11** (`versionCode 281`, package `com.rhmsoft.edit`):

- **Remove ads** — disables banner, interstitial, native and app-open ads, and removes ad-related permissions and metadata.
- **Remove telemetry** — disables Firebase Analytics, Crashlytics, Remote Config, Sessions and Installations, and Facebook Audience Network initialization.

Both patches are enabled by default.

### How to use these patches

Click the button below, or manually add this repo URL to Morphe Manager: https://github.com/Ashishsri2018/quickedit-patches

<a href="https://morphe.software/add-source?github=Ashishsri2018/quickedit-patches">
  <img src=".github/assets/add-to-morphe.svg" alt="Add to Morphe" height="48">
</a>

Download the **APKM bundle** for QuickEdit Text Editor 1.12.11 (Android 7.0+), universal/nodpi variant, from APKMirror. Do not use split APKs or a different version.

## Patches list

<!-- PATCHES_START -->
<!-- The patch list is generated automatically on release. -->
<!-- PATCHES_END -->

## Building locally

- Run `./gradlew buildAndroid`
- The built bundle is found at `patches/build/libs/patches-*.mpp`
- Apply it with [Morphe Desktop](https://github.com/MorpheApp/morphe-desktop) or Morphe Manager

See `notes.md` for the reverse-engineering and verification notes.

## License

QuickEdit Patches are licensed under the [GNU General Public License v3.0](LICENSE).
