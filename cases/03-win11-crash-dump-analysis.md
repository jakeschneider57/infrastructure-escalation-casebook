# Windows 11 Crash Loop: Kernel Dump Analysis

**Context:** A client laptop on a current Windows 11 feature release crashed at every sign-in with bugcheck `0x1 APC_INDEX_MISMATCH`. It booted only in Safe Mode, and the standard fixes had already failed.

## Hypotheses tested and eliminated

| Hypothesis | Test | Result |
|---|---|---|
| Firmware capsule re-arming on every boot | Found and cleared the pending capsule from the BCD firmware store | Crash continued; **eliminated** |
| Intel Platform Framework drivers (consistent in early dumps) | Disabled the services, then confirmed from a **later dump** that they were no longer loaded | Crash continued; **eliminated** |
| That day's cumulative update | Event logs showed crashes started about 3 hours **before** the update installed; DISM removal didn't help | **Eliminated** |
| Third-party endpoint security kernel drivers | Driver file metadata (not file names) identified a legacy security suite with an anti-keylogger filter driver in the system-call path, where stop `0x1` originates | **Most likely cause** |

I parsed **9 minidumps** down to one consistent signature before testing anything.

## What I did

- Found that the security suite's uninstaller stalled at 1% in Safe Mode because of its own self-protection.
- **Changed course** when the client confirmed that suite was their active endpoint agent. I dropped a planned registry-level disable:
  - its anti-tamper would likely revert the change
  - a half-disabled security agent is its own failure mode
- With the client's authorization, **reimaged** the device.
- Got the reimage out of an OOBE / Audit Mode loop with `sysprep /oobe /reboot`.

## Outcome

The machine was reimaged and working. Follow-ups handed to the client:
- confirm the security vendor supports that Windows build
- check their console for other devices on the same version combination, since the fault would recur there

## Takeaways

- Disprove each hypothesis with evidence (a later dump, an event timestamp), not by feel.
- Identify drivers by file metadata (company, product, version), never by guessing from file names.
- Kernel-level security agents are a common crash source after OS feature updates.

Method: [`crash-dump-elimination.md`](../runbooks/crash-dump-elimination.md)
