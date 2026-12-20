#!/usr/bin/env bash
# Decodes an APK and reports the facts needed to write Morphe patches:
# package/version, signing cert, manifest components, and whether the DEX is packed.
# Usage: scripts/analyze-apk.sh <apk> [outdir]
# Requires: java, python3, unzip; tools from scripts/setup-tools.sh.
set -eu

APK=${1:?usage: analyze-apk.sh <apk> [outdir]}
OUT=${2:-$(dirname "$APK")/analysis}
TOOLS_DIR=${TOOLS_DIR:-/data/workspace/tools}
SDK_DIR=${SDK_DIR:-/opt/android-sdk}
BT=$(ls -d "$SDK_DIR"/build-tools/*/ 2>/dev/null | sort -V | tail -1)
BT=${BT%/}

mkdir -p "$OUT"
APK=$(realpath "$APK")

echo "== Basic info"
"$BT/aapt2" dump badging "$APK" 2>/dev/null | head -3
echo "== Signing cert"
"$BT/apksigner" verify --print-certs "$APK" 2>/dev/null | grep -E 'certificate (DN|SHA-256)' || true

echo "== Manifest -> $OUT/manifest.txt"
"$BT/aapt2" dump xmltree "$APK" --file AndroidManifest.xml > "$OUT/manifest.txt"
grep -oE '(activity|service|receiver|provider|uses-permission|uses-library|meta-data)' "$OUT/manifest.txt" | sort | uniq -c

echo "== Decoding with apktool -> $OUT/full"
java -jar "$TOOLS_DIR/apktool.jar" d -f "$APK" -o "$OUT/full" >/dev/null 2>&1 || true

echo "== DEX packing check"
python3 - "$APK" "$OUT" <<'PY'
import sys, zipfile, math, collections
apk, out = sys.argv[1], sys.argv[2]
z = zipfile.ZipFile(apk)
dexs = [i for i in z.infolist() if i.filename.endswith('.dex') and i.file_size > 0]
def entropy(b):
    c = collections.Counter(b)
    return -sum((v/len(b))*math.log2(v/len(b)) for v in c.values()) if b else 0
for info in dexs:
    data = z.read(info.filename)
    n_classes = data.count(b'L')  # cheap: actual class count needs dexdump
    hi = sum(1 for i in range(0, len(data), 65536) if entropy(data[i:i+65536]) > 7.5)
    blocks = max(1, (len(data)+65535)//65536)
    print(f"{info.filename}: {info.file_size} bytes, high-entropy blocks {hi}/{blocks}, magic {data[:8]!r}")
    if hi > blocks * 0.6:
        print("  PACKED? most of the dex is high-entropy: code is likely encrypted.")
        print("  Only manifest/resource patches are safe; a dex rebuild would destroy the payload.")
smali_du = __import__('subprocess').run(['du','-sh', out+'/full/smali'], capture_output=True, text=True).stdout.strip()
print("smali size:", smali_du)
PY

echo "== Ad/telemetry manifest entries"
grep -iE 'ads|advert|Ad_ID|ADSERVICES|firebase|analytics|crashlytics|datatransport|measurement|install_referrer' "$OUT/manifest.txt" | grep -oE '"[^"]+"' | sort -u | head -60
