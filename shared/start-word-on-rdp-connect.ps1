# RDP Bağlantısında Otomatik Word Başlatma
# Bu script'i Windows Startup'a ekleyin

# Word path'lerini dene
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
    # Word'ü başlat
    Start-Process -FilePath $WordPath -WindowStyle Normal
    Write-Host "Word başlatıldı: $WordPath"
} else {
    # Word bulunamadı, başlat menüsünden ara
    Start-Process "winword.exe"
}
