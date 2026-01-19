# RDP Tam Düzeltme Script'i
# PowerShell'i Yönetici olarak çalıştırın

Write-Host "RDP ayarları düzeltiliyor..." -ForegroundColor Yellow

# RDP'yi etkinleştir
Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server' -Name "fDenyTSConnections" -Value 0
Write-Host "✓ RDP etkinleştirildi" -ForegroundColor Green

# NLA gerekliliğini kaldır (bağlantı sorunu için)
Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name "UserAuthentication" -Value 0
Write-Host "✓ NLA gerekliliği kaldırıldı" -ForegroundColor Green

# Güvenlik Katmanını RDP olarak ayarla (TLS yerine)
Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name "SecurityLayer" -Value 0
Write-Host "✓ Güvenlik katmanı RDP olarak ayarlandı" -ForegroundColor Green

# Güvenlik duvarı kuralı
Enable-NetFirewallRule -DisplayGroup "Remote Desktop"
Write-Host "✓ Güvenlik duvarı kuralları etkinleştirildi" -ForegroundColor Green

# RDP servisini yeniden başlat
Restart-Service TermService -Force
Write-Host "✓ RDP servisi yeniden başlatıldı" -ForegroundColor Green

Write-Host ""
Write-Host "════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  ✅ RDP AYARLARI DÜZELTİLDİ!" -ForegroundColor Green
Write-Host "════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "Şimdi bilgisayarı yeniden başlatın:" -ForegroundColor Yellow
Write-Host "  shutdown /r /t 0" -ForegroundColor White
Write-Host ""
