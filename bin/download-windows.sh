#!/bin/bash
# Windows ISO İndirme Aracı
# Tiny11 veya resmi Windows ISO indirme

set -e

# Renkli çıktı
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Konfigürasyon
ISO_DIR="$HOME/.local/share/windows-vm/iso"
TEMP_DIR="/tmp/windows-vm-download"

# Gerekli araçlar
REQUIRED_TOOLS=("wget" "curl")

# Fonksiyonlar
print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_header() {
    echo -e "${CYAN}$1${NC}"
}

check_tools() {
    print_info "Gerekli araçlar kontrol ediliyor..."
    for tool in "${REQUIRED_TOOLS[@]}"; do
        if ! command -v "$tool" &> /dev/null; then
            print_error "$tool bulunamadı. Kurulum: sudo apt install $tool"
            exit 1
        fi
    done
    print_success "Gerekli araçlar mevcut"
}

create_dirs() {
    mkdir -p "$ISO_DIR"
    mkdir -p "$TEMP_DIR"
}

# Tiny11 İndirme Fonksiyonu
download_tiny11() {
    print_header "════════════════════════════════════════"
    print_header "  Tiny11 İndirme"
    print_header "════════════════════════════════════════"
    echo ""
    
    print_info "Tiny11, Windows 11'in optimize edilmiş minimal versiyonudur."
    print_info "Boyut: ~3-4 GB (normal Windows 11: ~5-6 GB)"
    print_warning "Bu üçüncü taraf bir projedir. GitHub'dan indirilecek."
    echo ""
    
    # Tiny11 GitHub/Main link (güncel repo linkini kullanacağız)
    # Tiny11 genellikle Archive.org veya GitHub releases'da bulunur
    TINY11_URLS=(
        "https://archive.org/download/tiny11-23h2/Tiny11_23H2_x64.iso"
        "https://archive.org/download/tiny-11_202301/Tiny11%20x64.iso"
    )
    
    # Direct download link'leri (mirror sites)
    print_info "Tiny11 download linkleri kontrol ediliyor..."
    
    # Archive.org'dan indirmeyi dene
    TINY11_ISO="Tiny11_x64.iso"
    TINY11_URL="https://archive.org/download/tiny-11_202301/Tiny11%20x64.iso"
    
    print_info "İndirme başlatılıyor: $TINY11_URL"
    print_warning "Bu işlem 3-5 GB indirme yapacak ve birkaç dakika sürebilir..."
    echo ""
    
    # wget ile indir (devam edilebilir)
    cd "$TEMP_DIR"
    
    if wget --continue --progress=bar:force:noscroll \
        --referer="https://archive.org/" \
        --user-agent="Mozilla/5.0" \
        -O "$TINY11_ISO" \
        "$TINY11_URL" 2>&1 | grep -E "([0-9]+%)|saved|already"; then
        
        if [ -f "$TINY11_ISO" ] && [ -s "$TINY11_ISO" ]; then
            # ISO'yu hedef dizine taşı
            mv "$TINY11_ISO" "$ISO_DIR/"
            print_success "Tiny11 ISO indirildi: $ISO_DIR/$TINY11_ISO"
            echo "$ISO_DIR/$TINY11_ISO"
            return 0
        fi
    fi
    
    print_error "Archive.org'dan indirme başarısız oldu"
    print_info "Alternatif yöntemler deneniyor..."
    
    # Alternatif: curl ile dene
    cd "$TEMP_DIR"
    if curl -L -C - --progress-bar \
        -H "Referer: https://archive.org/" \
        -H "User-Agent: Mozilla/5.0" \
        -o "$TINY11_ISO" \
        "$TINY11_URL"; then
        
        if [ -f "$TINY11_ISO" ] && [ -s "$TINY11_ISO" ]; then
            mv "$TINY11_ISO" "$ISO_DIR/"
            print_success "Tiny11 ISO indirildi: $ISO_DIR/$TINY11_ISO"
            echo "$ISO_DIR/$TINY11_ISO"
            return 0
        fi
    fi
    
    print_error "Otomatik indirme başarısız oldu"
    print_info "Manuel indirme gerekli"
    print_info ""
    print_info "Tiny11'i manuel olarak indirmek için:"
    print_info "1. https://archive.org/download/tiny-11_202301/"
    print_info "2. 'Tiny11 x64.iso' dosyasını indirin"
    print_info "3. Şuraya kopyalayın: $ISO_DIR/"
    print_info ""
    
    return 1
}

# Resmi Windows İndirme Fonksiyonu
download_official_windows() {
    local version=$1  # "11" veya "10"
    
    print_header "════════════════════════════════════════"
    print_header "  Windows $version Resmi ISO İndirme"
    print_header "════════════════════════════════════════"
    echo ""
    
    print_info "Microsoft'un resmi Windows ISO indirme sayfası açılacak"
    print_warning "Microsoft web sitesinden manuel olarak ISO indirmeniz gerekecek"
    echo ""
    
    if command -v xdg-open &> /dev/null; then
        if [ "$version" == "11" ]; then
            print_info "Windows 11 indirme sayfası açılıyor..."
            xdg-open "https://www.microsoft.com/software-download/windows11" 2>/dev/null || \
            xdg-open "https://www.microsoft.com/en-us/software-download/windows11" 2>/dev/null
        else
            print_info "Windows 10 indirme sayfası açılıyor..."
            xdg-open "https://www.microsoft.com/software-download/windows10" 2>/dev/null || \
            xdg-open "https://www.microsoft.com/en-us/software-download/windows10" 2>/dev/null
        fi
    else
        print_info "Tarayıcı açılamadı. Lütfen şu adrese gidin:"
        if [ "$version" == "11" ]; then
            echo "   https://www.microsoft.com/software-download/windows11"
        else
            echo "   https://www.microsoft.com/software-download/windows10"
        fi
    fi
    
    echo ""
    print_info "İndirme talimatları:"
    echo "1. Sayfada 'Download Now' veya 'Download Windows 11/10 Installation Media' butonuna tıklayın"
    echo "2. 'MediaCreationTool.exe' dosyasını indirin (Windows gerekli)"
    echo "   VEYA"
    echo "3. 'Download Windows 11/10 Disk Image (ISO)' seçeneğini seçin"
    echo "4. İndirilen ISO dosyasını şuraya kopyalayın:"
    echo "   $ISO_DIR/"
    echo ""
    
    read -p "ISO'yu indirdikten sonra ENTER'a basın... " dummy
    
    # ISO kontrolü
    local iso_files=$(find "$ISO_DIR" -maxdepth 1 -type f -iname "*.iso" 2>/dev/null)
    if [ -n "$iso_files" ]; then
        print_success "ISO dosyası bulundu:"
        echo "$iso_files" | while read -r iso; do
            local size=$(du -h "$iso" | cut -f1)
            echo "   - $(basename "$iso") ($size)"
        done
    else
        print_warning "ISO dosyası henüz bulunamadı"
    fi
}

# ISO doğrulama
verify_iso() {
    local iso_file=$1
    
    if [ ! -f "$iso_file" ]; then
        return 1
    fi
    
    local size=$(stat -f%z "$iso_file" 2>/dev/null || stat -c%s "$iso_file" 2>/dev/null)
    local size_gb=$((size / 1024 / 1024 / 1024))
    
    print_info "ISO doğrulama:"
    echo "   Dosya: $(basename "$iso_file")"
    echo "   Boyut: ${size_gb} GB"
    
    # Minimum boyut kontrolü (1 GB)
    if [ "$size_gb" -lt 1 ]; then
        print_error "ISO dosyası çok küçük, muhtemelen bozuk"
        return 1
    fi
    
    # ISO format kontrolü (file komutu ile)
    if command -v file &> /dev/null; then
        if file "$iso_file" | grep -qi "iso\|bootable\|dos/mbr"; then
            print_success "ISO formatı doğrulandı"
            return 0
        else
            print_warning "ISO formatı belirlenemedi ama devam ediliyor"
            return 0
        fi
    fi
    
    return 0
}

# Ana menü
show_menu() {
    print_header "════════════════════════════════════════"
    print_header "  Windows ISO İndirme Aracı"
    print_header "════════════════════════════════════════"
    echo ""
    echo "1) Tiny11 İndir (Windows 11 Minimal - Önerilen)"
    echo "   - Boyut: ~3-4 GB"
    echo "   - Hızlı kurulum"
    echo "   - Minimal gereksinimler"
    echo ""
    echo "2) Windows 11 Resmi ISO (Microsoft)"
    echo "   - Tam Windows 11"
    echo "   - Boyut: ~5-6 GB"
    echo "   - Manuel indirme gerekli"
    echo ""
    echo "3) Windows 10 Resmi ISO (Microsoft)"
    echo "   - Tam Windows 10"
    echo "   - Boyut: ~4-5 GB"
    echo "   - Manuel indirme gerekli"
    echo ""
    echo "4) Mevcut ISO'ları Listele"
    echo ""
    echo "0) Çıkış"
    echo ""
}

# Ana fonksiyon
main() {
    check_tools
    create_dirs
    
    if [ -n "$1" ]; then
        # Komut satırı argümanı varsa direkt indir
        case "$1" in
            tiny11|tiny|1)
                download_tiny11
                ;;
            win11|11|2)
                download_official_windows "11"
                ;;
            win10|10|3)
                download_official_windows "10"
                ;;
            list|4)
                echo "Mevcut ISO dosyaları:"
                find "$ISO_DIR" -maxdepth 1 -type f -iname "*.iso" -exec ls -lh {} \;
                ;;
            *)
                echo "Kullanım: $0 [tiny11|win11|win10|list]"
                exit 1
                ;;
        esac
        exit 0
    fi
    
    # İnteraktif menü
    while true; do
        show_menu
        read -p "Seçiminiz (0-4): " choice
        
        case "$choice" in
            1)
                iso_file=$(download_tiny11)
                if [ -n "$iso_file" ] && verify_iso "$iso_file"; then
                    echo ""
                    print_success "Tiny11 hazır! VM oluşturabilirsiniz:"
                    echo "   ~/.local/bin/windows-vm/create-vm.sh"
                fi
                echo ""
                read -p "Devam etmek için ENTER'a basın... " dummy
                ;;
            2)
                download_official_windows "11"
                ;;
            3)
                download_official_windows "10"
                ;;
            4)
                echo ""
                echo "Mevcut ISO dosyaları:"
                echo ""
                if find "$ISO_DIR" -maxdepth 1 -type f -iname "*.iso" | head -1 | read -r iso; then
                    find "$ISO_DIR" -maxdepth 1 -type f -iname "*.iso" -exec ls -lh {} \; | \
                        awk '{print "   " $9 " (" $5 ")"}'
                else
                    print_warning "ISO dosyası bulunamadı"
                fi
                echo ""
                read -p "Devam etmek için ENTER'a basın... " dummy
                ;;
            0)
                print_info "Çıkılıyor..."
                exit 0
                ;;
            *)
                print_error "Geçersiz seçim"
                sleep 1
                ;;
        esac
    done
}

main "$@"
