#!/bin/bash
# Apre ChillBefore a schermo intero (una sola volta, anche se lanciato due volte)
exec 9>"/tmp/chillbefore-kiosk-$(id -u).lock"
flock -n 9 || exit 0
for _ in $(seq 60); do
  python3 -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:8000',timeout=1)" 2>/dev/null && break
  sleep 1
done
BROWSER="$(command -v chromium || command -v chromium-browser)"
exec "$BROWSER" --kiosk --noerrdialogs --disable-infobars --no-first-run \
  --password-store=basic --disable-session-crashed-bubble --disable-features=Translate \
  --touch-events=enabled --ozone-platform-hint=auto --enable-wayland-ime \
  --check-for-update-interval=31536000 --user-data-dir="$HOME/.config/chillbefore-chromium" \
  http://127.0.0.1:8000
