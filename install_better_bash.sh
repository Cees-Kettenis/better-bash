#!/usr/bin/env bash
set -euo pipefail

# Installs Starship + ble.sh on Debian/LMDE, then appends an idempotent block to ~/.bashrc.
# Safe to run multiple times.

BASHRC="${HOME}/.bashrc"
MARK_START="# >>> starship+ble.sh (managed) >>>"
MARK_END="# <<< starship+ble.sh (managed) <<<"

echo "[1/5] Prereqs"
sudo apt update
sudo apt install -y curl git make gawk ca-certificates unzip >/dev/null

echo "[2/5] Install Starship"
if ! command -v starship >/dev/null 2>&1; then
  # Try apt first; if missing, fall back to official installer.
  if apt-cache show starship >/dev/null 2>&1; then
    sudo apt install -y starship
  else
    curl -sS https://starship.rs/install.sh | sh -s -- -y
  fi
else
  echo "  - starship already installed: $(starship --version | head -n1)"
fi

echo "[3/5] Install ble.sh"
BLE_DIR="${HOME}/.local/share/ble.sh"
if [ ! -d "${BLE_DIR}/.git" ]; then
  mkdir -p "$(dirname "$BLE_DIR")"
  git clone --depth 1 https://github.com/akinomyoga/ble.sh.git "$BLE_DIR"
else
  echo "  - ble.sh repo already exists, updating..."
  git -C "$BLE_DIR" pull --ff-only || true
fi

# Build ble.sh if needed
if [ ! -f "${BLE_DIR}/out/ble.sh" ]; then
  make -C "$BLE_DIR"
fi

echo "[4/5] Update ~/.bashrc (backup + idempotent block)"
if [ -f "$BASHRC" ]; then
  cp "$BASHRC" "${BASHRC}.bak.$(date +%Y%m%d%H%M%S)"
else
  touch "$BASHRC"
fi

# Remove old managed block if present (NOTE: don't use awk variable name "in")
tmp="$(mktemp)"
awk -v start="$MARK_START" -v end="$MARK_END" '
  $0==start {inside=1; next}
  $0==end   {inside=0; next}
  !inside {print}
' "$BASHRC" > "$tmp"
cat "$tmp" > "$BASHRC"
rm -f "$tmp"

# Append fresh block
cat >> "$BASHRC" <<'EOF'

# >>> starship+ble.sh (managed) >>>
# Starship prompt
eval "$(starship init bash)"

# ble.sh (bash autosuggestions)
if [[ $- == *i* ]]; then
  source ~/.local/share/ble.sh/out/ble.sh

  # When an auto-suggestion is being shown: TAB accepts/inserts it
  ble-bind -m auto_complete -f TAB auto_complete/insert

  # Many terminals treat TAB as C-i, so bind that too for consistency
  ble-bind -m auto_complete -f C-i auto_complete/insert

  # Execute current input (incl. multiline) with Alt+J
  ble-bind -m emacs  -f 'M-j' accept-line
  ble-bind -m vi_imap -f 'M-j' accept-line
fi
# <<< starship+ble.sh (managed) <<<
EOF

echo "[5/5] Done"
echo "Reload your shell with:  source ~/.bashrc"
echo "Or restart your terminal."
