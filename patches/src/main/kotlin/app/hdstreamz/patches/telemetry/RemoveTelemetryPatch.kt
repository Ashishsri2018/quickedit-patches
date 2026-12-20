package app.hdstreamz.patches.telemetry

import app.morphe.patcher.patch.patch
import app.morphe.patcher.patch.resourceXml
import app.hdstreamz.patches.shared.Constants.COMPATIBILITY_HDSTREAMZ

// Firebase Analytics/Measurement, Crashlytics, Remote Config, Sessions,
// Installations and the datatransport backend all report through these
// manifest components. Disabling them keeps the SDKs inert.
private val TELEMETRY_COMPONENTS = mapOf(
    "provider" to setOf(
        "com.google.firebase.provider.FirebaseInitProvider",
    ),
    "service" to setOf(
        "com.google.firebase.components.ComponentDiscoveryService",
        "com.google.firebase.sessions.SessionLifecycleService",
        "com.google.firebase.messaging.FirebaseMessagingService",
        "com.google.android.gms.analytics.AnalyticsService",
        "com.google.android.gms.analytics.AnalyticsJobService",
        "com.google.android.gms.measurement.AppMeasurementService",
        "com.google.android.gms.measurement.AppMeasurementJobService",
        "com.google.android.datatransport.runtime.backends.TransportBackendDiscovery",
        "com.google.android.datatransport.runtime.scheduling.jobscheduling.JobInfoSchedulerService",
    ),
    "receiver" to setOf(
        "com.google.firebase.iid.FirebaseInstanceIdReceiver",
        "com.google.android.gms.analytics.AnalyticsReceiver",
        "com.google.android.gms.measurement.AppMeasurementReceiver",
        "com.google.android.datatransport.runtime.scheduling.jobscheduling.AlarmManagerSchedulerBroadcastReceiver",
    ),
)

private val TELEMETRY_PERMISSIONS = setOf(
    "com.google.android.finsky.permission.BIND_GET_INSTALL_REFERRER_SERVICE",
)

@Suppress("unused")
val removeTelemetryPatch = patch(
    name = "Remove telemetry",
    description = "Disables Firebase Analytics, Crashlytics, Remote Config, Sessions, Installations, Messaging and datatransport manifest components, and removes the install-referrer permission.",
    default = true
) {
    compatibleWith(COMPATIBILITY_HDSTREAMZ)

    execute {
        resourceXml("AndroidManifest.xml").use { manifest ->
            manifest.elements("uses-permission").toList()
                .filter { it.attribute("android:name").orEmpty() in TELEMETRY_PERMISSIONS }
                .forEach { it.remove() }

            for ((tag, names) in TELEMETRY_COMPONENTS) {
                manifest.elements(tag).toList()
                    .filter { it.attribute("android:name").orEmpty() in names }
                    .forEach { it.setAttribute("android:enabled", "false") }
            }
        }
    }
}
