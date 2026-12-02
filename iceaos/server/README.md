# ICEAOS Remote sunucusu

Açık kaynak [rustdesk-server](https://github.com/rustdesk/rustdesk-server) (hbbs + hbbr), Docker ile.

## 1. Sunucu (Oracle Cloud Always Free)
1. cloud.oracle.com'da hesap aç (kart yalnız doğrulama için istenir).
2. Compute > Instances > Create instance: Ubuntu 24.04, şekil "Always Free eligible" (ör. VM.Standard.A1.Flex, 1 OCPU, 6 GB).
3. "Generate a key pair" seçip özel anahtarı indir. Bu dosya gizlidir, kimseyle paylaşma, repoya koyma.
4. Instance'ın VCN > Security List'ine giriş kuralları ekle: TCP 21115-21117, UDP 21116.

## 2. Kurulum (sunucuda)
```bash
sudo apt-get update && sudo apt-get install -y docker.io docker-compose-v2
sudo iptables -I INPUT -p tcp -m multiport --dports 21115,21116,21117 -j ACCEPT
sudo iptables -I INPUT -p udp --dport 21116 -j ACCEPT
sudo netfilter-persistent save || true
mkdir -p ~/iceaos-remote && cd ~/iceaos-remote
# docker-compose.yml bu klasörden kopyalanır
sudo docker compose up -d
cat data/id_ed25519.pub
```

## 3. Repo değişkenleri
GitHub > Settings > Secrets and variables > Actions > Variables:
- `ICEAOS_SERVER`: sunucunun genel IP adresi
- `ICEAOS_PUBKEY`: `data/id_ed25519.pub` içeriği (açık anahtar, gizli değildir)

`data/id_ed25519` (özel anahtar) sunucudan hiç çıkmaz. Kaybolursa yeni anahtar üretilir ve uygulama yeniden derlenir.

## English
Run `docker compose up -d` from this folder on any Linux host, open TCP 21115-21117 and UDP 21116, then put the server IP and `data/id_ed25519.pub` into the `ICEAOS_SERVER` / `ICEAOS_PUBKEY` repository variables and run the Windows workflow.
