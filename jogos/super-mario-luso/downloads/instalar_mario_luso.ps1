param([switch]$NaoAbrir)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$pasta = Join-Path $env:LOCALAPPDATA 'SuperMarioLuso'
$comp = Join-Path $pasta 'lusocodigo.exe'
$fdir = Join-Path $pasta 'fonte'
$exe = Join-Path $pasta 'mario-luso.exe'
$exeTmp = $exe + '.tmp'
$ico = Join-Path $pasta 'mario_luso.ico'
$shaTxt = Join-Path $pasta 'commit.txt'
$compVerTxt = Join-Path $pasta 'comp_ver.txt'
$lancarPs1 = Join-Path $pasta 'Lancar_Mario.ps1'
$lancarVbs = Join-Path $pasta 'Lancar_Mario.vbs'
$logOut = Join-Path $pasta 'compilacao_saida.log'
$logErr = Join-Path $pasta 'compilacao_erro.log'

$urlComp = 'https://github.com/lusocodigo/lusocodigo/releases/latest/download/lusocodigo-windows.exe'
$urlCompApi = 'https://api.github.com/repos/lusocodigo/lusocodigo/releases/latest'
$urlApi = 'https://api.github.com/repos/lusocodigo/programas-exemplo/commits/main'
$urlZip = 'https://github.com/lusocodigo/programas-exemplo/archive/refs/heads/main.zip'
$urlExeRes = 'https://lusocodigo.org/jogos/super-mario-luso/downloads/super_mario_luso_windows.exe'
$urlIco = 'https://lusocodigo.org/jogos/super-mario-luso/downloads/mario_luso.ico'

function Mover-ComRetentativa {
    param([string]$Origem, [string]$Destino)
    for ($i = 1; $i -le 5; $i++) {
        try {
            Move-Item -Force -Path $Origem -Destination $Destino -ErrorAction Stop
            return $true
        } catch {
            if ($i -lt 5) { Start-Sleep -Milliseconds 400 }
        }
    }
    return $false
}

if (-not (Test-Path $pasta)) {
    New-Item -ItemType Directory -Path $pasta -Force | Out-Null
}

# Remove ficheiros temporários ou antigos da pasta de instalação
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

Write-Host '[1/4] A preparar pasta e ícone oficial do mario-luso...'
try {
    Invoke-WebRequest -Uri $urlIco -OutFile $ico -TimeoutSec 15 -UseBasicParsing
} catch {}

Write-Host '[2/4] A verificar compilador autónomo LusoCódigo (sem Python)...'
$tagRemota = ''
try {
    $rel = Invoke-RestMethod -Uri $urlCompApi -Headers @{ 'User-Agent' = 'LusoCodigo' } -TimeoutSec 8
    $tagRemota = [string]$rel.tag_name
} catch {}
$tagLocal = if (Test-Path $compVerTxt) { ("" + (Get-Content $compVerTxt -Raw -ErrorAction SilentlyContinue)).Trim() } else { '' }
$compAtualizado = $false
if (-not (Test-Path $comp) -or ($tagRemota -and $tagRemota -ne $tagLocal)) {
    try {
        Write-Host '       A descarregar compilador LusoCódigo mais recente...'
        Invoke-WebRequest -Uri $urlComp -OutFile ($comp + '.tmp') -TimeoutSec 120 -UseBasicParsing
        if (Mover-ComRetentativa -Origem ($comp + '.tmp') -Destino $comp) {
            Unblock-File -Path $comp -ErrorAction SilentlyContinue
            if ($tagRemota) { Set-Content -Path $compVerTxt -Value $tagRemota -NoNewline -Encoding UTF8 }
            $compAtualizado = $true
        }
    } catch {
        Write-Host ("       Aviso ao descarregar compilador: " + $_.Exception.Message)
        Remove-Item -Force ($comp + '.tmp') -ErrorAction SilentlyContinue
    }
} else {
    Unblock-File -Path $comp -ErrorAction SilentlyContinue
}

Write-Host '[3/4] A descarregar código .luso e a compilar localmente...'
$compilado = $false
$sha = ''
if (Test-Path $comp) {
    try {
        $r = Invoke-RestMethod -Uri $urlApi -Headers @{ 'User-Agent' = 'LusoCodigo' } -TimeoutSec 10
        $sha = [string]$r.sha
        $loc = if (Test-Path $shaTxt) { ("" + (Get-Content $shaTxt -Raw -ErrorAction SilentlyContinue)).Trim() } else { '' }

        if (-not (Test-Path $exe) -or ($sha -and $sha -ne $loc)) {
            $zip = Join-Path $pasta 'fonte.zip'
            $tmpEx = Join-Path $pasta 'tmp_ext'
            Invoke-WebRequest -Uri $urlZip -OutFile $zip -TimeoutSec 45 -UseBasicParsing
            if (Test-Path $tmpEx) { Remove-Item -Recurse -Force $tmpEx }
            Expand-Archive -Path $zip -DestinationPath $tmpEx -Force
            $orig = Join-Path $tmpEx 'programas-exemplo-main\jogos\super_mario_luso'
            if (Test-Path $fdir) { Remove-Item -Recurse -Force $fdir }
            Move-Item -Force $orig $fdir
            Remove-Item -Recurse -Force $zip, $tmpEx -ErrorAction SilentlyContinue

            Stop-Process -Name 'mario-luso' -Force -ErrorAction SilentlyContinue
            Start-Sleep -Milliseconds 150
            if (Test-Path $exeTmp) { Remove-Item -Force $exeTmp -ErrorAction SilentlyContinue }

            $entrada = Join-Path $fdir 'super_mario_luso_2d.luso'
            $proc = Start-Process -FilePath $comp `
                -ArgumentList @('compilar', $entrada, 'formato', 'executavel_windows', 'saida', $exeTmp) `
                -WorkingDirectory $pasta `
                -NoNewWindow `
                -PassThru `
                -RedirectStandardOutput $logOut `
                -RedirectStandardError $logErr

            if (-not $proc.WaitForExit(60000)) {
                try { $proc.Kill() } catch {}
                Write-Host '       Aviso: a compilação local excedeu 60s; a usar executável de reserva.'
            } else {
                $proc.WaitForExit()
                $proc.Refresh()
                if ($proc.ExitCode -eq 0 -and (Test-Path $exeTmp)) {
                    if (Mover-ComRetentativa -Origem $exeTmp -Destino $exe) {
                        Unblock-File -Path $exe -ErrorAction SilentlyContinue
                        Set-Content -Path $shaTxt -Value $sha -NoNewline -Encoding UTF8
                        $compilado = $true
                    } else {
                        Write-Host '       Aviso: não foi possível substituir mario-luso.exe (ficheiro bloqueado).'
                    }
                } else {
                    $erroMsg = if (Test-Path $logErr) { ("" + (Get-Content $logErr -Raw -ErrorAction SilentlyContinue)).Trim() } else { '' }
                    Write-Host ("       Aviso na compilação (código " + $proc.ExitCode + "): " + $erroMsg)
                    Remove-Item -Force $exeTmp -ErrorAction SilentlyContinue
                }
            }
        } else {
            Unblock-File -Path $exe -ErrorAction SilentlyContinue
            $compilado = $true
        }
    } catch {
        Write-Host ("       Aviso ao atualizar código .luso: " + $_.Exception.Message)
    }
}

if (-not $compilado) {
    try {
        Write-Host '       A obter executável pré-compilado de reserva...'
        Stop-Process -Name 'mario-luso' -Force -ErrorAction SilentlyContinue
        Start-Sleep -Milliseconds 150
        $urlResCache = $urlExeRes + '?t=' + [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
        Invoke-WebRequest -Uri $urlResCache -OutFile $exeTmp -TimeoutSec 45 -UseBasicParsing
        if (Mover-ComRetentativa -Origem $exeTmp -Destino $exe) {
            Unblock-File -Path $exe -ErrorAction SilentlyContinue
            if ($sha) { Set-Content -Path $shaTxt -Value $sha -NoNewline -Encoding UTF8 }
        }
    } catch {
        Write-Host ("       Erro ao obter executável de reserva: " + $_.Exception.Message)
        Remove-Item -Force $exeTmp -ErrorAction SilentlyContinue
    }
}

Write-Host '[4/4] A criar atalho mario-luso e arranque automático...'
$conteudoLancar = @'
$ErrorActionPreference = 'SilentlyContinue'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$pasta = Join-Path $env:LOCALAPPDATA 'SuperMarioLuso'
$comp = Join-Path $pasta 'lusocodigo.exe'
$exe = Join-Path $pasta 'mario-luso.exe'
$exeTmp = $exe + '.tmp'
$shaTxt = Join-Path $pasta 'commit.txt'
$fdir = Join-Path $pasta 'fonte'

$urlComp = 'https://github.com/lusocodigo/lusocodigo/releases/latest/download/lusocodigo-windows.exe'
$urlApi = 'https://api.github.com/repos/lusocodigo/programas-exemplo/commits/main'
$urlZip = 'https://github.com/lusocodigo/programas-exemplo/archive/refs/heads/main.zip'
$urlExeRes = 'https://lusocodigo.org/jogos/super-mario-luso/downloads/super_mario_luso_windows.exe'

try {
    if (-not (Test-Path $comp)) {
        Invoke-WebRequest -Uri $urlComp -OutFile ($comp + '.tmp') -TimeoutSec 120 -UseBasicParsing
        if (Test-Path ($comp + '.tmp')) {
            Move-Item -Force ($comp + '.tmp') $comp
            Unblock-File -Path $comp
        }
    }
    $r = Invoke-RestMethod -Uri $urlApi -Headers @{ 'User-Agent' = 'LusoCodigo' } -TimeoutSec 4
    $sha = [string]$r.sha
    $loc = if (Test-Path $shaTxt) { ("" + (Get-Content $shaTxt -Raw -ErrorAction SilentlyContinue)).Trim() } else { '' }
    if (-not (Test-Path $exe) -or ($sha -and $sha -ne $loc)) {
        $atualizado = $false
        if (Test-Path $comp) {
            $zip = Join-Path $pasta 'fonte.zip'
            $tmpEx = Join-Path $pasta 'tmp_ext'
            Invoke-WebRequest -Uri $urlZip -OutFile $zip -TimeoutSec 30 -UseBasicParsing
            if (Test-Path $tmpEx) { Remove-Item -Recurse -Force $tmpEx }
            Expand-Archive -Path $zip -DestinationPath $tmpEx -Force
            $orig = Join-Path $tmpEx 'programas-exemplo-main\jogos\super_mario_luso'
            if (Test-Path $fdir) { Remove-Item -Recurse -Force $fdir }
            Move-Item -Force $orig $fdir
            Remove-Item -Recurse -Force $zip, $tmpEx
            if (Test-Path $exeTmp) { Remove-Item -Force $exeTmp }
            $entrada = Join-Path $fdir 'super_mario_luso_2d.luso'
            $proc = Start-Process -FilePath $comp `
                -ArgumentList @('compilar', $entrada, 'formato', 'executavel_windows', 'saida', $exeTmp) `
                -WorkingDirectory $pasta `
                -NoNewWindow `
                -PassThru
            if ($proc.WaitForExit(45000)) {
                $proc.WaitForExit()
                $proc.Refresh()
            }
            if ($proc.HasExited -and $proc.ExitCode -eq 0 -and (Test-Path $exeTmp)) {
                for ($i = 1; $i -le 5; $i++) {
                    try {
                        Move-Item -Force $exeTmp $exe -ErrorAction Stop
                        Unblock-File -Path $exe
                        Set-Content -Path $shaTxt -Value $sha -NoNewline -Encoding UTF8
                        $atualizado = $true
                        break
                    } catch {
                        Start-Sleep -Milliseconds 300
                    }
                }
            } else {
                try { if (-not $proc.HasExited) { $proc.Kill() } } catch {}
                Remove-Item -Force $exeTmp
            }
        }
        if (-not $atualizado) {
            $urlResCache = $urlExeRes + '?t=' + [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
            Invoke-WebRequest -Uri $urlResCache -OutFile $exeTmp -TimeoutSec 45 -UseBasicParsing
            if (Test-Path $exeTmp) {
                for ($i = 1; $i -le 5; $i++) {
                    try {
                        Move-Item -Force $exeTmp $exe -ErrorAction Stop
                        Unblock-File -Path $exe
                        if ($sha) { Set-Content -Path $shaTxt -Value $sha -NoNewline -Encoding UTF8 }
                        break
                    } catch {
                        Start-Sleep -Milliseconds 300
                    }
                }
            }
        }
    }
} catch {}

if (Test-Path $exe) {
    Unblock-File -Path $exe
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
