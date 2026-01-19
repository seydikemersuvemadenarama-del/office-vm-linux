# Microsoft Office on Linux via Windows VM

Run Microsoft Office applications (Word, Excel, PowerPoint) natively on Linux using QEMU/KVM virtualization and RemoteApp technology.

## ✨ Features

- **Native Experience**: Microsoft Office applications open as individual windows, not full desktop (via RemoteApp)
- **RemoteApp Support**: Requires Windows Server 2016 or later for RemoteApp functionality
- **Microsoft 365 Ready**: Supports Microsoft 365 with native experience (requires official Microsoft 365 subscription)
- **Seamless Integration**: Desktop menu entries for Word, Excel, and PowerPoint
- **Auto-start VM**: VM automatically starts on system boot
- **File Access**: Access Linux home directory from Windows via Z: drive
- **Auto-login**: Windows automatically logs in after reboot
- **Optimized**: Hardware acceleration, RemoteFX graphics, clipboard sharing

## 📋 Requirements

- Linux distribution (Ubuntu/Pop!_OS/Debian recommended)
- QEMU/KVM with virtualization support
- 4GB+ RAM (VM uses 4GB)
- 50GB+ free disk space
- **Windows Server 2016 or later ISO** (RemoteApp requires Server edition, not Windows 10/11)
- Microsoft Office 2016/2019/2021/365 installation
- **For Microsoft 365**: Official Microsoft 365 subscription required for native experience and activation

## 🚀 Quick Start

### 1. Install Dependencies

```bash
sudo apt update
sudo apt install -y qemu-system-x86 qemu-utils virt-manager freerdp2-x11 spice-client-gtk libvirt-daemon-system
```

### 2. Clone and Install

```bash
git clone https://github.com/YOUR_USERNAME/office-vm-linux.git
cd office-vm-linux
./install.sh
```

### 3. Configure

Edit `~/.local/share/windows-vm/config/rdp.conf`:

```bash
RDP_USER="Administrator"
RDP_PASS="YourPassword"
WINDOWS_USER="Administrator"
WINDOWS_PASS="YourPassword"
```

### 4. Create VM

```bash
~/.local/bin/windows-vm/create-vm.sh
```

Follow the prompts to create the VM disk image.

### 5. Install Windows and Office

1. Start the VM: `~/.local/bin/windows-vm/start-vm.sh`
2. Connect via SPICE: `~/.local/bin/windows-vm/connect-vm.sh`
3. Install Windows Server 2016 or later (RemoteApp requires Server edition)
4. Install Microsoft Office:
   - **Office 2016/2019/2021**: Standard installation
   - **Microsoft 365**: Requires official subscription for full functionality
5. Enable RDP (run `enable-rdp.ps1` from shared folder)

**Important Notes:**
- RemoteApp functionality is **only available in Windows Server editions** (2016+)
- Windows 10/11 Home/Pro do not support RemoteApp
- Microsoft 365 requires an official subscription for activation and native experience
- Evaluation versions of Windows Server are available for testing

### 6. Setup Auto-login (Optional)

In Windows, run:
```powershell
.\setup-auto-login.ps1
```

## 📖 Usage

### Starting Office Applications

**From Desktop Menu:**
- Open your applications menu
- Click on Microsoft Word, Excel, or PowerPoint

**From Terminal:**
```bash
~/.local/bin/windows-vm/office-word.sh
~/.local/bin/windows-vm/office-excel.sh
~/.local/bin/windows-vm/office-powerpoint.sh
```

**Opening Files:**
- Double-click an Office file (.docx, .xlsx, .pptx)
- Office will open, then use File > Open > Z: drive to access your files

### VM Management

```bash
# Start VM
~/.local/bin/windows-vm/start-vm.sh

# Stop VM
~/.local/bin/windows-vm/stop-vm.sh

# Check Status
~/.local/bin/windows-vm/status-vm.sh

# Connect via SPICE (full desktop)
~/.local/bin/windows-vm/connect-vm.sh

# Connect via RDP (full desktop)
~/.local/bin/windows-vm/rdp-connect.sh
```

## 📁 Project Structure

```
office-vm-linux/
├── bin/                    # Executable scripts
│   ├── office-word.sh
│   ├── office-excel.sh
│   ├── office-powerpoint.sh
│   ├── start-vm.sh
│   ├── stop-vm.sh
│   └── ...
├── config/                 # Configuration templates
│   ├── vm.conf
│   └── rdp.conf
├── desktop/                # Desktop entry files
│   ├── office-word.desktop
│   ├── office-excel.desktop
│   └── office-powerpoint.desktop
├── shared/                 # Windows scripts (copy to VM)
│   ├── enable-rdp.ps1
│   ├── setup-auto-login.ps1
│   └── ...
├── scripts/                # Setup/utility scripts
│   └── install.sh
└── README.md
```

## ⚙️ Configuration

### VM Resources

Edit `~/.local/share/windows-vm/config/vm.conf`:

```bash
RAM_SIZE="4G"           # VM RAM (adjust based on system)
CPU_CORES="2"           # CPU cores for VM
VM_NAME="WindowsServer"
```

### RDP Settings

Edit `~/.local/share/windows-vm/config/rdp.conf`:

```bash
RDP_USER="Administrator"
RDP_PASS="YourPassword"
```

## 🔧 Troubleshooting

### Office won't open

1. Check VM is running: `~/.local/bin/windows-vm/status-vm.sh`
2. Check RDP port: `netstat -tln | grep 33890`
3. Restart VM: `~/.local/bin/windows-vm/stop-vm.sh && ~/.local/bin/windows-vm/start-vm.sh`

### Can't access files (Z: drive)

1. Ensure RDP connection has `+home-drive` parameter
2. In Windows File Explorer, check if Z: drive appears
3. Files should be in your Linux home directory

### VM won't start on boot

```bash
systemctl --user status windows-vm.service
systemctl --user enable windows-vm.service
```

### Poor graphics performance

- Ensure KVM acceleration is enabled
- Check `/dev/kvm` exists and you're in `kvm` group
- VM uses RemoteFX for graphics acceleration

## 📝 Notes

- **First boot**: VM may take 30-60 seconds to start
- **Auto-start**: VM starts automatically on system boot via systemd
- **File access**: Use Z: drive in Windows to access Linux home directory
- **Performance**: Office runs smoothly with 4GB RAM and 2 CPU cores

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

MIT License - feel free to use this for personal or commercial projects.

## 🙏 Acknowledgments

- QEMU/KVM for virtualization
- FreeRDP for Remote Desktop Protocol client
- SPICE for VM display protocol

## 📞 Support

If you encounter issues:
1. Check the Troubleshooting section
2. Review the logs in `~/.local/share/windows-vm/config/`
3. Open an issue on GitHub

## 🔐 Licensing & Legal

### Windows Server
- Windows Server 2016+ is required for RemoteApp functionality
- Evaluation versions are available for testing (180 days)
- Production use requires proper Windows Server licensing

### Microsoft Office
- **Office 2016/2019/2021**: Requires valid retail or volume license
- **Microsoft 365**: Requires official Microsoft 365 subscription
  - This project does NOT provide Microsoft 365 licenses
  - You must have your own active subscription
  - Provides native experience and cloud features when properly licensed

### Compliance
- This project enables running Office on Linux through virtualization
- You are responsible for ensuring proper licensing compliance
- Follow Microsoft's licensing terms and conditions

## 📝 Important Requirements

1. **Windows Server Edition Required**: RemoteApp only works on Windows Server 2016+
   - Windows 10/11 Home/Pro do NOT support RemoteApp
   - Without Server edition, apps will open in full desktop mode

2. **Microsoft 365 Subscription**: For Microsoft 365 users
   - Official subscription required for activation
   - Provides native experience with cloud features
   - This project does not include or provide licenses

See [IMPORTANT_NOTES.md](IMPORTANT_NOTES.md) for detailed information.
