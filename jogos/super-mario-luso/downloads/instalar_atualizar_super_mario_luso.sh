#!/usr/bin/env bash
set -euo pipefail

PASTA="$HOME/.local/share/super-mario-luso"
APPS_DIR="$HOME/.local/share/applications"
DESK_DIR="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
COMP="$PASTA/lusocodigo"
FONTE_DIR="$PASTA/fonte"
JOGO_BIN="$PASTA/mario-luso"
JOGO_HTML="$PASTA/super_mario_luso.html"
ICONE="$PASTA/mario_luso.png"
SHA_TXT="$PASTA/commit.txt"
LANCAR="$PASTA/lancar_mario.sh"
URL_COMP="https://github.com/lusocodigo/lusocodigo/releases/latest/download/lusocodigo-linux"
URL_API="https://api.github.com/repos/lusocodigo/programas-exemplo/commits/main"
URL_TAR="https://github.com/lusocodigo/programas-exemplo/archive/refs/heads/main.tar.gz"
URL_HTML="https://lusocodigo.org/jogos/super-mario-luso/index.html"
URL_ICO="https://lusocodigo.org/jogos/super-mario-luso/downloads/mario_luso.png"

echo "[1/3] A preparar pasta local e ícone oficial do mario-luso..."
mkdir -p "$PASTA" "$APPS_DIR" "$DESK_DIR"
curl -fsSL --max-time 15 "$URL_ICO" -o "$ICONE" 2>/dev/null || true

echo "[2/3] A configurar lançador e compilação automática local..."
# Gera o lançador que descarrega o compilador, compila o código .luso ou usa a reserva pré-compilada.
cat > "$LANCAR" << 'EOF'
#!/usr/bin/env bash
PASTA="$HOME/.local/share/super-mario-luso"
COMP="$PASTA/lusocodigo"
FONTE_DIR="$PASTA/fonte"
JOGO_BIN="$PASTA/mario-luso"
JOGO_HTML="$PASTA/super_mario_luso.html"
SHA_TXT="$PASTA/commit.txt"
URL_COMP="https://github.com/lusocodigo/lusocodigo/releases/latest/download/lusocodigo-linux"
URL_API="https://api.github.com/repos/lusocodigo/programas-exemplo/commits/main"
URL_TAR="https://github.com/lusocodigo/programas-exemplo/archive/refs/heads/main.tar.gz"
URL_BIN_RES="https://lusocodigo.org/jogos/super-mario-luso/downloads/super_mario_luso_linux"
URL_HTML="https://lusocodigo.org/jogos/super-mario-luso/index.html"

# Descarrega o compilador autónomo caso ainda não exista localmente.
if [ ! -x "$COMP" ]; then
  if curl -fsSL --max-time 120 "$URL_COMP" -o "$COMP.tmp"; then
    mv -f "$COMP.tmp" "$COMP"
    chmod +x "$COMP"
  else
    rm -f "$COMP.tmp"
  fi
fi

# Verifica o último commit do repositório de exemplos para atualizar e recompilar quando necessário.
SHA="$(curl -fsSL --max-time 4 -H "User-Agent: LusoCodigo" "$URL_API" 2>/dev/null | sed -n 's/.*"sha"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1 || true)"
LOC=""
[ -f "$SHA_TXT" ] && LOC="$(tr -d '[:space:]' < "$SHA_TXT")"

if [ ! -x "$JOGO_BIN" ] || { [ -n "$SHA" ] && [ "$SHA" != "$LOC" ]; }; then
  ATUALIZADO=0
  if [ -x "$COMP" ]; then
    TMP_EX="$PASTA/tmp_ext"
    rm -rf "$TMP_EX"
    mkdir -p "$TMP_EX"
    if curl -fsSL --max-time 30 "$URL_TAR" | tar -xz -C "$TMP_EX" 2>/dev/null; then
      rm -rf "$FONTE_DIR"
      mv "$TMP_EX/programas-exemplo-main/jogos/super_mario_luso" "$FONTE_DIR"
      rm -rf "$TMP_EX"
      if "$COMP" compilar "$FONTE_DIR/super_mario_luso_2d.luso" formato executavel_linux saida "$JOGO_BIN.tmp" >/dev/null 2>&1; then
        mv -f "$JOGO_BIN.tmp" "$JOGO_BIN"
        chmod +x "$JOGO_BIN"
        [ -n "$SHA" ] && printf '%s' "$SHA" > "$SHA_TXT"
        ATUALIZADO=1
      else
        rm -f "$JOGO_BIN.tmp"
      fi
    else
      rm -rf "$TMP_EX"
    fi
  fi
  if [ "$ATUALIZADO" -eq 0 ]; then
    if curl -fsSL --max-time 45 "$URL_BIN_RES?t=$(date +%s)" -o "$JOGO_BIN.tmp"; then
      mv -f "$JOGO_BIN.tmp" "$JOGO_BIN"
      chmod +x "$JOGO_BIN"
      [ -n "$SHA" ] && printf '%s' "$SHA" > "$SHA_TXT"
    else
      rm -f "$JOGO_BIN.tmp"
    fi
    if curl -fsSL --max-time 30 "$URL_HTML?t=$(date +%s)" -o "$JOGO_HTML.tmp"; then
      mv -f "$JOGO_HTML.tmp" "$JOGO_HTML"
    else
      rm -f "$JOGO_HTML.tmp"
    fi
  fi
fi

# Inicia o binário nativo em X11 ou abre a versão HTML autónoma em janela de aplicação.
if [ -x "$JOGO_BIN" ] && [ -S /tmp/.X11-unix/X0 ]; then
  exec "$JOGO_BIN"
fi

if [ ! -s "$JOGO_HTML" ]; then
  curl -fsSL --max-time 30 "$URL_HTML" -o "$JOGO_HTML" 2>/dev/null || true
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

echo "[3/3] A criar atalhos do sistema e a iniciar o mario-luso..."
# Remove atalhos obsoletos de versões anteriores e cria a entrada atual no menu e ambiente de trabalho.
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
