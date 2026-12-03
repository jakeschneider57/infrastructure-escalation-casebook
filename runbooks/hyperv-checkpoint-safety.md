# Hyper-V Checkpoint Safety

| Operation | What happens to data written since the checkpoint |
|---|---|
| **Delete checkpoint** (`Remove-VMSnapshot`) | **Kept.** The `.avhdx` merges forward into the parent disk. |
| **Apply / Restore** (`Restore-VMSnapshot`) | **Discarded.** The VM goes back to the checkpoint's state. |
| Deleting `.avhdx` files by hand | **Corrupts** the chain. Never do this. |

## Before merging a long-lived chain
- [ ] Current backup that's verified restorable.
- [ ] Free space on the volume ≥ size of the `.avhdx` (merges need room).
- [ ] Pause the backup job that created the checkpoint so it doesn't make another.
- [ ] Maintenance window: large merges can take hours and slow I/O.
- [ ] After: `Get-VM <vm> | Get-VMHardDiskDrive` should point at `.vhdx`, not `.avhdx`.

## Detecting orphaned chains
Any `.avhdx` older than a day, with no checkpoint shown in Hyper-V Manager, is a backup checkpoint that didn't clean up. See [`Get-HyperVChainHealth.ps1`](../scripts/Get-HyperVChainHealth.ps1).
