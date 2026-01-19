#!/bin/bash
# Desktop Launcher'ları Düzeltme ve Test

VM_DIR="$HOME/.local/share/windows-vm"
RDP_CONFIG="$VM_DIR/config/rdp.conf"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}  Desktop Launcher Düzeltme${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

# 1. RDP şifresi ayarla
if [ ! -f "$RDP_CONFIG" ] || ! grep -q "WINDOWS_PASS=" "$RDP_CONFIG" || [ -z "$(grep "WINDOWS_PASS=" "$RDP_CONFIG" | cut -d'"' -f2)" ]; then
    echo -e "${YELLOW}⚠️  RDP şifresi ayarlanmamış${NC}"
    echo ""
    echo -e "${BLUE}Windows kullanıcı adı ve şifresini girin:${NC}"
    read -p "Kullanıcı adı: " WINDOWS_USER
    read -sp "Şifre: " WINDOWS_PASS
    echo ""
    
    mkdir -p "$VM_DIR/config"
    cat > "$RDP_CONFIG" << EOF
# Windows VM RDP Kimlik Bilgileri
WINDOWS_USER="$WINDOWS_USER"
WINDOWS_PASS="$WINDOWS_PASS"
RDP_USER="$WINDOWS_USER"
RDP_PASS="$WINDOWS_PASS"
EOF
    chmod 600 "$RDP_CONFIG"
    echo -e "${GREEN}✅ Şifre kaydedildi${NC}"
else
    source "$RDP_CONFIG"
    echo -e "${GREEN}✅ RDP şifresi mevcut${NC}"
fi

# 2. Script'leri test et
echo ""
echo -e "${BLUE}🧪 Script'ler test ediliyor...${NC}"
if bash -n ~/.local/bin/windows-vm/office-word.sh 2>/dev/null; then
    echo -e "${GREEN}✅ Script syntax hatası yok${NC}"
else
    echo -e "${RED}❌ Script syntax hatası var${NC}"
    exit 1
fi

# 3. Desktop entry'leri kontrol et
echo ""
echo -e "${BLUE}📋 Desktop entry'ler kontrol ediliyor...${NC}"
for entry in ~/.local/share/applications/office-*-vm.desktop; do
    if desktop-file-validate "$entry" 2>/dev/null; then
        echo -e "${GREEN}✅ $(basename $entry) geçerli${NC}"
    else
        echo -e "${RED}❌ $(basename $entry) hatalı${NC}"
    fi
done

# 4. Desktop database güncelle
update-desktop-database ~/.local/share/applications 2>/dev/null
echo -e "${GREEN}✅ Desktop database güncellendi${NC}"

# 5. Test çalıştır
echo ""
echo -e "${BLUE}🧪 Test çalıştırılıyor...${NC}"
echo -e "${YELLOW}Word başlatılıyor (5 saniye içinde açılmalı)...${NC}"
timeout 5 ~/.local/bin/windows-vm/office-word.sh 2>&1 | head -5 &
TEST_PID=$!

sleep 2
if ps -p $TEST_PID > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Script çalışıyor${NC}"
else
    echo -e "${YELLOW}⚠️  Script durdu (normal olabilir - RDP bağlantısı)${NC}"
fi

echo ""
echo -e "${CYAN}═══════════════════════════════════════${NC}"
echo -e "${CYAN}  ✅ TAMAMLANDI!${NC}"
echo -e "${CYAN}═══════════════════════════════════════${NC}"
echo ""
echo -e "${GREEN}Artık desktop menüsünden Office uygulamalarını açabilirsiniz!${NC}"
echo ""
