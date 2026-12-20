package app.hdstreamz.patches.shared

import app.morphe.patcher.patch.ApkFileType
import app.morphe.patcher.patch.AppTarget
import app.morphe.patcher.patch.Compatibility

internal object Constants {
    val COMPATIBILITY_HDSTREAMZ = Compatibility(
        name = "HD Streamz",
        packageName = "topic.election.sector",
        apkFileType = ApkFileType.APK,
        appIconColor = 0x3948AA,
        signatures = setOf(
            "5eaaca0a2c72ccc4c5e369d0009c98c44b638557f5f5c1eb67fec3feb4eba3bb"
        ),
        targets = listOf(
            AppTarget(
                version = "3.19-a",
                minSdk = 24
            )
        )
    )
}
