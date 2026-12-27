#!/bin/bash
# Installs YouTube to MP3 on a Mac, or brings it up to date. In the Terminal:
#   curl -fsSL https://raw.githubusercontent.com/CiprianVatamanu/YouTubeToMP3-Download/main/mac.sh | bash
set -euo pipefail

stop() { echo; echo "$1"; exit 1; }

install() {
  local page=https://github.com/CiprianVatamanu/YouTubeToMP3-Download/releases place=/Applications work version name sum app
  [ "$(uname)" = Darwin ] || stop "YouTube to MP3 is a Mac app. It needs macOS 14 or newer on Apple silicon."
  if [ "$(uname -m)" != arm64 ] && [ "$(sysctl -in sysctl.proc_translated 2>/dev/null || echo 0)" != 1 ]; then
    stop "YouTube to MP3 needs an Apple silicon Mac (M1 or newer)."
  fi
  [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 14 ] || stop "YouTube to MP3 needs macOS 14 or newer."
  [ -w "$place" ] || place="$HOME/Applications"
  app="$place/YouTubeToMP3.app"
  work=$(mktemp -d)
  # shellcheck disable=SC2064
  trap "hdiutil detach -quiet -force '$work/installer' 2>/dev/null; rm -rf '${work:?}'" EXIT

  echo "Looking for the newest YouTube to MP3..."
  curl -fsSL "$page/latest/download/latest.txt" -o "$work/latest.txt" || stop "The page with the installers doesn't answer. Try again later."
  head -1 "$work/latest.txt" > "$work/latest.json"
  version=$(plutil -extract version raw -o - "$work/latest.json")
  name=$(plutil -extract mac.name raw -o - "$work/latest.json")
  sum=$(plutil -extract mac.sha256 raw -o - "$work/latest.json")

  echo "Downloading YouTube to MP3 $version..."
  curl -fL --progress-bar "$page/download/v$version/$name" -o "$work/$name"
  echo "$sum  $work/$name" | shasum -a 256 -c - > /dev/null 2>&1 || stop "The download isn't complete. Try again."
  mkdir "$work/installer"
  hdiutil attach "$work/$name" -quiet -nobrowse -readonly -noautoopen -mountpoint "$work/installer"
  ditto "$work/installer/YouTubeToMP3.app" "$work/YouTubeToMP3.app"
  codesign --verify --deep --strict "$work/YouTubeToMP3.app"

  if pgrep -xq YouTubeToMP3; then
    echo "YouTube to MP3 is open. Closing it to update..."
    "$work/YouTubeToMP3.app/Contents/MacOS/YouTubeToMP3" --quit || stop "YouTube to MP3 is still open. Quit it, then run this again."
  fi
  mkdir -p "$place"
  if [ -e "$app" ] && ! mv "$app" "$work/old.app"; then blocked; fi
  if ! mv "$work/YouTubeToMP3.app" "$app"; then
    if [ -e "$work/old.app" ]; then mv "$work/old.app" "$app"; fi
    blocked
  fi
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app" >/dev/null 2>&1 || true
  echo "Setting up download tools..."
  "$app/Contents/MacOS/YouTubeToMP3" --prepare || true
  open "$app"
  echo
  echo "YouTube to MP3 $version is installed and open."
}

blocked() {
  stop "macOS didn't let this window replace YouTube to MP3. Open System Settings > Privacy & Security > App Management, turn on Terminal, and run this again."
}

install
