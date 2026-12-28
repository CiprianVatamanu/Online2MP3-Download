#!/bin/bash
# Installs Online2MP3 on a Mac, or brings it up to date. In the Terminal:
#   curl -fsSL https://raw.githubusercontent.com/CiprianVatamanu/Online2MP3-Download/main/mac.sh | bash
set -euo pipefail

stop() { echo; echo "$1"; exit 1; }

install() {
  local page=https://github.com/CiprianVatamanu/Online2MP3-Download/releases place="${ONLINE2MP3_PLACE:-/Applications}" work version name sum new app copy id
  [ "$(uname)" = Darwin ] || stop "Online2MP3 is a Mac app. It needs macOS 14 or newer on Apple silicon."
  if [ "$(uname -m)" != arm64 ] && [ "$(sysctl -in sysctl.proc_translated 2>/dev/null || echo 0)" != 1 ]; then
    stop "Online2MP3 needs an Apple silicon Mac (M1 or newer)."
  fi
  [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 14 ] || stop "Online2MP3 needs macOS 14 or newer."
  [ -w "$place" ] || place=/Applications
  [ -w "$place" ] || place="$HOME/Applications"
  work=$(mktemp -d)
  # shellcheck disable=SC2064
  trap "hdiutil detach -quiet -force '$work/installer' 2>/dev/null; rm -rf '${work:?}'" EXIT

  echo "Looking for the newest Online2MP3..."
  curl -fsSL "$page/latest/download/latest.txt" -o "$work/latest.txt" || stop "The page with the installers doesn't answer. Try again later."
  head -1 "$work/latest.txt" > "$work/latest.json"
  version=$(plutil -extract version raw -o - "$work/latest.json")
  name=$(plutil -extract mac.name raw -o - "$work/latest.json")
  sum=$(plutil -extract mac.sha256 raw -o - "$work/latest.json")

  echo "Downloading Online2MP3 $version..."
  curl -fL --progress-bar "$page/download/v$version/$name" -o "$work/$name"
  echo "$sum  $work/$name" | shasum -a 256 -c - > /dev/null 2>&1 || stop "The download isn't complete. Try again."
  mkdir "$work/installer"
  hdiutil attach "$work/$name" -quiet -nobrowse -readonly -noautoopen -mountpoint "$work/installer"
  # The app's name is read from the download, so it can change without changing this script.
  new=$(basename "$(ls -d "$work/installer/"*.app | head -1)")
  mkdir "$work/new" "$work/old"
  ditto "$work/installer/$new" "$work/new/$new"
  # Signed with the app's own certificate, or by the maker's team at Apple (up to 1.5.1).
  codesign --verify --deep --strict -R='certificate leaf = H"6b1421760c5e5f2ef1d95c014c7a28bba2403ce2" or (anchor apple generic and certificate leaf[subject.OU] = "S3QBKC9M56")' "$work/new/$new" \
    || stop "The downloaded app isn't signed by its maker. Nothing was changed."
  app="$place/$new"
  id=$(plutil -extract CFBundleIdentifier raw -o - "$work/new/$new/Contents/Info.plist")

  "$work/new/$new/Contents/MacOS/$(plutil -extract CFBundleExecutable raw -o - "$work/new/$new/Contents/Info.plist")" --quit \
    || stop "Online2MP3 is still open. Quit it, then run this again."
  mkdir -p "$place"
  # Older copies make room, also those with an earlier name (YouTubeToMP3).
  for copy in "$place"/*.app; do
    if [ "$(plutil -extract CFBundleIdentifier raw -o - "$copy/Contents/Info.plist" 2>/dev/null)" = "$id" ]; then
      mv "$copy" "$work/old/" || { restore; blocked; }
    fi
  done
  if [ -e "$app" ] || ! mv "$work/new/$new" "$app"; then restore; blocked; fi
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app" >/dev/null 2>&1 || true
  echo "Setting up download tools..."
  "$app/Contents/MacOS/$(plutil -extract CFBundleExecutable raw -o - "$app/Contents/Info.plist")" --prepare || true
  open "$app"
  echo
  echo "Online2MP3 $version is installed and open."
}

# Uses the folders of install().
restore() {
  local copy
  for copy in "$work/old/"*.app; do
    if [ -e "$copy" ]; then mv "$copy" "$place/" || true; fi
  done
}

blocked() {
  stop "macOS didn't let this window replace Online2MP3. Open System Settings > Privacy & Security > App Management, turn on Terminal, and run this again."
}

install
