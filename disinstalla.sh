#!/bin/bash
# Toglie ChillBefore dall'avvio automatico. I tuoi dati in ~/chillbefore restano.
set -u
sudo systemctl disable --now chillbefore.service 2>/dev/null
sudo rm -f /etc/systemd/system/chillbefore.service /etc/udev/rules.d/99-chillbefore-backlight.rules
sudo systemctl daemon-reload
rm -f "$HOME/.config/autostart/chillbefore.desktop" "$HOME/.local/share/applications/chillbefore.desktop"
echo "ChillBefore disinstallato. I dati sono ancora in $HOME/chillbefore (cancellala a mano se vuoi)."
