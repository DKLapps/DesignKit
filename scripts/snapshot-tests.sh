#!/usr/bin/env bash
# Runs the component snapshot tests (Gallery/SnapshotTests) on an iOS Simulator.
#
#   scripts/snapshot-tests.sh            # compare with the references; fail on a difference
#   SNAPSHOT_TESTING_RECORD=all scripts/snapshot-tests.sh   # (re)write every reference
#
# SNAPSHOT_TESTING_RECORD: never (default here) | missing | failed | all.
# SNAPSHOT_SUITES: only these suites of ComponentSnapshots, space-separated ("Media CreatureBodies");
# empty runs everything.
# SNAPSHOT_ARTIFACTS: where the images of failing snapshots are written (CI uploads them).
# SNAPSHOT_DEVICE: simulator name, "iPhone 17 Pro Max" by default (440 pt wide: the snapshot
# window of a 360 pt component must fit on the screen). References are recorded on
# CI (manual CI run with record_snapshots) with the Xcode pinned in .github/workflows/ci.yml;
# see docs/snapshots.md.
set -euo pipefail

cd "$(dirname "$0")/../Gallery"

RECORD="${SNAPSHOT_TESTING_RECORD:-never}"
ARTIFACTS="${SNAPSHOT_ARTIFACTS:-${TMPDIR:-/tmp}/snapshot-artifacts}"
DEVICE_NAME="${SNAPSHOT_DEVICE:-iPhone 17 Pro Max}"
mkdir -p "$ARTIFACTS"

command -v xcodegen >/dev/null || brew install xcodegen
xcodegen generate

# The newest iOS runtime of the selected Xcode, the named iPhone in it (else the first iPhone).
DEVICE=$(xcrun simctl list devices available --json | DEVICE_NAME="$DEVICE_NAME" python3 -c '
import json, os, sys
devices = json.load(sys.stdin)["devices"]
runtimes = sorted((r for r in devices if ".iOS-" in r),
                  key=lambda r: [int(x) for x in r.rsplit(".iOS-", 1)[1].split("-")], reverse=True)
want = os.environ["DEVICE_NAME"]
for runtime in runtimes:
    phones = [d for d in devices[runtime] if d["name"].startswith("iPhone")]
    if not phones:
        continue
    pick = next((d for d in phones if d["name"] == want), phones[0])
    print(pick["udid"], runtime.rsplit(".", 1)[1], pick["name"], sep="|")
    break
')
DEVICE_ID="${DEVICE%%|*}"
echo "Snapshot device: ${DEVICE#*|} · $(xcodebuild -version | awk 'NR == 1') · record=$RECORD"

# PROBE
rm -rf /tmp/press-screen; mkdir -p /tmp/press-screen
xcrun simctl bootstatus "$DEVICE_ID" -b >/dev/null 2>&1 || true
( for i in $(seq 1000 1900); do
    if [ -f /tmp/press-probe/held-0.png ]; then
      t=$(ls /tmp/press-probe | sed -n 's/held-\([0-9]*\).png/\1/p' | sort -n | tail -1)
      xcrun simctl io "$DEVICE_ID" screenshot "/tmp/press-screen/new.png" >/dev/null 2>&1 && mv /tmp/press-screen/new.png "/tmp/press-screen/screen-$t.png"
    fi; sleep 0.3
  done ) & SHOTS=$!
xcodebuild test -project Gallery.xcodeproj -scheme Gallery -destination "id=$DEVICE_ID" -derivedDataPath build \
  -parallel-testing-enabled NO -only-testing:PressProbeTests CODE_SIGNING_ALLOWED=NO 2>&1 | grep -aE "error:|PRESS|\*\* TEST" || true
mkdir -p SnapshotTests/__Snapshots__/PressProbe && kill $SHOTS; rm -f /tmp/press-screen/new.png
cp /tmp/press-probe/*.png /tmp/press-screen/*.png SnapshotTests/__Snapshots__/PressProbe/ || true
ONLY=()
for suite in ${SNAPSHOT_SUITES:-}; do
  ONLY+=("-only-testing:GallerySnapshotTests/ComponentSnapshots/$suite")
done

# Crash reports newer than this file are the run's own (printed below when the run fails).
STARTED=$(mktemp)

set +e
TEST_RUNNER_SNAPSHOT_TESTING_RECORD="$RECORD" \
TEST_RUNNER_SNAPSHOT_ARTIFACTS="$ARTIFACTS" \
xcodebuild test \
  -project Gallery.xcodeproj \
  -scheme Gallery \
  -destination "id=$DEVICE_ID" \
  -derivedDataPath build \
  -parallel-testing-enabled NO \
  ${ONLY[@]+"${ONLY[@]}"} \
  CODE_SIGNING_ALLOWED=NO \
  2>&1 | tee snapshot-test.log | grep -aE "error:|failed|[Cc]rash|Fatal error|precondition|recorded|SNAPSHOT-UNSETTLED|SNAPSHOT-RESIZED|SNAPSHOT-RETRY|Test run with|\*\* TEST (SUCCEEDED|FAILED)"
set -e

if grep -aq "\*\* TEST SUCCEEDED \*\*" snapshot-test.log; then
  exit 0
fi

# A component that crashes the Gallery (the test host) stops the run: its crash report, the
# reason and the crashed thread, so the job log names the line.
find "$HOME/Library/Logs/DiagnosticReports" -name 'DesignKitGallery*' -newer "$STARTED" -type f 2>/dev/null | sort |
while read -r report; do
  echo "::group::Crash ${report##*/}"
  python3 - "$report" <<'PY' || head -c 20000 "$report"
import json, sys
header, _, body = open(sys.argv[1]).read().partition("\n")
report = json.loads(body)
images = report.get("usedImages", [])
print("exception:", report.get("exception"))
print("termination:", report.get("termination"))
print("asi:", report.get("asi"))
thread = report["threads"][report.get("faultingThread", 0)]
for frame in thread.get("frames", [])[:80]:
    index = frame.get("imageIndex")
    image = images[index].get("name", "?") if index is not None and index < len(images) else "?"
    print(f"  {image}  {frame.get('symbol', '?')}")
PY
  echo "::endgroup::"
done

# Recording reports every written image as a failure: nothing to diagnose.
[ "$RECORD" = never ] || exit 1

# A failure is diagnosable from the job log alone (the artifact is not always at hand):
# the snapshot library's message for each failing image (which reference, how much it
# differs), then each failing image base64-encoded (decode with `base64 -d`).
echo "::group::Snapshot differences"
grep -aE -B2 -A12 "does not match reference" snapshot-test.log || true
echo "::endgroup::"
echo "::group::Snapshots that never settled"
grep -a "SNAPSHOT-UNSETTLED" snapshot-test.log || echo "none"
echo "::endgroup::"
echo "::group::Snapshots drawn twice (the first render differed)"
grep -a "SNAPSHOT-RETRY" snapshot-test.log || echo "none"
echo "::endgroup::"
echo "::group::Snapshots that grew after the first layout (shown again at the final size)"
grep -a "SNAPSHOT-RESIZED" snapshot-test.log || echo "none"
echo "::endgroup::"
find "$ARTIFACTS" -name '*.png' -type f | sort | while read -r png; do
  echo "::group::base64 ${png#"$ARTIFACTS"/}"
  echo "BEGIN-SNAPSHOT-PNG ${png#"$ARTIFACTS"/}"
  base64 < "$png"
  echo "END-SNAPSHOT-PNG"
  echo "::endgroup::"
done
exit 1
