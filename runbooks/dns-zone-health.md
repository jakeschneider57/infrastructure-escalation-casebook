# DNS Zone Health Triage

```powershell
$zone = 'example.com'
$ns = (Resolve-DnsName $zone -Type NS).NameHost
foreach ($s in $ns) {
    try {
        $soa = Resolve-DnsName $zone -Type SOA -Server $s -DnsOnly -ErrorAction Stop
        "{0,-30} serial {1}" -f $s, $soa.SerialNumber
    } catch { "{0,-30} NO ANSWER" -f $s }
}
```

| Check | Healthy | Problem it reveals |
|---|---|---|
| Every NS answers | Yes | Dark nameservers: some resolvers get timeouts or old data |
| SOA serial identical on all NS | Yes | Secondaries aren't getting transfers |
| Serial changes when you edit the zone | Yes | Frozen serial: secondaries never pull new records |
| New record visible on every NS | Yes | Split-brain: you edited a server nobody queries |
| DNSSEC validates (`Resolve-DnsName -DnssecOk`, or an online DNSSEC analyzer) | Yes | Signing failures: validating resolvers return SERVFAIL |

**Need a verification done today and DNS is broken?** Use the provider's HTML file or meta-tag verification, and fix DNS as its own project.
