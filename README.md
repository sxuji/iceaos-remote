<p align="center">
  <img src="iceaos/assets/iceaos-simge-512.png" width="96" height="96" alt="ICEAOS Remote logosu">
</p>

<h1 align="center">ICEAOS Remote</h1>

<p align="center">
  Kendi sunucunla çalışan uzak masaüstü. Windows için tek dosyalık kurulum.<br>
  Self-hosted remote desktop. One-file installer for Windows.
</p>

## İndir / Download

<p align="center">
  <a href="https://github.com/sxuji/iceaos-remote/releases/latest/download/ICEAOS-Remote-x64.exe"><b>ICEAOS-Remote-x64.exe</b></a> · Windows 10 / 11 (64 bit)
</p>

> [!NOTE]
> Bu bağlantı her zaman en son sürümü indirir. Bağlantı ICEAOS'un kendi sunucusu üzerinden kurulur; bilgisayarın ICEAOS ağında (Tailscale) olması gerekir.<br>
> This link always downloads the newest build. Connections go through ICEAOS's own server, so the computer must be on the ICEAOS network (Tailscale).

Tüm sürümler / All releases: [Releases](https://github.com/sxuji/iceaos-remote/releases)

---

## Türkçe

**Kurulum**
1. Yukarıdaki bağlantıdan `ICEAOS-Remote-x64.exe` dosyasını indir.
2. Çift tıkla, "Kur" de.
3. Bilgisayara bir kalıcı şifre ver (Ayarlar > Güvenlik). Şifreyi hiçbir yere yazma.

**Neler var**
- Sunucu adresi ve sunucu anahtarı uygulamanın içinde. Kurulumdan sonra ayar girilmez.
- Yalnız bizim sunucu anahtarımızı taşıyan uygulamalar birbirine bağlanır.
- Karşı tarafta "kabul et" tıklamak gerekmez, bağlantı kalıcı şifreyle açılır. Bağlantı sürerken ekranda bağlantı penceresi görünür.
- Güncelleme denetimi kapalı.

**Kendi sunucunla derle**
Repoyu fork'la, `ICEAOS_SERVER` ve `ICEAOS_PUBKEY` değişkenlerini ayarla, Actions sekmesinden "ICEAOS Remote Windows" akışını çalıştır. Sunucu kurulumu: [`iceaos/server`](iceaos/server).

## English

**Install**
1. Download `ICEAOS-Remote-x64.exe` from the link above.
2. Double-click it and choose "Install".
3. Set a permanent password (Settings > Security). Keep it out of files and chats.

**What you get**
- Server address and key are compiled in. Nothing to configure after install.
- Only builds carrying our server key can connect to each other.
- No "accept" click on the remote side: sessions open with the permanent password. The connection window stays visible while connected.
- Update check is off.

**Build with your own server**
Fork this repository, set the `ICEAOS_SERVER` and `ICEAOS_PUBKEY` repository variables, and run the "ICEAOS Remote Windows" workflow from the Actions tab. Server setup: [`iceaos/server`](iceaos/server). ICEAOS changes live in `iceaos/`, `src/iceaos.rs`, the icons and the Windows resource strings.

---

<sub>
Lisans / License: <a href="LICENCE">GNU AGPL-3.0</a>, kaynak kodun tamamı bu repoda / full source in this repository.
ICEAOS Remote is built on the open-source RustDesk project (© Purslane Tech Pte. Ltd. and contributors) and is not affiliated with or endorsed by it. Original README: <a href="docs/README-RustDesk.md">docs/README-RustDesk.md</a>.
<a href="https://iceaos.com">iceaos.com</a>
</sub>
