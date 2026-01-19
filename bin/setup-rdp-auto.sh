#!/bin/bash
# RDP Otomatik Kurulum - Windows VM'de otomatik çalıştırma

VM_DIR="$HOME/.local/share/windows-vm"
SHARED_FOLDER="$VM_DIR/shared"
RDP_SCRIPT="$VM_DIR/scripts/enable-rdp.ps1"

echo "🔧 RDP otomatik kurulumu hazırlanıyor..."

# Shared folder oluştur
mkdir -p "$SHARED_FOLDER"

# RDP script'ini shared folder'a kopyala
if [ -f "$RDP_SCRIPT" ]; then
    cp -f "$RDP_SCRIPT" "$SHARED_FOLDER/"
    echo "✅ RDP script shared folder'a kopyalandı"
fi

# Windows başlangıç script'i oluştur (autostart için)
cat > "$SHARED_FOLDER/startup.bat" << 'BATEOF'
@echo off
REM Windows VM otomatik başlangıç scripti
REM Bu script Windows açılışında çalışacak

REM RDP'yi etkinleştir (sadece ilk kez)
powershell -ExecutionPolicy Bypass -File "\\VBOXSRV\shared\enable-rdp.ps1"

REM Veya manuel çalıştırmak için:
REM powershell -ExecutionPolicy Bypass -File "C:\shared\enable-rdp.ps1"
BATEOF

echo ""
echo "✅ Otomatik kurulum hazır!"
echo ""
echo "📋 Windows'ta yapılacaklar:"
echo "   1. SPICE viewer'da masaüstüne gidin"
echo "   2. PowerShell'i Yönetici olarak çalıştırın"
echo "   3. Şu komutu çalıştırın:"
echo ""
echo "      cd \\VBOXSRV\shared"
echo "      powershell -ExecutionPolicy Bypass -File enable-rdp.ps1"
echo ""
echo "📝 Not: SPICE shared folder Windows'ta \\VBOXSRV\shared olarak görünecek"
echo ""
