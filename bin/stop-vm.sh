#!/bin/bash
# Windows VM Durdurma Scripti

VM_DIR="$HOME/.local/share/windows-vm"
PID_FILE="$VM_DIR/config/vm.pid"

# Renkli çıktı
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

if [ ! -f "$PID_FILE" ]; then
    echo -e "${YELLOW}⚠️  VM çalışmıyor gibi görünüyor${NC}"
    exit 0
fi

PID=$(cat "$PID_FILE")

if ! ps -p "$PID" > /dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  VM zaten durmuş (PID: $PID)${NC}"
    rm -f "$PID_FILE"
    exit 0
fi

echo -e "${YELLOW}🛑 VM durduruluyor (PID: $PID)...${NC}"

# Önce graceful shutdown dene
kill -SIGTERM "$PID"

# 10 saniye bekle
for i in {1..10}; do
    if ! ps -p "$PID" > /dev/null 2>&1; then
        echo -e "${GREEN}✅ VM durduruldu${NC}"
        rm -f "$PID_FILE"
        exit 0
    fi
    sleep 1
    echo -n "."
done

echo ""

# Hala çalışıyorsa force kill
if ps -p "$PID" > /dev/null 2>&1; then
    echo -e "${RED}⚠️  Graceful shutdown başarısız, zorla kapatılıyor...${NC}"
    kill -9 "$PID"
    sleep 1
fi

if ps -p "$PID" > /dev/null 2>&1; then
    echo -e "${RED}❌ VM durdurulamadı${NC}"
    exit 1
else
    echo -e "${GREEN}✅ VM durduruldu${NC}"
    rm -f "$PID_FILE"
    exit 0
fi
