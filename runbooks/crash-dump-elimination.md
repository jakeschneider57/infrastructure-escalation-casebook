# Crash-Dump Elimination Method

1. **Collect all dumps**, not just the latest: `C:\Windows\Minidump\*.dmp` and `MEMORY.DMP`.
2. **Find the consistent signature.** For each dump in WinDbg: `!analyze -v`, then note the bugcheck code, faulting module, process name, and the stack. One dump is an anecdote; a signature across many is evidence.
3. **List hypotheses**, each with a test that could disprove it.
4. **Test one change at a time**, then **prove the change took effect** (a later dump shows the driver no longer loaded, the service is gone, etc.) before judging it.
5. **Check the timeline.** Event log (`System`, Event 41 / 1001 / 6008) against update and install history. A cause can't come after the effect.
6. **Identify drivers by metadata**, not by name: `lmvm <module>` in WinDbg, or file Properties → Details (company, product, version).
7. **Prefer the vendor's removal tool** for security software. Registry-disabling an agent with anti-tamper usually gets reverted, and leaves it half-working.
8. **Reimage** when the cost of further diagnosis exceeds the rebuild, and record the remaining suspects so the issue can be caught on other devices.
