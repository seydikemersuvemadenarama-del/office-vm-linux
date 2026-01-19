#!/bin/bash
# Windows Server 2016 VM Başlatma

VM_DIR="$HOME/.local/share/windows-vm"
CONFIG_FILE="$VM_DIR/config/vm.conf"

# Config dosyasını yükle
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
fi

# Varsayılan değerler
VM_NAME="${VM_NAME:-WindowsServer}"
RAM_SIZE="${RAM_SIZE:-6G}"
CPU_CORES="${CPU_CORES:-4}"
DISK_PATH="${DISK_PATH:-$VM_DIR/disk/WindowsServer.qcow2}"
ISO_PATH="$VM_DIR/iso/WindowsServer2016.iso"

# PID dosyası
PID_FILE="$VM_DIR/config/vm.pid"

# Zaten çalışıyor mu kontrol et
if [ -f "$PID_FILE" ]; then
    OLD_PID=$(cat "$PID_FILE")
    if ps -p "$OLD_PID" > /dev/null 2>&1; then
        echo "VM zaten çalışıyor (PID: $OLD_PID)"
        exit 0
    fi
fi

# QEMU parametreleri
QEMU_ARGS=(
    -name "$VM_NAME,process=$VM_NAME"
    -machine type=q35,accel=kvm
    -cpu host
    -smp "$CPU_CORES",sockets=1,cores=$CPU_CORES,threads=1
    -m "$RAM_SIZE"
    -drive file="$DISK_PATH",format=qcow2,if=ide,cache=writeback
    -netdev user,id=net0,hostfwd=tcp::3389-:3389,hostfwd=tcp::33890-:3389
    -device e1000,netdev=net0
    -usb -device usb-tablet
    -vga qxl
    -spice port=5900,addr=127.0.0.1,disable-ticketing=on
    -device virtio-serial-pci
    -chardev spicevmc,id=spicechannel0,name=vdagent
    -device virtserialport,chardev=spicechannel0,name=com.redhat.spice.0
    -device virtio-rng
    -rtc base=localtime,clock=host
    -enable-kvm
    -fsdev local,id=homefs,path="$HOME",security_model=none
    -device virtio-9p-pci,fsdev=homefs,mount_tag=home
)

# ISO varsa ekle (kurulum için)
if [ -f "$ISO_PATH" ]; then
    QEMU_ARGS+=(-cdrom "$ISO_PATH")
    QEMU_ARGS+=(-boot d)
fi

# VM'i başlat
qemu-system-x86_64 "${QEMU_ARGS[@]}" &

VM_PID=$!
echo $VM_PID > "$PID_FILE"

echo "Windows Server VM başlatıldı (PID: $VM_PID)"
echo "SPICE bağlantısı: spice://localhost:5900"
