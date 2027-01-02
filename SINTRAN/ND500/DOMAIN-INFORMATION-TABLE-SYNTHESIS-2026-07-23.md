# The domain information table (DIT) and the context block of the ND-500/5000

The two blocks in memory that hold the state of an ND-500 process: the domain information table, one for each domain, and the context block, one for each process. For each field the place in the manual, in the NDIX kernel and in the microcode is given, and where the bit "privileged instructions allowed" (PIA) comes from.

**Where it comes from.**

- Manual ND-05.009.4 EN, *ND-500 Reference Manual*, table 6 (`Reference-Manuals/`).
- The source of the NDIX kernel, Norsk Data's Unix for the ND-500, release 3: `machine/pcb.h` 3.7 (88/11/29), `machine/cxb.h` 3.6 (88/12/14), `machine/vm_machdep.c`.
- The B30 microcode (ND-5800), listing `microcode/MICRO-5800-B30.md` in the repository nd5000uc. Microword addresses are octal.

---

## 1. What the table is

One table of 256 bytes for each domain, at most 256 for a process. Together they make the **process segment**. The register CED (current executing domain) selects the table; the process segment is found through PS and the physical segment table. There is no register that holds the address of the table. NDIX calls it the
process control block, PCB ("Process Control Block (DIT) for ND-500").

## 2. The fields

| Byte | Octal | Size | Field | Name in NDIX |
|---|---|---|---|---|
| 0x00 | 0 | 64 | program capabilities, 32 of 2 bytes | `pcb_pc[32]` |
| 0x40 | 100 | 64 | data capabilities, 32 of 2 bytes | `pcb_dc[32]` |
| 0x80 | 200 | 1 | calling domain | `call_ce` |
| 0x81 | 201 | 1 | alternative of calling domain | `call_ca` |
| 0x83 | 203 | 4 | P of calling domain | `call_p` |
| 0x87 | 207 | 4 | B of calling domain | `call_b` |
| 0x8B | 213 | 1 | trapped domain | `trap_ce` |
| 0x8C | 214 | 1 | alternative of trapped domain | `trap_ca` |
| 0x8E | 216 | 8 | saved status register | `trap_st1`, `trap_st2` |
| 0x96 | 226 | 8 | own trap enable | `pcb_ote1`, `pcb_ote2` |
| 0x9E | 236 | 8 | child trap enable | `pcb_cte1`, `pcb_cte2` |
| 0xA6 | 246 | 8 | mother trap enable | `pcb_mte1`, `pcb_mte2` |
| 0xAE | 256 | 8 | trap enable modification mask | `pcb_temm1`, `pcb_temm2` |
| 0xB6 | 266 | 4 | trap handler address | `pcb_tha` |
| 0xBA | 272 | 1 | mother domain | `pcb_md` |
| 0xBB | 273 | 1 | inside trap handler | `pcb_ith` |
| 0xBC | 274 | 4 | top of stack | `pcb_tos` |
| 0xC0 | 300 | 4 | low limit | `pcb_ll` |
| 0xC4 | 304 | 4 | high limit | `pcb_hl` |
| **0xC8** | **310** | 1 | domain status; **bit 0 = PIA** | `pcb_pia` |
| 0xC9 | 311 | | not used by the hardware | `pcb_xxx[3]`, `pcb_cad` (0xCC), `pcb_ced` (0xCD) |

The manual and NDIX give the same places. The manual writes 4 bytes for the status register and each trap enable; NDIX and the distance between the fields show 8.

## 3. How the B30 microcode reads it

`CNTXTLOAD` -> `TRAPSET` (015057) -> `CED_TO_DIT` (012035) -> the reads at 015072-015102.

- `CED_TO_DIT` computes `DPA := 0x80 + CED * 256` (012043: `DPA := BM07 + Q`). The factor 256 comes from a doubling loop (012037-012042); it was also measured by running the microcode with other values of CED.
- So the address points at byte 0x80 of the table, `call_ce`.
- The reads are of the kind `RD,PHYS`, in the process segment.

| Microword | Offset in the microword | Byte in the table | Field |
|---|---|---|---|
| 015072 | 0x16 | 0x96 | own trap enable |
| 015073 | 0x3B | 0xBB | inside trap handler |
| 015074 | 0x26 | 0xA6 | mother trap enable |
| 015075 | 0x48 | 0xC8 | domain status; bit 0 = PIA |

It also reads 0x3C (top of stack, to SRF12), 0x40 and 0x44 (the limits).

Microwords 015100-015102 test bit 0 of the domain status and set or clear bit 1 of the macro status, which every privileged instruction checks. In the listing the offset 0x48 is printed as `ORCON=0x08 IX*2`; the two together are the number.

## 4. Who sets PIA

- **The manual:** "Privileged Instructions Allowed ... defined in the domain information table ... may not be changed by instructions."
- **NDIX:** the kernel sets it. `kpcbinit()` (`vm_machdep.c:120-168`) fills in the table of the kernel, domain 0 (`KDOM`), with `pcb_pia = 1`, and makes the "call" information ready for the return to the first user program: domain 1, P = 4, B = the top of the user stack. Then `dctsb` loads the new data.
- **SINTRAN:** not known. No SINTRAN code that writes a domain information table was found. SINTRAN has a number for it (`5DITN`, `5DITNO`), and a monitor function `SETDIT` that is commented out. The symbols `AUPIA` and `NUPIA` are paging and XMSG masks in the ND-100 and have nothing to do with it.
- At a cold start the microcode sets P = 4, PS = 1, DOM = ADOM = 1, PSTP = 0 as constants (`MACRO_STARTL`).

Without PIA in the table of its domain the swapper stops at its first privileged instruction (*emulator*).

## 5. The context block

256 bytes for each process (`struct cxb`), all fields 4 bytes:

| Byte | Name | | Byte | Name |
|---|---|---|---|---|
| 0x00 | `cx_p` | | 0x58 | `cx_tha` |
| 0x04 | `cx_l` | | 0x5C, 0x60 | `cx_ced`, `cx_cad` |
| 0x08 | `cx_b` | | 0x64, 0x68 | `cx_nu1`, `cx_nu2` |
| 0x0C | `cx_r` | | 0x6C, 0x70 | `cx_am11`, `cx_al11` |
| 0x10-0x1C | `cx_i1`-`cx_i4` | | 0x74, 0x78 | `cx_ote1`, `cx_ote2` |
| 0x20-0x2C | `cx_a1`-`cx_a4` | | 0x7C, 0x80 | `cx_cte1`, `cx_cte2` |
| 0x30-0x3C | `cx_e1`-`cx_e4` | | 0x84, 0x88 | `cx_mte1`, `cx_mte2` |
| 0x40, 0x44 | `cx_st1`, `cx_st2` | | 0x8C, 0x90 | `cx_temm1`, `cx_temm2` |
| 0x48 | `cx_ps` | | 0x94, 0x98 | `cx_mic1`, `cx_mic2` |
| 0x4C | `cx_tos` | | 0x9C-0xC0 | `cx_pmem[10]` |
| 0x50, 0x54 | `cx_ll`, `cx_hl` | | 0xC4-0xD4 | `cx_trapnum`, `cx_bsp`, `cx_trap_p`, `cx_info`, `cx_vaddr` |
| | | | 0xD8 | `cx_sftwbuffer[10]` |

- The fields from 0x94 on are for the classic ND-500 as NDIX uses it. An ND-5000 puts its trap information there; see [R2-VALIDATION-FROM-BUS-SESSION-2026-07-17.md](R2-VALIDATION-FROM-BUS-SESSION-2026-07-17.md) section 2.
- There are places for the top of stack, the limits, the trap handler and the trap enables, but `CNTXTLOAD` takes these from the domain information table.
- `CNTXMASK` = `0x1c3ffff` is the mask NDIX uses to save and load a context: it holds the ordinary registers and the status, not the trap enables.
- Bits of ST1 in NDIX: PIA 1, Z 5, C 6, S 7, K 8, O 9. Trap 33 (`T_IIC`) is the illegal-instruction trap that `dctsb` gives without PIA.

## 6. Also in NDIX

Calls from the ND-500 to the ND-100 (MON 600B): `FE_INIT`, `FE_IDEV`, `FE_OPEN`, `FE_CLOS`, `FE_READ`, `FE_WRIT`, `FE_DCTL`, `FE_EXIT`, `FE_ERRM` (`if.h`), with the packets `init_pkt` and `exit_pkt` and the devices disk, tape, terminal, clock, XMSG and others. The macros `htob(x) = x<<1` and `btoh(x) = x>>1` change between
ND-100 word addresses and ND-500 byte addresses. Page = 2048 bytes, segment = 128 MB. The 3022/5015 interface is not in the NDIX source. More: [NDIX-KERNEL-INTERFACE-EVIDENCE-2026-07-20.md](NDIX-KERNEL-INTERFACE-EVIDENCE-2026-07-20.md).
