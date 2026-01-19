@echo off
REM Windows RDP Otomatik Etkinleştirme - Çift Tıkla!
REM Bu dosyayı Yönetici olarak çalıştırın (sağ tık -> Yönetici olarak çalıştır)

echo ========================================
echo   RDP Otomatik Etkinleştirme
echo ========================================
echo.

REM Yönetici kontrolü
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo HATA: Bu script Yonetici yetkisi gerektirir!
    echo Sag tik -^> "Yonetici olarak calistir" secenegini kullanin.
    pause
    exit /b 1
)

echo [1/4] RDP registry ayari yapiliyor...
reg add "HKLM\System\CurrentControlSet\Control\Terminal Server" /v fDenyTSConnections /t REG_DWORD /d 0 /f >nul
if %errorLevel% equ 0 (
    echo [OK] RDP etkinlestirildi
) else (
    echo [HATA] Registry ayari basarisiz!
    pause
    exit /b 1
)

echo [2/4] Firewall kurallari etkinlestiriliyor...
netsh advfirewall firewall set rule group="remote desktop" new enable=Yes >nul
echo [OK] Firewall kurallari etkinlestirildi

echo [3/4] RDP servisi baslatiliyor...
sc config TermService start= auto >nul
net start TermService >nul
if %errorLevel% equ 0 (
    echo [OK] RDP servisi baslatildi
) else (
    echo [UYARI] RDP servisi zaten calisiyor olabilir
)

echo [4/4] Tamamlandi!
echo.
echo ========================================
echo   RDP ETKINLESTIRILDI!
echo ========================================
echo.
echo Artik Linux'tan RDP ile baglanabilirsiniz:
echo   ~/.local/bin/windows-vm/rdp-connect.sh
echo.
pause
