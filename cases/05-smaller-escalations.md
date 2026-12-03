# Smaller Escalations

## OneDrive quota that doesn't match the files

**Problem:** a user's OneDrive reported much more usage than the visible files added up to.

**Where the space was:**
- the **first- and second-stage recycle bins**, which both count against quota
- a **Preservation Hold library**, where a retention policy keeps copies of edited and deleted files out of sight

**Takeaway:** for "hidden" OneDrive usage, check both recycle-bin stages, the Preservation Hold library, and version history before anything else. Reclaiming hold space is a compliance decision, not a cleanup task.

## iPad enrollment failures in an RMM's MDM

**Problem:** iPads failed MDM enrollment through Automated Device Enrollment (ADE). Provisional enrollment kept failing, and the ADE profile status kept flipping between assigned and unassigned.

**What I did:**
- worked the enrollment-profile state between Apple Business Manager and the MDM
- applied a USB-C Power Delivery workaround to keep the devices stable while enrolling, since a power-negotiation issue was part of the failures

**Outcome:** resolved. I wiped the iPads properly, applied the configuration profile, and the devices enrolled and synced to Intune.

**Takeaway:** ADE problems are often in the hand-off between Apple Business Manager and the MDM, not on the device. Check profile assignment on both sides before wiping hardware.
