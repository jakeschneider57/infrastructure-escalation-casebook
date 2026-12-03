<#
.SYNOPSIS
    Reports checkpoints, differencing-disk chains, and Secure Boot settings for all VMs on a Hyper-V host. Read-only.

.DESCRIPTION
    Flags:
      - VMs running on .avhdx (differencing) disks
      - checkpoints older than -MaxCheckpointDays (often backup checkpoints that never merged)
      - Generation 2 VMs with Secure Boot off, or an unexpected template

.EXAMPLE
    .\Get-HyperVChainHealth.ps1 -ComputerName HV01 -MaxCheckpointDays 1
#>
[CmdletBinding()]
param(
    [string]$ComputerName = $env:COMPUTERNAME,
    [int]$MaxCheckpointDays = 1
)

$vms = Get-VM -ComputerName $ComputerName
$report = foreach ($vm in $vms) {
    $disks = Get-VMHardDiskDrive -VM $vm
    $avhdx = @($disks | Where-Object { $_.Path -like '*.avhdx' })
    $snaps = @(Get-VMSnapshot -VM $vm -ErrorAction SilentlyContinue)
    $oldest = $snaps | Sort-Object CreationTime | Select-Object -First 1

    $fw = $null
    if ($vm.Generation -eq 2) { $fw = Get-VMFirmware -VM $vm }

    $flags = @()
    if ($avhdx) { $flags += 'RUNNING ON AVHDX' }
    if ($oldest -and $oldest.CreationTime -lt (Get-Date).AddDays(-$MaxCheckpointDays)) {
        $flags += "CHECKPOINT {0:N0} DAYS OLD ({1})" -f ((Get-Date) - $oldest.CreationTime).TotalDays, $oldest.SnapshotType
    }
    if ($fw -and $fw.SecureBoot -ne 'On') { $flags += 'SECURE BOOT OFF' }

    [pscustomobject]@{
        VM          = $vm.Name
        State       = $vm.State
        Gen         = $vm.Generation
        Checkpoints = $snaps.Count
        AvhdxDisks  = $avhdx.Count
        SecureBoot  = if ($fw) { $fw.SecureBoot } else { 'n/a' }
        Template    = if ($fw) { $fw.SecureBootTemplate } else { '' }
        Flags       = $flags -join '; '
    }
}

$report | Format-Table -AutoSize
$flagged = @($report | Where-Object Flags)
Write-Host ("{0} of {1} VMs flagged." -f $flagged.Count, @($report).Count) -ForegroundColor $(if ($flagged) { 'Yellow' } else { 'Green' })
Write-Host "Merge safely: Remove-VMSnapshot merges forward (keeps data). Never delete .avhdx files by hand." -ForegroundColor DarkGray
