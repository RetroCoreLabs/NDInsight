# Communication Products - Installation

**Installation material for the Norsk Data communication products (COSMOS, Ethernet, TCP/IP, X.21, X.25): product sheets, distribution floppy images, extracted distribution files, and verified install guides.**

Each subfolder covers one product family. Where a distribution floppy image is present, the
files extracted from it live in an `x/` subfolder.

---

## Subfolders

| Folder | Contents |
|--------|----------|
| [COSMOS Basic/](COSMOS%20Basic/README.md) | COSMOS Basic Module (ND-10374, rev E04): verified install guide, boot wiring, PI sheet ND-895036-2, floppy image + extracted files |
| [COSMOS Network Monitor/](COSMOS%20Network%20Monitor/README.md) | PD sheet for COSMOS Network Monitor (211104A) |
| [Ethernet/](Ethernet/README.md) | COSMOS Ethernet II Option (210580, rev B01): PD sheet, floppy image, extracted files, and the 68000 firmware reverse engineering |
| [IBM-Mainframe/](IBM-Mainframe/README.md) | Everything the repository holds on talking to IBM mainframes (2780/3780, HASP, 3270 over bisync, SNA): product sheets, NPL code map, the validated document on how SINTRAN talked to IBM, the sync modem card, and the SNA 3270 program for reverse engineering |
| [OctobusAccp/](OctobusAccp/README.md) | ACCP octobus controller (ND-324716 / PCB 5616): the physical AM27C512 EPROM pair, the merged 128 KB 68000 image `octo.bin`, and its validation |
| [TCP/](TCP/README.md) | COSMOS TCP/IP Gateway for Ethernet (211185, revs **D02** and **B05**) + Telnet/FTP/RSH clients (211154): PI sheets, both extracted kits, a verified install and start-up procedure, how to copy files onto a pack, and the 68000 PIOC firmware reverse engineering |
| [X.21/](X.21/README.md) | Norwegian internal memo with install tips for the COSMOS X.21 Option |
| [X.25/](X.25/README.md) | PD sheet COSMOS X.25 Program Access (211197A) + PI sheet COSMOS X.25 Option for PIOC (210570A) |

---

## Related

- [../OS/](../OS/README.md) - installing the SINTRAN III operating system itself
- [../Software/](../Software/README.md) - the software catalog (the products above appear in its section 7, Networking & Communications)
- [../../SINTRAN/XMSG/](../../SINTRAN/XMSG/README.md) - the XMSG message system these products ride on

---

**Parent:** [../README.md](../README.md)
