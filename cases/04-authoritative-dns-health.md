# Authoritative DNS Out of Sync

**Context:** While setting up a third-party domain verification, the TXT record I added never became visible to the outside verifier. Investigating that led to the health of the domain's authoritative DNS itself.

## What I found

- **Not every public nameserver was answering.** Some listed NS records didn't respond to public queries.
- **The SOA serial hadn't changed in years.** Secondary servers only pull a zone when the serial goes up, so they never received new records.
- **Internal and external zone data had diverged** (split-brain). Changes made on one server never reached the servers the internet was actually asking.
- **DNSSEC signing problems** on top of that.

**Result:** records added on the primary never appeared publicly, so any external verifier would fail.

## What I did

- Mapped which server was the real primary, which were internal-only, and which public nameservers were dark.
- **Unblocked the immediate need** by using the verifier's **HTML file / meta-tag** method, which doesn't depend on DNS.
- Documented the nameserver, SOA, and DNSSEC problems as a **separate remediation** rather than mixing them into the original ticket.

## Outcome

Verification succeeded through the non-DNS method. The zone-infrastructure fixes were handed off as their own project; their completion is unknown to me.

## Takeaways

- If a record "isn't showing up", query **every** authoritative nameserver directly and compare SOA serials.
- When DNS is the problem, don't let it block an unrelated deliverable. Use a DNS-independent path.

Triage: [`dns-zone-health.md`](../runbooks/dns-zone-health.md)
