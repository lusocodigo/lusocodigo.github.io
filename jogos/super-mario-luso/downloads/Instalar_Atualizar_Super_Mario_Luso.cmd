@echo off
setlocal EnableExtensions
chcp 65001 >nul 2>&1

set "PASTA=%LOCALAPPDATA%\SuperMarioLuso"
set "COMP=%PASTA%\lusocodigo.exe"
set "FONTE_DIR=%PASTA%\fonte"
set "EXE=%PASTA%\mario-luso.exe"
set "ICO=%PASTA%\mario_luso.ico"
set "SHA_TXT=%PASTA%\commit.txt"
set "LANCAR_PS1=%PASTA%\Lancar_Mario.ps1"
set "LANCAR_VBS=%PASTA%\Lancar_Mario.vbs"
set "URL_COMP=https://github.com/lusocodigo/lusocodigo/releases/latest/download/lusocodigo-windows.exe"
set "URL_API=https://api.github.com/repos/lusocodigo/programas-exemplo/commits/main"
set "URL_ZIP=https://github.com/lusocodigo/programas-exemplo/archive/refs/heads/main.zip"
set "URL_EXE_RES=https://lusocodigo.org/jogos/super-mario-luso/downloads/super_mario_luso_windows.exe"
set "URL_ICO=https://lusocodigo.org/jogos/super-mario-luso/downloads/mario_luso.ico"

if not exist "%PASTA%" mkdir "%PASTA%"

echo A instalar mario-luso (compilacao universal sem Python)...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue';" ^
  "$pasta='%PASTA%'; $comp='%COMP%'; $exe='%EXE%'; $ico='%ICO%'; $shaTxt='%SHA_TXT%'; $fdir='%FONTE_DIR%';" ^
  "try { Invoke-WebRequest -Uri '%URL_ICO%' -OutFile $ico -TimeoutSec 15 } catch {};" ^
  "if (-not (Test-Path $comp)) { try { Write-Host 'A descarregar compilador LusoCodigo...'; Invoke-WebRequest -Uri '%URL_COMP%' -OutFile ($comp + '.tmp') -TimeoutSec 120; Move-Item -Force ($comp + '.tmp') $comp } catch { Remove-Item -Force ($comp + '.tmp') -ErrorAction SilentlyContinue } };" ^
  "$compilado = $false;" ^
  "if (Test-Path $comp) {" ^
  "  try {" ^
  "    $r = Invoke-RestMethod -Uri '%URL_API%' -Headers @{'User-Agent'='LusoCodigo'} -TimeoutSec 6;" ^
  "    $sha = [string]$r.sha;" ^
  "    $loc = if (Test-Path $shaTxt) { (Get-Content $shaTxt -Raw).Trim() } else { '' };" ^
  "    if (-not (Test-Path $exe) -or ($sha -and $sha -ne $loc)) {" ^
  "      Write-Host 'A descarregar codigo .luso e compilar localmente...';" ^
  "      $zip = Join-Path $pasta 'fonte.zip'; $tmpEx = Join-Path $pasta 'tmp_ext';" ^
  "      Invoke-WebRequest -Uri '%URL_ZIP%' -OutFile $zip -TimeoutSec 45;" ^
  "      if (Test-Path $tmpEx) { Remove-Item -Recurse -Force $tmpEx };" ^
  "      Expand-Archive -Path $zip -DestinationPath $tmpEx -Force;" ^
  "      $orig = Join-Path $tmpEx 'programas-exemplo-main\jogos\super_mario_luso';" ^
  "      if (Test-Path $fdir) { Remove-Item -Recurse -Force $fdir };" ^
  "      Move-Item -Force $orig $fdir;" ^
  "      Remove-Item -Recurse -Force $zip, $tmpEx -ErrorAction SilentlyContinue;" ^
  "      & $comp compilar (Join-Path $fdir 'super_mario_luso_2d.luso') formato executavel_windows saida ($exe + '.tmp');" ^
  "      if ($LASTEXITCODE -eq 0 -and (Test-Path ($exe + '.tmp'))) { Move-Item -Force ($exe + '.tmp') $exe; Set-Content -Path $shaTxt -Value $sha -NoNewline -Encoding UTF8; $compilado = $true }" ^
  "    } else { $compilado = $true }" ^
  "  } catch {}" ^
  "};" ^
  "if (-not $compilado -and -not (Test-Path $exe)) { try { Invoke-WebRequest -Uri '%URL_EXE_RES%' -OutFile $exe -TimeoutSec 45 } catch {} }"

> "%LANCAR_PS1%" (
  echo $ErrorActionPreference = 'SilentlyContinue'
  echo $ProgressPreference = 'SilentlyContinue'
  echo $pasta = '%PASTA%'
  echo $comp = '%COMP%'
  echo $exe = '%EXE%'
  echo $shaTxt = '%SHA_TXT%'
  echo $fdir = '%FONTE_DIR%'
  echo try {
  echo   if ^(-not ^(Test-Path $comp^)^) {
  echo     Invoke-WebRequest -Uri '%URL_COMP%' -OutFile ^($comp + '.tmp'^) -TimeoutSec 120
  echo     if ^(Test-Path ^($comp + '.tmp'^)^) { Move-Item -Force ^($comp + '.tmp'^) $comp }
  echo   }
  echo   if ^(Test-Path $comp^) {
  echo     $r = Invoke-RestMethod -Uri '%URL_API%' -Headers @{'User-Agent'='LusoCodigo'} -TimeoutSec 4
  echo     $sha = [string]$r.sha
  echo     $loc = if ^(Test-Path $shaTxt^) { ^(Get-Content $shaTxt -Raw^).Trim^(^) } else { '' }
  echo     if ^(-not ^(Test-Path $exe^) -or ^($sha -and $sha -ne $loc^)^) {
  echo       $zip = Join-Path $pasta 'fonte.zip'
  echo       $tmpEx = Join-Path $pasta 'tmp_ext'
  echo       Invoke-WebRequest -Uri '%URL_ZIP%' -OutFile $zip -TimeoutSec 30
  echo       if ^(Test-Path $tmpEx^) { Remove-Item -Recurse -Force $tmpEx }
  echo       Expand-Archive -Path $zip -DestinationPath $tmpEx -Force
  echo       $orig = Join-Path $tmpEx 'programas-exemplo-main\jogos\super_mario_luso'
  echo       if ^(Test-Path $fdir^) { Remove-Item -Recurse -Force $fdir }
  echo       Move-Item -Force $orig $fdir
  echo       Remove-Item -Recurse -Force $zip, $tmpEx
  echo       ^& $comp compilar ^(Join-Path $fdir 'super_mario_luso_2d.luso'^) formato executavel_windows saida ^($exe + '.tmp'^)
  echo       if ^($LASTEXITCODE -eq 0 -and ^(Test-Path ^($exe + '.tmp'^)^)^) {
  echo         Move-Item -Force ^($exe + '.tmp'^) $exe
  echo         Set-Content -Path $shaTxt -Value $sha -NoNewline -Encoding UTF8
  echo       }
  echo     }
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
  echo Nao foi possivel preparar o jogo. Verifique a ligacao a Internet.
  pause
)
