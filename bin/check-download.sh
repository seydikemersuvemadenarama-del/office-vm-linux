#!/bin/bash
# İndirme durumu kontrolü

ISO_DIR="$HOME/.local/share/windows-vm/iso"
TEMP_DIR="/tmp/windows-vm-download"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}📊 İndirme Durumu${NC}"
echo ""

# İndirme sürecini kontrol et
if pgrep -f "wget.*Tiny11\|curl.*Tiny11" > /dev/null; then
    echo -e "${YELLOW}⏳ İndirme devam ediyor...${NC}"
    echo ""
    ps aux | grep -E "wget|curl" | grep -i tiny | grep -v grep | head -2
    echo ""
    
    # Geçici dosya boyutunu kontrol et
    if [ -f "$TEMP_DIR/Tiny11_x64.iso" ]; then
        size=$(du -h "$TEMP_DIR/Tiny11_x64.iso" | cut -f1)
        echo "Geçici dosya: $TEMP_DIR/Tiny11_x64.iso ($size)"
    fi
else
    echo -e "${GREEN}✅ İndirme tamamlandı veya başlamadı${NC}"
fi

echo ""
echo "Mevcut ISO dosyaları:"
if ls "$ISO_DIR"/*.iso 2>/dev/null | head -1 | read -r iso; then
    ls -lh "$ISO_DIR"/*.iso 2>/dev/null | awk '{printf "  %s (%s)\n", $9, $5}'
else
    echo "  Henüz ISO dosyası yok"
fi
