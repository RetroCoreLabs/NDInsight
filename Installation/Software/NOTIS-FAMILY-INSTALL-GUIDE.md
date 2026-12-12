# NOTIS on SINTRAN III (ND-100) - install guide built from the Software Archive floppies

> Status: IN-PROGRESS  -  nothing in this guide has been run on a machine yet.
> Every statement carries a tag: **[PD]** program description sheet, **[PI]** product information sheet,
> **[FLOPPY]** read from a file on the floppy image itself, **[ARCHIVE]** read from the Software Archive
> catalog, **[IMG]** read from the target disk image with a read-only tool, **[INF]** worked out by the writer
> (not read anywhere), **UNKNOWN** nobody has read or measured it. An UNKNOWN always comes with the test that
> would answer it (section 8).

NOTIS is Norsk Data's office software: word processor, text formatter, spreadsheet, graphics, document
storage, information retrieval, mail and so on. This guide lists what the Norsk Data Software Archive really
holds for the ND-100, which floppies make a complete set, what each install description says, and how an
install could be split between work done on the disk image from outside and work typed on the running SINTRAN.

Source locations (all relative to the repository that holds this file, or to the archive root):

- Archive catalog: `catalog/floppies.json`, `catalog/products.json`, `products/<ND-id>.yaml`, and the images in
  `images/<md5>/<name>.img.gz` with a `.yaml` per image (Norsk Data Software Archive).
- Program descriptions in this repository: `../Installation-Description/10079M07_NOTIS-WP_for_ND-100.md`,
  `../Installation-Description/10079M05_NOTIS-WP_for_ND-100.md`, `../Installation-Description/ND-210530-04-EN.md`,
  `../Installation-Description/ND-10724-2-EN.md`, and in the manual folder
  `../../Reference-Manuals/Notis/210079N_NOTIS-WP_for_ND-100.md`,
  `../../Reference-Manuals/Notis/210691C_NOTIS-DS_for_ND-100.md`,
  `../../Reference-Manuals/Notis/210193C_NOTIS-RG_for_ND-100.md`.
- Product information sheets: `../Product-Info/ND-210079-A1-EN.md`, `../Product-Info/ND-210691-A2-EN.md`,
  `../Product-Info/ND-211004-A1-EN.md`, `../Product-Info/ND-10530-A1-EN.md`.
- Install procedure details marked **[FLOPPY]** were read from the macro text inside the installer files on the
  floppies (the installers are XCOM macro programs, the text is readable after clearing bit 7 of each byte).

---

## 1. The target machine

Read-only look at the test disk image (`WD0-TCP.IMG`, volume PACK-ONE) with `ndtool -i`, `-u`, `-t`, `--segments`:

| Item | Value | Tag |
|---|---|---|
| SINTRAN version | M (read from INIBU) | [IMG] |
| Users | SYSTEM, FLOPPY-USER, UTILITY, BPUN-FILES, SCRATCH, RT, COSMOS-BASIC, TCP-IP, GAMES, ADV-ENG, SIMULA, NPL | [IMG] |
| User NOTIS | does **not** exist | [IMG] |
| Free pages on the pack | 20587 of 38400 | [IMG] |
| SYSTEM: reserved / used / free | 15000 / 12294 / 2706 pages | [IMG] |
| BPUN-FILES: reserved / used / free | 1000 / 139 / 861 pages | [IMG] |
| Any NOTIS, WP- or TF- file | none found in any user | [IMG] |
| HENT-MODE:MODE | not present on SYSTEM; only `LOAD-MODE:BATC` exists | [IMG] |
| Segment file | SEGFIL0:DATA, 10000 pages; segment table goes up to segment 157 octal | [IMG] |
| Free segments and free contiguous segment pages | UNKNOWN (must be asked with RT-LOADER) | UNKNOWN |
| Is User Environment, BACKUP-SYSTEM, SPRINT, ISAM already dumped reentrant | UNKNOWN (only `LIST-REENTRANT` answers) | UNKNOWN |
| 4 MB memory, ND-100/CX | stated by Ronny, not checked | - |

---

## 2. Overview - every NOTIS floppy in the archive that fits an ND-100

How the archive was searched: every product whose yaml mentions NOTIS (60 products), plus every floppy whose
volume name or file names contain NOTIS, 93 floppy records in all [ARCHIVE]. All images named below were
unpacked into a scratch folder and their md5 matched the catalog [ARCHIVE + check].

"SD" = single density (image is 315392 bytes, 154 pages). "DD" = double density (1261568 bytes, 616 pages, same size
as the test machine's `FLOPPY.IMG`), "DD640" = 1310720 bytes, 640 pages [ARCHIVE]. Language code in the volume
name: NO Norwegian, EN English, SW Swedish, XX = same for all languages. The PD sheet confirms the meaning of XX:
the Norwegian and the English list of the M07 revision both name the same XX floppies
(`10079M07-XX-1S`, `-2S`, `-3S`, `-1D`) [PD, `10079M07_NOTIS-WP_for_ND-100.md`, "Revision M07 is delivered on
the following diskettes"].

| # | Product (ND no.) | Version | Language and evidence | Floppies in set (volume name, md5) | Needs (install description) | Norwegian / English both? |
|---|---|---|---|---|---|---|
| 1 | NOTIS-WP + NOTIS-TF text formatter, ND-100 (ND-10079) | **M08** | Norwegian: volume `-NO-`, files `WP-MAIN-NO-M08`, `NOTIS-WP-NO-M06:HELP` | 7 SD: `10079M08-XX-1S` ff060602701c7ad4b598034095a4f809, `-XX-2S` 420c29d708e0b937b6422c7fe97b2d4a, `-XX-3S` b01034fd40877965be1db08acc27369c, `10079M08-NO-1S` b77fa9c246f222fa45f86317f6f0a26c, `-NO-2S` 5afb6f9d658445c3ca53a43d1aa02433, `-NO-3S` 737358acd6805a0d889521a0893e1137, `-NO-4S` a34ba51ce14eb2e4e78b11c9fd1dc149 | No PD for M08 in this repository (UNKNOWN). Installer file is byte-identical to the M07 one (md5 3a6401d1f457540938b4cd674cbcf400) [FLOPPY] | NO only for M08 (no EN M08 floppy) |
| 2 | same | **M07** | Norwegian | 7 SD: `10079M07-XX-1S` cc897a69c6693b64bfd5723cb611d58b, `-XX-2S` 64c4e685863f4db5c528c15b5383ea21, `-XX-3S` 52dfb5fa7ec36d58f57a26773b352180, `10079M07-NO-1S` 62caae43d67b7bfedb18bf17dc079e0d, `-NO-2S` 1be01d4de7bbfc2fb0aef61691ec37d5, `-NO-3S` b19a430e79c8c7c0178ab09a8527ad5b, `-NO-4S` df7fe893cf47c3236757e36f3974cd56 | **SINTRAN III version I or newer** (the sheet says "1", OCR of "I"; the same sheet's first page says "SIN III >= I"); memory 250 Kb + (50-80) Kb per user for 1-5 users, +100 Kb if TF is used; SYSTEM 159 pages / 12 files, NOTIS user 340 pages / 9 files, program user 459 pages / 7 files; 6 segments (+2 per extra language), 519 segment-file pages; terminals must use XON/XOFF; SINTRAN I needs revision level 610; ND-616CN printer needs SINTRAN K [PD, pages 22-23, 29-30, 40] | EN M07 exists as **2 DD**: `10079M07-XX-1D` 0789cdf1ed3133ea4341ab82ee7391be (a second copy 1cac21307752c17355260b54ebf12e43 has the same installer md5) plus `10079M07-EN-1D` 13cb80da9d6aea64801e664d00761ff0 (DD640). English single-density `-EN-1S..4S` are **not** in the archive |
| 3 | same | M05 | Norwegian (`10079M05-NO-1D`), English (`-EN-1D`) | 2 DD each: `10079M05-XX-1D` d0ec36d09bbd84367c1b5e44bcfffb8a + `10079M05-NO-1D` f5eae5c20b16ec714ea22cfb1c0341d8 (or `-EN-1D` e16f390cae360a85fe2c6c4702a1a664) | SINTRAN I or newer [PD, M05 sheet line 852]; installer is `INST-WP-100-M02` | both exist; the only **Norwegian double-density** set |
| 4 | NOTIS-WP-N for ND-100 (ND-210079) | **N08** | Norwegian: `-NO-`, files `WP-EKS-*-NO-N04`, `NOTIS-WP-NO-N05:HELP` | 4 DD: `210079N08-NO-01D` d8f2c92ed49cbb34a9e1e2f9f3613559, `-NO-02D` 381c04cb707278dc16f7eedbbb4dfa34, `210079N08-XX-01D` 24add3d48b5362c146c72892dc999101 (DD640), `-XX-02D` 2a58aaf504f87bb02e235a4e9e59145c (DD640) | PD exists only for N07 (dated 87.11.02): **SIN III J, or K with patch file >= 3300 (4000 if remote)**; User Environment >= B; UE error message file revision C05 or newer (a C06/C07 kit is on the `-02D` floppy); 500 segment-file pages, 9 segments; 275/305/514 pages for SYSTEM/NOTIS/program user [PD, `210079N_NOTIS-WP_for_ND-100.md` pages 23-24]. SINTRAN M is outside the stated range (UNKNOWN whether it works) | N08: NO and SW exist; **EN only as N07**: `210079N07-EN-01D` f867eb2b96ee4a038aa242b760375568, `-EN-02D` 7f6ecba58f7a8be54d3ffb5b3ef85efa, `210079N07-XX-01D` 64c99e2979af5aa074cfae82dfa74927, `-XX-02D` 189a3326f21ac82b92a1cb67258a45a5 (all DD) |
| 5 | same | N08 Swedish | Swedish (`-SW-`) | 4: `210079N08-SW-01D` 625032b55a340f53755ed1c5722911a6, `-SW-02D` 228ca540eb48eb12a4e9afc5fb8059e8 + the same two XX floppies | as row 4 | - |
| 6 | NOTIS-WP, older | L00/L01 | Norwegian (`10079L00-NO-1`, `-NO-2`); the other two are language-free | 4 SD: `10079L01-1` 94431c610794510a56387f8e3ee35767 (installer `INST-WP-100-L01:COM`), `10079L00-2` d8e7cffc020103c6c8c4ea0aaecfa731 (volume name has no language code), `10079L00-NO-1` d755d0bc3c5ef2f29e4d7420f569984e, `10079L00-NO-2` bce8af07920054b35b5a9bdb86b67c91 | no PD for L in this repository (UNKNOWN) | - |
| 7 | NOTIS-WP, loose Swedish floppies (no product id) | I and K | Swedish: file names `-SWE-` | `ND-10079K-SWE-1` 2e8b3e9cb2ca8e064a7f9e73013c2399, `ND-10079K-SWE-2` 24572762e2b5ed3a1c75a8c7a087e685, `GODIS-2` 04e93155bee9a5ff45959693ae0a354f | no installer on them [FLOPPY]; not a usable set | Swedish only |
| 8 | NOTIS-CALC, ND-100 (ND-10530) | **B00** | one floppy holds both: `NOTIS-CALC-N-B00:HELP` (Norwegian) and `NOTIS-CALC-E-B00:HELP` (English) | 1 SD: `ND-10530B` 66f9a14c35c1322d3f1786de800a8356 (also a loose `NOTIS-CALC` 558515a9b080cef9fb42e3f67424c96a with `NOTIS-CALC:PROG`, `:HELP`, `:TEXT`, version unknown) | the floppy's own mode files: SINTRAN **H or earlier** or **I or later** variants [FLOPPY]. The only PD found is for **D** (`ND-210530-04-EN.md`: SINTRAN III > I, SYSTEM 137 pages / 4 files, UTILITY 174 pages / 2 files, 2 segments); D files are not in the archive | NO + EN on the same floppy |
| 9 | NOTIS-BG business graphics, ND-100, 48-bit float (ND-10724) | B04 (disk 1), B03 (disks 2, 3) | English: `10724B04-EN-01D`. The PD lists a Norwegian `10724B00-NO-1`; it is **not** in the archive | 3 DD: `10724B04-EN-01D` 37f576820d5f4f1c3f18fc6c70656770, `10724B03-XX-02D` bce578118a06c8ee7d200d139cd616d4, `10724B03-XX-03D` d9e0b34c58a454f3a59d98604dfd4390 | SIN III VS >= I, floating format 48 bit [PD `ND-10724-2-EN.md` lines 31-35; installer text "demands SINTRAN version I or later" FLOPPY]; the 32-bit BG (ND-10758, ND-210758) has no floppy in the archive | EN only |
| 10 | NOTIS-DS document storage, ND-100 (ND-210691) | **D04** (DD), D03 (SD) | Norwegian: `210691D04-NO-01D`; files `NOTIS-DS-NO-D04`. No English D floppy for ND-100 | 3 DD: `210691D04-NO-01D` 6c63dc47a88af1bc62b484646245e825, `210691D04-XX-01D` 73abcb7e552e5690afdfc0771a2b8fd0, `210691D04-XX-02D` fd9493465927bf7e4f1207fc9ae076f4. D03 is 9 SD (3 NO + 6 XX), md5 list in section 9 | **SINTRAN K or later; User Environment B or later** [PI `ND-210691-A2-EN.md` lines 100-105]. The installer macro itself tests for J or later [FLOPPY]. The only PD in the repository is for **C** (`210691C_NOTIS-DS_for_ND-100.md`: J, patch >= 4000) | NO only for D |
| 11 | NOTIS-DS + NOTIS-ID for Butterfly-110 (ND-211093) | A00 (DS C01, ID B01) | English: `-EN-` | 2 DD: `211093A00-EN-01D` 1beee8d40ec4a552d395dcd725bb85d3, `211093A00-EN-02D` 9c21d47ca710d83a41a12b3069ad8f14 (DD640) | read from the installer data: SINTRAN **J** or later; BACKUP-SYSTEM must be dumped reentrant; SYSTEM 140 pages / 4 files, NOTIS user 530 pages / 10 files; 515 contiguous segment-file pages; 6 free segments [FLOPPY, `IN-DS-ID-EN-A00:INIT`]. The archive product page for ND-211093 has no name or description; the name "NOTIS-DS/ID for BUTTERFLY-110" is the text in that INIT file | EN only |
| 12 | NOTIS-RG report generator, ND-100 (ND-10193) | B00 (one floppy) | English: `10193B00-EN-0` | `10193B00-EN-0` 9b0d87dcc08af2f0bf69e02ef16bad65 holds the installer and `NOTIS-RG1-EN-B:PROG`; `ND-10193A-PART2` e837d1ddd700511bb2898cd649a3558c and `ND-10193A-PART3` 46cdb23aceae060ef66fff65705ea17a are version **A** | installer: SINTRAN I or later [FLOPPY]. PD in repository is for C (I, J, K). Whether the B set is complete: UNKNOWN (the installer asks for floppies `10193B00-EN-<n>`; only `-0` is in the archive) | EN only |
| 13 | NOTIS-IR information retrieval, ND-100 (ND-10152) | E04 / E02 / E03 | NOR, ENG, SWE and FIN screen tables are separate files (`IR-VTM-NOR-E02` and so on) | 6 SD: `10152E04-1` 587d263e7dd41ce98c2d2d27fbdcd591 (installer `INST-IR-100-E04:COM`), `10152E02-2` f011a50ba17be22ff6e749c7678934a2, `-3` fed064f1957ab1287ece50925e414785, `-4` 49276220213f8fbccdde863b8fd5b0b3, `-5` 0960b9276ffa5c1815743f859df655fb, `10152E03-6` 8b0d19e4ca0897f92cf7598f156ebb48. A version D set (4 + 3 floppies) and a Swedish G03 set (2 DD640) also exist | no PD in the repository; the product sheet only says "SINTRAN III/VS" [PI `ND-10152-A2-EN.md` line 228] | languages chosen at install |
| 14 | NOTIS-ENCRYPT, ND-100 (ND-211004) | A01 | Norwegian: `211004A01-NO-01D`, file `NOTIS-ENCR-NO-A0:PROG` | 1 DD: `211004A01-NO-01D` 215e1892756481efe87945febe882f5c | SINTRAN III version J or later; one program of 31 pages [PI `ND-211004-A1-EN.md` "Requirements"] | NO only |

Not for the ND-100 (floppies exist, but ND-500 or ND-5000 only): NOTIS-BG for ND-500 (`10793C02-EN-01D`,
`210793C01-EN-02D`), NOTIS-RG for ND-500 (`210528D10-SW-01D`), NOTIS-RP (`211066D10-SW-01D`, `-02D`), NOTIS-DS for
ND-500 (`210794B00-EN-01D`, `-02D`, both have an empty file list). Products named NOTIS with **no floppy at all**
in the archive: ID for ND-500/5000 (ND-210792), CALC for ND-500 (ND-210716), DE (ND-211011, ND-211015), DRAW
(ND-211016, ND-211019), PM/Personal Manager (ND-211053, ND-211054), MAIL (ND-211286 and relatives), DM, DH, PRO,
SPELL, TELETEX, DISOSS bridge, ENCRYPT for anything but A01, and the PC-NOTIS family [ARCHIVE `products/*.yaml`,
`catalog/floppies.json`].

Two errors in the archive links, found while reading:

1. `products/ND-210079.yaml` lists `ND-895045-1A-EN` as the installation description of NOTIS-WP for ND-100. That
   document is the program description of **NOTIS-DS for ND-500/5000 (210794D)**, not of WP [PD, page 1 of
   `ND-895045-1A-EN.md`]. The real N sheet is `210079N_NOTIS-WP_for_ND-100.md` in the manual folder.
2. `products/ND-10079.yaml` links `ND-10079-B2-EN`, which describes the early TED-WP text editor (volume 10079 B
   product information), not the M revision.

### Recommendation

| Product | Take | Why |
|---|---|---|
| Word processor + text formatter | **Row 2, 10079M07 Norwegian (7 SD)** first; row 1 (M08) is the later revision of the same product | M07 is the only Norwegian revision that has a program description in this repository, with SINTRAN I or newer as the requirement (the target is M). M08 uses the same installer file (same md5), so the procedure is the same, but no sheet describes what changed [INF]. N08 Norwegian is newer, but its sheet names SINTRAN J or K and needs User Environment, so it is a second step. |
| Spreadsheet | Row 8, CALC B00, the Norwegian help file | The only CALC version in the archive; Norwegian and English are on one floppy |
| Business graphics | Row 9 (English) | Only language available |
| Document storage / mail | Row 10 (Norwegian D04) for DS alone; row 11 (English) if ID mail is wanted | Row 10 needs User Environment, which is a separate install |
| Encryption | Row 14 | Small, Norwegian, one floppy |
| Not yet | Rows 12, 13 | Sets look incomplete or have no sheet |

Single-density floppies: all Norwegian M-revision sets are single density. Whether the emulator's floppy unit
can read an SD image (315392 bytes) is **UNKNOWN** (test E1 in section 8). If it cannot, the Norwegian choice
falls back to M05 on two DD floppies (older), or the files are copied into the image from outside
(section 6), which does not need the floppy unit at all.

---

## 3. Order of installation (dependencies read from the sheets)

```mermaid
flowchart TD
    A["SINTRAN III M running<br/>users SYSTEM, BPUN-FILES, SCRATCH"]:::blue
    B["Create user NOTIS<br/>(about 400 pages)"]:::teal
    C["NOTIS-WP M + NOTIS-TF<br/>10079M, Norwegian"]:::green
    D["NOTIS-CALC B00"]:::green
    E["NOTIS-BG B04 (48 bit)"]:::green
    F["User Environment<br/>210518 (needed by N and DS)"]:::orange
    G["NOTIS-DS D04<br/>or DS/ID 211093"]:::purple
    H["NOTIS-WP N08<br/>(optional, second step)"]:::purple
    I["NOTIS-ENCRYPT A01"]:::green
    A --> B --> C
    B --> D
    B --> E
    A --> F --> G --> H
    C --> I
    classDef blue fill:#E3F2FD,stroke:#0D47A1,color:#000000
    classDef teal fill:#E0F7FA,stroke:#00838F,color:#000000
    classDef green fill:#E8F5E9,stroke:#2E7D32,color:#000000
    classDef purple fill:#F3E5F5,stroke:#7B1FA2,color:#000000
    classDef orange fill:#FFF3E0,stroke:#E65100,color:#000000
```

Why this order:

- WP M, CALC and BG ask for nothing besides SINTRAN I or later and disk space [PD, FLOPPY]. They can go first.
- DS D needs User Environment B or later [PI]. The User Environment floppies are in the archive (ND-210518, versions
  C01, C02, C03) but their installation is a product of its own and is not covered here.
- WP N needs User Environment and (to store documents in drawers) DS C02 or later [PD N sheet, "Additional
  Products" and "Changed prerequisites"].
- ENCRYPT: the N sheet says that if WP N uses encryption, "only NOTIS-ENCRYPT for ND-100 can be used" [PD]. Whether
  WP M works with it is UNKNOWN.

---

## 4. NOTIS-WP M (with NOTIS-TF) - step by step

Taken from the M07 sheet (section 5 "Installation procedure", `10079M07_NOTIS-WP_for_ND-100.md`) and from the
macro text inside `INST-WP-100-M04:PROG` [FLOPPY]. The same steps with the same installer apply to M08 [INF].

### 4.1 Before

1. Free space on the target (section 1): SYSTEM needs 159 pages and 12 files, program user (BPUN-FILES is the
   default) 459 pages and 7 files, user NOTIS 340 pages and 9 files [PD]. The installer's own numbers differ a
   little because it counts what it has already used [PD, page 5.1].
2. Create user NOTIS with at least 400 pages. UNKNOWN whether the installer creates it itself; it asks "Please
   specify the user for the WP error, help, init files (default: NOTIS)" and complains "illegal user name" if the
   user is missing [FLOPPY].
3. If friend access is used between the users, it must be RWACD, "otherwise the installation procedure will
   fail" [PD, software information report 20].
4. Segments: the installer text counts 5 segments + 2 per language = 7 for one language and 294 pages + the
   language share [FLOPPY: `SEGS == 5`, `LNG_SEGS == 2`, `SEG_PAGES == 294`], while the PD sheet says "6 segments
   plus two for each additional language" and "519 pages plus 237 for each additional language" [PD page 30].
   **The two sources disagree.** Ask RT-LOADER for free segments first (test E3). The PD also warns that the
   numbers in the sheet are decimal, but the RT-LOADER prints octal [PD, report 20].
5. Terminals must use XON/XOFF [PD report 20].

### 4.2 Typed commands

Log in as user SYSTEM, with User Environment turned off on the terminal (the sheet says "Disable USER
ENVIRONMENT") [PD]:

```
ENTER-DIRECTORY 10079M,FLOPPY-DISC-1,0
(10079M:FLOPPY-USER)INST-WP-100-M
```

The sheet writes the first line as `@ENTER-DIRECTORY <10079M>,F,<floppy unit>`, and the floppy name is an
abbreviation of the volume name (`10079M07-XX-1S`). Whether SINTRAN accepts the short form for the volume names in
the archive is UNKNOWN (test E2).

The installer then asks, in this order [FLOPPY]:

1. "TERMINAL-STATUS (T), CONTINUE (CR) or ABORT (A)" - nobody else may be using WP M.
2. I (install), R (revision) or M (modify) - the sheet says answer **I** [PD report 20].
3. Languages - type `NORWEGIAN` (names can be shortened, several are separated by commas).
4. User for the program files (default BPUN-FILES) and user for error, help and init files (default NOTIS).
5. Change level 1, 2 or 3 for the setting questions (default 1 = no change; the default values are in the PD
   table: expand mode, alternative delete, fetch INIT, justify, storage format 7, terminal type 93, and so on).
6. It asks for the next floppy by name (`10079M-XX-2S`, `10079M-XX-3S`, `10079M-NO-1S` ... `10079M-NO-4S` for
   single density; two floppies only for double density) and enters each one itself with
   `ENTER-DIRECTORY <name>,FLOPPY-DISC-<n>,<unit>` [FLOPPY]. Typing `/` followed by a command at the "insert
   floppy" question runs that command [FLOPPY, same macro in the N installer].

What the installer does by itself [FLOPPY, `INST-WP-100-M04:PROG` macro text]:

| Step | Detail |
|---|---|
| Copy to SYSTEM | `WP-PRINTERS-L:SYMB`, `DDBTABLES-E:VTM` (public R, friend R, own RWACD). If an older copy exists the new file gets type `:NEW`, as the PD also says (section 4.8, 4.9) |
| Copy to NOTIS | `TF-LIB-COMPRESS:PROG`; per language: `LANGUAGE-DEP-NO:LDEP`, the demo files `NYE-FUNK-WP-NO-M` (`:STXT`, `:BDT`, `:TEXT`), `NOTIS-WP-NO-M:HELP` (see 6.2), `NOTIS-TF-NO-M:LIB`, `NOTIS-WP-NO-M:INIT`, `NOTIS-WP-NO-M:ERR`, `TAB-HY-NO-J:HBRF` |
| Copy to program user | `WP-EDITOR-M`, `WP-CMD-M`, `WP-PRM-M`, `WP-HYPH-M`, `WP-UTIL-M` (`:PROG`); per language `WP-MAIN-NO-M:PROG`, `NOTIS-TF-NO-M:PROG` |
| Write the dump file | `WP-100-DUMP-M:MODE` in the program user's area |
| Run it with `@MODE <dump file>,,` | log goes to `(SYSTEM)WP-100-DUMP-M:LOG` |
| Start WP once | `@SET-TERMINAL-TYPE,,<terminal type>`, then an initialising run ("hard copy terminals will not behave well") |

The commands inside the dump file are, for language NO [FLOPPY]:

```
@SCHEDULE 503B
@DELETE-REENTRANT NOTIS-WP-NO-M
@SCHEDULE 503B
@RT-LOADER Clearing WPNOM segment
CLEAR-SEGMENT WPNOM
YES
YES
DELETE-SEGMENT-NAME WPNOM
EXIT
@SCHEDULE 503B
@DUMP-PROGRAM-REENTRANT NOTIS-WP-NO-M (BPUN-FILES)WP-MAIN-NO-M WPNOM
```

The same block is written for `NOTIS-TF-NO-M` (segment `TFNOM`, file `NOTIS-TF-NO-M`), and then, with
`@LOAD-REENTRANT-SEGMENT (BPUN-FILES)<file> <segment>` instead of the dump command, for `WP-PRM-M` (segment
WPPRMM), `WP-HYPH-M` (WPHYPHM), `WP-UTIL-M` (WPUTILM), `WP-CMD-M` (WPCMDM) and `WP-EDITOR-M` (WPEDITM). The
segment names with `NOM` are worked out from the pattern `WP<language code>M` in the macro [INF]. What
`@SCHEDULE 503B` does is not explained in any file read (UNKNOWN).

### 4.3 After

1. Check `(SYSTEM)WP-100-DUMP-M:LOG`, then `LIST-REENTRANT NOTIS-WP-NO-M` and `LIST-REENTRANT NOTIS-TF-NO-M`.
2. Put `@MODE (BPUN-FILES)WP-100-DUMP-M:MODE,,` into the HENT-MODE file so the subsystem is rebuilt after a cold
   start [installer text; the N sheet says the same for N]. The target has **no** HENT-MODE:MODE (section 1), so
   what rebuilds the segments there is UNKNOWN (test E4).
3. Leftover files on SYSTEM: the macro names `(SYSTEM)INSTALL-WP-M:TEMP`, `(SYSTEM)WP-100-INSTALL-M:LOG` and
   `(SYSTEM)WP-100-DUMP-M:LOG`. Read the logs before deleting anything.
4. Start it: `NOTIS-WP` (the name is the one given to `DUMP-PROGRAM-REENTRANT`; for NO the macro uses
   `NOTIS-WP-NO-M`; the short name a user types is UNKNOWN).

---

## 5. The other ND-100 products - what the floppies say

### 5.1 NOTIS-CALC B00 (floppy `ND-10530B`) [FLOPPY mode files, decoded]

The floppy holds five mode files [FLOPPY, decoded with ndtool and bit 7 cleared]. Their text, as it stands on
the floppy (each line starts with `@`, because these are mode files):

`INST-NC-NOR-B00:MODE` (Norwegian help file):

```
@Delete-file Notis-Calc--B:help
@Delete-file Convert-A-to-B:prog
@Copy-file "Ddbtables-D-C:vtm" (ND-:FLOPPY-USER)Ddbtables-D-C:vtm
@Copy-File "Convert-A-to-B:prog" (ND-:FLOPPY-USER)Convert-A-to-B:prog
@Copy-File "Notis-Calc-N-B00:help" (ND-:FLOPPY-USER)Notis-Calc-N-B00:help
```

`INST-100NC-I-B00:MODE` (program, SINTRAN I or later):

```
@Delete-file Notis-Calc-B:prog
@Delete-Reentrant Notis-Calc-B
@Dump-Prog-Reent Notis-Calc-B00 (ND-10530B:FLOPPY-USER)Notis-Calc-B00
```

`INST-NC-ENG-B00:MODE` is the same as the Norwegian one with `Notis-Calc-E-B00:help`. `INST-100NC-H-B00:MODE` (H or
earlier) copies the program with `@Copy-File` and uses `@Ditap` and `@Dump-Reentrant Notis-Calc-B00 0 0 Notis-Calc-B00`.
`INST-100NC-P-B00:MODE` copies the program as a plain `:PROG` file without the reentrant dump.

Notes:

- The floppy name in the Norwegian and English files is written `(ND-:FLOPPY-USER)`, the I file has
  `(ND-10530B:FLOPPY-USER)`. The `--B` in `Notis-Calc--B:help` looks like a typo for `-N-B` or `-E-B`; the file on the
  floppy is `NOTIS-CALC-N-B00:HELP`. Both are as read; whether the abbreviation matches is UNKNOWN.
- The commands are applied after `ENTER-DIRECTORY ND-10530B,FLOPPY-DISC-1,0` [INF: no file says so].
- The `Delete-file` lines fail harmlessly on a machine that has no earlier CALC [INF].
- These files were read, not run. Which user runs them: the sheet for version D says SYSTEM and UTILITY receive the
  files [PD D]; for B it is UNKNOWN.

### 5.2 NOTIS-BG B04 (48 bit, English)

Installer: `(10724B04-EN-01D:FLOPPY-USER)` file `INST-BG148-B04:COM` with `XCOM:PROG` (the sheet: "the installation job
resides on diskette 10724B00-EN-1"; start it from the first floppy) [PD `ND-10724-2-EN.md` Instruction 5]. It
checks SINTRAN I or later, asks for a language and a user for the BRF files, checks free pages on SYSTEM, the BRF
user and NOTIS, checks segment number and segment file space (172 octal pages on one segment file), copies plot
examples and drivers (`BG-DRIV01..15`), loads and dumps the system, and creates `BG-LOAD:LOGG` and `BG-DUMP:LOGG` on
SYSTEM, which are not to be deleted [FLOPPY, PD]. Plotter and printer devices must be defined in `BG-PRINTERS`
afterwards [PD].

### 5.3 NOTIS-DS D04 (Norwegian) and DS/ID A00 (English)

Both installers are XCOM macros started from the first floppy: `INSTALL-DS-D:PROG` (D04) with `DS-INSTALL-D:XCOM`,
and `IN-DS-ID-EN-A00:PROG` (211093) [FLOPPY]. For D the older C sheet says:

```
ENTER-DIRECTORY 210691C FLOPPY-DISC-1 0
(210691C:FLOPPY-USER)INSTALL-DS-C
```

Only the C names are in the sheet [PD C]; for D04 the name would be `210691D04...` and `INSTALL-DS-D` [INF].
Default users are NOTIS and NOTIS-DS; XMSG, if running, needs `XMSG-COMMAND` to define the document server
(`*DSSYSTEM`) with the system number from `LIST-TITLE` [PD C sections 3, 5]. The database files are ISAM files
(`DS-DB-DOCUMENTS:ISAM`, `DS-DB-TEXTS:ISAM`, `DS-DB-NAMES:ISAM`), created by the installer [FLOPPY]. The sheet
warns not to copy the database with BACKUP-SYSTEM but with `DS-SERVICE ... TAKE-BACKUP` [PD C].
Needs: 634 segment-file pages and 150 pages of error-message file for a D install [FLOPPY: `NEEDSEG==634`,
`NERR==150`; D for ND-100 also 180 + 300 pages for the DS and backup segments].
The DS/ID installer has five modules that must be run in order (1 and 2 any time, 3 needs 1, 4 needs 3 and the
message "The environment is OK", 5 last) [FLOPPY help text].

### 5.4 NOTIS-ENCRYPT A01

`INST-ENCRYPT-A01:PROG` copies `NOTIS-ENCR-NO-A0:PROG` to a user and asks for a language code (the floppy text:
"NOTIS-ENCRYPT is copied to this user ... NOTIS-ENCR-<ANS>-A0:PROG") [FLOPPY]. How it is dumped: UNKNOWN.

### 5.5 NOTIS-RG B and NOTIS-IR E

Both are XCOM macros (`INST-RG-EN-100:COM`, `INST-IR-100-E04:COM`) [FLOPPY]. RG B needs four separate contiguous
areas in the segment file (146 + 136 + 127 + 112 octal pages) and warns against users of RT/RG. IR E asks for the
BPUN user, languages, copies common and language files, installs IR-SERVICE and IR-UPDATE, makes and runs a load
and a dump mode file, and tells to put the dump file into DUMP-REENTRANT. Both need a closer reading before they
are used; not done yet.

---

## 6. What can be done from outside, and what must be typed on SINTRAN

### 6.1 The split

| Work | From outside with `ndtool` (emulator stopped, copy of the image first) | Typed on the running SINTRAN |
|---|---|---|
| Create users NOTIS (and quota) | `ndtool --useradd NOTIS 500 <image>` | `CREATE-USER` / `GIVE-USER-SPACE` possible instead |
| Copy files from the floppy images to users | yes: `ndtool -x` from the floppy image, then `ndtool --put <file> --dest <USER> <image>`; set access afterwards (`--put` leaves public access NONE, then `--chmod PUBLIC+R`) | `COPY-FILE` from the floppy unit, which the installer does by itself |
| Join the split help file | yes (see 6.2) | the installer's "continued" copy |
| `DUMP-PROGRAM-REENTRANT`, `LOAD-REENTRANT-SEGMENT`, RT-LOADER segment clearing | **no** - these change the segment table and the segment file while SINTRAN keeps its own copy in memory | yes, always |
| First run of WP (builds the INIT file, sets terminal type) | no | yes |
| HENT-MODE / LOAD-MODE lines | the file can be written from outside, but SINTRAN rebuilds its tables only when it runs the commands | yes |
| Starting the product, testing | no | yes |

Outside copying is optional: the installers do all the copying themselves from a mounted floppy. It is useful
only to save time or when the emulator cannot mount the single-density floppy (E1).

### 6.2 One trap: the help file is split over two floppies

For M07 and M08 Norwegian, `NOTIS-WP-NO-M06:HELP` is on floppy `-NO-3S` (146 pages, 299008 bytes) and again on
`-NO-4S` with the same length of 405504 bytes but only 52 pages stored. Checked on the extracted files: the first
146 pages of the `-NO-4S` file are all zero and pages 146 to 197 hold data, so the full file is the `-NO-3S` file
followed by bytes 299008 to 405503 of the `-NO-4S` file [checked on the images]. The installer copies the second
part with a "CONTINUED" flag [FLOPPY]. The English DD floppy and the Norwegian M05 DD floppy hold the whole file in
one piece.

### 6.3 Plan for automation (outline only, not written or run)

```
 1. Stop the emulator. Make a backup copy of WD0-TCP.IMG (name it with the date).
 2. Host side, once per floppy image:   ndtool -x -o <scratch>/<volume> <floppy image>
 3. Host side:   ndtool --useradd NOTIS 500 <image>   (check with ndtool -u)
 4. Host side:   ndtool --put ... --dest BPUN-FILES   for the 5 common PROG files + 2 language PROG files
                 ndtool --put ... --dest NOTIS        for HELP (joined), ERR, INIT, LIB, HBRF, LDEP, demo files, TF-LIB-COMPRESS
                 ndtool --put ... --dest SYSTEM       for WP-PRINTERS-L:SYMB, DDBTABLES-E:VTM
                 then --chmod so public has R on the PROG files
 5. ndtool --fsck <image>   must end with IMAGE VERDICT: CLEAN
 6. Start the emulator. Log in as SYSTEM over telnet.
 7. Telnet script (expect/send):
      RT-LOADER ... LIST-FREE-SEGMENTS          -> read the free segment numbers (octal)
      write the dump mode file with QED or COPY-FILE ...,TERM (section 4.2 text)
      MODE (BPUN-FILES)WP-100-DUMP-M:MODE,,
      LIST-REENTRANT NOTIS-WP-NO-M   -> expect a line with the name
 8. Add the MODE line to the boot chain (HENT-MODE or LOAD-MODE, see E4).
 9. Log in as a plain user, start NOTIS-WP, check the Norwegian help text.
```

The fully typed alternative (no step 2 to 5): use the floppy installer step by step as in section 4.2 and answer
its questions from a telnet script. Both need the single-density question (E1) answered first.

---

## 7. Where each file in this folder tree goes

- Product page for NOTIS-WP/TF: `ND-10079/README.md`
- Version page for the M revisions: `ND-10079/ND-10079M/README.md`

---

## 8. Open questions (UNKNOWN) and the test that answers each

| # | Question | Test |
|---|---|---|
| E1 | Does the emulator's floppy unit accept a single-density image (315392 bytes)? And a 640-page DD image (1310720 bytes)? | Attach `10079M07-XX-1S` (md5 cc897a69...) as the floppy and type `ENTER-DIRECTORY 10079M07-XX-1S,FLOPPY-DISC-1,0`, then `LIST-FILES`. Do the same with `10079M07-EN-1D` for the 640-page image. |
| E2 | Does SINTRAN accept the short directory names the installers use (`10079M`, `10079M-XX-2S`, `210079N-NO-02D`) for volumes whose full name has the revision in it (`10079M07-XX-2S`)? | Enter the floppy with the short name. If it answers "no such directory", use the full name, and for the macro use the `/` escape at "insert floppy" to set `DIRECTORY` first. |
| E3 | How many free segments and free contiguous segment-file pages does the target have? | `RT-LOADER`, then `LIST-FREE-SEGMENTS` and `DUMP-SEGFILE-BITMAP` (octal output). Need 7 segments and 294+ pages for one language (installer) or 6 and 519 (sheet). |
| E4 | What rebuilds reentrant subsystems on this machine after a cold start, since there is no `HENT-MODE:MODE`? | Read `LOAD-MODE:BATC` and the initial-command list (`LIST-INITIAL-COMMANDS`) on the running machine; do one cold start of a scratch copy and run `LIST-REENTRANT`. |
| E5 | Does NOTIS-WP M07/M08 run correctly on SINTRAN M? The sheet says "I or newer", written long before M existed. | Run the install on a copy of the image and start WP. Note any trap or illegal-instruction message. |
| E6 | Does the installer create user NOTIS if it is missing? | Run the installer on a copy without the user and read the answer to the "user for error, help, init files" question. |
| E7 | What does `@SCHEDULE 503B` do in the dump file? | Look it up in the SINTRAN reference manual; or run the file and watch the result. |
| E8 | Is User Environment installed on the target (needed by DS D and WP N)? Are BACKUP-SYSTEM, ISAM and SPRINT dumped? | `LIST-REENTRANT` on the running machine. |
| E9 | What changed from M07 to M08? | No sheet found. Compare file by file with `ndtool -x` on both sets (sizes already differ for `WP-PRM`, `WP-MAIN`, `DDBTABLES`, `WP-PRINTERS`). |
| E10 | Does the 48-bit NOTIS-BG work on this CPU, and is the 32-bit version needed? | Floating format of the emulated CPU: read from the machine; the 32-bit BG has no floppy in the archive. |
| E11 | Do the CALC B00 mode files work on SINTRAN M (written for H/I)? | Run `INST-100NC-I-B00:MODE` on a copy and start `NOTIS-CALC-B`. |
| E12 | Is the NOTIS-RG B set complete, and is there a Norwegian NOTIS-DS D for ND-100 in a different archive item? | Search the archive for `10193B00-EN-1`..; none found in `catalog/floppies.json` on 12-NOV-2026. |
| E13 | Name a user types to start the word processor after the M install, and whether the Norwegian screen texts need the Norwegian terminal type. | Try `NOTIS-WP`, `NOTIS-WP-NO-M`, `WP` after the install. |

---

## 9. Extra md5 list (floppies named above but not spelled out in the table)

| Volume | md5 |
|---|---|
| `210691D03-NO-01S` | 80a3b5c8c573da6fd942d3550c5dfbe9 |
| `210691D03-NO-02S` | b4b08e29297e3247ed22a12162a76ea9 |
| `210691D03-NO-03S` | 419e58daee82bf7089ae9a3fbe1572d8 |
| `210691D03-XX-01S` to `-06S` | f6f6511f1a437560a91ce7b11d37d622, 5bb6ff003ba785c4f0f453316f3391f4, ff79606c7c9841f47ef3f5cc77968505, a0cc3c70ef888e1dbd79cb3ba00b2ecf, 7ee150230ad5aa6581b2c12dd5b8cea5, d8bc1c74bc7fa48d77cbbd8bef4af902 |
| `10079M05-XX-1S` | 0e199029474204c79f5b29ba89513d00 |
| `10079M06-XX-1D` | e81b2cbdbcae347ab86fca3aa04d45a4 |
| `210152G03-SW-01D`, `-02D` | 6445376c282a1deb064cd4991553cbf1, be31a4ba8b7f0595eb1561141f069563 |
