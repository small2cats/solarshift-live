#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[*] Installing SolarShift Live KDE Plasma 6 Wallpaper Plugin..."
mkdir -p "${HOME}/.local/share/plasma/wallpapers/solarshift-live" \
         "${HOME}/.local/share/wallpapers/SolarShift/images" \
         "${HOME}/.local/bin" \
         "${HOME}/.config/systemd/user"

cp -a "${ROOT_DIR}/plasmoid/." "${HOME}/.local/share/plasma/wallpapers/solarshift-live/"
install -m 755 "${ROOT_DIR}/bin/seasonal-dynamic-wallpaper" "${HOME}/.local/bin/seasonal-dynamic-wallpaper"
ln -sf "${HOME}/.local/bin/seasonal-dynamic-wallpaper" "${HOME}/.local/bin/rice-status"
ln -sf "${HOME}/.local/bin/seasonal-dynamic-wallpaper" "${HOME}/.local/bin/set-season"
ln -sf "${HOME}/.local/bin/seasonal-dynamic-wallpaper" "${HOME}/.local/bin/set-slot"

install -m 644 "${ROOT_DIR}/systemd/solarshift.service" "${HOME}/.config/systemd/user/solarshift.service"
install -m 644 "${ROOT_DIR}/systemd/solarshift.timer" "${HOME}/.config/systemd/user/solarshift.timer"

if [ -f "${ROOT_DIR}/solarshift-wallpapers-1080p.tar.gz" ]; then
  echo "[*] Extracting 1080p wallpaper pack..."
  tar -xzf "${ROOT_DIR}/solarshift-wallpapers-1080p.tar.gz" -C "${HOME}/.local/share/wallpapers/"
fi

systemctl --user daemon-reload
systemctl --user enable --now solarshift.timer
echo "[+] SolarShift installed! Download the wallpaper pack from GitHub Releases if not extracted yet."
