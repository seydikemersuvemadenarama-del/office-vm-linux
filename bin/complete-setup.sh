#!/bin/bash
# Tam Kurulum Scripti - Native Windows Office Deneyimi

VM_DIR="$HOME/.local/share/windows-vm"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}════════════════════════════════════════════════${NC}"
echo -e "${CYAN}  Windows VM - Native Office Kurulum${NC}"
echo -e "${CYAN}════════════════════════════════════════════════${NC}"
echo ""

# 1. RDP kimlik bilgilerini ayarla
echo -e "${BLUE}📋 Adım 1: RDP Kimlik Bilgileri${NC}"
if [ ! -f "$VM_DIR/config/rdp.conf" ]; then
    echo -e "${YELLOW}⚠️  RDP kimlik bilgileri ayarlanmalı${NC}"
    echo "Çalıştırın: ~/.local/bin/windows-vm/setup-rdp-credentials.sh"
    echo ""
    read -p "Şimdi ayarlamak ister misiniz? (E/h): " SETUP_CRED
    if [[ "$SETUP_CRED" =~ ^[Ee]$ ]] || [ -z "$SETUP_CRED" ]; then
        ~/.local/bin/windows-vm/setup-rdp-credentials.sh
    fi
else
    source "$VM_DIR/config/rdp.conf"
    echo -e "${GREEN}✅ RDP kimlik bilgileri mevcut${NC}"
fi

echo ""

# 2. VM çalışıyor mu kontrol et
echo -e "${BLUE}📋 Adım 2: VM Durumu${NC}"
if [ ! -f "$VM_DIR/config/vm.pid" ] || ! ps -p $(cat "$VM_DIR/config/vm.pid" 2>/dev/null) > /dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  VM çalışmıyor, başlatılıyor...${NC}"
    ~/.local/bin/windows-vm/start-vm.sh > /dev/null 2>&1 &
    sleep 5
    echo -e "${GREEN}✅ VM başlatıldı${NC}"
else
    echo -e "${GREEN}✅ VM çalışıyor${NC}"
fi

echo ""

# 3. RDP durumunu kontrol et
echo -e "${BLUE}📋 Adım 3: RDP Durumu${NC}"
if timeout 2 bash -c "echo > /dev/tcp/localhost/33890" 2>/dev/null; then
    echo -e "${GREEN}✅ RDP aktif${NC}"
else
    echo -e "${YELLOW}⚠️  RDP etkin değil${NC}"
    echo ""
    echo -e "${CYAN}🔧 RDP'yi etkinleştirmek için:${NC}"
    echo "   1. SPICE viewer'da Windows masaüstüne gidin"
    echo "   2. PowerShell'i Yönetici olarak çalıştırın"
    echo "   3. Şu komutu çalıştırın:"
    echo ""
    echo -e "${GREEN}      cd \\\\\\\\VBOXSRV\\\\shared${NC}"
    echo -e "${GREEN}      powershell -ExecutionPolicy Bypass -File enable-rdp.ps1${NC}"
    echo ""
    echo -e "${YELLOW}VEYA${NC}"
    echo -e "${GREEN}      ~/.local/share/windows-vm/scripts/enable-rdp.ps1${NC}"
    echo "   (Script'i Windows'a kopyalayıp çalıştırın)"
    echo ""
fi

echo ""

# 4. Özet
echo -e "${CYAN}════════════════════════════════════════════════${NC}"
echo -e "${CYAN}  ✅ KURULUM HAZIR!${NC}"
echo -e "${CYAN}════════════════════════════════════════════════${NC}"
echo ""
echo -e "${GREEN}🚀 Kullanım:${NC}"
echo ""
echo -e "${BLUE}Office Uygulamaları (Native Deneyim):${NC}"
echo "   ~/.local/bin/windows-vm/office-word.sh"
echo "   ~/.local/bin/windows-vm/office-excel.sh"
echo "   ~/.local/bin/windows-vm/office-powerpoint.sh"
echo ""
echo -e "${BLUE}VEYA Desktop'tan:${NC}"
echo "   Uygulama menüsünde 'Word (Windows VM)' gibi uygulamalar"
echo ""
echo -e "${BLUE}Tam Windows Masaüstü:${NC}"
echo "   ~/.local/bin/windows-vm/rdp-connect.sh"
echo ""
echo -e "${BLUE}VM Yönetimi:${NC}"
echo "   Durum:  ~/.local/bin/windows-vm/status-vm.sh"
echo "   Başlat: ~/.local/bin/windows-vm/start-vm.sh"
echo "   Durdur: ~/.local/bin/windows-vm/stop-vm.sh"
echo ""
echo -e "${YELLOW}💡 İpucu:${NC} RDP etkinleştirildikten sonra Office uygulamaları"
echo "   native Windows deneyimiyle açılacak!"
echo ""
