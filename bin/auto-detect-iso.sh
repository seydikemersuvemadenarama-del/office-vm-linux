#!/bin/bash
# ISO dosyası otomatik algılama ve VM oluşturma

ISO_DIR="$HOME/.local/share/windows-vm/iso"
CONFIG_DIR="$HOME/.local/share/windows-vm/config"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}═══════════════════════════════════════${NC}"
echo -e "${CYAN}  ISO Otomatik Algılama${NC}"
echo -e "${CYAN}═══════════════════════════════════════${NC}"
echo ""

# ISO dosyalarını ara
ISO_FILES=$(find "$ISO_DIR" -maxdepth 1 -type f -iname "*.iso" 2>/dev/null)

if [ -z "$ISO_FILES" ]; then
    echo -e "${YELLOW}⚠️  ISO dosyası bulunamadı${NC}"
    echo ""
    echo "ISO dosyasını şuraya kopyalayın:"
    echo "   $ISO_DIR/"
    echo ""
    echo "Sonra tekrar çalıştırın:"
    echo "   ~/.local/bin/windows-vm/auto-detect-iso.sh"
    exit 1
fi

echo -e "${GREEN}✅ ISO dosyaları bulundu:${NC}"
echo ""

count=0
declare -a iso_array

while IFS= read -r iso; do
    count=$((count + 1))
    size=$(du -h "$iso" | cut -f1)
    bytes=$(stat -c%s "$iso" 2>/dev/null || stat -f%z "$iso" 2>/dev/null)
    gb=$((bytes / 1024 / 1024 / 1024))
    
    echo "$count) $(basename "$iso")"
    echo "   Boyut: $size (${gb} GB)"
    echo "   Konum: $iso"
    echo ""
    
    iso_array+=("$iso")
done <<< "$ISO_FILES"

# Eğer tek ISO varsa otomatik seç
if [ $count -eq 1 ]; then
    SELECTED_ISO="${iso_array[0]}"
    echo -e "${GREEN}✅ Tek ISO bulundu, otomatik seçildi${NC}"
else
    # Kullanıcıdan seçim al
    read -p "Hangi ISO'yu kullanmak istersiniz? (1-$count): " choice
    
    if [ "$choice" -ge 1 ] && [ "$choice" -le $count ]; then
        SELECTED_ISO="${iso_array[$((choice - 1))]}"
    else
        echo -e "${YELLOW}⚠️  Geçersiz seçim${NC}"
        exit 1
    fi
fi

echo ""
echo -e "${CYAN}📋 Seçilen ISO: $(basename "$SELECTED_ISO")${NC}"
echo ""

# VM konfigürasyonunu güncelle
if [ -f "$CONFIG_DIR/vm.conf" ]; then
    # ISO yolunu güncelle
    sed -i "s|^ISO_PATH=.*|ISO_PATH=\"$SELECTED_ISO\"|" "$CONFIG_DIR/vm.conf"
    echo -e "${GREEN}✅ VM konfigürasyonu güncellendi${NC}"
else
    echo -e "${YELLOW}⚠️  VM konfigürasyonu bulunamadı${NC}"
    echo "VM oluşturulmalı: ~/.local/bin/windows-vm/create-vm.sh"
    exit 1
fi

echo ""
echo -e "${CYAN}🚀 Sonraki adımlar:${NC}"
echo ""
echo "1. VM'yi başlatın:"
echo "   ~/.local/bin/windows-vm/start-vm.sh"
echo ""
echo "2. VM'ye bağlanın:"
echo "   ~/.local/bin/windows-vm/connect-vm.sh"
echo ""
