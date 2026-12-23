#!/bin/bash
# Installs or updates the usage collector on a Mac. Safe to run again. release.ts fills in the version and checksums.
main() {
  set -euo pipefail
  local from="${USAGE_TELEMETRY_DOWNLOAD:-https://github.com/Priyajit-tech/ai-usage-dashboard/releases/download/v0.5.0}" base="${USAGE_TELEMETRY_HOME:-$HOME}/.usage-telemetry" keep="" name sum
  say() { printf '\n==> %s\n' "$1"; }
  fail() { printf '\nStopped: %s\n' "$1" >&2; exit 1; }
  [ "$(uname)" = Darwin ] || fail "this command is for a Mac."
  # Asks the hardware: a Terminal running under Rosetta calls itself Intel.
  if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || true)" = 1 ]; then name=mac-arm64 sum=06db591fc01404546483047495f9ac5279ec499a765ba0a74f575fabfd3526d9; else name=mac-x64 sum=f990a52ffaba78de4daf0b4090291f312d3dfde9df2166a0f24e784b71f94049; fi
  work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
  say "Downloading version 0.5.0"
  curl -fL --progress-bar --retry 2 --connect-timeout 30 "$from/usage-collector-$name.zip" -o "$work/program.zip" || fail "the program could not be downloaded. Check your internet connection and try again. Nothing was changed."
  [ "$(shasum -a 256 "$work/program.zip" | cut -d' ' -f1)" = "$sum" ] || fail "the download is damaged or not the expected file. Try again. If it happens twice, tell your admin. Nothing was changed."
  unzip -q "$work/program.zip" -d "$work" || fail "the program could not be unpacked. Nothing was changed."
  if [ -f "$base/config.json" ]; then keep="--keep"; say "Updating. Your settings stay."; else say "Installing"; fi
  "$work/usage-collector" install $keep || fail "see the message above."
  say "Done. This is its status:"
  "$base/usage-collector" status
}
main
