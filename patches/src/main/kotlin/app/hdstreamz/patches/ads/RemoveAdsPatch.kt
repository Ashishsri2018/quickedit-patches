package app.hdstreamz.patches.ads

import app.morphe.patcher.patch.patch
import app.morphe.patcher.patch.resourceXml
import app.hdstreamz.patches.shared.Constants.COMPATIBILITY_HDSTREAMZ

// HD Streamz ships a packed (encrypted) classes.dex, so ad SDK classes cannot be
// fingerprinted. Its manifest still declares the ad/tracking permissions below.
private val AD_PERMISSIONS = setOf(
    "android.permission.Ad_ID",
    "com.google.android.gms.permission.AD_ID",
    "android.permission.ACCESS_ADSERVICES_TOPICS",
    "android.permission.ACCESS_ADSERVICES_AD_ID",
    "android.permission.ACCESS_ADSERVICES_ATTRIBUTION",
)

@Suppress("unused")
val removeAdsPatch = patch(
    name = "Remove ad permissions",
    description = "Removes advertising-ID, Privacy Sandbox ad-services permissions and the adservices uses-library from the manifest.",
    default = true
) {
    compatibleWith(COMPATIBILITY_HDSTREAMZ)

    execute {
        resourceXml("AndroidManifest.xml").use { manifest ->
            manifest.elements("uses-permission").toList()
                .filter { it.attribute("android:name").orEmpty() in AD_PERMISSIONS }
                .forEach { it.remove() }

            manifest.elements("uses-library").toList()
                .filter { it.attribute("android:name") == "android.ext.adservices" }
                .forEach { it.remove() }
        }
    }
}
