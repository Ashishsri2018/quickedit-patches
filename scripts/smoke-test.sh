#!/usr/bin/env bash
# Applies the built patches to a target APK with Morphe Patcher and verifies the result.
# Usage: scripts/smoke-test.sh <apk> [workdir]
# The harness at the bottom applies the HD Streamz patch set; edit HARNESS_PATCHES
# and the imports for a different app. Never commit the harness to the repo.
set -eu

APK=${1:?usage: smoke-test.sh <apk> [workdir]}
WORK=${2:-/tmp/morphe-smoke-test}
REPO=$(cd "$(dirname "$0")/.." && pwd)
TOOLS_DIR=${TOOLS_DIR:-/data/workspace/tools}
SDK_DIR=${SDK_DIR:-/opt/android-sdk}
BT=$(ls -d "$SDK_DIR"/build-tools/*/ 2>/dev/null | sort -V | tail -1)
BT=${BT%/}
APK=$(realpath "$APK")

rm -rf "$WORK"
mkdir -p "$WORK/repo" "$WORK/out"
cp -r "$REPO/." "$WORK/repo/"
rm -rf "$WORK/repo/.gradle" "$WORK/repo/build" "$WORK/repo/patches/build"

cat > "$WORK/repo/patches/src/main/kotlin/app/hdstreamz/ApplyTest.kt" <<'KOTLIN'
package app.hdstreamz

import app.morphe.patcher.Patcher
import app.morphe.patcher.PatcherConfig
import app.morphe.patcher.dex.SdkDexVerifier
import app.hdstreamz.patches.ads.removeAdsPatch
import app.hdstreamz.patches.misc.optimizePatch
import app.hdstreamz.patches.telemetry.removeTelemetryPatch
import java.io.File
import kotlinx.coroutines.runBlocking

fun main(args: Array<String>) {
    Patcher(
        PatcherConfig(
            apkFile = File(args[0]),
            temporaryFilesPath = File(args[2]),
            verifier = SdkDexVerifier(File(args[3])),
            validate = true
        )
    ).use { p ->
        p += setOf(removeAdsPatch, removeTelemetryPatch, optimizePatch)
        runBlocking { p().collect { println("${it.patch.name}: ${it.exception}") } }
        p.writeApk(File(args[1]))
    }
}
KOTLIN

cat > "$WORK/init.gradle" <<'GRADLE'
allprojects {
    afterEvaluate {
        if (project.name == 'patches') {
            dependencies {
                add('implementation', 'org.jetbrains.kotlinx:kotlinx-coroutines-core:1.10.2')
            }
            tasks.register('printRuntimeCp') {
                doLast {
                    println 'RUNTIMECP=' + project.sourceSets.main.runtimeClasspath.asPath
                }
            }
        }
    }
}
GRADLE

cd "$WORK/repo"
./gradlew -I "$WORK/init.gradle" :patches:printRuntimeCp --console=plain -q \
    | grep '^RUNTIMECP=' | sed 's/^RUNTIMECP=//' > "$WORK/cp.txt"
./gradlew -I "$WORK/init.gradle" :patches:classes --console=plain -q

java -Xmx4g -cp "$(cat "$WORK/cp.txt")" app.hdstreamz.ApplyTestKt \
    "$APK" "$WORK/out/patched.apk" "$WORK/work" "$SDK_DIR" | tee "$WORK/patch.log"

echo "== DEX preservation check"
md5_in=$(unzip -p "$APK" 'classes*.dex' | md5sum | cut -d' ' -f1)
md5_out=$(unzip -p "$WORK/out/patched.apk" 'classes*.dex' | md5sum | cut -d' ' -f1)
echo "input:   $md5_in"
echo "patched: $md5_out"
[ "$md5_in" = "$md5_out" ] && echo "OK: dex files unchanged" || echo "WARNING: dex changed - check that this is intended"

echo "== Manifest check"
"$BT/aapt2" dump xmltree "$WORK/out/patched.apk" --file AndroidManifest.xml > "$WORK/out/manifest.txt"
echo "manifest written to $WORK/out/manifest.txt"
echo "Patched APK: $WORK/out/patched.apk"
