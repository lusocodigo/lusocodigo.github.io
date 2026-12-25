@echo off
setlocal EnableExtensions
chcp 65001 >nul 2>&1

set "PASTA=%LOCALAPPDATA%\SuperMarioLuso"
set "EXE=%PASTA%\super_mario_luso_windows.exe"
set "ICO=%PASTA%\lusocodigo.ico"
set "VER_TXT=%PASTA%\versao.txt"
set "LANCAR_PS1=%PASTA%\Lancar_Mario.ps1"
set "LANCAR_VBS=%PASTA%\Lancar_Mario.vbs"
set "ATUAL_PS1=%PASTA%\Atualizar_Mario.ps1"
set "ATUAL_VBS=%PASTA%\Atualizar_Mario.vbs"
set "URL_VERSAO=https://lusocodigo.org/jogos/super-mario-luso/downloads/versao.json"
set "URL_EXE=https://lusocodigo.org/jogos/super-mario-luso/downloads/super_mario_luso_windows.exe"
set "URL_ICO=https://lusocodigo.org/jogos/super-mario-luso/downloads/lusocodigo.ico"

if not exist "%PASTA%" mkdir "%PASTA%"

echo A instalar Super Mario Luso 2D em %PASTA%...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference='Stop';" ^
  "$pasta='%PASTA%'; $exe='%EXE%'; $ico='%ICO%'; $ver='%VER_TXT%';" ^
  "try { Invoke-WebRequest -Uri '%URL_ICO%' -OutFile $ico -TimeoutSec 15 } catch {};" ^
  "try {" ^
  "  $r = Invoke-RestMethod -Uri ('%URL_VERSAO%?t=' + [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()) -TimeoutSec 6;" ^
  "  $v = [string]$r.versao;" ^
  "  $loc = if (Test-Path $ver) { (Get-Content $ver -Raw).Trim() } else { '' };" ^
  "  if (-not (Test-Path $exe) -or $v -ne $loc) {" ^
  "    Write-Host ('A descarregar versao ' + $v + '...');" ^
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

> "%ATUAL_PS1%" (
  echo $ErrorActionPreference = 'Stop'
  echo Add-Type -AssemblyName System.Windows.Forms
  echo $pasta = '%PASTA%'
  echo $exe = '%EXE%'
  echo $ver = '%VER_TXT%'
  echo try {
  echo   $r = Invoke-RestMethod -Uri ^('%URL_VERSAO%?t=' + [DateTimeOffset]::UtcNow.ToUnixTimeSeconds^(^)^) -TimeoutSec 6
  echo   $v = [string]$r.versao
  echo   $loc = if ^(Test-Path $ver^) { ^(Get-Content $ver -Raw^).Trim^(^) } else { '' }
  echo   if ^(-not ^(Test-Path $exe^) -or $v -ne $loc^) {
  echo     Invoke-WebRequest -Uri $r.plataformas.windows.url -OutFile ^($exe + '.tmp'^) -TimeoutSec 45
  echo     Move-Item -Force ^($exe + '.tmp'^) $exe
  echo     Set-Content -Path $ver -Value $v -NoNewline -Encoding UTF8
  echo     [System.Windows.Forms.MessageBox]::Show^('Mario atualizado para a versao ' + $v + '!', 'Super Mario Luso 2D'^) ^| Out-Null
  echo   } else {
  echo     [System.Windows.Forms.MessageBox]::Show^('Ja tens a versao mais recente ^(' + $v + '^).', 'Super Mario Luso 2D'^) ^| Out-Null
  echo   }
  echo } catch {
  echo   [System.Windows.Forms.MessageBox]::Show^('Nao foi possivel verificar atualizacoes. A abrir a versao local.', 'Super Mario Luso 2D'^) ^| Out-Null
  echo }
  echo if ^(Test-Path $exe^) { Start-Process -FilePath $exe -WorkingDirectory $pasta }
)

> "%LANCAR_VBS%" (
  echo CreateObject^("WScript.Shell"^).Run "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File ""%LANCAR_PS1%""", 0, False
)

> "%ATUAL_VBS%" (
  echo CreateObject^("WScript.Shell"^).Run "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File ""%ATUAL_PS1%""", 0, False
)

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$desk = [Environment]::GetFolderPath('Desktop');" ^
  "$ws = New-Object -ComObject WScript.Shell;" ^
  "$ico = if (Test-Path '%ICO%') { '%ICO%,0' } else { '%EXE%,0' };" ^
  "$s1 = $ws.CreateShortcut((Join-Path $desk 'Mario.lnk'));" ^
  "$s1.TargetPath = 'wscript.exe';" ^
  "$s1.Arguments = '\"%LANCAR_VBS%\"';" ^
  "$s1.WorkingDirectory = '%PASTA%';" ^
  "$s1.IconLocation = $ico;" ^
  "$s1.Save();" ^
  "$s2 = $ws.CreateShortcut((Join-Path $desk 'Atualizar Mario.lnk'));" ^
  "$s2.TargetPath = 'wscript.exe';" ^
  "$s2.Arguments = '\"%ATUAL_VBS%\"';" ^
  "$s2.WorkingDirectory = '%PASTA%';" ^
  "$s2.IconLocation = $ico;" ^
  "$s2.Save();" >nul 2>&1

if exist "%EXE%" (
  start "" "%EXE%"
) else (
  echo Nao foi possivel descarregar o jogo. Verifique a ligacao a Internet.
  pause
)
