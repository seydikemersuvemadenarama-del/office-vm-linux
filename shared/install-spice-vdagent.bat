@echo off
REM Spice VDAgent Kurulumu - Clipboard Paylaşımı İçin
REM Bu script Windows VM içinde çalıştırılacak

echo ========================================
echo   Spice VDAgent Kurulumu
echo ========================================
echo.

REM spice-vdagent'i kontrol et ve kur
where spice-vdagent >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] spice-vdagent zaten kurulu
    spice-vdagent -d
) else (
    echo [INFO] spice-vdagent bulunamadı
    echo [INFO] Kurulum için: https://www.spice-space.org/download/windows/spice-guest-tools/spice-guest-tools-latest.exe
    echo.
    echo Geçici çözüm: RDP clipboard kullanın
)

echo.
echo ========================================
echo   Clipboard Paylaşımı İçin
echo ========================================
echo.
echo 1. SPICE clipboard için spice-vdagent gerekli
echo 2. Geçici çözüm: RDP ile bağlanın (clipboard otomatik)
echo 3. RDP: ~/.local/bin/windows-vm/rdp-connect.sh
echo.
pause
