@echo off
setlocal
chcp 65001 >nul 2>&1
echo A preparar instalacao do mario-luso (sem Python)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; [Console]::OutputEncoding=[System.Text.Encoding]::UTF8; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $p=Join-Path $env:TEMP 'instalar_mario_luso.ps1'; Invoke-WebRequest -Uri 'https://lusocodigo.org/jogos/super-mario-luso/downloads/instalar_mario_luso.ps1' -OutFile $p -UseBasicParsing; Unblock-File -Path $p -ErrorAction SilentlyContinue; & $p"
if errorlevel 1 (
  echo.
  echo Ocorreu um erro durante a instalacao. Verifique a ligacao a Internet ou execute no PowerShell:
  echo   irm https://lusocodigo.org/jogos/super-mario-luso/downloads/instalar_mario_luso.ps1 ^| iex
  pause
)
