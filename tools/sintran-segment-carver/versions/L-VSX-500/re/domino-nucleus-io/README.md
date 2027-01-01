# DOMINO, NUCLEUS and the octobus driver in SINTRAN L07

The SINTRAN L07 host-side I/O stack toward octobus
device controllers (DOMINO SCSI, MF controllers, ND-5000 CPUs), read from the bytes. This page is the index.

Evidence: [V] = byte-verified (dd-reproduced anchors), [NPL-V] = NPL
logic (different revision), [I] = inference, [OPEN] = not known.
Most routines here are in **017-S3SMPIT = 026-S3IMPIT**
(byte-identical, cmp = 0 diffs), load base 032000B. The documents name the segment where it is another one.

## Files

| File | What |
|---|---|
| `BDIO-DOMINO-DRIVER-CARVE.md` | The in-kernel DOMINO block-I/O driver: STRBDIO/REBDIO/MBUILD/DCNVA annotated asm + pseudo-C. BDIO message in DOMDF=041064 (body at DSVER=041104B), fn 166B read (size 74B) / 167B write (70B) / 213B compare (70B), sent via NKWRI 043411 / NKSEN 042171, completion NKREC 043076 / NKREA 043375, HSTAT error ladder (-2 SINEC 1661, -4 SINEC 1662 + BDTMU retry). DCNVA: DOMINO byte addr = ((word_addr - (ADRZERO<<10dec)) << 1) \| bit31, self-modifying bias cache |
| `OCTOBUS-DRIVER-ROUTINES-CARVE.md` | SKICK/SIDEN (037254/037256), MBSEND (037425), OMBREAD (037660), XKICK500/LV12KICK (146526/146555), XRS5CPU/RS5CPU, 5OMBREAD (146756), CON5OMD, MFPREPARE (147300), CON5IDENT, 5MTRANS (143445), 5MRDTRANS - annotated asm + pseudo-C. MBSEND has NO IOXT (queues + fires level 13 P:=SOCTW); OMBREAD record = [0]=src station [1]=src OMD [2]=broadcast [3]=count +4 payload; MFPREPARE wire body 0E 01 <5OMDNO>; L07 SAMSON stations 70-77B |
| `NUCLEUS-PRIMITIVES-CARVE.md` | NKSEND/NKGETINFO/NCALL/NKWRI + NUCST: kernel structure byte layout (master block; 40B-word descriptors; port +20 = KICK DEST octobus station; kick table 14B-word entries KHEAD/KTAIL/KLOCK), NKSEND -> SKICK(kick 1 NUCKI) path, DKICK 044747 receive drain, MON 347B = SERVE 047072 (MCTAB), TSET opcode 140516 lock 070000B |
| `NUCLEUS-SEGMENTS-RECON.md` | Segments 104/105-NKSE (NUCLEUS server "C02 Sep 26 1988") + 106/107-NKNA (PLANC name server) |
| `CONKI-KICKENT-CARVE.md` | CONKI @040765. Incoming octobus KICK 1 dispatches to DKICK @044747 (NKINI -> CONKI(T=1, A=14B=PIL level 12, X=0, B=125144); receive chain 035555 -> 036047 KICKENT[frame & 17B] -> 036233 level-12 fire, P := mem[125143]). Kick args proven, receiver masks with 17B, dispatch codes 0-2/5/12B-14B mapped |
| `DOMDF-INITIALIZER-CARVE.md` | DOMDF initializer = FILSYS 006-S3FS pool/port module (QUINI @134206 lazy -> DLPRT/DSVER/DMSIDs via MON 347 fn 1/6; PDF.DRPRT via DOPPR @136352 = fn 3 open-port-by-NAME). The words DSVER+32..67 are a don't-care tail, not a header. Unit binding = named pool port + DXPOO/OPAIN. BDTMU/BDTMV are in the RPIT segment, not MPIT |
| `NKSE-SERVER-INTERIOR-CARVE.md` | Inside segment 105-S3INKSE. PLANC-compiled server (runtime lib 112xxx); doNuc dispatcher @037033 fns 1..14B (table dd-verified); fn 10B @047432 = descriptor create/provision (port +20 KICKDEST, +30 OWNID, same layout as the kernel's); ACONV/walker/allocators; NCALL wrappers. Backed by 6 a-nkse-105-*.txt listings |
| `PROMAN-AUTORUN-RECON.md` | PROMAN does NOT run at boot on the system read [V] (RT listing PASSIVE P=0; no PMA-* files on the pack; segments 120/121=PROMAN, 124/125=BOPCOM string-proven). DIOC stations 10B-13B get NO boot traffic. [OPEN]: command-processor server-start table (003-S3CP @0xbb60) with unknown consumer |
| `QUDF-ABPA2-PRODUCER-CARVE-2026-07-23.md` | The unit of DSTBL. `GAPFU 000744B` / `GAPFD 034006B` copy the ABSTrans media address (ABP21) into QUDF.ABPA2 VERBATIM (`LDD I,B 2 / STD ,X 17`), and the DOMINO `BDMTR` path skips the SMD `TOSECT` geometry conversion. So DSTBL is a LOGICAL 2KB-page/block index handed to the DIOC unchanged; disk byte offset = DSTBL*2048. [V driver path] |
| `BDIO-ADDRESS-MODEL-FINDINGS-2026-07-23.md` | The BDIO record IS an ABSTrans message (field map to ND-820023). Memory address DMYAD is window-relative once bit 31 is stripped (`mpmByte = mpmStart + (DMYAD & 0x7FFFFFFF)`; ADRZERO cancels). Media address DSTBL (ABP21) is a 2KB-page index [V path, I unit] |
| `a-*.txt` | Full annotated disassembly listings (EAs, resolved indirect pointers, labels) backing the NUCLEUS doc + the S0 carves (a-conki-040765.txt, a-domdf-init-006-s3fs.txt) |

## What is not known

- The sub-offsets of DRPRT/DLPRT, and the master-block offset of the freelist head (a runtime global, zero on disk).
- Full per-word maps of the NCALL and MON 347 requests and answers, and the connect-answer
  fields DIPOO/OPAIX/ARESZ.
- The fn 11B-14B worker bodies.
- ENKIC=047526 (N500-SYMBOLS, ACCP family) resolves in no carved
  overlay tried; callers in 007-S3DMAC, 130-CFT, 135-XFTRAD, 134-SNA3270.
- OMBREAD entry[-10..-12] counter semantics; helper 036765
  dispatch; MBSEND error 101426 site; WT12/NFUNC wake path internals.
- Controller-side firmware (PROMAN boot images, DOMINOS, PMA-SCSI-BDIO /
  PMA-ETH3-*) has not been found; only the manuals are known. What happens inside a DIOC is therefore not known beyond
  the host-visible contract.

Octobus messages: `SINTRAN\ND5000\SINTRAN-OCTOBUS-MESSAGE-CATALOG.md`. In L07, LN5DEST=77B and the 9FLER offsets are
LMREC+2/+3.
