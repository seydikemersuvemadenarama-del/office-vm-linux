#!/bin/bash
# Microsoft PowerPoint - RemoteApp
# Dosya açma: Eğer dosya parametresi verilirse, PowerPoint açılır ve kullanıcı dosyayı manuel açabilir

VM_DIR="$HOME/.local/share/windows-vm"
source "$VM_DIR/config/rdp.conf" 2>/dev/null

# Zaten çalışıyorsa yeni pencere açma
if pgrep -f "xfreerdp.*POWERPNT" > /dev/null 2>&1; then
    exit 0
fi

# VM çalışıyor mu?
if ! pgrep -f "qemu-system.*WindowsServer" > /dev/null 2>&1; then
    notify-send "Microsoft PowerPoint" "VM başlatılıyor..." -t 3000 2>/dev/null || true
    ~/.local/bin/windows-vm/start-vm.sh &
    sleep 20
fi

# Dosya parametresi varsa bilgi ver ama normal şekilde aç
if [ -n "$1" ] && [ -f "$1" ]; then
    FILE_PATH=$(realpath "$1")
    FILE_NAME=$(basename "$FILE_PATH")
    # Bildirimi göster
    export DISPLAY=${DISPLAY:-:0}
    notify-send "Microsoft PowerPoint" "PowerPoint açılıyor\nDosya: $FILE_NAME\n\nDosyayı PowerPoint'ten açabilirsiniz:\nFile > Open > Z: sürücüsü" -t 5000 -i libreoffice-impress 2>/dev/null || \
    zenity --info --text="PowerPoint açılıyor\nDosya: $FILE_NAME\n\nDosyayı PowerPoint'ten açabilirsiniz:\nFile > Open > Z: sürücüsü" --title="Microsoft PowerPoint" 2>/dev/null || \
    echo "PowerPoint açılıyor. Dosya: $FILE_NAME"
    sleep 2
fi

# Normal RemoteApp - dosya açma desteklenmiyor (Z: sürücüsü sorunlu)
exec xfreerdp /v:127.0.0.1:33890 /u:"$RDP_USER" /p:"$RDP_PASS" \
    /app:program:"C:\\Program Files\\Microsoft Office\\root\\Office16\\POWERPNT.EXE" \
    /cert:ignore /clipboard /bpp:32 /gfx /rfx /network:lan +fonts +home-drive
