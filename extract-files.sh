#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 The HC600S LineageOS Port Contributors
# SPDX-License-Identifier: Apache-2.0
#
# Extract the OEM files needed by this device tree from YOUR OWN device or an
# extracted stock firmware tree. The results are git-ignored: never commit them.
#
# Usage:
#   ./extract-files.sh --adb [adb-serial]          # target must be a STOCK HC600S
#   ./extract-files.sh --from-stock-tree DIR       # DIR = extracted stock tree
#
# Files placed:
#   prebuilt/HCKeyboardHelper/HCKeyboardHelper.apk
#   prebuilt/NlscanLibs/libNlscanHostDecodeJni.so
#   prebuilt/NlscanLibs/libNlscanCamera.so
#   prebuilt/NlscanLibs/libNlscanCameraJava.so
#
# Note: on a stock HC600S the helper is /system/preload/app/keyboard.apk and the
# libs are in /system/lib64. On the LineageOS port the helper lives under
# /product/app/HCKeyboardHelper/ (re-signed build). Use a stock device/dump if
# you want the pristine stock APK; any APK from your own device is accepted.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
APK_DIR="$HERE/prebuilt/HCKeyboardHelper"
LIB_DIR="$HERE/prebuilt/NlscanLibs"
APK_DEST="$APK_DIR/HCKeyboardHelper.apk"
LIBS=(libNlscanHostDecodeJni.so libNlscanCamera.so libNlscanCameraJava.so)

die() { echo "extract-files: $*" >&2; exit 1; }
usage() { sed -n '2,22p' "$0"; exit "${1:-1}"; }

MODE=""
ARG=""
case "${1:-}" in
  --adb) MODE=adb; ARG="${2:-}"; [ $# -le 2 ] || usage 1 ;;
  --from-stock-tree) MODE=tree; ARG="${2:-}"; [ -n "$ARG" ] || usage 1; [ $# -eq 2 ] || usage 1 ;;
  -h|--help) usage 0 ;;
  *) usage 1 ;;
esac

mkdir -p "$APK_DIR" "$LIB_DIR"

if [ "$MODE" = tree ]; then
  [ -d "$ARG" ] || die "not a directory: $ARG"
  APK_SRC="$(find "$ARG" -type f \( -name 'HCKeyboardHelper.apk' -o -name 'keyboard.apk' \) 2>/dev/null | head -n1 || true)"
  [ -n "$APK_SRC" ] || die "could not find keyboard.apk / HCKeyboardHelper.apk under $ARG"
  cp -- "$APK_SRC" "$APK_DEST"
  for lib in "${LIBS[@]}"; do
    src="$(find "$ARG" -type f -name "$lib" 2>/dev/null | head -n1 || true)"
    [ -n "$src" ] || die "could not find $lib under $ARG"
    cp -- "$src" "$LIB_DIR/$lib"
  done
else
  command -v adb >/dev/null || die "adb not found in PATH"
  ADB=(adb)
  [ -n "$ARG" ] && ADB+=(-s "$ARG")
  "${ADB[@]}" get-state >/dev/null 2>&1 || die "no adb device (check 'adb devices')"

  # helper APK: ask package manager first (works on stock and port), fallback to known stock path
  pkg_path="$("${ADB[@]}" shell pm path com.hc.hckeyboardhelper 2>/dev/null | tr -d '\r' | sed -n 's/^package://p' | head -n1 || true)"
  if [ -z "$pkg_path" ]; then
    pkg_path="/system/preload/app/keyboard.apk"
  fi
  "${ADB[@]}" pull "$pkg_path" "$APK_DEST" >/dev/null || die "failed to pull $pkg_path"

  for lib in "${LIBS[@]}"; do
    src=""
    for cand in "/system/lib64/$lib" "/product/lib64/$lib" "/system/lib/$lib"; do
      if "${ADB[@]}" shell "[ -f '$cand' ]" >/dev/null 2>&1; then src="$cand"; break; fi
    done
    [ -n "$src" ] || die "could not locate $lib on device (tried /system/lib64, /product/lib64, /system/lib)"
    "${ADB[@]}" pull "$src" "$LIB_DIR/$lib" >/dev/null || die "failed to pull $src"
  done
fi

echo "Extracted (git-ignored, do NOT commit or redistribute):"
for f in "$APK_DEST" "$LIB_DIR"/libNlscan*.so; do
  [ -f "$f" ] || continue
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$f"
  else
    shasum -a 256 "$f"
  fi
done
echo
echo "Tip: on a fresh install the stock helper may need its preferences seeded; see hc600s-tools/seed-hckeyboard-prefs.sh."
