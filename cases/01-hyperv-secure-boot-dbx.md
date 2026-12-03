# Hyper-V VM Won't Boot: Secure Boot DBX Revocation

**Context:** A manufacturer's file and design-software server running as a VM on a two-host Hyper-V cluster. The VM was down: UEFI refused to boot it, and it couldn't even be turned off.

## Root causes (three stacked problems)

1. **Secure Boot rejected the boot manager.** The hash of `bootmgfw.efi` on the VM's EFI partition had been revoked in the **DBX** (the Secure Boot "forbidden" list, updated in response to the BlackLotus bootkit).
2. **A hung worker process.** A `vmwp.exe` for this VM was stuck (error `0x800710DF`), left behind by a backup job still holding the VHDX open, so the VM couldn't be stopped.
3. **An orphaned backup checkpoint.** A backup "Recovery" checkpoint from about **seven months earlier** had never merged. The VM had been running on a differencing (`.avhdx`) chain the whole time.

## What I did

1. **Found the right host.** My first commands returned "object not found" because they ran on the wrong cluster node. I redirected the session to the owning host.
2. **Cleared the lock, least-disruptive step first:**
   1. `Stop-VM -TurnOff -Force`
   2. checked `Get-VMSnapshot`
   3. `Restart-Service vmms -Force`
   4. last resort: killed only the hung `vmwp.exe` for this VM, matched by the VM's GUID in the process command line
3. **Ruled out misconfiguration.** `Get-VMFirmware` showed the correct Secure Boot template. Disabled Secure Boot with `Set-VMFirmware` and booted the guest. Hyper-V-Worker event 18601 confirmed the start.
4. **Explained the checkpoint risk precisely:**
   - `Remove-VMSnapshot` **merges forward** and keeps all data written since the checkpoint.
   - *Apply / Restore* is the destructive operation; it throws that data away.
   - Recommended a planned merge after confirming free disk space.
5. **Handed off follow-ups:**
   - repair the EFI partition in the guest (`bcdboot`) and re-enable Secure Boot in a maintenance window
   - pause the backup job until the chain consolidates, and review backup history for when it went wrong
   - check the **other four VMs on the host**: same revoked boot manager, so they were healthy only until their next reboot

## Outcome

Service was restored in the same session. The merge and Secure Boot re-enable were handed off; their completion is **unknown** to me.

## Takeaways

- A DBX update doesn't break a running VM. It breaks the **next boot**, so check the whole host.
- Know which checkpoint operation keeps data and which discards it before touching a production chain.
- Backup checkpoints that never merge are silent risks. Monitor for `.avhdx` files older than a day.

Runbooks: [`hyperv-vm-wont-stop.md`](../runbooks/hyperv-vm-wont-stop.md), [`hyperv-checkpoint-safety.md`](../runbooks/hyperv-checkpoint-safety.md) · Script: [`Get-HyperVChainHealth.ps1`](../scripts/Get-HyperVChainHealth.ps1)
