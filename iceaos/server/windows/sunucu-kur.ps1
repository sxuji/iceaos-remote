# ICEAOS Remote sunucusu: Windows'a (ana terminal) kurar.
# - rustdesk-server 1.1.16 (hbbs + hbbr) indirir, SHA256 ile dogrular, C:\ICEAOS\remote-sunucu altina acar.
# - Windows acilinca kendiliginden baslayan iki zamanlanmis gorev ekler (SYSTEM olarak).
# - Guvenlik duvarinda portlari YALNIZ Tailscale agina (100.64.0.0/10) acar.
# - Sonunda ICEAOS_SERVER ve ICEAOS_PUBKEY icin gereken iki degeri yazar (acik anahtar gizli degildir).
# Ozel anahtar (id_ed25519) bu bilgisayardan cikmaz. Hicbir sey silmez. Yonetici gerekir.
param([string]$Adres = 'iceaos-ana-terminal')
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'

$SURUM = '1.1.16'
$URL   = "https://github.com/rustdesk/rustdesk-server/releases/download/$SURUM/rustdesk-server-windows-x86_64-unsigned.zip"
$SHA   = 'B865A3A62FC8755B45480C508F1C4871C3338590408DDA8C58C7E9C373B7ADB0'
$hedef = 'C:\ICEAOS\remote-sunucu'
$TS_AG = '100.64.0.0/10'

$yonetici = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $yonetici) { Write-Host "Yonetici olarak calistirilmali (SUNUCU-KUR.bat Windows'tan 'Evet' ister)." -ForegroundColor Red; Read-Host 'Enter'; exit 1 }

New-Item -ItemType Directory -Force $hedef | Out-Null
$zip = Join-Path $hedef "rustdesk-server-$SURUM.zip"
if (-not (Test-Path (Join-Path $hedef 'hbbs.exe'))) {
  Write-Host "[1/4] Sunucu indiriliyor..."
  Invoke-WebRequest $URL -OutFile $zip -UseBasicParsing
  $h = (Get-FileHash $zip -Algorithm SHA256).Hash
  if ($h -ne $SHA) { Write-Host "HATA: indirilen dosyanin parmak izi tutmuyor ($h). Kurulum durdu." -ForegroundColor Red; Read-Host 'Enter'; exit 1 }
  $gecici = Join-Path $hedef 'acilan'
  Expand-Archive $zip -DestinationPath $gecici -Force
  Copy-Item (Join-Path $gecici 'x86_64\hbbs.exe') $hedef -Force
  Copy-Item (Join-Path $gecici 'x86_64\hbbr.exe') $hedef -Force
} else { Write-Host "[1/4] Sunucu dosyalari zaten var." }

Write-Host "[2/4] Acilista baslayan gorevler kuruluyor..."
$ayar  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable `
         -RestartCount 999 -RestartInterval (New-TimeSpan -Minutes 1) -ExecutionTimeLimit ([TimeSpan]::Zero)
$tetik = New-ScheduledTaskTrigger -AtStartup
$kim   = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
$hbbr  = New-ScheduledTaskAction -Execute (Join-Path $hedef 'hbbr.exe') -Argument '-k _' -WorkingDirectory $hedef
$hbbs  = New-ScheduledTaskAction -Execute (Join-Path $hedef 'hbbs.exe') -Argument "-r ${Adres}:21117 -k _" -WorkingDirectory $hedef
Register-ScheduledTask -TaskName 'ICEAOS Remote hbbr' -Action $hbbr -Trigger $tetik -Principal $kim -Settings $ayar -Force | Out-Null
Register-ScheduledTask -TaskName 'ICEAOS Remote hbbs' -Action $hbbs -Trigger $tetik -Principal $kim -Settings $ayar -Force | Out-Null

Write-Host "[3/4] Guvenlik duvari (yalniz Tailscale agi)..."
foreach ($k in @(
  @{ Ad = 'ICEAOS Remote TCP'; Pr = 'TCP'; Port = @('21115','21116','21117') },
  @{ Ad = 'ICEAOS Remote UDP'; Pr = 'UDP'; Port = @('21116') })) {
  Get-NetFirewallRule -DisplayName $k.Ad -ErrorAction SilentlyContinue | Remove-NetFirewallRule
  New-NetFirewallRule -DisplayName $k.Ad -Direction Inbound -Action Allow -Protocol $k.Pr -LocalPort $k.Port -RemoteAddress $TS_AG | Out-Null
}

Write-Host "[4/4] Sunucu baslatiliyor..."
Start-ScheduledTask -TaskName 'ICEAOS Remote hbbr'
Start-ScheduledTask -TaskName 'ICEAOS Remote hbbs'
$pub = Join-Path $hedef 'id_ed25519.pub'
for ($i = 0; $i -lt 20 -and -not (Test-Path $pub); $i++) { Start-Sleep -Seconds 1 }
if (-not (Test-Path $pub)) { Write-Host "HATA: anahtar olusmadi, $hedef klasorune bak." -ForegroundColor Red; Read-Host 'Enter'; exit 1 }

$ts = 'C:\Program Files\Tailscale\tailscale.exe'
$ip = if (Test-Path $ts) { (& $ts ip -4 2>$null | Select-Object -First 1) } else { '' }
$sonuc = @"
ICEAOS_SERVER = $Adres   (Tailscale IP: $ip)
ICEAOS_PUBKEY = $((Get-Content $pub -Raw).Trim())
"@
$sonuc | Set-Content (Join-Path $hedef 'repo-degiskenleri.txt') -Encoding UTF8
Write-Host ""
Write-Host "SUNUCU CALISIYOR." -ForegroundColor Green
Write-Host $sonuc
Write-Host "Bu iki satir $hedef\repo-degiskenleri.txt dosyasinda da duruyor (ikisi de gizli degil)."
Read-Host "Kapatmak icin Enter"
