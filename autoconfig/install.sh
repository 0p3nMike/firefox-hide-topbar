#!/usr/bin/env bash
# install or remove the firefox autoconfig files on linux or macos.
# usage:
#   sudo ./install.sh
#   sudo ./install.sh remove
#   sudo FIREFOX_DIR=/opt/firefox ./install.sh
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)

if [ -n "${FIREFOX_DIR:-}" ]; then
  ff="$FIREFOX_DIR"
elif [ "$(uname -s)" = "Darwin" ]; then
  ff="/Applications/Firefox.app/Contents/Resources"
elif [ -d "/usr/lib/firefox" ]; then
  ff="/usr/lib/firefox"
elif [ -d "/usr/lib64/firefox" ]; then
  ff="/usr/lib64/firefox"
else
  echo "could not find firefox install dir; set FIREFOX_DIR and rerun" >&2
  exit 1
fi

if [ "${1:-}" = "remove" ]; then
  rm -f "$ff/mozilla.cfg" "$ff/defaults/pref/autoconfig.js"
  echo "removed from $ff; fully quit and reopen firefox"
else
  install -d "$ff/defaults/pref"
  install -m 644 "$here/mozilla.cfg" "$ff/mozilla.cfg"
  install -m 644 "$here/autoconfig.js" "$ff/defaults/pref/autoconfig.js"
  echo "installed to $ff; fully quit and reopen firefox"
fi
