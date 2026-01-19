# Paylaşılan Klasör Ayarları
# Windows'ta Home klasörünü Z: sürücüsü olarak bağla

# 9P dosya sistemi için VirtIO driver'ı kontrol et
$virtioInstalled = Test-Path "C:\Program Files\VirtIO"

if (-not $virtioInstalled) {
    Write-Host "⚠️  VirtIO driver'ı bulunamadı. Paylaşılan klasör için gerekli." -ForegroundColor Yellow
    Write-Host "Şu an Windows'ta RDP ile Home klasörüne erişebilirsiniz." -ForegroundColor Yellow
} else {
    Write-Host "✅ VirtIO driver bulundu" -ForegroundColor Green
}

# Alternatif: RDP üzerinden erişim için net use komutu
# (xfreerdp zaten +home-drive ile home klasörünü paylaşıyor)

Write-Host ""
Write-Host "📁 Dosyalarınızı kaydetmek için:" -ForegroundColor Cyan
Write-Host "   - Linux: ~/Documents klasörüne kaydedin" -ForegroundColor White
Write-Host "   - Windows: RDP bağlantısı Z: sürücüsünde görünecek" -ForegroundColor White
