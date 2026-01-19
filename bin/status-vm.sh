#!/bin/bash
# Windows VM Durum Kontrolü

VM_DIR="$HOME/.local/share/windows-vm"
CONFIG_FILE="$VM_DIR/config/vm.conf"
PID_FILE="$VM_DIR/config/vm.pid"

# Renkli çıktı
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}  Windows VM Durum${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

if [ ! -f "$CONFIG_FILE" ]; then
    echo -e "${RED}❌ VM konfigürasyonu bulunamadı${NC}"
    exit 1
fi

source "$CONFIG_FILE"

echo -e "${BLUE}📋 Konfigürasyon:${NC}"
echo "   VM Adı: $VM_NAME"
echo "   RAM: $RAM_SIZE"
echo "   CPU: $CPU_CORES çekirdek"
echo "   Disk: $DISK_PATH"
if [ -f "$DISK_PATH" ]; then
    DISK_SIZE=$(du -h "$DISK_PATH" | cut -f1)
    echo "   Disk Boyutu: $DISK_SIZE"
fi
echo ""

if [ -f "$PID_FILE" ]; then
    PID=$(cat "$PID_FILE")
    if ps -p "$PID" > /dev/null 2>&1; then
        echo -e "${GREEN}✅ VM ÇALIŞIYOR${NC}"
        echo "   PID: $PID"
        echo ""
        echo -e "${GREEN}📡 Bağlantı bilgileri:${NC}"
        echo "   SPICE: spice://localhost:5901 (önerilen)"
        echo "   VNC: vnc://localhost:5900"
        echo "   RDP: localhost:33890 (Windows kurulum sonrası)"
        echo ""
        
        # CPU ve RAM kullanımı
        CPU_USAGE=$(ps -p "$PID" -o %cpu --no-headers | tr -d ' ')
        MEM_USAGE=$(ps -p "$PID" -o %mem --no-headers | tr -d ' ')
        echo "   CPU Kullanımı: ${CPU_USAGE}%"
        echo "   RAM Kullanımı: ${MEM_USAGE}%"
        echo ""
        
        # Port kontrolü
        echo -e "${BLUE}🔌 Port Durumu:${NC}"
        if netstat -tuln 2>/dev/null | grep -q ":5901 "; then
            echo -e "   ${GREEN}✅ SPICE (5901): Açık${NC}"
        else
            echo -e "   ${RED}❌ SPICE (5901): Kapalı${NC}"
        fi
        
        if netstat -tuln 2>/dev/null | grep -q ":5900 "; then
            echo -e "   ${GREEN}✅ VNC (5900): Açık${NC}"
        else
            echo -e "   ${RED}❌ VNC (5900): Kapalı${NC}"
        fi
        
        if netstat -tuln 2>/dev/null | grep -q ":33890 "; then
            echo -e "   ${GREEN}✅ RDP (33890): Açık${NC}"
        else
            echo -e "   ${YELLOW}⚠️  RDP (33890): Kapalı (Windows kurulum gerekli)${NC}"
        fi
    else
        echo -e "${RED}❌ VM DURMUŞ${NC}"
        echo "   Eski PID dosyası mevcut ama process çalışmıyor"
        rm -f "$PID_FILE"
    fi
else
    echo -e "${RED}❌ VM DURMUŞ${NC}"
fi

echo ""
