# Runbook: Hyper-V VM Won't Stop

Go one step at a time; stop at the first that works.

0. **Right host?** In a cluster, run `Get-ClusterGroup` or `Get-VM -ComputerName <node>`. "Object not found" often means the wrong node.
1. Graceful: `Stop-VM -Name <vm>`
2. Hard power-off: `Stop-VM -Name <vm> -TurnOff -Force`
3. Check for a running backup or checkpoint operation: `Get-VMSnapshot -VMName <vm>`, backup console, `Get-VM <vm> | Select State, Status`
4. Restart the management service (running VMs are **not** affected):
   `Restart-Service vmms -Force`
5. Last resort: kill **only** this VM's worker process:
   ```powershell
   $id = (Get-VM -Name '<vm>').Id.Guid
   Get-CimInstance Win32_Process -Filter "Name='vmwp.exe'" |
       Where-Object CommandLine -match $id |
       Select-Object ProcessId, CommandLine
   # verify the match, then:
   Stop-Process -Id <ProcessId> -Force
   ```
6. Never kill `vmms.exe` or any `vmwp.exe` you haven't matched to the VM's GUID.

## If it then won't boot (Secure Boot)
- `Get-VMFirmware <vm>`: confirm `SecureBootTemplate` = `MicrosoftWindows` (or the UEFI CA template for Linux).
- Boot failure on a correct template after a DBX update → boot manager revoked. Temporarily `Set-VMFirmware <vm> -EnableSecureBoot Off`, boot, repair the EFI partition in the guest (`bcdboot C:\Windows /s <ESP>: /f UEFI`), re-enable Secure Boot in a window.
- Check every other VM on the host for the same exposure before its next reboot.
