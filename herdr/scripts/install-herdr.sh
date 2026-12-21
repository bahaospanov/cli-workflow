#!/usr/bin/env bash
# Install herdr 0.9.4 with my tmux image fix: write the formula of the local
# Homebrew tap baha/local (herdr.rb + the patch) and build it from source.
set -euo pipefail

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TAP="baha/local"
FORMULA="$TAP/herdr"

if ! command -v brew >/dev/null 2>&1; then
  echo "ERROR: Homebrew not found. Install it first: https://brew.sh" >&2
  exit 1
fi

if brew list --formula herdr >/dev/null 2>&1 \
  && ! grep -q '"tap": *"baha/local"' "$(brew --prefix herdr)/INSTALL_RECEIPT.json" 2>/dev/null; then
  echo "ERROR: herdr is installed from another tap, and brew takes a formula name from one tap only." >&2
  echo "       Run 'brew uninstall herdr', then rerun this script." >&2
  exit 1
fi

if ! brew tap | grep -qx "$TAP"; then
  echo "==> Creating local tap $TAP"
  brew tap-new --no-git "$TAP"
fi

# Homebrew 7 refuses to load a formula from a tap nobody trusted.
if brew trust --help >/dev/null 2>&1 \
  && ! brew trust --json=v1 | grep -qE "\"($TAP|$FORMULA)\""; then
  echo "ERROR: Homebrew won't load $FORMULA until you trust it, so it can't build herdr." >&2
  echo "       Run 'brew trust --formula $FORMULA', then rerun this script." >&2
  exit 1
fi

TAP_FORMULA="$(brew --repository "$TAP")/Formula/herdr.rb"
mkdir -p "$(dirname "$TAP_FORMULA")"

NEW_FORMULA="$(mktemp)"
trap 'rm -f "$NEW_FORMULA"' EXIT
{
  cat "$MODULE_DIR/herdr.rb"
  echo "__END__"
  cat "$MODULE_DIR/tmux-kitty-graphics.patch"
} > "$NEW_FORMULA"

CHANGED=0
if ! cmp -s "$NEW_FORMULA" "$TAP_FORMULA"; then
  cp "$NEW_FORMULA" "$TAP_FORMULA"
  CHANGED=1
  echo "Wrote $TAP_FORMULA"
fi

BUILT=1
if ! brew list --formula herdr >/dev/null 2>&1; then
  echo "==> Building herdr from source"
  brew install --build-from-source "$FORMULA"
elif [ -n "$(brew outdated --formula --quiet "$FORMULA")" ]; then
  echo "==> Rebuilding herdr: the formula has a newer revision"
  brew upgrade --build-from-source "$FORMULA"
elif [ "$CHANGED" -eq 1 ]; then
  echo "==> Rebuilding herdr: the formula changed"
  brew reinstall --build-from-source "$FORMULA"
else
  BUILT=0
  echo "    OK       herdr is built from the current formula"
fi

if [ "$BUILT" -eq 1 ]; then
  echo
  echo "Quit and restart herdr to run the new build. The fix lives in the client, so the server can stay up."
fi
