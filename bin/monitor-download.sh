#!/bin/bash
# İndirme izleme scripti

LOG_FILE="/tmp/tiny11_download.log"
ISO_FILE="/tmp/windows-vm-download/Tiny11_x64.iso"
TARGET_DIR="$HOME/.local/share/windows-vm/iso"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}═══════════════════════════════════════${NC}"
echo -e "${CYAN}  Tiny11 İndirme İzleyici${NC}"
echo -e "${CYAN}═══════════════════════════════════════${NC}"
echo ""

# Process kontrolü
if pgrep -f "wget.*Tiny11" > /dev/null; then
    PID=$(pgrep -f "wget.*Tiny11" | head -1)
    echo -e "${GREEN}✅ İndirme devam ediyor (PID: $PID)${NC}"
    echo ""
    
    # Dosya boyutu
    if [ -f "$ISO_FILE" ]; then
        size=$(du -h "$ISO_FILE" | cut -f1)
        bytes=$(stat -c%s "$ISO_FILE" 2>/dev/null || stat -f%z "$ISO_FILE" 2>/dev/null)
        gb=$((bytes / 1024 / 1024 / 1024))
        mb=$(((bytes % (1024 * 1024 * 1024)) / 1024 / 1024))
        
        echo -e "${BLUE}📦 Dosya bilgileri:${NC}"
        echo "   Konum: $ISO_FILE"
        echo "   Boyut: $size (${gb} GB ${mb} MB)"
        echo ""
        
        # Tahmini ilerleme (3.5 GB hedef)
        if [ "$gb" -gt 0 ]; then
            percent=$((gb * 100 / 4))
            if [ "$percent" -gt 100 ]; then percent=100; fi
            echo -e "${YELLOW}📊 Tahmini ilerleme: ~${percent}%${NC}"
        fi
    fi
    
    # Log son satırları
    if [ -f "$LOG_FILE" ]; then
        echo ""
        echo -e "${BLUE}📋 Son durum:${NC}"
        tail -3 "$LOG_FILE" | sed 's/^/   /'
    fi
    
    echo ""
    echo "İndirme tamamlanana kadar bekleyin..."
    echo "Kontrol için: ~/.local/bin/windows-vm/monitor-download.sh"
    
elif [ -f "$ISO_FILE" ]; then
    # İndirme tamamlanmış olabilir
    size=$(du -h "$ISO_FILE" | cut -f1)
    bytes=$(stat -c%s "$ISO_FILE" 2>/dev/null || stat -f%z "$ISO_FILE" 2>/dev/null)
    gb=$((bytes / 1024 / 1024 / 1024))
    
    if [ "$gb" -ge 3 ]; then
        echo -e "${GREEN}✅ İndirme tamamlanmış görünüyor!${NC}"
        echo "   Dosya: $ISO_FILE"
        echo "   Boyut: $size"
        echo ""
        
        # Hedef dizine taşı
        if [ ! -f "$TARGET_DIR/Tiny11_x64.iso" ]; then
            echo -e "${YELLOW}📦 Dosya hedef dizine taşınıyor...${NC}"
            mv "$ISO_FILE" "$TARGET_DIR/" && \
            echo -e "${GREEN}✅ Dosya taşındı: $TARGET_DIR/Tiny11_x64.iso${NC}"
        else
            echo -e "${GREEN}✅ Dosya zaten hedef dizinde${NC}"
        fi
        
        echo ""
        echo "🚀 Artık VM oluşturabilirsiniz:"
        echo "   ~/.local/bin/windows-vm/create-vm.sh"
    else
        echo -e "${YELLOW}⚠️  İndirme tamamlanmamış veya hata var${NC}"
        echo "   Mevcut boyut: $size (beklenen: ~3-4 GB)"
    fi
else
    echo -e "${YELLOW}⚠️  İndirme bulunamadı${NC}"
    echo ""
    echo "İndirmeyi başlatmak için:"
    echo "   ~/.local/bin/windows-vm/download-windows.sh tiny11"
fi

echo ""
