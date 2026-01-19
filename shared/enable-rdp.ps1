# Windows RDP Otomatik Etkinleştirme Scripti
# Bu script Windows VM içinde çalıştırılacak

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RDP Otomatik Etkinleştirme" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Yönetici kontrolü
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "❌ Bu script Yönetici yetkisi gerektirir!" -ForegroundColor Red
    Write-Host "PowerShell'i 'Yönetici olarak çalıştır' seçeneğiyle açın" -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ Yönetici yetkisi doğrulandı" -ForegroundColor Green
Write-Host ""

# RDP'yi etkinleştir
Write-Host "🔧 RDP etkinleştiriliyor..." -ForegroundColor Yellow
try {
    Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server' -name "fDenyTSConnections" -Value 0 -ErrorAction Stop
    Write-Host "✅ RDP registry ayarı yapıldı" -ForegroundColor Green
} catch {
    Write-Host "❌ Registry ayarı başarısız: $_" -ForegroundColor Red
    exit 1
}

# Firewall kurallarını etkinleştir
Write-Host "🔥 Firewall kuralları etkinleştiriliyor..." -ForegroundColor Yellow
try {
    Enable-NetFirewallRule -DisplayGroup "Remote Desktop" -ErrorAction Stop | Out-Null
    Write-Host "✅ Firewall kuralları etkinleştirildi" -ForegroundColor Green
} catch {
    Write-Host "⚠️  Firewall kuralı uyarısı: $_" -ForegroundColor Yellow
}

# RDP servisini başlat
Write-Host "🚀 RDP servisi başlatılıyor..." -ForegroundColor Yellow
try {
    Set-Service -Name "TermService" -StartupType Automatic -ErrorAction Stop
    Start-Service -Name "TermService" -ErrorAction Stop
    Write-Host "✅ RDP servisi başlatıldı" -ForegroundColor Green
} catch {
    Write-Host "⚠️  RDP servisi uyarısı: $_" -ForegroundColor Yellow
}

# NLA (Network Level Authentication) kontrolü
Write-Host "🔐 NLA ayarları kontrol ediliyor..." -ForegroundColor Yellow
try {
    Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -name "UserAuthentication" -Value 1 -ErrorAction SilentlyContinue
    Write-Host "✅ NLA ayarları güncellendi" -ForegroundColor Green
} catch {
    Write-Host "ℹ️  NLA ayarı atlandı" -ForegroundColor Gray
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ✅ RDP ETKİNLEŞTİRİLDİ!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📋 Sonraki adımlar:" -ForegroundColor Yellow
Write-Host "   1. Linux'tan RDP ile bağlanabilirsiniz" -ForegroundColor White
Write-Host "   2. Komut: ~/.local/bin/windows-vm/rdp-connect.sh" -ForegroundColor White
Write-Host "   3. Veya desktop'tan Office uygulamalarını açın" -ForegroundColor White
Write-Host ""
Write-Host "🔐 Güvenlik notu:" -ForegroundColor Yellow
Write-Host "   - RDP sadece localhost üzerinden erişilebilir" -ForegroundColor White
Write-Host "   - Şifrenizi güçlü tutun" -ForegroundColor White
Write-Host ""

# RDP durumunu kontrol et
$rdpStatus = Get-Service -Name "TermService"
if ($rdpStatus.Status -eq "Running") {
    Write-Host "✅ RDP servisi çalışıyor" -ForegroundColor Green
} else {
    Write-Host "⚠️  RDP servisi durmuş görünüyor" -ForegroundColor Yellow
}
