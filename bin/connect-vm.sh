#!/bin/bash
# Windows VM Otomatik Bağlantı Scripti

VM_DIR="$HOME/.local/share/windows-vm"
PID_FILE="$VM_DIR/config/vm.pid"

# Renkli çıktı
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

# VM çalışıyor mu?
if [ ! -f "$PID_FILE" ]; then
    echo -e "${YELLOW}⚠️  VM çalışmıyor, başlatılıyor...${NC}"
    ~/.local/bin/windows-vm/start-vm.sh
    sleep 3
fi

PID=$(cat "$PID_FILE" 2>/dev/null)
if [ -z "$PID" ] || ! ps -p "$PID" > /dev/null 2>&1; then
    echo -e "${RED}❌ VM başlatılamadı${NC}"
    exit 1
fi

echo -e "${BLUE}🔗 VM'ye bağlanılıyor...${NC}"
echo ""

# Önce SPICE dene (en iyi deneyim)
if command -v remote-viewer &> /dev/null; then
    echo -e "${GREEN}✅ SPICE ile bağlanılıyor (önerilen)${NC}"
    remote-viewer spice://localhost:5901 &
    exit 0
fi

# VNC dene
if command -v remmina &> /dev/null; then
    echo -e "${YELLOW}⚠️  SPICE bulunamadı, VNC kullanılıyor${NC}"
    remmina vnc://localhost:5900 &
    exit 0
fi

# RDP dene (eğer Windows kuruluysa)
if command -v xfreerdp &> /dev/null; then
    echo -e "${YELLOW}⚠️  VNC bulunamadı, RDP deneniyor${NC}"
    echo "   Not: Windows kurulumu tamamlanmış olmalı"
    xfreerdp /v:localhost:33890 /u:MyWindowsUser /p:MyWindowsPassword /dynamic-resolution /clipboard &
    exit 0
fi

echo -e "${RED}❌ Bağlantı aracı bulunamadı${NC}"
echo ""
echo "Lütfen şunlardan birini kurun:"
echo "   sudo apt install virt-viewer    (SPICE - önerilen)"
echo "   sudo apt install remmina        (VNC)"
echo "   sudo apt install freerdp2-x11   (RDP)"
echo ""
echo "Manuel bağlantı için:"
echo "   SPICE: remote-viewer spice://localhost:5901"
echo "   VNC: remmina vnc://localhost:5900"
echo "   RDP: xfreerdp /v:localhost:33890 /u:USER /p:PASS"
