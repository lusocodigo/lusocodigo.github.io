@echo off
setlocal EnableExtensions
chcp 65001 >nul 2>&1

set "PASTA=%LOCALAPPDATA%\SuperMarioLuso"
set "EXE=%PASTA%\super_mario_luso_windows.exe"
set "ICO=%PASTA%\mario_luso.ico"
set "VER_TXT=%PASTA%\versao.txt"
set "LANCAR_PS1=%PASTA%\Lancar_Mario.ps1"
set "LANCAR_VBS=%PASTA%\Lancar_Mario.vbs"
set "URL_VERSAO=https://lusocodigo.org/jogos/super-mario-luso/downloads/versao.json"
set "URL_EXE=https://lusocodigo.org/jogos/super-mario-luso/downloads/super_mario_luso_windows.exe"
set "URL_ICO=https://lusocodigo.org/jogos/super-mario-luso/downloads/mario_luso.ico"

if not exist "%PASTA%" mkdir "%PASTA%"

echo A instalar mario-luso em %PASTA%...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference='Stop';" ^
  "$pasta='%PASTA%'; $exe='%EXE%'; $ico='%ICO%'; $ver='%VER_TXT%';" ^
  "try { Invoke-WebRequest -Uri '%URL_ICO%' -OutFile $ico -TimeoutSec 15 } catch {};" ^
  "try {" ^
  "  $r = Invoke-RestMethod -Uri ('%URL_VERSAO%?t=' + [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()) -TimeoutSec 6;" ^
  "  $v = [string]$r.versao;" ^
  "  $loc = if (Test-Path $ver) { (Get-Content $ver -Raw).Trim() } else { '' };" ^
  "  if (-not (Test-Path $exe) -or $v -ne $loc) {" ^
  "    Write-Host ('A descarregar ' + $v + '...');" ^
  "    Invoke-WebRequest -Uri $r.plataformas.windows.url -OutFile ($exe + '.tmp') -TimeoutSec 45;" ^
  "    Move-Item -Force ($exe + '.tmp') $exe;" ^
  "    Set-Content -Path $ver -Value $v -NoNewline -Encoding UTF8;" ^
  "  }" ^
  "} catch {" ^
  "  if (-not (Test-Path $exe)) {" ^
  "    try { Invoke-WebRequest -Uri '%URL_EXE%' -OutFile $exe -TimeoutSec 45 } catch {}" ^
  "  }" ^
  "}"

> "%LANCAR_PS1%" (
  echo $ErrorActionPreference = 'SilentlyContinue'
  echo $pasta = '%PASTA%'
  echo $exe = '%EXE%'
  echo $ver = '%VER_TXT%'
  echo try {
  echo   $r = Invoke-RestMethod -Uri ^('%URL_VERSAO%?t=' + [DateTimeOffset]::UtcNow.ToUnixTimeSeconds^(^)^) -TimeoutSec 4
  echo   $v = [string]$r.versao
  echo   $loc = if ^(Test-Path $ver^) { ^(Get-Content $ver -Raw^).Trim^(^) } else { '' }
  echo   if ^(-not ^(Test-Path $exe^) -or $v -ne $loc^) {
  echo     Invoke-WebRequest -Uri $r.plataformas.windows.url -OutFile ^($exe + '.tmp'^) -TimeoutSec 30
  echo     Move-Item -Force ^($exe + '.tmp'^) $exe
  echo     Set-Content -Path $ver -Value $v -NoNewline -Encoding UTF8
  echo   }
  echo } catch {}
  echo if ^(Test-Path $exe^) { Start-Process -FilePath $exe -WorkingDirectory $pasta }
)

> "%LANCAR_VBS%" (
  echo CreateObject^("WScript.Shell"^).Run "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File ""%LANCAR_PS1%""", 0, False
)

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$desk = [Environment]::GetFolderPath('Desktop');" ^
  "foreach ($old in @('Super Mario Luso 2D.lnk', 'Mario.lnk', 'Atualizar Mario.lnk')) {" ^
  "  $pOld = Join-Path $desk $old; if (Test-Path $pOld) { Remove-Item -Force $pOld }" ^
  "};" ^
  "$ws = New-Object -ComObject WScript.Shell;" ^
  "$ico = if (Test-Path '%ICO%') { '%ICO%,0' } else { '%EXE%,0' };" ^
  "$s1 = $ws.CreateShortcut((Join-Path $desk 'mario-luso.lnk'));" ^
  "$s1.TargetPath = 'wscript.exe';" ^
  "$s1.Arguments = '\"%LANCAR_VBS%\"';" ^
  "$s1.WorkingDirectory = '%PASTA%';" ^
  "$s1.IconLocation = $ico;" ^
  "$s1.Save();" >nul 2>&1

if exist "%EXE%" (
  start "" "%EXE%"
) else (
  echo Nao foi possivel descarregar o jogo. Verifique a ligacao a Internet.
  pause
)
