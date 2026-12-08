#!/usr/bin/env bash
# Build a release of SubShield and install it over the copy on a real phone,
# iPhone or Android, without ever uninstalling it first.
#
# Why not `flutter install`: when the signature or bundle of the installed copy
# differs, it uninstalls before installing, and uninstalling deletes
# subdock.sqlite. The app has no account and no server, so that is everything
# the user typed in, gone (docs/running.md 3.3; it has happened on a real phone).
# This script only ever installs over: `devicectl device install app` on iOS,
# `adb install -r` on Android. If the phone refuses an install-over, it stops
# and says so instead of falling back to a wipe.
#
# Usage:
#   scripts/build-and-install.sh              the one phone plugged in
#   scripts/build-and-install.sh <device-id>  one of several (`flutter devices`)
#
# Release builds only: a debug build on iOS does not open without the computer
# attached. Simulators and emulators are out of scope; use `flutter run` there.

set -euo pipefail

readonly APP_ID="space.subshield.app"
readonly IOS_APP="build/ios/iphoneos/Runner.app"
readonly APK="build/app/outputs/flutter-apk/app-release.apk"

cd "$(dirname "$0")/.."

fail() {
  echo "error: $*" >&2
  exit 1
}

# One line per real phone Flutter can see: id, platform, name, tab-separated.
list_phones() {
  flutter devices --machine 2>/dev/null | python3 -I -c '
import json, sys
for d in json.load(sys.stdin):
    platform = d.get("targetPlatform", "")
    if d.get("emulator") or not d.get("isSupported"):
        continue
    if platform == "ios" or platform.startswith("android"):
        kind = "ios" if platform == "ios" else "android"
        print("\t".join([d["id"], kind, d["name"]]))
'
}

pick_phone() {
  local wanted="${1:-}" phones count
  phones="$(list_phones)"
  [[ -n "$phones" ]] || fail "no phone found. Plug one in, unlock it, and check \`flutter devices\`.
An Android phone that shows as \"unauthorized\" in \`adb devices\` needs Allow tapped on its screen."

  if [[ -n "$wanted" ]]; then
    awk -F'\t' -v id="$wanted" '$1 == id' <<<"$phones" | grep . ||
      fail "no phone with id $wanted. Phones found:
$phones"
    return
  fi

  count="$(wc -l <<<"$phones" | tr -d ' ')"
  [[ "$count" == "1" ]] || fail "$count phones found, pass the id of one:
$phones"
  echo "$phones"
}

install_ios() {
  local id="$1"
  flutter build ios --release --device-id "$id"
  # Installs over the existing copy and keeps its container. Works on a locked
  # phone; only launching needs it unlocked.
  xcrun devicectl device install app --device "$id" "$IOS_APP"
  xcrun devicectl device process launch --device "$id" "$APP_ID" >/dev/null 2>&1 ||
    echo "Installed. The phone is probably locked: unlock it and tap the app."
}

install_android() {
  local id="$1" out
  flutter build apk --release
  # -r replaces and keeps the app's data. A different signature makes it fail
  # with INSTALL_FAILED_UPDATE_INCOMPATIBLE rather than wipe anything.
  if ! out="$(adb -s "$id" install -r "$APK" 2>&1)"; then
    echo "$out" >&2
    if grep -q "UPDATE_INCOMPATIBLE" <<<"$out"; then
      fail "the copy on the phone is signed with a different key, so it cannot be installed over.
Uninstalling would delete its data. Export a backup on the phone first
(Settings > Backup > Export a backup), then uninstall it by hand and run this again."
    fi
    fail "adb install failed."
  fi
  echo "$out"
  adb -s "$id" shell monkey -p "$APP_ID" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1 ||
    echo "Installed. Open the app on the phone."
}

main() {
  [[ $# -le 1 ]] || fail "usage: $0 [device-id]"

  local phone id kind name
  phone="$(pick_phone "${1:-}")"
  IFS=$'\t' read -r id kind name <<<"$phone"
  echo "Building for $name ($kind, $id)"

  case "$kind" in
    ios) install_ios "$id" ;;
    android) install_android "$id" ;;
  esac
  echo "Done: $name"
}

main "$@"
