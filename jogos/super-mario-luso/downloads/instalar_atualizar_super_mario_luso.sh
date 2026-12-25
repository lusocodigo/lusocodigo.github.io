#!/usr/bin/env bash
set -euo pipefail

PASTA="$HOME/.local/share/super-mario-luso"
APPS_DIR="$HOME/.local/share/applications"
DESK_DIR="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
JOGO_HTML="$PASTA/super_mario_luso.html"
ICONE="$PASTA/mario_luso.png"
VER_TXT="$PASTA/versao.txt"
LANCAR="$PASTA/lancar_mario.sh"
URL_VERSAO="https://lusocodigo.org/jogos/super-mario-luso/downloads/versao.json"
URL_HTML="https://lusocodigo.org/jogos/super-mario-luso/index.html"
URL_ICO="https://lusocodigo.org/jogos/super-mario-luso/downloads/mario_luso.png"

mkdir -p "$PASTA" "$APPS_DIR" "$DESK_DIR"
curl -fsSL --max-time 15 "$URL_ICO" -o "$ICONE" 2>/dev/null || true

cat > "$LANCAR" << 'EOF'
#!/usr/bin/env bash
PASTA="$HOME/.local/share/super-mario-luso"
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
  for nav in google-chrome chromium chromium-browser brave-browser microsoft-edge; do
    if command -v "$nav" >/dev/null 2>&1; then
      exec "$nav" --app="$URL_LOCAL" >/dev/null 2>&1 &
      exit 0
    fi
  done
  xdg-open "$URL_LOCAL" >/dev/null 2>&1 &
fi
EOF
chmod +x "$LANCAR"

rm -f "$APPS_DIR/mario.desktop" "$DESK_DIR/Mario.desktop" "$DESK_DIR/Atualizar Mario.desktop" 2>/dev/null || true

cat > "$APPS_DIR/mario-luso.desktop" << EOF
[Desktop Entry]
Type=Application
Name=mario-luso
Comment=Super Mário Luso 2D (LusoCódigo)
Exec=$LANCAR
Icon=$ICONE
Terminal=false
Categories=Game;
EOF
cp -f "$APPS_DIR/mario-luso.desktop" "$DESK_DIR/mario-luso.desktop" 2>/dev/null || true
chmod +x "$DESK_DIR/mario-luso.desktop" 2>/dev/null || true

exec "$LANCAR"
