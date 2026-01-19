#!/bin/bash
# Installation script for Microsoft Office on Linux via Windows VM

set -e

echo "=========================================="
echo "Microsoft Office on Linux - Installer"
echo "=========================================="
echo ""

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
   echo "Please do not run this script as root"
   exit 1
fi

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$HOME/.local"

# Create directories
echo "Creating directories..."
mkdir -p "$INSTALL_DIR/bin/windows-vm"
mkdir -p "$INSTALL_DIR/share/windows-vm"/{config,disk,iso,shared}
mkdir -p "$INSTALL_DIR/share/applications"
mkdir -p "$INSTALL_DIR/share/systemd/user"

# Copy scripts
echo "Installing scripts..."
cp -r "$SCRIPT_DIR/bin/"* "$INSTALL_DIR/bin/windows-vm/"
chmod +x "$INSTALL_DIR/bin/windows-vm/"*.sh

# Copy config files
echo "Installing configuration files..."
if [ ! -f "$INSTALL_DIR/share/windows-vm/config/vm.conf" ]; then
    cp "$SCRIPT_DIR/config/vm.conf" "$INSTALL_DIR/share/windows-vm/config/"
fi

if [ ! -f "$INSTALL_DIR/share/windows-vm/config/rdp.conf" ]; then
    cp "$SCRIPT_DIR/config/rdp.conf" "$INSTALL_DIR/share/windows-vm/config/"
    echo ""
    echo "⚠️  IMPORTANT: Edit $INSTALL_DIR/share/windows-vm/config/rdp.conf"
    echo "   Set your Windows Administrator username and password"
    echo ""
fi

# Copy desktop entries
echo "Installing desktop entries..."
cp "$SCRIPT_DIR/desktop/"*.desktop "$INSTALL_DIR/share/applications/"
update-desktop-database "$INSTALL_DIR/share/applications/" 2>/dev/null || true

# Copy Windows scripts
echo "Installing Windows scripts..."
cp -r "$SCRIPT_DIR/shared/"* "$INSTALL_DIR/share/windows-vm/shared/"

# Install systemd service
echo "Installing systemd service..."
sed "s|%h|$HOME|g" "$SCRIPT_DIR/scripts/windows-vm.service" > "$INSTALL_DIR/share/systemd/user/windows-vm.service"
systemctl --user daemon-reload 2>/dev/null || true

# Check dependencies
echo ""
echo "Checking dependencies..."
MISSING_DEPS=()

command -v qemu-system-x86_64 >/dev/null 2>&1 || MISSING_DEPS+=("qemu-system-x86")
command -v xfreerdp >/dev/null 2>&1 || MISSING_DEPS+=("freerdp2-x11")
command -v remote-viewer >/dev/null 2>&1 || MISSING_DEPS+=("spice-client-gtk")
command -v notify-send >/dev/null 2>&1 || MISSING_DEPS+=("libnotify-bin")

if [ ${#MISSING_DEPS[@]} -gt 0 ]; then
    echo ""
    echo "⚠️  Missing dependencies:"
    for dep in "${MISSING_DEPS[@]}"; do
        echo "   - $dep"
    done
    echo ""
    echo "Install them with:"
    echo "   sudo apt install ${MISSING_DEPS[*]}"
    echo ""
fi

# Check KVM support
if [ -c /dev/kvm ]; then
    echo "✅ KVM acceleration available"
    
    # Check if user is in kvm group
    if groups | grep -q kvm; then
        echo "✅ User in kvm group"
    else
        echo "⚠️  Add user to kvm group for better performance:"
        echo "   sudo usermod -aG kvm $USER"
        echo "   (Logout and login again)"
    fi
else
    echo "⚠️  /dev/kvm not found - KVM may not be available"
fi

echo ""
echo "=========================================="
echo "✅ Installation complete!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Edit $INSTALL_DIR/share/windows-vm/config/rdp.conf"
echo "2. Create VM: ~/.local/bin/windows-vm/create-vm.sh"
echo "3. Install Windows and Office in the VM"
echo "4. Start using Office from the application menu!"
echo ""
echo "Enable auto-start VM on boot:"
echo "   systemctl --user enable windows-vm.service"
echo ""
