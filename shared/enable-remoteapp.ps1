# RemoteApp Etkinleştirme ve Word Auto-Start

Write-Host "RemoteApp etkinleştiriliyor..." -ForegroundColor Yellow

# RemoteApp özelliğini etkinleştir
Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Terminal Server' -Name 'RemoteDesktopProtocolSupport' -Value 1 -ErrorAction SilentlyContinue
Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server' -Name 'fSingleSessionPerUser' -Value 0 -ErrorAction SilentlyContinue

Write-Host "RemoteApp etkinleştirildi!" -ForegroundColor Green
