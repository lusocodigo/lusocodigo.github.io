@echo off
setlocal EnableExtensions
chcp 65001 >nul 2>&1

set "PASTA=%LOCALAPPDATA%\SuperMarioLuso"
set "EXE=%PASTA%\super_mario_luso_windows.exe"
set "VER_TXT=%PASTA%\versao.txt"
set "ATUALIZADOR=%PASTA%\Super_Mario_Luso_Atualizador.cmd"
set "URL_VERSAO=https://lusocodigo.org/jogos/super-mario-luso/downloads/versao.json"
set "URL_EXE=https://lusocodigo.org/jogos/super-mario-luso/downloads/super_mario_luso_windows.exe"

if not exist "%PASTA%" mkdir "%PASTA%"
if /I not "%~f0"=="%ATUALIZADOR%" copy /Y "%~f0" "%ATUALIZADOR%" >nul 2>&1

echo A verificar atualizacoes de Super Mario Luso 2D...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference='Stop';" ^
  "try {" ^
  "  $r = Invoke-RestMethod -Uri ('%URL_VERSAO%?t=' + [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()) -TimeoutSec 4;" ^
  "  $v = [string]$r.versao;" ^
  "  $loc = ''; if (Test-Path '%VER_TXT%') { $loc = (Get-Content '%VER_TXT%' -Raw).Trim() };" ^
  "  if (-not (Test-Path '%EXE%') -or $v -ne $loc) {" ^
  "    Write-Host ('A descarregar versao ' + $v + '...');" ^
  "    Invoke-WebRequest -Uri $r.plataformas.windows.url -OutFile '%EXE%.tmp' -TimeoutSec 30;" ^
  "    Move-Item -Force '%EXE%.tmp' '%EXE%';" ^
  "    Set-Content -Path '%VER_TXT%' -Value $v -NoNewline -Encoding UTF8;" ^
  "  }" ^
  "} catch {" ^
  "  if (-not (Test-Path '%EXE%')) {" ^
  "    try {" ^
  "      Invoke-WebRequest -Uri '%URL_EXE%' -OutFile '%EXE%' -TimeoutSec 30;" ^
  "    } catch {}" ^
  "  }" ^
  "}"

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "try {" ^
  "  $desk = [Environment]::GetFolderPath('Desktop');" ^
  "  $lnk = Join-Path $desk 'Super Mario Luso 2D.lnk';" ^
  "  if (-not (Test-Path $lnk)) {" ^
  "    $ws = New-Object -ComObject WScript.Shell;" ^
  "    $s = $ws.CreateShortcut($lnk);" ^
  "    $s.TargetPath = '%ATUALIZADOR%';" ^
  "    $s.WorkingDirectory = '%PASTA%';" ^
  "    $s.IconLocation = '%EXE%,0';" ^
  "    $s.Save();" ^
  "  }" ^
  "} catch {}" >nul 2>&1

if exist "%EXE%" (
  start "" "%EXE%"
) else (
  echo Nao foi possivel descarregar o jogo. Verifique a ligacao a Internet.
  pause
)
