# Word Kısayol Oluşturma ve Otomatik Başlatma
# PowerShell'i Yönetici olarak çalıştırın

Write-Host "Word kısayol ve otomatik başlatma ayarlanıyor..." -ForegroundColor Yellow

# Desktop'ta Word kısayolu oluştur
$Desktop = [Environment]::GetFolderPath("Desktop")
$WordPaths = @(
    "C:\Program Files\Microsoft Office\root\Office16\WINWORD.EXE",
    "C:\Program Files (x86)\Microsoft Office\root\Office16\WINWORD.EXE",
    "C:\Program Files\Microsoft Office\Office16\WINWORD.EXE"
)

$WordPath = $null
foreach ($path in $WordPaths) {
    if (Test-Path $path) {
        $WordPath = $path
        break
    }
}

if ($WordPath) {
    # Desktop kısayolu
    $WshShell = New-Object -ComObject WScript.Shell
    $Shortcut = $WshShell.CreateShortcut("$Desktop\Word.lnk")
    $Shortcut.TargetPath = $WordPath
    $Shortcut.WorkingDirectory = (Split-Path $WordPath)
    $Shortcut.Save()
    
    Write-Host "✅ Desktop'ta Word kısayolu oluşturuldu" -ForegroundColor Green
    
    # Başlat menüsüne ekle
    $StartMenu = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"
    $Shortcut = $WshShell.CreateShortcut("$StartMenu\Word.lnk")
    $Shortcut.TargetPath = $WordPath
    $Shortcut.WorkingDirectory = (Split-Path $WordPath)
    $Shortcut.Save()
    
    Write-Host "✅ Başlat menüsüne Word eklendi" -ForegroundColor Green
} else {
    Write-Host "❌ Word bulunamadı!" -ForegroundColor Red
}

Write-Host ""
Write-Host "✅ Tamamlandı! Artık Desktop'ta veya Başlat menüsünde Word'ü görebilirsiniz." -ForegroundColor Green
