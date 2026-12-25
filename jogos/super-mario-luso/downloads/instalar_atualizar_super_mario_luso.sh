#!/usr/bin/env bash
set -euo pipefail

PASTA="$HOME/.local/share/super-mario-luso"
APPS_DIR="$HOME/.local/share/applications"
DESK_DIR="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
JOGO="$PASTA/super_mario_luso_linux"
ICONE="$PASTA/lusocodigo.png"
VER_TXT="$PASTA/versao.txt"
LANCAR="$PASTA/lancar_mario.sh"
ATUALIZAR="$PASTA/atualizar_mario.sh"
URL_VERSAO="https://lusocodigo.org/jogos/super-mario-luso/downloads/versao.json"
URL_BIN="https://lusocodigo.org/jogos/super-mario-luso/downloads/super_mario_luso_linux"
URL_ICO="https://lusocodigo.org/jogos/super-mario-luso/downloads/lusocodigo.png"

mkdir -p "$PASTA" "$APPS_DIR" "$DESK_DIR"
curl -fsSL --max-time 15 "$URL_ICO" -o "$ICONE" 2>/dev/null || true

cat > "$LANCAR" << 'EOF'
#!/usr/bin/env bash
PASTA="$HOME/.local/share/super-mario-luso"
JOGO="$PASTA/super_mario_luso_linux"
VER_TXT="$PASTA/versao.txt"
URL_VERSAO="https://lusocodigo.org/jogos/super-mario-luso/downloads/versao.json"
URL_BIN="https://lusocodigo.org/jogos/super-mario-luso/downloads/super_mario_luso_linux"
JSON="$(curl -fsSL --max-time 4 "${URL_VERSAO}?t=$(date +%s)" 2>/dev/null || true)"
REMOTA="$(printf '%s' "$JSON" | sed -n 's/.*"versao"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
LOCAL=""
[ -f "$VER_TXT" ] && LOCAL="$(tr -d '[:space:]' < "$VER_TXT")"
if [ ! -x "$JOGO" ] || { [ -n "$REMOTA" ] && [ "$REMOTA" != "$LOCAL" ]; }; then
  if curl -fsSL --max-time 30 "$URL_BIN" -o "$JOGO.tmp"; then
    mv -f "$JOGO.tmp" "$JOGO"
    chmod +x "$JOGO"
    [ -n "$REMOTA" ] && printf '%s' "$REMOTA" > "$VER_TXT"
  else
    rm -f "$JOGO.tmp"
  fi
fi
[ -x "$JOGO" ] && exec "$JOGO"
EOF
chmod +x "$LANCAR"

cat > "$ATUALIZAR" << 'EOF'
#!/usr/bin/env bash
"$HOME/.local/share/super-mario-luso/lancar_mario.sh"
EOF
chmod +x "$ATUALIZAR"

cat > "$APPS_DIR/mario.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Mario
Comment=Super Mário Luso 2D (LusoCódigo)
Exec=$LANCAR
Icon=$ICONE
Terminal=false
Categories=Game;
EOF
cp -f "$APPS_DIR/mario.desktop" "$DESK_DIR/Mario.desktop" 2>/dev/null || true
chmod +x "$DESK_DIR/Mario.desktop" 2>/dev/null || true

cat > "$DESK_DIR/Atualizar Mario.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Atualizar Mario
Comment=Atualizar Super Mário Luso 2D
Exec=$ATUALIZAR
Icon=$ICONE
Terminal=false
Categories=Game;
EOF
chmod +x "$DESK_DIR/Atualizar Mario.desktop" 2>/dev/null || true

exec "$LANCAR"
