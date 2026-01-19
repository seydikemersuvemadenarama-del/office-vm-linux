# RemoteApp Tam Etkinleştirme Script
# PowerShell'i Yönetici olarak çalıştırın!

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RemoteApp Etkinleştirme" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Yönetici kontrolü
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "❌ HATA: Bu script Yönetici yetkisi gerektirir!" -ForegroundColor Red
    Write-Host "PowerShell'i 'Yönetici olarak çalıştır' seçeneğiyle açın" -ForegroundColor Yellow
    pause
    exit 1
}

Write-Host "✅ Yönetici yetkisi doğrulandı" -ForegroundColor Green
Write-Host ""

# 1. RemoteApp özelliğini etkinleştir
Write-Host "[1/4] RemoteApp özelliği etkinleştiriliyor..." -ForegroundColor Yellow
try {
    Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Terminal Server' -Name 'RemoteDesktopProtocolSupport' -Value 1 -ErrorAction Stop
    Write-Host "✅ RemoteApp etkinleştirildi" -ForegroundColor Green
} catch {
    Write-Host "❌ Hata: $_" -ForegroundColor Red
    pause
    exit 1
}

# 2. Tek oturum kısıtlamasını kaldır
Write-Host "[2/4] Oturum kısıtlaması kaldırılıyor..." -ForegroundColor Yellow
try {
    Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server' -Name 'fSingleSessionPerUser' -Value 0 -ErrorAction Stop
    Write-Host "✅ Oturum kısıtlaması kaldırıldı" -ForegroundColor Green
} catch {
    Write-Host "⚠️  Uyarı: $_" -ForegroundColor Yellow
}

# 3. RDP servisini yeniden başlat
Write-Host "[3/4] RDP servisi yeniden başlatılıyor..." -ForegroundColor Yellow
try {
    Restart-Service TermService -Force -ErrorAction Stop
    Write-Host "✅ RDP servisi yeniden başlatıldı" -ForegroundColor Green
} catch {
    Write-Host "⚠️  Uyarı: $_" -ForegroundColor Yellow
}

# 4. Durum kontrolü
Write-Host "[4/4] Durum kontrol ediliyor..." -ForegroundColor Yellow
$rdpSupport = Get-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Terminal Server' -Name 'RemoteDesktopProtocolSupport' -ErrorAction SilentlyContinue

if ($rdpSupport.RemoteDesktopProtocolSupport -eq 1) {
    Write-Host "✅ RemoteApp ETKIN!" -ForegroundColor Green
} else {
    Write-Host "⚠️  RemoteApp durumu belirsiz" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ✅ TAMAMLANDI!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📋 Sonraki adımlar:" -ForegroundColor Yellow
Write-Host "   1. Windows'u yeniden başlatın (önerilen)" -ForegroundColor White
Write-Host "   2. Linux'tan Word'ü açmayı deneyin:" -ForegroundColor White
Write-Host "      ~/.local/bin/windows-vm/office-word.sh" -ForegroundColor Cyan
Write-Host ""
Write-Host "🎉 Artık direkt Word penceresi açılacak!" -ForegroundColor Green
Write-Host ""
pause
