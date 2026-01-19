# ⚠️ Important Notes

## Windows Edition Requirements

### RemoteApp Support
- **RemoteApp is ONLY available in Windows Server editions (2016 or later)**
- Windows 10/11 Home/Pro do NOT support RemoteApp
- This project uses RemoteApp to provide native window experience
- If you use Windows 10/11, applications will open in full desktop mode

### Recommended Editions
- Windows Server 2016 (evaluation available)
- Windows Server 2019 (evaluation available)
- Windows Server 2022 (evaluation available)

## Microsoft Office Licensing

### Office 2016/2019/2021
- Standard retail or volume licenses work
- Activation required per Microsoft terms

### Microsoft 365
- **Requires official Microsoft 365 subscription**
- Provides native experience and cloud features
- Subscription must be active for full functionality
- This project does NOT provide Microsoft 365 licenses
- You must have a valid Microsoft 365 subscription

### License Compliance
- You are responsible for ensuring proper licensing
- This project is for running Office on Linux, not bypassing licensing
- Follow Microsoft's licensing terms and conditions

## Performance Considerations

- Minimum 4GB RAM for VM (8GB+ recommended for better performance)
- CPU with virtualization support (Intel VT-x / AMD-V)
- SSD recommended for better disk I/O performance
- Network latency affects RemoteApp experience

## Security Notes

- Windows Server should be kept updated
- Use strong passwords for RDP connections
- Consider firewall rules for RDP port (33890)
- Regular backups recommended for VM disk

## Limitations

- RemoteApp requires Windows Server edition
- Microsoft 365 requires active subscription
- Some Office features may require internet connectivity
- File opening via double-click currently requires manual File > Open
- Z: drive may take a few seconds to appear after RDP connection

## Alternative Approaches

If you don't have Windows Server:
- Use Windows 10/11 but accept full desktop mode (no RemoteApp)
- Consider using Wine/PlayOnLinux (limited compatibility)
- Use online Office 365 (browser-based)
