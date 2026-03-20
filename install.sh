#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROGRAM_PATH="${ROOT_DIR}/keepscreen"

usage() {
  cat <<'EOF'
Usage:
  ./install.sh [--prefix <dir>] [--uninstall]

Defaults:
  --prefix "$HOME/.local"

Installs:
  <prefix>/bin/keepscreen -> (symlink to this repo's keepscreen)
EOF
}

PREFIX="${HOME}/.local"
UNINSTALL=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --prefix)
      [[ $# -ge 2 ]] || { echo "install.sh: --prefix requires a value" >&2; exit 2; }
      PREFIX="$2"
      shift 2
      ;;
    --uninstall)
      UNINSTALL=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "install.sh: unknown arg: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

BIN_DIR="${PREFIX}/bin"
LINK_PATH="${BIN_DIR}/keepscreen"

chmod +x "$PROGRAM_PATH"
mkdir -p "$BIN_DIR"

if [[ "$UNINSTALL" == "1" ]]; then
  if [[ -L "$LINK_PATH" || -f "$LINK_PATH" ]]; then
    rm -f "$LINK_PATH"
    echo "Removed: $LINK_PATH"
  else
    echo "Not found: $LINK_PATH"
  fi
  exit 0
fi

ln -sf "$PROGRAM_PATH" "$LINK_PATH"
echo "Installed: $LINK_PATH"

case ":$PATH:" in
  *":$BIN_DIR:"*)
    ;;
  *)
    echo
    echo "Note: $BIN_DIR is not on your PATH."
    echo "Add this to your shell config (e.g. ~/.zshrc):"
    echo "  export PATH=\"$BIN_DIR:\$PATH\""
    ;;
esac
