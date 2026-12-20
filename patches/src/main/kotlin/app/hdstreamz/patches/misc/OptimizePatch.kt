package app.hdstreamz.patches.misc

import app.morphe.patcher.patch.patch
import app.morphe.patcher.patch.resourceXml
import app.hdstreamz.patches.shared.Constants.COMPATIBILITY_HDSTREAMZ

// Compose UI tooling activity is debug-only, exported, and never used at runtime.
private val DEBUG_COMPONENTS = mapOf(
    "activity" to setOf(
        "androidx.compose.ui.tooling.PreviewActivity",
    ),
)

@Suppress("unused")
val optimizePatch = patch(
    name = "Optimize",
    description = "Disables debug-only Compose tooling components that are exported and unused in release builds.",
    default = true
) {
    compatibleWith(COMPATIBILITY_HDSTREAMZ)

    execute {
        resourceXml("AndroidManifest.xml").use { manifest ->
            for ((tag, names) in DEBUG_COMPONENTS) {
                manifest.elements(tag).toList()
                    .filter { it.attribute("android:name").orEmpty() in names }
                    .forEach { it.setAttribute("android:enabled", "false") }
            }
        }
    }
}
