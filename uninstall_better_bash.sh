#!/usr/bin/env bash
set -euo pipefail

# Uninstall script (no flags):
# - Removes the managed Starship+ble.sh block from ~/.bashrc
# - Deletes the local ble.sh directory
# - Uninstalls Starship (tries apt first, then common script locations)

BASHRC="${HOME}/.bashrc"
MARK_START="# >>> starship+ble.sh (managed) >>>"
MARK_END="# <<< starship+ble.sh (managed) <<<"
BLE_DIR="${HOME}/.local/share/ble.sh"

echo "[1/4] Backup ~/.bashrc (if it exists)"
if [[ -f "$BASHRC" ]]; then
  cp "$BASHRC" "${BASHRC}.bak.$(date +%Y%m%d%H%M%S)"
else
  echo "  - No ~/.bashrc found; creating an empty one."
  touch "$BASHRC"
fi

echo "[2/4] Remove managed block from ~/.bashrc"
tmp="$(mktemp)"
awk -v start="$MARK_START" -v end="$MARK_END" '
  $0==start {inside=1; next}
  $0==end   {inside=0; next}
  !inside {print}
' "$BASHRC" > "$tmp"
cat "$tmp" > "$BASHRC"
rm -f "$tmp"
echo "  - Removed (if present)."

echo "[3/4] Uninstall ble.sh (local files)"
if [[ -d "$BLE_DIR" ]]; then
  rm -rf "$BLE_DIR"
  echo "  - Deleted $BLE_DIR"
else
  echo "  - ble.sh directory not found; skipping."
fi

echo "[4/4] Uninstall Starship"
# Try apt removal first (covers apt-based installs)
if dpkg -s starship >/dev/null 2>&1; then
  sudo apt remove -y starship
  sudo apt autoremove -y
  echo "  - Removed starship via apt."
else
  echo "  - starship not installed via apt (or dpkg can't see it)."
fi

# Remove common binary locations for script/manual installs
removed_any=0
for p in \
  "$HOME/.local/bin/starship" \
  "/usr/local/bin/starship" \
  "/usr/bin/starship" \
  "/bin/starship"; do
  if [[ -f "$p" ]]; then
    # /usr/local/bin or /usr/bin may require sudo
    if [[ "$p" == /usr/* || "$p" == /bin/* ]]; then
      sudo rm -f "$p"
    else
      rm -f "$p"
    fi
    echo "  - Removed $p"
    removed_any=1
  fi
done

# If starship is still on PATH, tell the user what path it's coming from
if command -v starship >/dev/null 2>&1; then
  echo "  - NOTE: 'starship' is still found at: $(command -v starship)"
  echo "    It may be installed somewhere else (e.g., cargo/bin)."
  # Common cargo location
  if [[ -f "$HOME/.cargo/bin/starship" ]]; then
    rm -f "$HOME/.cargo/bin/starship"
    echo "  - Removed $HOME/.cargo/bin/starship"
  fi
  # Re-check
  if command -v starship >/dev/null 2>&1; then
    echo "  - Still present after cleanup. Path now: $(command -v starship)"
    echo "    Remove it manually from that location if you want it fully gone."
  else
    echo "  - Starship removed."
  fi
else
  if [[ "$removed_any" -eq 0 ]]; then
    echo "  - starship not found on PATH; nothing to remove."
  else
    echo "  - Starship removed."
  fi
fi

echo "Done."
echo "Reload your shell with: source ~/.bashrc"
