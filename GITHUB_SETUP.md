# GitHub'a Yükleme Adımları

## 1. GitHub'da Repository Oluşturun

1. https://github.com adresine gidin ve giriş yapın
2. Sağ üstteki "+" butonuna tıklayın
3. "New repository" seçin
4. Repository adı: `office-vm-linux` (veya istediğiniz isim)
5. Açıklama: "Run Microsoft Office on Linux via Windows VM using QEMU/KVM and RemoteApp"
6. Public veya Private seçin
7. **"Initialize this repository with a README" işaretlemeyin** (zaten README'miz var)
8. "Create repository" butonuna tıklayın

## 2. Terminal'de Komutları Çalıştırın

Repository oluşturduktan sonra GitHub size komutları gösterecek. Ya da aşağıdakileri kullanın:

```bash
cd ~/office-vm-linux

# Git repo başlat (eğer başlatılmadıysa)
git init

# Tüm dosyaları ekle
git add .

# İlk commit
git commit -m "Initial commit: Microsoft Office on Linux via Windows VM"

# Branch'i main yap
git branch -M main

# GitHub repository'nizi remote olarak ekleyin
# (YOUR_USERNAME ve REPO_NAME'i değiştirin!)
git remote add origin https://github.com/YOUR_USERNAME/office-vm-linux.git

# Dosyaları yükle
git push -u origin main
```

## 3. Alternatif: SSH Kullanarak

SSH key'iniz varsa:

```bash
git remote add origin git@github.com:YOUR_USERNAME/office-vm-linux.git
git push -u origin main
```

## 4. İlk Push Sonrası

- GitHub'da repository sayfanıza gidin
- README.md otomatik görünecek
- "About" bölümüne açıklama ve website ekleyebilirsiniz
- Topics ekleyin: `linux`, `windows`, `office`, `virtualization`, `qemu`, `kvm`

## 5. Sonraki Değişiklikler

Değişiklik yaptığınızda:

```bash
git add .
git commit -m "Açıklayıcı commit mesajı"
git push
```

## Sorun Giderme

### "Permission denied" hatası
- GitHub'da SSH key eklemelisiniz veya HTTPS kullanmalısınız
- HTTPS için: Git, kullanıcı adı/şifre veya Personal Access Token isteyecek

### "Repository not found" hatası
- Repository adını kontrol edin
- GitHub'da repository'nin gerçekten oluşturulduğundan emin olun

### İlk push'da kullanıcı adı/şifre sorarsa
- GitHub artık şifre kabul etmiyor
- Personal Access Token oluşturmalısınız:
  1. GitHub > Settings > Developer settings > Personal access tokens > Tokens (classic)
  2. "Generate new token" > "repo" yetkisi verin
  3. Token'ı şifre yerine kullanın
