# Quick Start Guide

## 1. Installation (5 minutes)

```bash
# Clone repository
git clone https://github.com/seydikemersuvemadenarama-del/office-vm-linux.git
cd office-vm-linux

# Run installer
./install.sh

# Edit configuration
nano ~/.local/share/windows-vm/config/rdp.conf
# Set: RDP_PASS="your_password" and WINDOWS_PASS="your_password"
```

## 2. Create VM (10 minutes)

```bash
# Create VM disk (20GB)
~/.local/bin/windows-vm/create-vm.sh

# Start VM
~/.local/bin/windows-vm/start-vm.sh

# Connect via SPICE
~/.local/bin/windows-vm/connect-vm.sh
```

## 3. Install Windows (30 minutes)

**⚠️ IMPORTANT: RemoteApp requires Windows Server 2016 or later**
- Install Windows Server 2016/2019/2022 from ISO (evaluation versions available)
- Windows 10/11 Home/Pro do NOT support RemoteApp
- Complete initial setup
- Create Administrator account (use same password as in rdp.conf)

## 4. Install Office (15 minutes)

- Download Office installer
- Install Office 2016/2019/2021/365
- **For Microsoft 365**: Requires official subscription for activation
- Activate with valid license

## 5. Enable RDP (2 minutes)

In Windows, open PowerShell as Administrator:

```powershell
# Navigate to shared folder (Z: drive or network share)
cd Z:\shared

# Enable RDP
.\enable-rdp.ps1

# Optional: Enable auto-login
.\setup-auto-login.ps1
```

## 6. Use Office! 🎉

- Open application menu
- Click Microsoft Word/Excel/PowerPoint
- Or double-click an Office file

## Troubleshooting

**VM won't start?**
```bash
~/.local/bin/windows-vm/status-vm.sh
```

**Office won't open?**
```bash
# Check RDP
netstat -tln | grep 33890

# Restart VM
~/.local/bin/windows-vm/stop-vm.sh
~/.local/bin/windows-vm/start-vm.sh
```

**Auto-start VM on boot:**
```bash
systemctl --user enable windows-vm.service
```
