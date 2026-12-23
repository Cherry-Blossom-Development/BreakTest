#!/usr/bin/env bash
# Runs the Greywire Android suite split across two emulators, about twice as
# fast as one. Start both first (emulator-5554 and emulator-5556 by default),
# with the local test backend up and a fresh APK built. Run from Git Bash.
#
#   scripts/run-greywire-android.sh                      # everything
#   scripts/run-greywire-android.sh "sessions" "bands"   # these specs, one list per emulator
#   REPORT=0 scripts/run-greywire-android.sh ...         # don't post the results
#
# The default split keeps specs that share data on one emulator: home, claim
# and transfers all depend on who owns which pedal.
set -u
cd "$(dirname "$0")/.."
export TEST_ENV="${TEST_ENV:-local}"
export ANDROID_HOME="${ANDROID_HOME:-$LOCALAPPDATA/Android/Sdk}"
[ "${REPORT:-1}" = 0 ] && export BREAKROOM_API_URL=
mkdir -p logs

run() { # udid, AVD, Android version, Appium port, specs, log name
    local specs=()
    for s in $5; do specs+=(--spec "test/greywire-android/$s.spec.ts"); done
    ANDROID_UDID=$1 DEVICE_NAME=$2 PLATFORM_VERSION=$3 APPIUM_PORT=$4 \
        npx wdio run ./config/wdio.greywire-android.conf.ts "${specs[@]}" > "logs/greywire-$6.log" 2>&1
}

run "${UDID_A:-emulator-5554}" "${AVD_A:-Pixel_7_API_34}" "${VERSION_A:-14}" 4723 \
    "${1:-friends chat login navigation lyric-lab}" a & a=$!
run "${UDID_B:-emulator-5556}" "${AVD_B:-Pixel_9_API_35}" "${VERSION_B:-15}" 4733 \
    "${2:-home claim transfers profile sessions bands}" b & b=$!
status=0
wait $a || status=1
wait $b || status=1

for name in a b; do
    echo "== logs/greywire-$name.log"
    grep -E "✓|✖|passing|failing|Run ID|Spec Files" "logs/greywire-$name.log" | cut -c1-200
    grep -E "#0-[0-9]+\] +(Error|at .*spec\.ts)" "logs/greywire-$name.log" | cut -c1-240
done
exit $status
