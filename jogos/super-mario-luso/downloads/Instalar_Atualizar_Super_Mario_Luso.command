#!/usr/bin/env bash
set -euo pipefail

PASTA="$HOME/Library/Application Support/SuperMarioLuso"
ATUALIZADOR="$PASTA/Instalar_Atualizar_Super_Mario_Luso.command"
JOGO="$PASTA/super_mario_luso_macos"
VER_TXT="$PASTA/versao.txt"
URL_VERSAO="https://lusocodigo.org/jogos/super-mario-luso/downloads/versao.json"
URL_BIN="https://lusocodigo.org/jogos/super-mario-luso/downloads/super_mario_luso_macos"

mkdir -p "$PASTA"
if [ "$0" != "$ATUALIZADOR" ]; then
  cp -f "$0" "$ATUALIZADOR" 2>/dev/null || true
  chmod +x "$ATUALIZADOR" 2>/dev/null || true
fi

echo "A verificar atualizações do Super Mário Luso 2D..."
JSON="$(curl -fsSL --max-time 4 "${URL_VERSAO}?t=$(date +%s)" 2>/dev/null || true)"
REMOTA="$(printf '%s' "$JSON" | sed -n 's/.*"versao"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
LOCAL=""
if [ -f "$VER_TXT" ]; then
  LOCAL="$(tr -d '[:space:]' < "$VER_TXT")"
fi

if [ ! -x "$JOGO" ] || { [ -n "$REMOTA" ] && [ "$REMOTA" != "$LOCAL" ]; }; then
  echo "A descarregar a versão mais recente (${REMOTA:-direta})..."
  if curl -fsSL --max-time 30 "$URL_BIN" -o "$JOGO.tmp"; then
    mv -f "$JOGO.tmp" "$JOGO"
    chmod +x "$JOGO"
    xattr -d com.apple.quarantine "$JOGO" 2>/dev/null || true
    if [ -n "$REMOTA" ]; then
      printf '%s' "$REMOTA" > "$VER_TXT"
    fi
  else
    rm -f "$JOGO.tmp"
  fi
fi

if [ -x "$JOGO" ]; then
  exec "$JOGO"
else
  echo "Não foi possível descarregar o jogo. Verifique a ligação à Internet."
  exit 1
fi
