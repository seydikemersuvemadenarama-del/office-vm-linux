#!/bin/bash
# Windows VM RDP Bağlantı Scripti

# RDP config yükle (varsa)
RDP_CONFIG="$HOME/.local/share/windows-vm/config/rdp.conf"
if [ -f "$RDP_CONFIG" ]; then
    source "$RDP_CONFIG"
fi

# Varsayılan kullanıcı bilgileri
RDP_USER="${RDP_USER:-${WINDOWS_USER:-MyWindowsUser}}"
RDP_PASS="${RDP_PASS:-${WINDOWS_PASS:-MyWindowsPassword}}"
RDP_HOST="localhost"
RDP_PORT="${RDP_PORT:-33890}"

# Renkli çıktı
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

# Parametre kontrolü
if [ "$1" == "--help" ] || [ "$1" == "-h" ]; then
    echo "Windows VM RDP Bağlantı Aracı"
    echo ""
    echo "Kullanım:"
    echo "  $0 [kullanıcı] [şifre]"
    echo ""
    echo "Örnek:"
    echo "  $0 Administrator MyPass123"
    echo ""
    echo "Veya environment variable ile:"
    echo "  export RDP_USER=Admin"
    echo "  export RDP_PASS=Pass123"
    echo "  $0"
    exit 0
fi

# Parametreler varsa kullan
if [ -n "$1" ]; then
    RDP_USER="$1"
fi

if [ -n "$2" ]; then
    RDP_PASS="$2"
fi

# FreeRDP kontrolü
if ! command -v xfreerdp &> /dev/null; then
    echo -e "${RED}❌ FreeRDP bulunamadı${NC}"
    echo "Kurulum: sudo apt install freerdp2-x11"
    exit 1
fi

# VM çalışıyor mu?
VM_DIR="$HOME/.local/share/windows-vm"
PID_FILE="$VM_DIR/config/vm.pid"

if [ ! -f "$PID_FILE" ]; then
    echo -e "${RED}❌ VM çalışmıyor${NC}"
    echo "VM'yi başlatın: ~/.local/bin/windows-vm/start-vm.sh"
    exit 1
fi

PID=$(cat "$PID_FILE" 2>/dev/null)
if [ -z "$PID" ] || ! ps -p "$PID" > /dev/null 2>&1; then
    echo -e "${RED}❌ VM çalışmıyor${NC}"
    exit 1
fi

# Port kontrolü
if ! netstat -tuln 2>/dev/null | grep -q ":$RDP_PORT "; then
    echo -e "${RED}❌ RDP portu ($RDP_PORT) açık değil${NC}"
    echo "Windows kurulumu tamamlanmış ve RDP aktif olmalı"
    exit 1
fi

echo -e "${BLUE}🔗 RDP ile bağlanılıyor...${NC}"
echo "   Host: $RDP_HOST:$RDP_PORT"
echo "   User: $RDP_USER"
echo ""

# FreeRDP ile bağlan
xfreerdp \
    /v:$RDP_HOST:$RDP_PORT \
    /u:"$RDP_USER" \
    /p:"$RDP_PASS" \
    /dynamic-resolution \
    /clipboard \
    /sound:sys:pulse \
    /microphone:sys:pulse \
    /gfx:RFX \
    /gfx-h264:AVC420 \
    /network:auto \
    /compression-level:2 \
    /rfx \
    /fonts \
    /aero \
    /window-drag \
    /menu-anims \
    /themes \
    /wallpaper \
    /smart-sizing \
    /bpp:32 \
    /auto-reconnect \
    +auto-reconnect-max-attempts:10 \
    /cert:ignore

exit $?
