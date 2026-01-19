# Windows Otomatik Login Ayarı
# Administrator hesabı için otomatik giriş

$RegPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon"

# Otomatik login'i etkinleştir
Set-ItemProperty -Path $RegPath -Name "AutoAdminLogon" -Value "1" -Type String
Set-ItemProperty -Path $RegPath -Name "DefaultUserName" -Value "Administrator" -Type String
Set-ItemProperty -Path $RegPath -Name "DefaultPassword" -Value "Marmaris48YE" -Type String
Set-ItemProperty -Path $RegPath -Name "AutoLogonCount" -Value "999999" -Type DWord

Write-Host "✅ Otomatik login ayarlandı!" -ForegroundColor Green
Write-Host "Yeniden başlatıldığında otomatik olarak giriş yapılacak." -ForegroundColor Yellow
