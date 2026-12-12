# NDInsight - Inside the Machines and Software of Norsk Data

## Keeping Norsk Data From Being Forgotten

The purpose of NDInsight is to document and preserve the history of Norsk Data - its computers, its operating systems and the technical detail behind them - so that this part of computing history is kept for future generations and not forgotten.

Norsk Data, founded in Norway in 1967, built the NORD-1, NORD-10, NORD-50, ND-100/110/120, ND-500 and ND-5000 computers. The company did not only make hardware; it supplied a complete software environment of its own:

- **Operating systems** - SINTRAN II and SINTRAN III, a multi-user system for real-time work and timesharing, with SINTRAN III-VSX for the ND-500 and ND-5000.
- **Programming languages** - compilers for FORTRAN, COBOL, Pascal, BASIC, SIMULA and C, the company's own system languages NPL and PLANC, and the MAC and MACM assemblers.
- **Editors** - QED, PED and LED for program text.
- **Office automation** - the NOTIS family: word processing (NOTIS-WP), text formatting (NOTIS-TF), business graphics (NOTIS-BG), calculation (NOTIS-CALC), information retrieval (NOTIS-IR), drawing (NOTIS-DRAW) and more.
- **Databases** - SIBAS and SIBAS II.
- **Networking** - COSMOS, the XMSG message system, HDLC, X.21, X.25, Ethernet and TCP/IP.

What survives of it is spread over old manuals, source listings and disk images. This repository brings it together, verifies it and records it in a form that can be read, searched and built upon.

## Measured, Read, Cited - How the Facts Are Found

The facts come from three places, in this order of trust:

1. **The machine itself** - programs run on SINTRAN III (on emulated machines) to measure what a call or a device really does.
2. **The source** - the SINTRAN III NPL source code and symbol tables, and code carved out of real system images.
3. **The manuals** - Norsk Data's own documentation, scanned and turned into text.

Each document should cite where its facts come from, and mark anything not yet checked as `ASSUMPTION:` or `UNVERIFIED:`.

**A warning:** much of the analysis was written with the help of AI tools (Claude, Cursor, ChatGPT). It contains mistakes. Where it matters, check a claim against the source code or the manual it cites.

## Inside the Archive

### Find Your Way In

| If you want to... | Start here |
|---|---|
| Learn the history of the machines | [History/](History/README.md) |
| Understand how SINTRAN III works | [SINTRAN/OS/00-SINTRAN-ARCHITECTURE-OVERVIEW.md](SINTRAN/OS/00-SINTRAN-ARCHITECTURE-OVERVIEW.md), then [SINTRAN/](SINTRAN/README.md) |
| Write programs for SINTRAN III | [Developer/](Developer/README.md) |
| Install SINTRAN III or a product | [Installation/](Installation/README.md) |
| Operate a running system | [Operations/](Operations/README.md) |
| Read an original Norsk Data manual | [Reference-Manuals/](Reference-Manuals/README.md) |
| Build an emulator | [SINTRAN/NPL-SOURCE/](SINTRAN/NPL-SOURCE/README.md), [SINTRAN/Emulator/](SINTRAN/Emulator/README.md), [SINTRAN/OS/19-MEMORY-MAP-REFERENCE.md](SINTRAN/OS/19-MEMORY-MAP-REFERENCE.md) |
| Take a SINTRAN image apart | [tools/sintran-segment-carver/](tools/sintran-segment-carver/README.md), [Developer/Reverse-Engineering/](Developer/Reverse-Engineering/README.md) |

### History and hardware

| Folder | What is in it |
|---|---|
| [History/](History/README.md) | The history of the machines, one chapter per generation, with a timeline, the original sources and credited images |
| [Hardware/](Hardware/README.md) | Cabinet sizes, weights and power taken from the manuals, and FreeCAD 3D models of the ND-100 Compact, the ND-100 Satellite, the ND-5900 cabinet and the ND 246 terminal ([3D-Models/](Hardware/3D-Models/README.md)) |
| [Installation/Machines/](Installation/Machines/README.md) | What is inside the ND-500 and ND-5000 cabinets: cages and board sets |

### The SINTRAN III operating system

| Folder | What is in it |
|---|---|
| [SINTRAN/](SINTRAN/README.md) | Overview of everything below |
| [SINTRAN/OS/](SINTRAN/OS/README.md) | How the kernel works, in numbered chapters (00-30) |
| [SINTRAN/NPL-SOURCE/](SINTRAN/NPL-SOURCE/README.md) | SINTRAN III source code: 45 NPL files split out of the `s3vs-4` generation listing, and symbol tables for versions J, K, L and M |
| [SINTRAN/NPL-SOURCE-2/](SINTRAN/NPL-SOURCE-2/README.md) | SINTRAN III VSE/VSX version J generation output (1985) and the NPL source split out of it |
| [SINTRAN/SINTRAN Structures/](SINTRAN/SINTRAN%20Structures/SINTRAN-STRUCTURES.md) | Kernel data structures, logical device numbers, system segments |
| [SINTRAN/Release-Documentation/](SINTRAN/Release-Documentation/SINTRAN-III-Release-History.md) | Release notes for versions J, K, L, M and N, and a release history |
| [SINTRAN/Filesystem/](SINTRAN/Filesystem/README.md) | How files are stored on disk |
| [SINTRAN/File-Formats/](SINTRAN/File-Formats/README.md) | Object and program file formats (BRF, :PROG, :NRF, :DOM/:SEG, :LINK, DESC), with a viewer that runs in the browser |
| [SINTRAN/Devices/](SINTRAN/Devices/README.md) | Device drivers: HDLC, SCSI, DOMINO/NUCLEUS |
| [SINTRAN/Print/](SINTRAN/Print/README.md) | Printing and the spooling system |
| [SINTRAN/ND500/](SINTRAN/ND500/README.md) | The ND-500 and how it talks to the ND-100 |
| [SINTRAN/ND5000/](SINTRAN/ND5000/README.md) | The ND-5000 and the Octobus |
| [SINTRAN/ND500-APPS/](SINTRAN/ND500-APPS/README.md) | Real ND-500 programs with every file needed to run them in the nd500x emulator, and a user guide for each |
| [SINTRAN/XMSG/](SINTRAN/XMSG/README.md) | The XMSG message system: wire protocol, the monitor-call interface, operator commands |
| [SINTRAN/TAD/](SINTRAN/TAD/README.md) | The TAD terminal protocol |
| [SINTRAN/Network/](SINTRAN/Network/COSMOS-XMSG-VS-TCPIP-ON-ETHERNET.md) | COSMOS/XMSG compared with TCP/IP on Ethernet |
| [SINTRAN/TSS/](SINTRAN/TSS/) | An introduction to TSS (PDF and slides) |
| [SINTRAN/Emulator/](SINTRAN/Emulator/README.md) | Emulator notes and C# code for the ND-100 / ND-500 interface |

### Programming

| Folder | What is in it |
|---|---|
| [Developer/](Developer/README.md) | Overview of everything below |
| [Developer/Languages/](Developer/Languages/README.md) | Guides for PLANC, C, Pascal, FORTRAN, COBOL, BASIC, SIMULA, SIBAS, NPL, MAC and the ND-500 assembler |
| [Developer/Editors/](Developer/Editors/README.md) | The SINTRAN text editors |
| [Developer/MON/](Developer/MON/README.md) | Every SINTRAN III monitor call, as structured data and generated pages |
| [Developer/Workflow/](Developer/Workflow/README.md) | Compiling, linking and building |
| [Developer/ND500/](Developer/ND500/README.md) | Writing, compiling and linking C and PLANC programs on the ND-500 / ND-5000 |
| [Developer/Graphics/](Developer/Graphics/GKS-AND-GPGS-GRAPHICS-LIBRARIES.md) | The GKS and GPGS graphics libraries |
| [Developer/System-Development/](Developer/System-Development/nd500-buddy-system.md) | The ND-500 buddy system |
| [Developer/Case-Studies/](Developer/Case-Studies/README.md) | Complete worked examples on SINTRAN III |
| [Developer/Reverse-Engineering/](Developer/Reverse-Engineering/README.md) | Taking a program apart, decoding ND-100 instructions |

### Installing and running a system

| Folder | What is in it |
|---|---|
| [Installation/](Installation/README.md) | Overview of everything below |
| [Installation/OS/](Installation/OS/README.md) | Installing SINTRAN III from the distribution floppies |
| [Installation/Communication/](Installation/Communication/README.md) | Installing COSMOS, Ethernet, TCP/IP, X.21 and X.25 |
| [Installation/Software/](Installation/Software/README.md) | Installing compilers and other programs, with the files each one needs |
| [Installation/OWS/](Installation/OWS/README.md) | The Office Work Station products: WinLink, WinPrint, WinSMX, PC-NOTIS, SPRINT printing, SIBAS/R |
| [Installation/Installation-Description/](Installation/Installation-Description/README.md) | Norsk Data's "Program Description" sheets: what each product needs to install |
| [Installation/Product-Info/](Installation/Product-Info/README.md) | Norsk Data product data sheets and brochures |
| [Installation/Sales-Info/](Installation/Sales-Info/README.md) | Norsk Data's internal "Sales Information Document" sheets |
| [Operations/](Operations/README.md) | Operator guides for COSMOS and SINTRAN |

### Original manuals

| Folder | What is in it |
|---|---|
| [Reference-Manuals/](Reference-Manuals/README.md) | Norsk Data's own manuals, scanned and turned into text: CPUs, SINTRAN III, assemblers, languages, editors, NOTIS, NORD-1, NORD-10, ND-500/5000 |

### Tools

| Folder | What is in it |
|---|---|
| [tools/](tools/README.md) | Overview of everything below |
| [tools/sintran-segment-carver/](tools/sintran-segment-carver/README.md) | SINTRAN system images cut into segments and matched against the symbol tables |
| [tools/boot-floppy/](tools/boot-floppy/README.md) | How the boot sector of a disk works, how a system disk is generated, and the patch format |
| [tools/ghidra-planc/](tools/ghidra-planc/README.md) | Scripts that let Ghidra decompile programs written in PLANC for the MC68000 |

### Size

Markdown files per folder, counted from the tracked files on 2026-12-12:

| Folder | Files |
|---|---|
| Installation/ | 957 |
| SINTRAN/ | 869 |
| tools/ | 453 |
| Reference-Manuals/ | 293 |
| Developer/ | 85 |
| History/ | 83 |
| Operations/ | 24 |
| Hardware/ | 5 |

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Diagrams follow [MERMAID_COLOR_STANDARDS.md](MERMAID_COLOR_STANDARDS.md).

## Acknowledgments

- **Norsk Data AS** - who made the machines and SINTRAN III.
- **Jonny Oddene** ([sintran.com](https://sintran.com/) / [norsk-data.com](http://norsk-data.com/)) - A huge thank-you for the enormous personal effort scanning and preserving thousands of Norsk Data documents. A number of the manuals in this repository were OCR'd from material sourced through his sites. Without his work to rescue and archive this documentation, a large part of it would have been lost.
- **[ndwiki.org](https://www.ndwiki.org/)** - a wiki about Norsk Data history and technology.
- **The emulator community** - for keeping these machines running.

## License

**Documentation**: Creative Commons Attribution 4.0 International (CC BY 4.0)
**Code**: MIT License

Full text, and what is not covered (the Norsk Data manuals and source code, which stay with their owners), in [LICENSE](LICENSE).

---

**Last Updated**: 2026-12-12
