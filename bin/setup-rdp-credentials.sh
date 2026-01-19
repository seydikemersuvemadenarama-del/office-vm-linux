#!/bin/bash
# RDP Kimlik Bilgilerini Ayarlama

VM_DIR="$HOME/.local/share/windows-vm"
RDP_CONFIG="$VM_DIR/config/rdp.conf"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}  RDP Kimlik Bilgileri Ayarlama${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

# Mevcut config'i yükle
if [ -f "$RDP_CONFIG" ]; then
    source "$RDP_CONFIG"
    echo -e "${GREEN}✅ Mevcut ayarlar yüklendi${NC}"
fi

# Kullanıcı adı
read -p "Windows kullanıcı adınız: " WINDOWS_USER
if [ -z "$WINDOWS_USER" ]; then
    WINDOWS_USER="${WINDOWS_USER:-$USER}"
fi

# Şifre
read -sp "Windows şifreniz: " WINDOWS_PASS
echo ""
if [ -z "$WINDOWS_PASS" ]; then
    echo -e "${YELLOW}⚠️  Şifre boş bırakıldı${NC}"
fi

# Config dosyasını oluştur
mkdir -p "$VM_DIR/config"
cat > "$RDP_CONFIG" << EOF
# Windows VM RDP Kimlik Bilgileri
WINDOWS_USER="$WINDOWS_USER"
WINDOWS_PASS="$WINDOWS_PASS"
RDP_USER="$WINDOWS_USER"
RDP_PASS="$WINDOWS_PASS"
EOF

chmod 600 "$RDP_CONFIG"
echo -e "${GREEN}✅ Kimlik bilgileri kaydedildi: $RDP_CONFIG${NC}"

# Environment variable olarak da export et
export RDP_USER="$WINDOWS_USER"
export RDP_PASS="$WINDOWS_PASS"

# Bashrc'ye ekle (isteğe bağlı)
read -p "Bashrc'ye eklemek ister misiniz? (y/N): " ADD_BASHRC
if [[ "$ADD_BASHRC" =~ ^[Yy]$ ]]; then
    if ! grep -q "source.*rdp.conf" ~/.bashrc 2>/dev/null; then
        echo "" >> ~/.bashrc
        echo "# Windows VM RDP Credentials" >> ~/.bashrc
        echo "if [ -f ~/.local/share/windows-vm/config/rdp.conf ]; then" >> ~/.bashrc
        echo "    source ~/.local/share/windows-vm/config/rdp.conf" >> ~/.bashrc
        echo "fi" >> ~/.bashrc
        echo -e "${GREEN}✅ Bashrc güncellendi${NC}"
    fi
fi

echo ""
echo -e "${BLUE}📋 Sonraki adım:${NC}"
echo "   RDP'yi etkinleştirin: ~/.local/bin/windows-vm/auto-setup-rdp.sh"
echo ""
