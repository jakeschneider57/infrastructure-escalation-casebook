# Hosted Exchange: A Partially Installed Security Update

**Context:** A multi-tenant hosted Exchange 2019 platform (two-server DAG) serving several customer domains. Users across those domains hit persistent Outlook credential prompts and unstable connections.

## Ruling things out

Before finding the cause, I checked and eliminated:
- **RPC connectivity.** Each server's dynamic RPC port was reachable.
- **Replication.** `Test-ReplicationHealth` passed every check on both servers.
- **Per-user settings.** Blank `MapiHttpEnabled` values in `Get-CASMailbox` appeared for every user, not just the broken ones, so they weren't the cause.

## Root cause

- The registry key for the latest Exchange security update had a **blank `ThisVersionInstallSuccessful`** value on **both** servers.
- Setup had copied the files but never written its success marker, which left a **mix of assembly versions** on disk.
- Later OS and .NET updates recycled the application pools and exposed the mismatch.
- Watson crash reports (Event 4999) showed the mismatched versions crashing MAPI/HTTP, OWA notifications, ActiveSync, and cross-server transport.

## What I did

1. **Client-side workaround:**
   - set `HKCU\Software\Microsoft\Exchange\MapiHttpDisabled = 1`, which makes Outlook fall back to Outlook Anywhere (RPC over HTTP) and avoid the broken MAPI/HTTP code
   - cleaned Credential Manager and rebuilt the Outlook profile
   - **fully rebooted the PC.** Without a reboot, stale state in system services and Office silently overrode the change, which is why earlier attempts looked like they "didn't work"
   
   I repeated this across the affected users.
2. **Autodiscover.** Fixed missing Autodiscover CNAMEs for several hosted customer domains. They were causing Outlook's "Something went wrong" errors during account setup.
3. **Server fix, documented for a maintenance window:**
   1. fail databases over
   2. re-run Setup in upgrade mode on each server
   3. confirm `ThisVersionInstallSuccessful = 1` and identical DLL builds on both servers

## Outcome

- The workaround restored Outlook for the affected hosted mailboxes, and the Autodiscover gaps were fixed.
- The server-side Setup re-run was **pending a maintenance window** at the time of writing.
- The `MapiHttpDisabled` + reboot procedure became a recurring knowledge-base pattern.

## Takeaways

- "Update installed" in the update history isn't proof. Check the installer's own success marker. See [`Test-ExchangeUpdateState.ps1`](../scripts/Test-ExchangeUpdateState.ps1).
- When a client-side change seems to do nothing, reboot before you abandon it.

Runbook: [`outlook-mapi-workaround.md`](../runbooks/outlook-mapi-workaround.md)
