# Runbook: Outlook Credential Loop After an Exchange Server Update

Use when an on-prem/hosted Exchange server has a broken MAPI/HTTP stack (for example a partially installed update) and users are stuck in credential prompts. This is a **client-side workaround**; the real fix is on the server.

1. Close Outlook.
2. Force Outlook Anywhere (RPC/HTTP):
   ```
   reg add HKCU\Software\Microsoft\Exchange /v MapiHttpDisabled /t REG_DWORD /d 1 /f
   ```
3. Credential Manager → Windows Credentials: remove entries for the Exchange host names only. Keep SSO and device entries.
4. Create a new Outlook profile (Control Panel → Mail → Show Profiles).
5. **Restart the PC.** Not sign-out. Without a full restart, cached state in system services and Office keeps overriding the change.
6. Open Outlook and sign in once.

## Undo (after the server is fixed)
```
reg delete HKCU\Software\Microsoft\Exchange /v MapiHttpDisabled /f
```
Restart, then confirm the connection type is HTTP (Ctrl+right-click the Outlook tray icon → Connection Status).

## Server-side verification
Run [`Test-ExchangeUpdateState.ps1`](../scripts/Test-ExchangeUpdateState.ps1) on every Exchange server.
