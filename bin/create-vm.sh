#!/bin/bash
# Windows VM Oluşturma Scripti
# QEMU/KVM ile native Windows VM kurulumu

set -e

# Renkli çıktı
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Konfigürasyon
VM_DIR="$HOME/.local/share/windows-vm"
ISO_DIR="$VM_DIR/iso"
DISK_DIR="$VM_DIR/disk"
CONFIG_DIR="$VM_DIR/config"
VM_NAME="Windows11"
DISK_SIZE="64G"
RAM_SIZE="8G"
CPU_CORES="4"
ISO_FILE=""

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

check_requirements() {
    print_info "Gereksinimler kontrol ediliyor..."
    
    if ! command -v qemu-system-x86_64 &> /dev/null; then
        print_error "QEMU bulunamadı. Lütfen kurun: sudo apt install qemu-kvm"
        exit 1
    fi
    
    if [ ! -c /dev/kvm ]; then
        print_error "/dev/kvm bulunamadı. KVM desteği aktif değil."
        exit 1
    fi
    
    if ! lsmod | grep -q kvm; then
        print_warning "KVM modülü yüklü değil, yükleniyor..."
        sudo modprobe kvm
        sudo modprobe kvm_amd 2>/dev/null || sudo modprobe kvm_intel 2>/dev/null
    fi
    
    print_success "Gereksinimler tamam"
}

find_windows_iso() {
    print_info "Windows ISO dosyası aranıyor..."
    
    # Olası konumlar
    ISO_LOCATIONS=(
        "$ISO_DIR"
        "$HOME/Downloads"
        "$HOME/Desktop"
        "$HOME/iso"
    )
    
    for location in "${ISO_LOCATIONS[@]}"; do
        if [ -d "$location" ]; then
            ISO_FILE=$(find "$location" -maxdepth 1 -type f \( -iname "*.iso" -o -iname "*.ISO" \) | grep -i "windows\|win11\|win10" | head -1)
            if [ -n "$ISO_FILE" ]; then
                print_success "ISO bulundu: $ISO_FILE"
                return 0
            fi
        fi
    done
    
    print_warning "Windows ISO bulunamadı"
    print_info "Lütfen Windows ISO dosyasını şu konuma yerleştirin: $ISO_DIR"
    print_info "Veya ISO yolunu parametre olarak verin: $0 /path/to/windows.iso"
    
    if [ -n "$1" ] && [ -f "$1" ]; then
        ISO_FILE="$1"
        print_success "Parametre ile ISO alındı: $ISO_FILE"
    else
        read -p "ISO dosyasının tam yolunu girin (boş bırakırsanız manuel kurulum yapılacak): " ISO_FILE
        if [ -z "$ISO_FILE" ] || [ ! -f "$ISO_FILE" ]; then
            print_warning "ISO dosyası belirtilmedi. Kurulum sonrası manuel olarak ekleyebilirsiniz."
            ISO_FILE=""
            return 1
        fi
    fi
    
    return 0
}

create_disk() {
    local disk_path="$DISK_DIR/${VM_NAME}.qcow2"
    
    if [ -f "$disk_path" ]; then
        print_warning "Disk dosyası zaten mevcut: $disk_path"
        read -p "Silmek istiyor musunuz? (y/N): " confirm
        if [[ "$confirm" =~ ^[Yy]$ ]]; then
            rm -f "$disk_path"
            print_success "Eski disk silindi"
        else
            print_info "Mevcut disk kullanılacak"
            return 0
        fi
    fi
    
    print_info "Disk oluşturuluyor: $DISK_SIZE ($disk_path)"
    qemu-img create -f qcow2 "$disk_path" "$DISK_SIZE"
    print_success "Disk oluşturuldu"
}

create_vm_config() {
    local config_file="$CONFIG_DIR/vm.conf"
    
    print_info "VM konfigürasyonu oluşturuluyor..."
    
    cat > "$config_file" << EOF
# Windows VM Konfigürasyonu
VM_NAME="$VM_NAME"
DISK_PATH="$DISK_DIR/${VM_NAME}.qcow2"
ISO_PATH="$ISO_FILE"
RAM_SIZE="$RAM_SIZE"
CPU_CORES="$CPU_CORES"
VNC_PORT=5900
RDP_PORT=3389
EOF
    
    print_success "Konfigürasyon kaydedildi: $config_file"
}

generate_start_script() {
    local start_script="$HOME/.local/bin/windows-vm/start-vm.sh"
    
    print_info "VM başlatma scripti oluşturuluyor..."
    
    cat > "$start_script" << 'SCRIPT_EOF'
#!/bin/bash
# Windows VM Başlatma Scripti

VM_DIR="$HOME/.local/share/windows-vm"
CONFIG_FILE="$VM_DIR/config/vm.conf"

if [ ! -f "$CONFIG_FILE" ]; then
    echo "❌ VM konfigürasyonu bulunamadı: $CONFIG_FILE"
    exit 1
fi

source "$CONFIG_FILE"

if [ -z "$DISK_PATH" ] || [ ! -f "$DISK_PATH" ]; then
    echo "❌ Disk dosyası bulunamadı: $DISK_PATH"
    exit 1
fi

echo "🚀 Windows VM başlatılıyor..."
echo "   VM: $VM_NAME"
echo "   RAM: $RAM_SIZE"
echo "   CPU: $CPU_CORES çekirdek"

# QEMU parametreleri
QEMU_ARGS=(
    -name "$VM_NAME,process=$VM_NAME"
    -machine type=q35,accel=kvm
    -cpu host
    -smp "$CPU_CORES",sockets=1,cores=$CPU_CORES,threads=1
    -m "$RAM_SIZE"
    -drive file="$DISK_PATH",format=qcow2,if=virtio,cache=writeback
    -netdev user,id=net0,hostfwd=tcp::3389-:3389,hostfwd=tcp::33890-:3389
    -device virtio-net,netdev=net0
    -usb -device usb-tablet
    -vga qxl
    -display vnc=:0,to=99
    -device virtio-rng
    -rtc base=localtime,clock=host
    -enable-kvm
)

# ISO varsa ekle
if [ -n "$ISO_PATH" ] && [ -f "$ISO_PATH" ]; then
    QEMU_ARGS+=(-cdrom "$ISO_PATH")
    echo "   📀 ISO: $(basename "$ISO_PATH")"
fi

# Spice (opsiyonel, daha iyi performans)
if command -v remote-viewer &> /dev/null; then
    QEMU_ARGS+=(
        -spice port=5901,addr=127.0.0.1,disable-ticketing
        -device virtio-serial-pci
        -chardev spicevmc,id=spicechannel0,name=vdagent
        -device virtserialport,chardev=spicechannel0,name=com.redhat.spice.0
    )
fi

# QEMU'yu başlat
echo ""
echo "📡 VNC: localhost:5900"
echo "📡 SPICE: localhost:5901"
echo ""
echo "Ctrl+C ile durdurabilirsiniz"
echo ""

exec qemu-system-x86_64 "${QEMU_ARGS[@]}"
SCRIPT_EOF
    
    chmod +x "$start_script"
    print_success "Başlatma scripti oluşturuldu: $start_script"
}

main() {
    echo "════════════════════════════════════════"
    echo "  Windows VM Oluşturma Aracı"
    echo "════════════════════════════════════════"
    echo ""
    
    check_requirements
    
    # Dizinleri oluştur
    mkdir -p "$ISO_DIR" "$DISK_DIR" "$CONFIG_DIR"
    
    # ISO kontrolü
    if [ -n "$1" ]; then
        find_windows_iso "$1"
    else
        find_windows_iso
    fi
    
    # Disk oluştur
    create_disk
    
    # Konfigürasyon oluştur
    create_vm_config
    
    # Başlatma scripti oluştur
    generate_start_script
    
    echo ""
    echo "════════════════════════════════════════"
    print_success "VM oluşturma tamamlandı!"
    echo "════════════════════════════════════════"
    echo ""
    echo "📋 Sonraki adımlar:"
    echo ""
    echo "1. Windows ISO dosyasını şuraya koyun:"
    echo "   $ISO_DIR"
    echo ""
    if [ -n "$ISO_FILE" ]; then
        echo "✅ ISO zaten hazır: $ISO_FILE"
        echo ""
        echo "2. VM'yi başlatmak için:"
    else
        echo "2. ISO'yu ekledikten sonra konfigürasyonu güncelleyin:"
        echo "   nano $CONFIG_DIR/vm.conf"
        echo ""
        echo "3. VM'yi başlatmak için:"
    fi
    echo "   ~/.local/bin/windows-vm/start-vm.sh"
    echo ""
    echo "4. VNC ile bağlanmak için:"
    echo "   remmina vnc://localhost:5900"
    echo "   veya"
    echo "   remote-viewer spice://localhost:5901"
    echo ""
}

main "$@"
