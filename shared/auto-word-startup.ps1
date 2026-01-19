# Word Otomatik Başlatma - Windows Startup Script
# Bu script'i Windows Startup'a ekleyin

$WordPaths = @(
    "C:\Program Files\Microsoft Office\root\Office16\WINWORD.EXE",
    "C:\Program Files (x86)\Microsoft Office\root\Office16\WINWORD.EXE",
    "C:\Program Files\Microsoft Office\Office16\WINWORD.EXE"
)

foreach ($path in $WordPaths) {
    if (Test-Path $path) {
        Start-Process -FilePath $path -WindowStyle Normal
        exit 0
    }
}

# Word bulunamadı, başlat menüsünden ara
Start-Process "winword.exe"
