<p align="center">
  <img src="iceaos/assets/iceaos-simge.svg" width="96" alt="ICEAOS Remote">
</p>

<h1 align="center">ICEAOS Remote</h1>

<p align="center">
  Kendi sunucunla çalışan uzak masaüstü. Windows için tek dosyalık kurulum.<br>
  Self-hosted remote desktop. One-file installer for Windows.
</p>

<p align="center">
  <a href="../../releases/latest">İndir / Download</a> ·
  <a href="#türkçe">Türkçe</a> ·
  <a href="#english">English</a> ·
  <a href="https://iceaos.com">iceaos.com</a>
</p>

---

## Türkçe

ICEAOS Remote, açık kaynak [RustDesk](https://github.com/rustdesk/rustdesk) üzerine kurulu, ICEAOS adıyla derlenen bir uzak masaüstü uygulamasıdır. Bağlantılar başkasının sunucusundan değil, bizim kurduğumuz [rustdesk-server](https://github.com/rustdesk/rustdesk-server) üzerinden geçer.

**Ne farkı var?**
- Sunucu adresi ve sunucu anahtarı uygulamanın içine gömülü. Kurulumdan sonra hiçbir ayar girilmez.
- Yalnız bizim sunucumuzun anahtarını taşıyan uygulamalar birbirine bağlanır.
- Karşı tarafta "kabul et" tıklamak gerekmez. Bağlantı, kurulumda belirlenen kalıcı şifreyle açılır. Bağlantı sürerken bilgisayarın ekranında bağlantı penceresi görünür.
- Güncelleme denetimi kapalı. Uygulama kendini RustDesk'e yükseltmeye çalışmaz.

**Kurulum**
1. [Releases](../../releases/latest) sayfasından `ICEAOS-Remote-...-x64.exe` dosyasını indir.
2. Çift tıkla, "Kur" de.
3. Bilgisayara bir kalıcı şifre ver (Ayarlar > Güvenlik). Şifreyi hiçbir yere yazma.

**Derleme**
Windows kurulum dosyası GitHub Actions ile derlenir: `.github/workflows/iceaos-windows.yml`. Kendi sunucunla derlemek için repoyu fork'la, `ICEAOS_SERVER` ve `ICEAOS_PUBKEY` değişkenlerini ayarla, Actions sekmesinden çalıştır. Sunucu kurulumu: [`iceaos/server`](iceaos/server).

## English

ICEAOS Remote is a remote desktop app built from open-source [RustDesk](https://github.com/rustdesk/rustdesk) under the ICEAOS name. Sessions go through our own [rustdesk-server](https://github.com/rustdesk/rustdesk-server), not a third-party one.

**What is different**
- Server address and server key are compiled in. Nothing to configure after install.
- Only builds carrying our server key can connect to each other.
- No "accept" click on the remote side: sessions open with the permanent password set at install. The connection window stays visible on the remote screen while connected.
- Update check is off, so the app never tries to upgrade itself to stock RustDesk.

**Build your own**
Fork this repository, set the `ICEAOS_SERVER` and `ICEAOS_PUBKEY` repository variables, and run the `ICEAOS Remote Windows` workflow from the Actions tab. Server setup lives in [`iceaos/server`](iceaos/server). All ICEAOS changes are in `iceaos/`, `src/iceaos.rs`, the icons and the Windows resource strings, so they are easy to review against upstream.

## Lisans / License

ICEAOS Remote, RustDesk gibi [GNU AGPL-3.0](LICENCE) lisanslıdır; kaynak kodun tamamı bu repoda açıktır.
ICEAOS Remote is licensed under [GNU AGPL-3.0](LICENCE), like RustDesk; the full source is in this repository.

RustDesk © Purslane Tech Pte. Ltd. and contributors. RustDesk adı ve logosu sahiplerine aittir; ICEAOS Remote, RustDesk projesiyle bağlantılı ya da onun tarafından onaylı değildir. The RustDesk name and logo belong to their owners; ICEAOS Remote is not affiliated with or endorsed by the RustDesk project. The original README is kept at [docs/README-RustDesk.md](docs/README-RustDesk.md).
