#!/usr/bin/env bash
set -euo pipefail

PASTA="$HOME/Library/Application Support/SuperMarioLuso"
JOGO_HTML="$PASTA/super_mario_luso.html"
ICONE_PNG="$PASTA/mario_luso.png"
VER_TXT="$PASTA/versao.txt"
APP_DIR="$HOME/Desktop/mario-luso.app"
URL_VERSAO="https://lusocodigo.org/jogos/super-mario-luso/downloads/versao.json"
URL_HTML="https://lusocodigo.org/jogos/super-mario-luso/index.html"
URL_ICO="https://lusocodigo.org/jogos/super-mario-luso/downloads/mario_luso.png"

rm -rf "$HOME/Desktop/Mario.app" "$HOME/Desktop/Atualizar Mario.command" 2>/dev/null || true
mkdir -p "$PASTA" "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
curl -fsSL --max-time 15 "$URL_ICO" -o "$ICONE_PNG" 2>/dev/null || true

if command -v sips >/dev/null 2>&1 && command -v iconutil >/dev/null 2>&1 && [ -f "$ICONE_PNG" ]; then
  ICONSET="$PASTA/mario_luso.iconset"
  mkdir -p "$ICONSET"
  sips -z 128 128 "$ICONE_PNG" --out "$ICONSET/icon_128x128.png" >/dev/null 2>&1 || true
  sips -z 256 256 "$ICONE_PNG" --out "$ICONSET/icon_128x128@2x.png" >/dev/null 2>&1 || true
  iconutil -c icns "$ICONSET" -o "$APP_DIR/Contents/Resources/mario_luso.icns" >/dev/null 2>&1 || true
fi

cat > "$APP_DIR/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>mario-luso</string>
  <key>CFBundleExecutable</key><string>mario-luso</string>
  <key>CFBundleIdentifier</key><string>org.lusocodigo.marioluso</string>
  <key>CFBundleIconFile</key><string>mario_luso</string>
  <key>CFBundlePackageType</key><string>APPL</string>
</dict>
</plist>
EOF

cat > "$APP_DIR/Contents/MacOS/mario-luso" << 'EOF'
#!/usr/bin/env bash
PASTA="$HOME/Library/Application Support/SuperMarioLuso"
JOGO_HTML="$PASTA/super_mario_luso.html"
VER_TXT="$PASTA/versao.txt"
URL_VERSAO="https://lusocodigo.org/jogos/super-mario-luso/downloads/versao.json"
URL_HTML="https://lusocodigo.org/jogos/super-mario-luso/index.html"

JSON="$(curl -fsSL --max-time 4 "${URL_VERSAO}?t=$(date +%s)" 2>/dev/null || true)"
REMOTA="$(printf '%s' "$JSON" | sed -n 's/.*"versao"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
LOCAL=""
[ -f "$VER_TXT" ] && LOCAL="$(tr -d '[:space:]' < "$VER_TXT")"

if [ ! -s "$JOGO_HTML" ] || { [ -n "$REMOTA" ] && [ "$REMOTA" != "$LOCAL" ]; }; then
  if curl -fsSL --max-time 30 "$URL_HTML" -o "$JOGO_HTML.tmp"; then
    mv -f "$JOGO_HTML.tmp" "$JOGO_HTML"
    [ -n "$REMOTA" ] && printf '%s' "$REMOTA" > "$VER_TXT"
  else
    rm -f "$JOGO_HTML.tmp"
  fi
fi

if [ -s "$JOGO_HTML" ]; then
  URL_LOCAL="file://$JOGO_HTML"
  for app_nav in "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser" "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge"; do
    if [ -x "$app_nav" ]; then
      "$app_nav" --app="$URL_LOCAL" >/dev/null 2>&1 &
      exit 0
    fi
  done
  open "$JOGO_HTML"
fi
EOF
chmod +x "$APP_DIR/Contents/MacOS/mario-luso"

open "$APP_DIR"
