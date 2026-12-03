# Infrastructure Escalation Casebook

Tier 3 escalations from an MSP environment: virtualization, messaging servers, Windows kernel crashes, DNS, and device management. These are the tickets that came up after first- and second-line fixes had already failed.

Each case follows the same shape: **context → problem → root cause → what I did → outcome → takeaway.** I've been explicit about what was confirmed, what was ruled out, and what was still open when I wrote it up.

> **Confidentiality:** Client names, server names, IPs, and dates are removed. Industries are kept for context only. Scripts are generic and read-only.

## Cases

| # | Case | Core skills |
|---|---|---|
| 01 | [Hyper-V VM won't boot: Secure Boot DBX revocation](cases/01-hyperv-secure-boot-dbx.md) | Hyper-V internals, UEFI/Secure Boot, checkpoints |
| 02 | [Hosted Exchange: partially installed security update](cases/02-exchange-partial-update.md) | Exchange 2019, patch-state forensics, Autodiscover |
| 03 | [Windows 11 crash loop: kernel dump analysis](cases/03-win11-crash-dump-analysis.md) | WinDbg, driver forensics, hypothesis elimination |
| 04 | [Authoritative DNS out of sync](cases/04-authoritative-dns-health.md) | DNS/SOA/zone transfers, pragmatic workarounds |
| 05 | [Smaller escalations: OneDrive quota, iPad enrollment](cases/05-smaller-escalations.md) | M365 storage, Apple ADE/MDM |

## Runbooks

- [VM won't stop: Hyper-V host-lock ladder](runbooks/hyperv-vm-wont-stop.md)
- [Hyper-V checkpoint safety](runbooks/hyperv-checkpoint-safety.md)
- [Outlook credential loop after an Exchange update](runbooks/outlook-mapi-workaround.md)
- [Crash-dump elimination method](runbooks/crash-dump-elimination.md)
- [DNS zone health triage](runbooks/dns-zone-health.md)

## Scripts

| Script | Purpose |
|---|---|
| [`Test-ExchangeUpdateState.ps1`](scripts/Test-ExchangeUpdateState.ps1) | Finds Exchange updates whose installer never wrote its success marker, and reports DLL build drift. Read-only. |
| [`Get-HyperVChainHealth.ps1`](scripts/Get-HyperVChainHealth.ps1) | Lists checkpoints, AVHDX chains, and Secure Boot settings for every VM on a host. Read-only. |

## License

MIT. See [LICENSE](LICENSE).
