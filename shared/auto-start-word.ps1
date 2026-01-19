# Word Otomatik Başlatma Script

$WordPath = "C:\Program Files\Microsoft Office\root\Office16\WINWORD.EXE"

if (Test-Path $WordPath) {
    Start-Process -FilePath $WordPath -WindowStyle Normal
    Write-Host "Word başlatıldı!" -ForegroundColor Green
} else {
    Write-Host "Word bulunamadı: $WordPath" -ForegroundColor Red
    # Alternatif path'ler dene
    $AltPaths = @(
        "C:\Program Files (x86)\Microsoft Office\root\Office16\WINWORD.EXE",
        "C:\Program Files\Microsoft Office\Office16\WINWORD.EXE"
    )
    
    foreach ($path in $AltPaths) {
        if (Test-Path $path) {
            Start-Process -FilePath $path -WindowStyle Normal
            Write-Host "Word başlatıldı: $path" -ForegroundColor Green
            exit 0
        }
    }
}
