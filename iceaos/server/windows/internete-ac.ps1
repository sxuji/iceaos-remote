# ICEAOS Remote sunucusunu internete acar (Tailscale'siz, AnyDesk gibi).
# - remote.iceaos.com adini Cloudflare'de bu hattin dis adresine baglar (gri bulut, proxy yok).
# - Her 5 dakikada dis adres degisti mi bakan bir gorev kurar (ddns).
# - Guvenlik duvarinda 21115-21117 TCP + 21116 UDP kurallarini her yere acar.
# - hbbs'e yeni relay adresini verir ve sunucuyu yeniden baslatir.
# Cloudflare anahtarini (yalniz iceaos.com DNS duzenleme yetkili) sunucu sahibi girer; dosyaya
# yalniz SYSTEM ve Yoneticiler okuyabilir izniyle yazilir. Hicbir sey silmez. Yonetici gerekir.
param([string]$Ad = 'remote.iceaos.com', [string]$Bolge = 'iceaos.com')
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'
$hedef = 'C:\ICEAOS\remote-sunucu'
$anahtarDosya = Join-Path $hedef 'cloudflare-anahtar.txt'
$ddns = Join-Path $hedef 'ddns.ps1'

$yonetici = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $yonetici) { Write-Host "Yonetici olarak calistirilmali." -ForegroundColor Red; Read-Host 'Enter'; exit 1 }
if (-not (Test-Path (Join-Path $hedef 'hbbs.exe'))) { Write-Host "Once SUNUCU-KUR calismali." -ForegroundColor Red; Read-Host 'Enter'; exit 1 }

# 1) Cloudflare anahtari
if (-not (Test-Path $anahtarDosya)) {
  Write-Host "[1/5] Cloudflare anahtarini yapistir (ekranda gorunmez), Enter'a bas:"
  $g = Read-Host -AsSecureString
  $duz = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($g))
  if ([string]::IsNullOrWhiteSpace($duz)) { Write-Host "Anahtar bos." -ForegroundColor Red; Read-Host 'Enter'; exit 1 }
  Set-Content $anahtarDosya $duz.Trim() -Encoding ASCII -NoNewline
  icacls $anahtarDosya /inheritance:r /grant:r 'SYSTEM:(R)' 'Administrators:(F)' | Out-Null
} else { Write-Host "[1/5] Cloudflare anahtari zaten kayitli." }

# 2) ddns betigi (her calismada dis adresi Cloudflare'e yazar)
Write-Host "[2/5] Adres guncelleyici yaziliyor..."
@"
`$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'
`$ad = '$Ad'; `$bolge = '$Bolge'
`$log = '$hedef\ddns.log'
try {
  `$h = @{ Authorization = 'Bearer ' + (Get-Content '$anahtarDosya' -Raw).Trim(); 'Content-Type' = 'application/json' }
  `$ip = (Invoke-RestMethod 'https://api.ipify.org' -TimeoutSec 15).Trim()
  `$z = (Invoke-RestMethod "https://api.cloudflare.com/client/v4/zones?name=`$bolge" -Headers `$h).result[0].id
  `$k = (Invoke-RestMethod "https://api.cloudflare.com/client/v4/zones/`$z/dns_records?type=A&name=`$ad" -Headers `$h).result
  `$govde = @{ type = 'A'; name = `$ad; content = `$ip; ttl = 60; proxied = `$false } | ConvertTo-Json
  if (-not `$k) {
    Invoke-RestMethod "https://api.cloudflare.com/client/v4/zones/`$z/dns_records" -Method Post -Headers `$h -Body `$govde | Out-Null
    Add-Content `$log "`$(Get-Date -f s) olusturuldu `$ip"
  } elseif (`$k[0].content -ne `$ip) {
    Invoke-RestMethod "https://api.cloudflare.com/client/v4/zones/`$z/dns_records/`$(`$k[0].id)" -Method Put -Headers `$h -Body `$govde | Out-Null
    Add-Content `$log "`$(Get-Date -f s) guncellendi `$(`$k[0].content) -> `$ip"
  }
} catch { Add-Content `$log "`$(Get-Date -f s) HATA `$(`$_.Exception.Message)"; exit 1 }
"@ | Set-Content $ddns -Encoding UTF8

$ayar = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 2)
$kim  = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
$tet  = @((New-ScheduledTaskTrigger -AtStartup), (New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 5)))
$eyl  = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$ddns`""
Register-ScheduledTask -TaskName 'ICEAOS Remote ddns' -Action $eyl -Trigger $tet -Principal $kim -Settings $ayar -Force | Out-Null

Write-Host "[3/5] $Ad Cloudflare'e yaziliyor..."
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $ddns
if ($LASTEXITCODE -ne 0) { Write-Host "HATA: Cloudflare'e yazilamadi. $hedef\ddns.log dosyasina bak." -ForegroundColor Red; Read-Host 'Enter'; exit 1 }

Write-Host "[4/5] Guvenlik duvari her yere aciliyor..."
foreach ($k in @(
  @{ Ad = 'ICEAOS Remote TCP'; Pr = 'TCP'; Port = @('21115','21116','21117') },
  @{ Ad = 'ICEAOS Remote UDP'; Pr = 'UDP'; Port = @('21116') })) {
  Get-NetFirewallRule -DisplayName $k.Ad -ErrorAction SilentlyContinue | Remove-NetFirewallRule
  New-NetFirewallRule -DisplayName $k.Ad -Direction Inbound -Action Allow -Protocol $k.Pr -LocalPort $k.Port -RemoteAddress Any -Profile Any | Out-Null
}

Write-Host "[5/5] Sunucu yeni adresle yeniden baslatiliyor..."
$hbbs = New-ScheduledTaskAction -Execute (Join-Path $hedef 'hbbs.exe') -Argument "-r ${Ad}:21117 -k _" -WorkingDirectory $hedef
Set-ScheduledTask -TaskName 'ICEAOS Remote hbbs' -Action $hbbs | Out-Null
Stop-ScheduledTask -TaskName 'ICEAOS Remote hbbs'; Get-Process hbbs -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep 2; Start-ScheduledTask -TaskName 'ICEAOS Remote hbbs'

Write-Host ""
Write-Host "TAMAM. $Ad -> $((Get-Content (Join-Path $hedef 'ddns.log') -Tail 1 -ErrorAction SilentlyContinue))" -ForegroundColor Green
Write-Host "Simdi modemde 21115-21117 TCP ve 21116 UDP kapilarini bu bilgisayara yonlendir."
Read-Host "Kapatmak icin Enter"
