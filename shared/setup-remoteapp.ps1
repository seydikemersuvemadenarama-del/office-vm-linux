# RemoteApp Kurulum Script'i - Windows Server 2016
# PowerShell'i Yönetici olarak çalıştırın

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RemoteApp Kurulumu Başlıyor..." -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Remote Desktop Services rolünü kur
Write-Host "1. Remote Desktop Services rolü kuruluyor..." -ForegroundColor Yellow
Install-WindowsFeature -Name RDS-RD-Server -IncludeManagementTools
Write-Host "   ✓ RDS Server rolü kuruldu" -ForegroundColor Green

# 2. Remote Desktop Licensing
Write-Host "2. RD Licensing kuruluyor..." -ForegroundColor Yellow
Install-WindowsFeature -Name RDS-Licensing -IncludeManagementTools
Write-Host "   ✓ RD Licensing kuruldu" -ForegroundColor Green

# 3. RDP'yi etkinleştir
Write-Host "3. RDP etkinleştiriliyor..." -ForegroundColor Yellow
Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server' -Name "fDenyTSConnections" -Value 0
Enable-NetFirewallRule -DisplayGroup "Remote Desktop"
Write-Host "   ✓ RDP etkinleştirildi" -ForegroundColor Green

# 4. RemoteApp için registry ayarları
Write-Host "4. RemoteApp ayarları yapılıyor..." -ForegroundColor Yellow

# RemoteApp için izin ver
$regPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Terminal Server\TSAppAllowList"
if (!(Test-Path $regPath)) {
    New-Item -Path $regPath -Force | Out-Null
}
Set-ItemProperty -Path $regPath -Name "fDisabledAllowList" -Value 1

Write-Host "   ✓ RemoteApp ayarları yapıldı" -ForegroundColor Green

# 5. Word için RemoteApp kaydı
Write-Host "5. Office uygulamaları RemoteApp olarak kaydediliyor..." -ForegroundColor Yellow

$apps = @(
    @{Name="Word"; Path="C:\Program Files\Microsoft Office\root\Office16\WINWORD.EXE"; Alias="Word"},
    @{Name="Excel"; Path="C:\Program Files\Microsoft Office\root\Office16\EXCEL.EXE"; Alias="Excel"},
    @{Name="PowerPoint"; Path="C:\Program Files\Microsoft Office\root\Office16\POWERPNT.EXE"; Alias="PowerPoint"}
)

foreach ($app in $apps) {
    $appPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Terminal Server\TSAppAllowList\Applications\$($app.Alias)"
    if (!(Test-Path $appPath)) {
        New-Item -Path $appPath -Force | Out-Null
    }
    Set-ItemProperty -Path $appPath -Name "Name" -Value $app.Name
    Set-ItemProperty -Path $appPath -Name "Path" -Value $app.Path
    Set-ItemProperty -Path $appPath -Name "CommandLineSetting" -Value 0
    Set-ItemProperty -Path $appPath -Name "RequiredCommandLine" -Value ""
    Set-ItemProperty -Path $appPath -Name "IconPath" -Value $app.Path
    Set-ItemProperty -Path $appPath -Name "IconIndex" -Value 0
    Write-Host "   ✓ $($app.Name) kaydedildi" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  ✅ RemoteApp Kurulumu Tamamlandı!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "⚠️  Bilgisayarı yeniden başlatın:" -ForegroundColor Yellow
Write-Host "    shutdown /r /t 0" -ForegroundColor White
Write-Host ""
