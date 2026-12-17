#!/bin/bash
# ChillBefore - installazione su Raspberry Pi OS (Pi 5, Bookworm o successivo)
# Uso:  bash installa.sh      (NON con sudo: la password te la chiede da solo)
set -euo pipefail
if [ "$(id -u)" -eq 0 ]; then echo "Lancialo senza sudo:  bash installa.sh"; exit 1; fi

SRC="$(cd "$(dirname "$0")" && pwd)"
APP="$HOME/chillbefore"
USER_NAME="$(id -un)"
echo "==> Installo ChillBefore in $APP"

echo "==> 1/6 Pacchetti (Python, font emoji, Chromium)"
sudo apt-get update
PKGS="python3 git fonts-noto-color-emoji"
if ! command -v chromium >/dev/null && ! command -v chromium-browser >/dev/null; then
  if grep -q 'Candidate: [0-9]' <<<"$(apt-cache policy chromium)"; then PKGS="$PKGS chromium"; else PKGS="$PKGS chromium-browser"; fi
fi
# shellcheck disable=SC2086
sudo apt-get install -y $PKGS

echo "==> 2/6 Copio i file (i tuoi dati non vengono toccati)"
mkdir -p "$APP"
if [ "$SRC" != "$APP" ]; then
  cp "$SRC/server.py" "$SRC/index.html" "$SRC/kiosk.sh" "$SRC/disinstalla.sh" "$SRC/README.md" "$APP/"
  for f in frigo.db chiave.txt chiave_groq.txt; do
    if [ -f "$SRC/$f" ] && [ ! -s "$APP/$f" ]; then cp "$SRC/$f" "$APP/"; echo "    importato $f"; fi
  done
fi
chmod +x "$APP/kiosk.sh" "$APP/disinstalla.sh"
touch "$APP/chiave.txt" "$APP/chiave_groq.txt"; chmod 600 "$APP/chiave.txt" "$APP/chiave_groq.txt"

echo "==> 3/6 Server che parte all'accensione (systemd)"
sudo tee /etc/systemd/system/chillbefore.service >/dev/null <<UNIT
[Unit]
Description=ChillBefore
After=network-online.target
Wants=network-online.target

[Service]
User=$USER_NAME
WorkingDirectory=$APP
ExecStart=/usr/bin/python3 $APP/server.py
Restart=always
RestartSec=3
Environment=PYTHONUNBUFFERED=1

[Install]
WantedBy=multi-user.target
UNIT
sudo systemctl daemon-reload
sudo systemctl enable chillbefore.service
sudo systemctl restart chillbefore.service

echo "==> 4/6 Schermo intero all'avvio del desktop"
mkdir -p "$HOME/.config/autostart" "$HOME/.local/share/applications"
DESK="[Desktop Entry]
Type=Application
Name=ChillBefore
Comment=Il tuo frigo, senza sprechi
Exec=$APP/kiosk.sh
Icon=applications-other
Terminal=false
Categories=Utility;"
printf '%s\n' "$DESK" > "$HOME/.config/autostart/chillbefore.desktop"
printf '%s\n' "$DESK" > "$HOME/.local/share/applications/chillbefore.desktop"

echo "==> 5/6 Spegnimento dello schermo in standby"
sudo apt-get install -y wlopm wlr-randr || echo "    (wlopm/wlr-randr non disponibili: lo standby userà solo lo schermo nero)"
sudo tee /etc/udev/rules.d/99-chillbefore-backlight.rules >/dev/null <<'RULE'
SUBSYSTEM=="backlight", ACTION=="add", RUN+="/bin/chgrp video /sys/class/backlight/%k/bl_power", RUN+="/bin/chmod g+w /sys/class/backlight/%k/bl_power"
RULE
sudo usermod -aG video,input "$USER_NAME"
BL=no
for f in /sys/class/backlight/*/bl_power; do
  [ -e "$f" ] || continue
  sudo chgrp video "$f"; sudo chmod g+w "$f"; BL=yes
done

echo "==> 6/6 Controllo"
ok=no
for _ in $(seq 15); do
  if python3 -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:8000',timeout=1)" 2>/dev/null; then ok=yes; break; fi
  sleep 1
done
echo
if [ "$ok" = yes ]; then echo "OK: il server risponde su http://127.0.0.1:8000"
else echo "ATTENZIONE: il server non risponde. Guarda l'errore con:  journalctl -u chillbefore -n 30"; fi
if [ "$BL" = yes ]; then echo "OK: display con retroilluminazione controllabile, lo standby puo' spegnerlo davvero"
elif command -v wlopm >/dev/null; then echo "OK: schermo HDMI, lo standby lo spegne togliendo il segnale (wlopm). Provalo con:  python3 ~/chillbefore/server.py --prova-schermo"
else echo "Nota: nessun metodo per spegnere lo schermo trovato: in standby diventa solo nero"; fi
echo
echo "Fatto! Riavvia con:  sudo reboot"
echo "Per uscire dallo schermo intero: Alt+F4. Per riaprirlo: menu > Accessori > ChillBefore"
