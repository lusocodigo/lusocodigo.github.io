#!/usr/bin/env bash
set -euo pipefail

PASTA="$HOME/Library/Application Support/SuperMarioLuso"
JOGO="$PASTA/super_mario_luso_macos"
ICONE_PNG="$PASTA/lusocodigo.png"
VER_TXT="$PASTA/versao.txt"
APP_DIR="$HOME/Desktop/Mario.app"
ATUAL_CMD="$HOME/Desktop/Atualizar Mario.command"
URL_VERSAO="https://lusocodigo.org/jogos/super-mario-luso/downloads/versao.json"
URL_BIN="https://lusocodigo.org/jogos/super-mario-luso/downloads/super_mario_luso_macos"
URL_ICO="https://lusocodigo.org/jogos/super-mario-luso/downloads/lusocodigo.png"

mkdir -p "$PASTA" "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
curl -fsSL --max-time 15 "$URL_ICO" -o "$ICONE_PNG" 2>/dev/null || true

if command -v sips >/dev/null 2>&1 && command -v iconutil >/dev/null 2>&1 && [ -f "$ICONE_PNG" ]; then
  ICONSET="$PASTA/lusocodigo.iconset"
  mkdir -p "$ICONSET"
  sips -z 128 128 "$ICONE_PNG" --out "$ICONSET/icon_128x128.png" >/dev/null 2>&1 || true
  sips -z 256 256 "$ICONE_PNG" --out "$ICONSET/icon_128x128@2x.png" >/dev/null 2>&1 || true
  iconutil -c icns "$ICONSET" -o "$APP_DIR/Contents/Resources/lusocodigo.icns" >/dev/null 2>&1 || true
fi

cat > "$APP_DIR/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Mario</string>
  <key>CFBundleExecutable</key><string>Mario</string>
  <key>CFBundleIdentifier</key><string>org.lusocodigo.supermario</string>
  <key>CFBundleIconFile</key><string>lusocodigo</string>
  <key>CFBundlePackageType</key><string>APPL</string>
</dict>
</plist>
EOF

cat > "$APP_DIR/Contents/MacOS/Mario" << 'EOF'
#!/usr/bin/env bash
PASTA="$HOME/Library/Application Support/SuperMarioLuso"
JOGO="$PASTA/super_mario_luso_macos"
VER_TXT="$PASTA/versao.txt"
URL_VERSAO="https://lusocodigo.org/jogos/super-mario-luso/downloads/versao.json"
URL_BIN="https://lusocodigo.org/jogos/super-mario-luso/downloads/super_mario_luso_macos"
JSON="$(curl -fsSL --max-time 4 "${URL_VERSAO}?t=$(date +%s)" 2>/dev/null || true)"
REMOTA="$(printf '%s' "$JSON" | sed -n 's/.*"versao"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
LOCAL=""
[ -f "$VER_TXT" ] && LOCAL="$(tr -d '[:space:]' < "$VER_TXT")"
if [ ! -x "$JOGO" ] || { [ -n "$REMOTA" ] && [ "$REMOTA" != "$LOCAL" ]; }; then
  if curl -fsSL --max-time 30 "$URL_BIN" -o "$JOGO.tmp"; then
    mv -f "$JOGO.tmp" "$JOGO"
    chmod +x "$JOGO"
    xattr -d com.apple.quarantine "$JOGO" 2>/dev/null || true
    [ -n "$REMOTA" ] && printf '%s' "$REMOTA" > "$VER_TXT"
  else
    rm -f "$JOGO.tmp"
  fi
fi
[ -x "$JOGO" ] && exec "$JOGO"
EOF
chmod +x "$APP_DIR/Contents/MacOS/Mario"

cat > "$ATUAL_CMD" << 'EOF'
#!/usr/bin/env bash
PASTA="$HOME/Library/Application Support/SuperMarioLuso"
JOGO="$PASTA/super_mario_luso_macos"
VER_TXT="$PASTA/versao.txt"
URL_VERSAO="https://lusocodigo.org/jogos/super-mario-luso/downloads/versao.json"
URL_BIN="https://lusocodigo.org/jogos/super-mario-luso/downloads/super_mario_luso_macos"
JSON="$(curl -fsSL --max-time 6 "${URL_VERSAO}?t=$(date +%s)" 2>/dev/null || true)"
REMOTA="$(printf '%s' "$JSON" | sed -n 's/.*"versao"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
LOCAL=""
[ -f "$VER_TXT" ] && LOCAL="$(tr -d '[:space:]' < "$VER_TXT")"
if [ -n "$REMOTA" ] && [ "$REMOTA" != "$LOCAL" ]; then
  if curl -fsSL --max-time 45 "$URL_BIN" -o "$JOGO.tmp"; then
    mv -f "$JOGO.tmp" "$JOGO"
    chmod +x "$JOGO"
    xattr -d com.apple.quarantine "$JOGO" 2>/dev/null || true
    printf '%s' "$REMOTA" > "$VER_TXT"
    osascript -e "display dialog \"Mario atualizado para a versão $REMOTA!\" buttons {\"Jogar\"} default button 1" >/dev/null 2>&1 || true
  fi
else
  osascript -e "display dialog \"Já tens a versão mais recente (${LOCAL:-atual}).\" buttons {\"Jogar\"} default button 1" >/dev/null 2>&1 || true
fi
open "$HOME/Desktop/Mario.app"
EOF
chmod +x "$ATUAL_CMD"

open "$APP_DIR"
