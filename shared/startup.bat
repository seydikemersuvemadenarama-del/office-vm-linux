@echo off
REM Windows VM otomatik başlangıç scripti
REM Bu script Windows açılışında çalışacak

REM RDP'yi etkinleştir (sadece ilk kez)
powershell -ExecutionPolicy Bypass -File "\\VBOXSRV\shared\enable-rdp.ps1"

REM Veya manuel çalıştırmak için:
REM powershell -ExecutionPolicy Bypass -File "C:\shared\enable-rdp.ps1"
