package app.quickedit.patches.ads

import app.morphe.patcher.Fingerprint
import app.morphe.patcher.patch.patch
import app.morphe.patcher.patch.resourceXml
import app.morphe.patcher.util.returnEarly
import app.quickedit.patches.shared.Constants.COMPATIBILITY_QUICKEDIT

private const val FACEBOOK_AUDIENCE_NETWORK_PROVIDER = "com.facebook.ads.AudienceNetworkContentProvider"

private val AD_PERMISSIONS = setOf(
    "com.google.android.gms.permission.AD_ID",
    "android.permission.ACCESS_ADSERVICES_TOPICS",
    "android.permission.ACCESS_ADSERVICES_AD_ID",
    "android.permission.ACCESS_ADSERVICES_ATTRIBUTION",
)

internal object BannerAdProviderFingerprint : Fingerprint(
    definingClass = "Lcom/rhmsoft/edit/activity/MainApplication;",
    name = "n",
    returnType = "LLa;",
    parameters = listOf("LLa\$a;")
)

internal object InterstitialAdProviderFingerprint : Fingerprint(
    definingClass = "Lcom/rhmsoft/edit/activity/MainApplication;",
    name = "p",
    returnType = "LaK;"
)

internal object NativeAdProviderFingerprint : Fingerprint(
    definingClass = "Lcom/rhmsoft/edit/activity/MainApplication;",
    name = "r",
    returnType = "LDX;"
)

internal object MobileAdsInitFingerprint : Fingerprint(
    definingClass = "Lcom/rhmsoft/edit/activity/MainApplication\$a;",
    name = "run",
    returnType = "V"
)

internal object AppOpenAdLoadFingerprint : Fingerprint(
    definingClass = "Lcom/rhmsoft/edit/activity/MainApplication\$c;",
    name = "h",
    returnType = "V"
)

internal object AppOpenAdShowFingerprint : Fingerprint(
    definingClass = "Lcom/rhmsoft/edit/activity/MainApplication\$c;",
    name = "k",
    returnType = "V",
    parameters = listOf("Landroid/app/Activity;")
)

@Suppress("unused")
val removeAdsPatch = patch(
    name = "Remove ads",
    description = "Disables banner, interstitial, native and app-open ads, and removes ad-related permissions.",
    default = true
) {
    compatibleWith(COMPATIBILITY_QUICKEDIT)

    execute {
        BannerAdProviderFingerprint.method.returnEarly(null)
        InterstitialAdProviderFingerprint.method.returnEarly(null)
        NativeAdProviderFingerprint.method.returnEarly(null)
        MobileAdsInitFingerprint.method.returnEarly()
        AppOpenAdLoadFingerprint.method.returnEarly()
        AppOpenAdShowFingerprint.method.returnEarly()

        resourceXml("AndroidManifest.xml").use { manifest ->
            manifest.elements("uses-permission").toList()
                .filter { it.attribute("android:name").orEmpty() in AD_PERMISSIONS }
                .forEach { it.remove() }

            manifest.elements("meta-data").toList()
                .filter { it.attribute("android:name") == "com.google.android.gms.ads.APPLICATION_ID" }
                .forEach { it.remove() }

            manifest.elements("provider").toList()
                .filter { it.attribute("android:name") == FACEBOOK_AUDIENCE_NETWORK_PROVIDER }
                .forEach { it.setAttribute("android:enabled", "false") }
        }
    }
}
