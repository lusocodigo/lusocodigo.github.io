#!/usr/bin/env bash
set -euo pipefail

PASTA="$HOME/Library/Application Support/SuperMarioLuso"
ICONE_PNG="$PASTA/mario_luso.png"
APP_DIR="$HOME/Desktop/mario-luso.app"
URL_ICO="https://lusocodigo.org/jogos/super-mario-luso/downloads/mario_luso.png"

echo "[1/3] A preparar pasta local e ícone oficial do mario-luso..."
# Remove atalhos obsoletos, cria a estrutura da aplicação macOS e gera o ícone .icns.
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

echo "[2/3] A gerar a aplicação mario-luso.app com compilação automática..."
# Escreve os metadados da aplicação e o executável de arranque com atualização automática.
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
COMP="$PASTA/lusocodigo"
FONTE_DIR="$PASTA/fonte"
JOGO_HTML="$PASTA/super_mario_luso.html"
SHA_TXT="$PASTA/commit.txt"
URL_COMP="https://github.com/lusocodigo/lusocodigo/releases/latest/download/lusocodigo-macos"
URL_API="https://api.github.com/repos/lusocodigo/programas-exemplo/commits/main"
URL_TAR="https://github.com/lusocodigo/programas-exemplo/archive/refs/heads/main.tar.gz"
URL_HTML="https://lusocodigo.org/jogos/super-mario-luso/index.html"

# Descarrega o compilador autónomo caso ainda não exista e remove a quarentena do sistema.
if [ ! -x "$COMP" ]; then
  if curl -fsSL --max-time 120 "$URL_COMP" -o "$COMP.tmp"; then
    mv -f "$COMP.tmp" "$COMP"
    chmod +x "$COMP"
    xattr -d com.apple.quarantine "$COMP" 2>/dev/null || true
  else
    rm -f "$COMP.tmp"
  fi
fi

# Verifica o último commit do repositório de exemplos para recompilar o jogo para HTML autónomo.
SHA="$(curl -fsSL --max-time 4 -H "User-Agent: LusoCodigo" "$URL_API" 2>/dev/null | sed -n 's/.*"sha"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1 || true)"
LOC=""
[ -f "$SHA_TXT" ] && LOC="$(tr -d '[:space:]' < "$SHA_TXT")"

if [ ! -s "$JOGO_HTML" ] || { [ -n "$SHA" ] && [ "$SHA" != "$LOC" ]; }; then
  ATUALIZADO=0
  if [ -x "$COMP" ]; then
    TMP_EX="$PASTA/tmp_ext"
    rm -rf "$TMP_EX"
    mkdir -p "$TMP_EX"
    if curl -fsSL --max-time 30 "$URL_TAR" | tar -xz -C "$TMP_EX" 2>/dev/null; then
      rm -rf "$FONTE_DIR"
      mv "$TMP_EX/programas-exemplo-main/jogos/super_mario_luso" "$FONTE_DIR"
      rm -rf "$TMP_EX"
      if "$COMP" compilar "$FONTE_DIR/super_mario_luso_2d.luso" formato executavel_web saida "$JOGO_HTML.tmp" >/dev/null 2>&1; then
        mv -f "$JOGO_HTML.tmp" "$JOGO_HTML"
        [ -n "$SHA" ] && printf '%s' "$SHA" > "$SHA_TXT"
        ATUALIZADO=1
      else
        rm -f "$JOGO_HTML.tmp"
      fi
    else
      rm -rf "$TMP_EX"
    fi
  fi
  if [ "$ATUALIZADO" -eq 0 ]; then
    if curl -fsSL --max-time 30 "$URL_HTML?t=$(date +%s)" -o "$JOGO_HTML.tmp"; then
      mv -f "$JOGO_HTML.tmp" "$JOGO_HTML"
      [ -n "$SHA" ] && printf '%s' "$SHA" > "$SHA_TXT"
    else
      rm -f "$JOGO_HTML.tmp"
    fi
  fi
fi

if [ ! -s "$JOGO_HTML" ]; then
  curl -fsSL --max-time 30 "$URL_HTML" -o "$JOGO_HTML" 2>/dev/null || true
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
echo "[3/3] A concluir instalação e a abrir o mario-luso..."
chmod +x "$APP_DIR/Contents/MacOS/mario-luso"

open "$APP_DIR"
