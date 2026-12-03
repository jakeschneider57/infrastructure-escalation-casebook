<#
.SYNOPSIS
    Detects partially installed Exchange Server updates. Read-only.

.DESCRIPTION
    Exchange Setup writes ThisVersionInstallSuccessful under each update's registry key when it
    finishes. A blank or missing value means files may have been copied without completing, which
    can leave mixed assembly versions and break MAPI/HTTP, OWA, ActiveSync, or transport.

    Also samples key Exchange DLLs and reports any whose FileVersion differs from the majority.
    Run on each Exchange server.

.EXAMPLE
    .\Test-ExchangeUpdateState.ps1
#>
[CmdletBinding()]
param()

$updatesRoot = 'HKLM:\SOFTWARE\Microsoft\Updates'
$keys = Get-ChildItem $updatesRoot -ErrorAction SilentlyContinue |
    Where-Object PSChildName -like 'Exchange*' |
    ForEach-Object { Get-ChildItem $_.PSPath -ErrorAction SilentlyContinue }

if (-not $keys) { Write-Warning "No Exchange update keys under $updatesRoot. Is this an Exchange server?"; return }

Write-Host "Installed Exchange updates:" -ForegroundColor Cyan
$keys | ForEach-Object {
    $p = Get-ItemProperty $_.PSPath
    $ok = $p.ThisVersionInstallSuccessful
    [pscustomobject]@{
        Update      = $_.PSChildName
        Description = $p.PackageName
        Installed   = $p.InstalledDate
        Successful  = if ([string]::IsNullOrWhiteSpace("$ok")) { 'BLANK  <-- incomplete' } else { "$ok" }
    }
} | Format-Table -AutoSize

$install = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\ExchangeServer\v15\Setup' -ErrorAction SilentlyContinue).MsiInstallPath
if ($install) {
    $bin = Join-Path $install 'Bin'
    $dlls = Get-ChildItem $bin -Filter 'Microsoft.Exchange.*.dll' -ErrorAction SilentlyContinue | Select-Object -First 400
    $versions = $dlls | ForEach-Object { [pscustomobject]@{ Name = $_.Name; Version = $_.VersionInfo.FileVersion } }
    $majority = ($versions | Group-Object Version | Sort-Object Count -Descending | Select-Object -First 1).Name
    $drift = $versions | Where-Object { $_.Version -and $_.Version -ne $majority }

    Write-Host "Majority DLL build in ${bin}: $majority" -ForegroundColor Cyan
    if ($drift) {
        Write-Host "$(@($drift).Count) DLL(s) on a different build:" -ForegroundColor Yellow
        $drift | Select-Object -First 25 | Format-Table -AutoSize
    } else {
        Write-Host "No build drift in sampled DLLs." -ForegroundColor Green
    }
}

Write-Host "If any update shows BLANK: fail over databases, re-run Setup in upgrade mode on this server, then re-check." -ForegroundColor DarkGray
