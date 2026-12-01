<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# MAC (ND-100 assembler): files, install and state

MAC assembler for the ND-100 (MAC-1415C, MAC-1628C, FMAC-1408D, FMAC-1920C) (not known), ND-100, versions MAC-1415C, MAC-1628C, FMAC-1408D, FMAC-1920C.

The ND-100 assembler MAC in its 1-bank :PROG and :BPUN forms, and FMAC (the assembler of lane 2, FMAC-1408D). The nd-lang MAC writes BRF equal to the real MAC. The archive floppies that hold MAC-1415C (ND-10400A, 210400B00-XX-01D) also hold NPL and QED; which product those floppies are is not known here.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs, byte-equal**. nd100x --shell: MAC-1415C assembles from the terminal and from a file (`)9ASSM MONQL:MAC,,"MOBJ:BRF"` gives 000000 DIAGNOSTICS and a BRF byte-equal to lane 2's). The source must carry even parity in bit 7, else MAC reports ILL. CHARACTER, and must be wrapped as lane2-nd100.sh does ()9BEG, the text, )9END, )9EOF, )LINE, CR LF), else MAC reads past the end and stops with I/O-ERROR NO SUCH PAGE, on lane 2 too. Again byte-equal since nd100x 321b336 (the loader had put the program's last page, 177400B..177777B, into the page-table shadow memory). FMAC-1408D, copied with its whole last page (the rest of the disc page after the byte count), takes `"M5MACIMG:DATA"` at IMAGE-FILE and `)9ASSM MONRC:MAC,,"MONRC:BRF"`: 000000 DIAGNOSTICS and a BRF byte-equal to the one FMAC-1408D wrote on lane 2. FMAC-1920C is refused: the byte-count copy is one byte short of its last Bank 1 word. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md sections 3, 7, 12, 14, 17, 19. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. FMAC-1408D is the assembler of ND5000.IMG and is used for the lane-2 probes; MAC-1415C assembles there. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 7. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)MAC-1415C:PROG` | 28160 | `f679c564105b7f477cfc95180869e4dc` | binary | n/a | MAC, 1-bank program, start 177777B. |
| `(FLOPPY-USER)MAC-1415C:BPUN` | 28389 | `dd107d879dd86758d947aea1f5772f33` | binary | n/a | MAC as a :BPUN; the same bytes on three archive floppies and in BPUN-FILES on four disk images. |
| `(SYSTEM)MAC-1628C:PROG` | 28160 | `36ad1cef1c6da2d9a1f548bfd6bc6244` | binary | n/a | A later MAC, 1-bank program. |
| `(SYSTEM)FMAC-1408D:PROG` | 28791 | `521fdcbd39349cba18db3aebad2f7569` | binary | n/a | FMAC, the assembler on ND5000.IMG (lane 2). |
| `(SYSTEM)FMAC-1920C:PROG` | 28791 | `6fe5e92f08c9bcaac1614bce4ee3a3d6` | binary | n/a | A later FMAC; one byte short of its last word as stored. |

### Where each file comes from and where the shell has it

- `(SYSTEM)MAC-1415C:PROG`
  - from image: `c3/Tingo-HDD/raw/tingo_raw_debug.img`, as `SYSTEM/MAC-1415C:PROG`
  - shell root: not installed there
- `(FLOPPY-USER)MAC-1415C:BPUN`
  - from archive: `images/10d6c2c73db9101f9e8ff484917e8128/ND-10400A.img.gz`, volume `ND-10400A`, as `FLOPPY-USER/MAC-1415C:BPUN`
  - from archive: `images/9cb614a4585fba6cca25c2ca5d69381e/ND-disk-00078.img.gz`, volume `210400B00-XX-01D`, as `FLOPPY-USER/MAC-1415C:BPUN`
  - shell root: not installed there
- `(SYSTEM)MAC-1628C:PROG`
  - from image: `SI1.img`, as `SYSTEM/MAC-1628C:PROG`
  - shell root: not installed there
- `(SYSTEM)FMAC-1408D:PROG`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/FMAC-1408D:PROG`
  - shell root: not installed there
- `(SYSTEM)FMAC-1920C:PROG`
  - from image: `cv/BD.IMG`, as `SYSTEM/FMAC-1920C:PROG`
  - shell root: not installed there

## Install on SINTRAN III

How the installed :PROG copies were made from the :BPUN is not known (not recorded on any image).
The :PROG files used here are taken as they are installed on the disk images named below. DMAC-1915 is not a user program (SINTRAN
segment 7, called by the MACD command routine) and has no start address.

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/MAC-1415C:PROG' <ND images>/c3/Tingo-HDD/raw/tingo_raw_debug.img   # never -p on a :PROG
cp /tmp/ndl-x/MAC-1415C.PROG ~/ND100USERS/
```
`RUN-PROGRAM MAC-1415C` at the shell's `@` loads it from the root; files it opens are under
`SYSTEM/`. Sources go in with even parity in bit 7. FMAC: read the whole last page of the file, not
the byte count, or the last word loses its low byte.

## Manuals

- [ND-60.096.01 MAC Interactive Assembly and Debugging System User's Guide](../../../Reference-Manuals/ND-60.096.01%20MAC%20Interactive%20Assembly%20and%20Debugging%20System%20User's%20Guide.md)
- [ND-60.009.02 MACM Mac Mass Storage Assembler](../../../Reference-Manuals/ND-60.009.02%20MACM%20Mac%20Mass%20Storage%20Assembler.md)

## Known faults and open questions

- MAC-1415C and FMAC-1408D: start word 177777B holds 125377B, JMP I *-1 (P-relative, indirect), which jumps through 177776B; B is not used. Words 177400B..177777B are program words, so a loader must put them in memory, not in the page-table shadow memory.
- FMAC-1920C: 28791 bytes, one short of its last Bank 1 word; the shell loader refuses it. With the next byte of its last disc page it starts (inference that SINTRAN reads the whole page).
- MAC-1415C, MAC-1628C and FMAC copies on different images differ in bytes (1325.img has its own MAC-1628C); which differences matter is not known.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
