#!/bin/bash
# RDP Otomatik Etkinleştirme Scripti
# Windows VM'e PowerShell script'i kopyalayıp çalıştırır

VM_DIR="$HOME/.local/share/windows-vm"
RDP_SCRIPT="$VM_DIR/scripts/enable-rdp.ps1"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}  RDP Otomatik Etkinleştirme${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

# VM çalışıyor mu?
PID_FILE="$VM_DIR/config/vm.pid"
if [ ! -f "$PID_FILE" ]; then
    echo -e "${YELLOW}⚠️  VM çalışmıyor, başlatılıyor...${NC}"
    ~/.local/bin/windows-vm/start-vm.sh &
    sleep 5
fi

# RDP script'i hazır mı?
if [ ! -f "$RDP_SCRIPT" ]; then
    echo -e "${RED}❌ RDP script bulunamadı: $RDP_SCRIPT${NC}"
    exit 1
fi

echo -e "${BLUE}📋 RDP'yi etkinleştirmek için:${NC}"
echo ""
echo -e "${YELLOW}1. SPICE viewer'da Windows masaüstüne gidin${NC}"
echo -e "${YELLOW}2. PowerShell'i Yönetici olarak çalıştırın${NC}"
echo -e "   (Başlat menüsü → PowerShell → Sağ tık → Yönetici olarak çalıştır)"
echo ""
echo -e "${BLUE}3. Şu komutu çalıştırın:${NC}"
echo ""
echo -e "${GREEN}   \\\\\\\\VBOXSRV\\\\shared\\\\enable-rdp.ps1${NC}"
echo ""
echo -e "${YELLOW}VEYA${NC}"
echo ""
echo -e "${BLUE}4. RDP script'ini manuel kopyalayın ve çalıştırın:${NC}"
echo -e "${GREEN}   ~/.local/share/windows-vm/scripts/enable-rdp.ps1${NC}"
echo ""
echo -e "${BLUE}📝 Not:${NC} RDP script'i hazır, sadece Windows'ta çalıştırmanız gerekiyor."
echo ""
