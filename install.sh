#!/bin/bash
# Installs the newest Ship Lite in the Applications folder inside your home
# folder, and removes the older Ship Lite it replaces. No admin password.
#
# It's safe to run from a terminal inside the old Ship Lite: everything is
# downloaded and checked first, then the swap finishes on its own after the
# old app closes. The old app goes only once the new one is open. Your
# projects, chats and settings are copied, never deleted.
#
#   --check   download and check everything, say what would happen, change nothing
set -euo pipefail

FEED="${SHIPLITE_FEED:-https://github.com/adambwhitten/ship-lite-releases/releases/latest/download}"
SYSTEM_APPS="${SHIPLITE_SYSTEM_APPS:-/Applications}"
OPEN="${SHIPLITE_OPEN:-/usr/bin/open}"
DEST="$HOME/Applications/Ship Lite.app"
WORK="$HOME/Library/Caches/ship-lite-install"
LOG="$HOME/Library/Logs/ship-lite-install.log"
SIGNED_BY='identifier "com.shiplite.next" and anchor apple generic and certificate leaf[subject.OU] = "752UCF5A6Z"'

stop() { echo "Stopped: $1 Nothing was changed." >&2; exit 1; }
id_of() { /usr/bin/defaults read "$1/Contents/Info" CFBundleIdentifier 2>/dev/null || true; }
version_of() { /usr/bin/defaults read "$1/Contents/Info" CFBundleShortVersionString 2>/dev/null || true; }

# ---- the second half, on its own after the terminal may be gone ------------
if [ "${1:-}" = --finish ]; then
  shift
  say() { echo "$(date '+%H:%M:%S') $*"; }
  pids() { /usr/bin/pgrep -f "^$1/Contents/MacOS/" || true; }
  # A fresh start, as if you'd clicked it: nothing from the terminal or agent
  # that ran this carries over into the app.
  open_app() {
    /usr/bin/env -i HOME="$HOME" USER="${USER:-$(id -un)}" LOGNAME="${USER:-$(id -un)}" \
      SHELL="${SHELL:-/bin/zsh}" TMPDIR="${TMPDIR:-/tmp}" LANG="${LANG:-en_US.UTF-8}" \
      ${SSH_AUTH_SOCK:+SSH_AUTH_SOCK="$SSH_AUTH_SOCK"} \
      PATH=/usr/bin:/bin:/usr/sbin:/sbin "$OPEN" "$1"
  }
  # Long enough for whoever started this to say what's happening.
  sleep "${SHIPLITE_WAIT:-10}"

  for app in "$@"; do
    for sig in TERM KILL; do
      p=$(pids "$app"); [ -n "$p" ] || break
      say "closing $app"
      # shellcheck disable=SC2086
      kill -$sig $p 2>/dev/null || true
      for _ in 1 2 3 4 5 6 7 8 9 10; do [ -n "$(pids "$app")" ] || break; sleep 1; done
    done
  done

  # The edition without a server kept its things under its own names.
  S="$HOME/Library/Application Support"
  if [ -d "$HOME/.ship-lite-serverless" ] && [ ! -e "$HOME/.ship-lite" ]; then
    if cp -cRp "$HOME/.ship-lite-serverless" "$HOME/.ship-lite" 2>/dev/null || cp -Rp "$HOME/.ship-lite-serverless/." "$HOME/.ship-lite/"; then
      say "copied workspaces and chats"
    else
      say "couldn't copy every workspace; the originals are still in ~/.ship-lite-serverless"
    fi
  fi
  if [ ! -e "$S/ShipLite-Next/app_state.json" ] && [ ! -e "$S/ShipLite/app_state.json" ] && [ -f "$S/ShipLite-Serverless/app_state.json" ]; then
    mkdir -p "$S/ShipLite-Next"
    for f in app_state.json pins.json; do
      [ ! -f "$S/ShipLite-Serverless/$f" ] || cp -p "$S/ShipLite-Serverless/$f" "$S/ShipLite-Next/$f"
    done
    say "copied the workspace list"
  fi

  mkdir -p "$HOME/Applications"
  if [ -e "$DEST" ] && ! mv "$DEST" "$WORK/previous.app"; then
    say "FAILED: macOS didn't allow replacing $DEST. The old app is still there."
    open_app "$DEST"; exit 1
  fi
  if ! /usr/bin/ditto "$WORK/new/Ship Lite.app" "$DEST"; then
    say "FAILED: couldn't copy the new app into place"
    rm -rf "$DEST"; [ ! -e "$WORK/previous.app" ] || mv "$WORK/previous.app" "$DEST"
    [ ! -e "$DEST" ] || open_app "$DEST"
    [ -e "$DEST" ] || [ $# -eq 0 ] || open_app "$1"
    exit 1
  fi
  # Out of the way first, so it can't be reopened halfway and the new one
  # knows it's the only one. Kept until the new one is running.
  mkdir -p "$WORK/old"
  n=0; FROM=(); KEPT=()
  for app in "$@"; do
    [ "$app" != "$DEST" ] || continue
    n=$((n + 1))
    if mv "$app" "$WORK/old/$n.app" 2>/dev/null; then FROM+=("$app"); KEPT+=("$WORK/old/$n.app")
    else say "couldn't remove $app; drag it to the Trash"; fi
  done
  open_app "$DEST" || say "macOS didn't open it"
  sleep 12
  if [ -z "$(pids "$DEST")" ]; then
    say "FAILED: the new app was installed but isn't running, so nothing old was removed."
    say "If macOS or your company's security blocked it, that's their call. Ask them."
    for ((i = 0; i < ${#FROM[@]}; i++)); do mv "${KEPT[$i]}" "${FROM[$i]}" || say "the old app is in ${KEPT[$i]}"; done
    if [ -e "$WORK/previous.app" ]; then rm -rf "$DEST"; mv "$WORK/previous.app" "$DEST"; open_app "$DEST"; say "put the old app back"
    elif [ $# -gt 0 ]; then open_app "$1"; say "reopened the old app"; fi
    exit 1
  fi
  for ((i = 0; i < ${#FROM[@]}; i++)); do
    rm -rf "${KEPT[$i]}"; say "removed ${FROM[$i]}"
  done
  say "DONE: Ship Lite $(version_of "$DEST") is open"
  rm -rf "$WORK"
  exit 0
fi

# ---- the first half: look, download, check ---------------------------------
[ "$(uname -m)" = arm64 ] || stop "Ship Lite needs a Mac with an Apple chip."
OS=$(/usr/bin/sw_vers -productVersion)
[ "$(printf '14.4\n%s\n' "$OS" | sort -t. -k1,1n -k2,2n | head -1)" = 14.4 ] || stop "Ship Lite needs macOS 14.4 or later. This Mac has $OS."

OLD=()
for app in "$HOME/Applications/"*.app "$SYSTEM_APPS/"*.app; do
  case "$(id_of "$app")" in
    com.shiplite.app | com.shiplite.serverless | com.shiplite.next)
      if [ -w "$(dirname "$app")" ] && [ -w "$app" ]; then
        OLD+=("$app"); echo "Will replace: $app ($(version_of "$app"))"
      else
        echo "Can't change: $app. It needs an admin. The new one will go in $DEST."
      fi ;;
  esac
done
[ ${#OLD[@]} -gt 0 ] || echo "No older Ship Lite to replace."

rm -rf "$WORK"; mkdir -p "$WORK/new" "$(dirname "$LOG")"
echo "Downloading…"
curl -fsSL "$FEED/Ship-Lite.zip" -o "$WORK/Ship-Lite.zip" || stop "the download didn't work."
/usr/bin/ditto -x -k "$WORK/Ship-Lite.zip" "$WORK/new" || stop "the download is damaged."
/usr/bin/codesign --verify --deep --strict -R="$SIGNED_BY" "$WORK/new/Ship Lite.app" 2>/dev/null ||
  stop "the download isn't signed the way Ship Lite always is."
NEW=$(version_of "$WORK/new/Ship Lite.app")
echo "Checked: Ship Lite $NEW, signature good."

if [ "${1:-}" = --check ]; then
  rm -rf "$WORK"; echo "Only checking, so nothing was changed."; exit 0
fi

# This script again, cut loose from this terminal so closing the old app can't
# stop it halfway. When it's piped in there's no file, so fetch one.
if [ -f "${BASH_SOURCE[0]:-}" ]; then
  cp "${BASH_SOURCE[0]}" "$WORK/install.sh"
else
  curl -fsSL "https://raw.githubusercontent.com/adambwhitten/ship-lite-releases/main/install.sh" -o "$WORK/install.sh" || stop "the installer didn't download."
fi
: > "$LOG"
SL_LOG="$LOG" /usr/bin/perl -MPOSIX -e 'exit if fork; POSIX::setsid(); exit if fork; open STDIN,"<","/dev/null"; open STDOUT,">>",$ENV{SL_LOG}; open STDERR,">&STDOUT"; exec "/bin/bash",@ARGV' \
  "$WORK/install.sh" --finish ${OLD[@]+"${OLD[@]}"} || stop "couldn't start the last step."
echo
echo "Ready. In about 10 seconds the old Ship Lite closes, and Ship Lite $NEW opens by itself."
echo "If this terminal is inside the old app, it closes too. That's expected."
echo "How it went: $LOG"
