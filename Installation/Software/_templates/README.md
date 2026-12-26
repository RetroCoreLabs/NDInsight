# Software Documentation Templates

**Copy-paste templates for documenting products and product versions in the [Software catalog](../README.md).**

---

## Files

| File | Use |
|------|-----|
| [PRODUCT-TEMPLATE.md](PRODUCT-TEMPLATE.md) | Product overview - copy to `Installation/Software/<ND-XXXXX>/README.md`. One page per ND product (article number), listing all known versions with links to their version subfolders. |
| [VERSION-TEMPLATE.md](VERSION-TEMPLATE.md) | Version install doc - copy to `Installation/Software/<ND-XXXXX>/<ND-XXXXXv>/README.md`. One page per product VERSION; this is the install-bearing document. Handles missing PD/PI sheets by tagging each install step with its source (`[PD]/[PI]/[MODE]/[WIKI]/[OBS]/[INF]`). |
| [FLOPPY-INSTALL-TEMPLATE.md](FLOPPY-INSTALL-TEMPLATE.md) | Record of one install from floppy done for a test (real SINTRAN and/or sintranx) - copy to `Installation/Software/<ND-XXXXX>/<ND-XXXXXv>/INSTALL-FROM-FLOPPY.md`: the floppy with its catalogue md5, what was typed and every answer, files made, how it was checked, real SINTRAN against sintranx, bugs, what is not measured yet, sources. |

All templates require verified facts; anything inferred is marked UNVERIFIED / TODO.
Worked example of the process: [../INSTALL-METHODOLOGY.md](../INSTALL-METHODOLOGY.md).

---

**Parent:** [../README.md](../README.md)
