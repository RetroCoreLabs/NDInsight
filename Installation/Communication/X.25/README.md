# COSMOS X.25 Products - Product Sheets

**Product sheets for the COSMOS X.25 product family (scans; identified from each sheet's page 1).**

No ND distribution floppy for these products has been found - only the sheets. The COSMOS X.25
Option (HDLC DMA, 210573 version C00) was read out of a working SINTRAN K pack instead; see
[COSMOS-X25-OPTION-C00/](COSMOS-X25-OPTION-C00/README.md), which holds the files and an installer.

An X.29 PAD for calling out from SINTRAN (KBS-PAD-GATE, "COSMOS BYGG-PAD B02Prel"), with its
address books and the site's boot files, was read out of the Tor disk; see
[KBS-X29-PAD-GATE-A00/](KBS-X29-PAD-GATE-A00/README.md). Tested 2026-11-17: a call from SINTRAN
over the option reached a host behind the switch.

Logging in to SINTRAN FROM a PAD needs the COSMOS X.29 Server (ND 10578), which has not been
found; everything known about it is in [COSMOS-X29-SERVER.md](COSMOS-X29-SERVER.md).

---

## Files

| File | Contents |
|------|----------|
| `ND-211197-1-EN.pdf` | Program Description: COSMOS X.25 Program Access, ND-no. 211197A (dated 88.04.13). PLANC libraries (XM-LIB, files XMP-*) for accessing the COSMOS X.25 Option from PLANC programs on ND-100/110/120/500/5000. Requires X-MESSAGE (210373 >= J) and one of COSMOS X.25 Option for PIOC (210570 >= A) or COSMOS X.25 Option HDLC (210573 >= C). |
| `ND-895398-01A-EN.pdf` | Product Information: COSMOS X.25 Option for PIOC, product 210570A (rev A06). Access to public data networks (PDNs); includes the COSMOS X.25 Network Server; related products COSMOS X.29 PAD (210405), COSMOS X.29 Server (210578), OSI Transport Service (211023). |

---

**Parent:** [../README.md](../README.md)
