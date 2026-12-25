param([switch]$NaoAbrir)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$pasta = Join-Path $env:LOCALAPPDATA 'SuperMarioLuso'
$comp = Join-Path $pasta 'lusocodigo.exe'
$fdir = Join-Path $pasta 'fonte'
$exe = Join-Path $pasta 'mario-luso.exe'
$ico = Join-Path $pasta 'mario_luso.ico'
$shaTxt = Join-Path $pasta 'commit.txt'
$lancarPs1 = Join-Path $pasta 'Lancar_Mario.ps1'
$lancarVbs = Join-Path $pasta 'Lancar_Mario.vbs'

$urlComp = 'https://github.com/lusocodigo/lusocodigo/releases/latest/download/lusocodigo-windows.exe'
$urlApi = 'https://api.github.com/repos/lusocodigo/programas-exemplo/commits/main'
$urlZip = 'https://github.com/lusocodigo/programas-exemplo/archive/refs/heads/main.zip'
$urlExeRes = 'https://lusocodigo.org/jogos/super-mario-luso/downloads/super_mario_luso_windows.exe'
$urlIco = 'https://lusocodigo.org/jogos/super-mario-luso/downloads/mario_luso.ico'

if (-not (Test-Path $pasta)) {
    New-Item -ItemType Directory -Path $pasta -Force | Out-Null
}

# Limpar ficheiros obsoletos de instalações anteriores
foreach ($obsoleto in @(
    'Atualizar_Mario.ps1',
    'Atualizar_Mario.vbs',
    'Super_Mario_Luso_Atualizador.cmd',
    'lusocodigo.ico',
    'super_mario_luso_windows.exe',
    'versao.txt',
    'mario-luso.exe.tmp'
)) {
    $pObs = Join-Path $pasta $obsoleto
    if (Test-Path $pObs) { Remove-Item -Force $pObs -ErrorAction SilentlyContinue }
}

Write-Host 'A instalar mario-luso (compilação universal sem Python)...'
try {
    Invoke-WebRequest -Uri $urlIco -OutFile $ico -TimeoutSec 15 -UseBasicParsing
} catch {}

if (-not (Test-Path $comp)) {
    try {
        Write-Host 'A descarregar compilador autónomo LusoCódigo...'
        Invoke-WebRequest -Uri $urlComp -OutFile ($comp + '.tmp') -TimeoutSec 120 -UseBasicParsing
        Move-Item -Force ($comp + '.tmp') $comp
        Unblock-File -Path $comp -ErrorAction SilentlyContinue
    } catch {
        Remove-Item -Force ($comp + '.tmp') -ErrorAction SilentlyContinue
    }
} else {
    Unblock-File -Path $comp -ErrorAction SilentlyContinue
}

$compilado = $false
if (Test-Path $comp) {
    try {
        $r = Invoke-RestMethod -Uri $urlApi -Headers @{ 'User-Agent' = 'LusoCodigo' } -TimeoutSec 10
        $sha = [string]$r.sha
        $loc = if (Test-Path $shaTxt) { (Get-Content $shaTxt -Raw).Trim() } else { '' }

        if (-not (Test-Path $exe) -or ($sha -and $sha -ne $loc)) {
            Write-Host 'A descarregar código .luso e a compilar localmente...'
            $zip = Join-Path $pasta 'fonte.zip'
            $tmpEx = Join-Path $pasta 'tmp_ext'
            Invoke-WebRequest -Uri $urlZip -OutFile $zip -TimeoutSec 45 -UseBasicParsing
            if (Test-Path $tmpEx) { Remove-Item -Recurse -Force $tmpEx }
            Expand-Archive -Path $zip -DestinationPath $tmpEx -Force
            $orig = Join-Path $tmpEx 'programas-exemplo-main\jogos\super_mario_luso'
            if (Test-Path $fdir) { Remove-Item -Recurse -Force $fdir }
            Move-Item -Force $orig $fdir
            Remove-Item -Recurse -Force $zip, $tmpEx -ErrorAction SilentlyContinue

            & $comp compilar (Join-Path $fdir 'super_mario_luso_2d.luso') formato executavel_windows saida ($exe + '.tmp')
            if ($LASTEXITCODE -eq 0 -and (Test-Path ($exe + '.tmp'))) {
                Move-Item -Force ($exe + '.tmp') $exe
                Unblock-File -Path $exe -ErrorAction SilentlyContinue
                Set-Content -Path $shaTxt -Value $sha -NoNewline -Encoding UTF8
                $compilado = $true
            } else {
                Remove-Item -Force ($exe + '.tmp') -ErrorAction SilentlyContinue
            }
        } else {
            Unblock-File -Path $exe -ErrorAction SilentlyContinue
            $compilado = $true
        }
    } catch {}
}

if (-not $compilado -and -not (Test-Path $exe)) {
    try {
        Write-Host 'A obter executável de recurso...'
        Invoke-WebRequest -Uri $urlExeRes -OutFile ($exe + '.tmp') -TimeoutSec 45 -UseBasicParsing
        Move-Item -Force ($exe + '.tmp') $exe
        Unblock-File -Path $exe -ErrorAction SilentlyContinue
    } catch {
        Remove-Item -Force ($exe + '.tmp') -ErrorAction SilentlyContinue
    }
}

$conteudoLancar = @'
$ErrorActionPreference = 'SilentlyContinue'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$pasta = Join-Path $env:LOCALAPPDATA 'SuperMarioLuso'
$comp = Join-Path $pasta 'lusocodigo.exe'
$exe = Join-Path $pasta 'mario-luso.exe'
$shaTxt = Join-Path $pasta 'commit.txt'
$fdir = Join-Path $pasta 'fonte'

$urlComp = 'https://github.com/lusocodigo/lusocodigo/releases/latest/download/lusocodigo-windows.exe'
$urlApi = 'https://api.github.com/repos/lusocodigo/programas-exemplo/commits/main'
$urlZip = 'https://github.com/lusocodigo/programas-exemplo/archive/refs/heads/main.zip'

try {
    if (-not (Test-Path $comp)) {
        Invoke-WebRequest -Uri $urlComp -OutFile ($comp + '.tmp') -TimeoutSec 120 -UseBasicParsing
        if (Test-Path ($comp + '.tmp')) {
            Move-Item -Force ($comp + '.tmp') $comp
            Unblock-File -Path $comp -ErrorAction SilentlyContinue
        }
    }
    if (Test-Path $comp) {
        $r = Invoke-RestMethod -Uri $urlApi -Headers @{ 'User-Agent' = 'LusoCodigo' } -TimeoutSec 4
        $sha = [string]$r.sha
        $loc = if (Test-Path $shaTxt) { (Get-Content $shaTxt -Raw).Trim() } else { '' }
        if (-not (Test-Path $exe) -or ($sha -and $sha -ne $loc)) {
            $zip = Join-Path $pasta 'fonte.zip'
            $tmpEx = Join-Path $pasta 'tmp_ext'
            Invoke-WebRequest -Uri $urlZip -OutFile $zip -TimeoutSec 30 -UseBasicParsing
            if (Test-Path $tmpEx) { Remove-Item -Recurse -Force $tmpEx }
            Expand-Archive -Path $zip -DestinationPath $tmpEx -Force
            $orig = Join-Path $tmpEx 'programas-exemplo-main\jogos\super_mario_luso'
            if (Test-Path $fdir) { Remove-Item -Recurse -Force $fdir }
            Move-Item -Force $orig $fdir
            Remove-Item -Recurse -Force $zip, $tmpEx -ErrorAction SilentlyContinue
            & $comp compilar (Join-Path $fdir 'super_mario_luso_2d.luso') formato executavel_windows saida ($exe + '.tmp')
            if ($LASTEXITCODE -eq 0 -and (Test-Path ($exe + '.tmp'))) {
                Move-Item -Force ($exe + '.tmp') $exe
                Unblock-File -Path $exe -ErrorAction SilentlyContinue
                Set-Content -Path $shaTxt -Value $sha -NoNewline -Encoding UTF8
            } else {
                Remove-Item -Force ($exe + '.tmp') -ErrorAction SilentlyContinue
            }
        }
    }
} catch {}

if (Test-Path $exe) {
    Unblock-File -Path $exe -ErrorAction SilentlyContinue
    Start-Process -FilePath $exe -WorkingDirectory $pasta
}
'@

Set-Content -Path $lancarPs1 -Value $conteudoLancar -Encoding UTF8
$vbsLinha = 'CreateObject("WScript.Shell").Run "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & "' + $lancarPs1 + '" & """", 0, False'
Set-Content -Path $lancarVbs -Value $vbsLinha -Encoding ASCII

$desk = [Environment]::GetFolderPath('Desktop')
foreach ($old in @('Super Mario Luso 2D.lnk', 'Mario.lnk', 'Atualizar Mario.lnk')) {
    $pOld = Join-Path $desk $old
    if (Test-Path $pOld) { Remove-Item -Force $pOld -ErrorAction SilentlyContinue }
}

$ws = New-Object -ComObject WScript.Shell
$icoLoc = if (Test-Path $ico) { "$ico,0" } else { "$exe,0" }
$atalho = $ws.CreateShortcut((Join-Path $desk 'mario-luso.lnk'))
$atalho.TargetPath = (Join-Path $env:SystemRoot 'System32\wscript.exe')
$atalho.Arguments = "`"$lancarVbs`""
$atalho.WorkingDirectory = $pasta
$atalho.IconLocation = $icoLoc
$atalho.Save()

Write-Host "Instalação concluída: $exe"
if (-not $NaoAbrir) {
    if (Test-Path $exe) {
        Start-Process -FilePath $exe -WorkingDirectory $pasta
    } else {
        Write-Host 'Não foi possível preparar o jogo. Verifique a ligação à Internet.'
        exit 1
    }
}
