# Reading the SINTRAN III L07 code: where things are, how a monitor call finds its worker, and the mistakes to avoid

An overview of what has been read in the carved SINTRAN III VSX/500 **L07** images: the folders, the monitor-call dispatch
(section 3a), the traps (section 3), and the main results with a pointer to the page that has the details. "Carved" means cut out of a
disc image into one file per memory segment. [V] = read in the bytes, [I] = inferred, [OPEN] = not known.

For the ND-500 side see [`ND500/ND500-STATUS-AND-INDEX.md`](ND500/ND500-STATUS-AND-INDEX.md): the evidence register,
the 5MPM message layout, and links to every ND-500 document.

---

## 0. Where things are

| What | Path |
|---|---|
| One folder per monitor call | `tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/` |
| List of all monitor calls, with worker address and folder | `tools/sintran-segment-carver/versions/L-VSX-500/re/MON-CALL-INDEX.md` |
| A monitor call followed step by step | `tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/GOLDEN-PATH.md` |
| Parameters of 31 little-known calls | `tools/sintran-segment-carver/versions/L-VSX-500/re/TASK-05-results.md` |
| Carved segments, all versions | `tools/sintran-segment-carver/versions/{K,L,M}-VSX-500/segments/` |
| Symbol tables per version | `SINTRAN/NPL-SOURCE/SYMBOLS/{K03,K05,L07,M06}/` |
| ND-500 subject docs | `SINTRAN/ND500/` |
| How to carve | `tools/sintran-segment-carver/EXTRACTING-SEGMENTS.md`, `EXTRACTING-RESIDENT-CODE.md` |

**The best example of a monitor-call folder is `317B-ExecuteCommand/`.** Some older folders still show a way to the worker that
does not exist (see section 3a).

---

## 1. What has been read

### 1.1 Monitor calls

`MCTAB` has a worker for 216 of the 256 ND-100 call numbers in L07. Not in `MCTAB`, although folders exist for them:
`155B`, `175B`, `176B`, `177B`, `324B`.

175B is a call for the site's own use. The table entries (MCTAB, TMCTAB, MPPTAB, GOTAB) and how to install a routine there:
`../Developer/MON/USER-DEFINED-MON-175B.md`.

### 1.2 Segments

About 60 segments are carved. Before writing that a routine or table is not in the images, look in all of them: an address that
makes no sense in one segment is often right in another (section 3, point 3). `003-S3CP` is the command processor (it also holds `UECOM`/`COMSB`/`UELOG`), and
`044-S3IDPIT` holds `MCTAB`.

### 1.3 ND-500 calls

**The handlers of 500B-515B, read in `026-S3IMPIT` (load `32000B`) and named by the symbol lists:**
`STAPR=140356B` (500B) · `NSTOP=140511B` (501B) · `NINST=141272B` / `XNINS=141277B` (503B) ·
`OSTRS=141205B` (504B) · `GERRC=141633B` (505B) · `5SIBM=141716B` (506B) · `SWMC=142153B` (510B) ·
`DVIO=141027B` (511B) · `A5XMS=142253B` (512B) · `B5XMS=142253B` (513B — **same body as 512B**) ·
`M5TMO=140563B` (514B, in `026-S3IMPIT`, load `32000B`) · `5MTRA=143445B` (515B).

**Not read in the bytes:** the table that leads from `MON 5xxB` to these handlers (the level-12 `GOSW` on `5CMNO-L12MIN`). The order of
500B-523B comes from the NPL source (`MP-P2-N500.NPL:1385-1390`), which is another revision than the carved bytes.

**400B-440B** have their own table in `030-S3SM5`, at word `040041B` + the call number (`MO400` = 131327B ... `MO440` = 137717B). All
of them are there, also `425B` (135154B), `426B` (135235B), `427B` (135341B), `436B` (136766B) and `437B` (137017B).

**The message fields** have their offsets in `SYMBOLS/L07/N500-SYMBOLS.SYMB.TXT`, under names cut to five characters: `MCNO` 13B, `SMCNO` 37B,
`FUNCV` 13B, `KFLIP` 11B, `NUMPA` 12B, `N5STA` 2. The status values are `MSGN500`=1, `WAITING`=2, `ANSWER`=3, `5ERANSWER`=4. All fields:
[`Emulator/ND500-MESSAGE-STRUCTURE-VERIFIED.md`](Emulator/ND500-MESSAGE-STRUCTURE-VERIFIED.md).

**ND-500 values from the symbol lists:** `MOCAL=1`, `TRAPC=2`, `5FMOC=3`; MICFU
`3STAR=23B`, `3MONC=24B`, `3TRAC=25B`, `3WMON=26B`, `3MONO=34B`, `33MON=46B`; `STOPR` at message
offset `000011B`; `TRAPN` at `000016B`; STOPREASON = bits 10-14 of `RSTA5`, mask `037000B`.

### 1.3a The ND-100 <-> ND-500 path

The full path `command -> thunk -> gateway -> MON 60 -> N500M 5IFUNC ->
FPT2ENTRY -> FUNCS[code] -> ND-500 op` is read in the bytes. The control store counts as loaded when
`RSTA5` STATUS bit 9 `5CLOST` is clear. Both sides:

- **ND-100 -> ND-500 (MON 60B / N500M worker):**
  `tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/60B-N500M/`
  — one folder per subfunction + the `5IFUNC` table + the call seen from both ends.
- **ND-500 system monitor (S3SM5 side):**
  `tools/sintran-segment-carver/versions/L-VSX-500/re/ND500-SYSTEM-MONITOR/`
  — the `FUNCS` operation table, the `3022` IOX driver + byte-validated register map, the
  control-store gate, the `5MPM` message + activation, the level-12 return path, and all
  `FUNCS` routine bodies.
- **All ND-500 pages:** `SINTRAN/ND500/ND500-STATUS-AND-INDEX.md`.

### 1.4 There is no "TAG code" protocol

Some texts describe a "TAG code" protocol between the ND-100 and the ND-500 (codes 8/9/16 = MonitorCall / PageFault / OperationComplete).
It exists neither in the ND hardware nor in SINTRAN. What is there is the 5MPM message handshake of section 1.3a.

### 1.4a The SCSI directory mount and the RDIV instruction

The mount's geometry check divides `(UHLIM/2)/divisor` with `RDIV` (141600). The quotient can be from 32768 to 65535, for example 61036 / 1. By the microcode that is no
overflow, and A and D are written. An emulator that takes it as an overflow and leaves A and D alone gives error 243B
before block 0 is read. See [`scsi-control-record-and-mount-math.md`](Devices/SCSI/scsi-control-record-and-mount-math.md) section 5.

### 1.5 File-name abbreviation matcher

The SINTRAN file-name subpart abbreviation/matching algorithm (used by OPEN/FOPEN and the whole
FILSYS name/list family). All of it:
`tools\sintran-segment-carver\versions\L-VSX-500\re\segments-ref\006-S3FS\FLPAR-MDEAB-FILENAME-RESOLVER-CARVE.md`.

Result: matching is **character-prefix** via one shared comparator **`COMPS @041552`** (supplied
string is a prefix of the stored string = match; exact match distinguished; `-`(55) = positional/
empty subpart that matches any value in that slot; `*`(52) = wildcard; `'`(47) = string terminator).
Each name class scanner (`GDIRI` dir, `GNAMI` name/device, `GOBJI` file) **counts** COMPS matches:
exact wins outright; else 0 -> "No such", 1 -> unique, >1 -> "Ambiguous". Verified file codes from
`GOBJI @056326`: **056** no-such / unique / **057** ambiguous (056576-056607). Callers use the
`SPUSH/SPOP` (003752/003776) reentrant-stack **multi-return skip-count** (`MIN ,B4`) convention.

Ambiguous-file is **057**, not `0111`. GOBJI also has a hash pre-filter; the deciding compare is COMPS, and it is a prefix match.

Not known: GOBJI hash-prefilter field layout (entry[42]/[44]); FLPAR descriptor output layout.

**The codes 0106-0114** come from the MDEAB `,B27` bit-tree and are the ACCESS-DENIED error
family (ND-60.050.06 p.286): 070 not-directory, 0106 not-write, 0110 not-write+append,
0111 **not-read**, 0112 not-R+W+common, 0113 not-R+W, 0114 not-R+common. `,B27` = requested
access mask, bit0..4 = R/W/A/C/D. GFIAC@057771 reads the granted side from file entry[43B]
(owner/friend/public select via GUSEN/GUSEI/RUSER/RUSEB) and returns `(access>>12B)&17B`.

**Names with `-`** (bytes 041624-041706): if the STORED
name ends before its next `-` while the supplied name still has a `-` subpart -> **NO MATCH**
(041624-041627, checked every skip iteration). A match that used a positional `-` can only be
**PREFIX**, never EXACT (041664->041666->041613). `,B12` = -(field width): budget exhaustion in
the main loop = EXACT (full-field equality); during a B-skip = NO MATCH. Field width is
caller-supplied (GNAMI passes `SAT 20` = 16 chars). GNAMI does a **LINEAR scan**
(`,B22 += 16B` = entry stride) and UNPACKS the stored name for COMPS.

### 1.6 The background logout loop, BLOGO

All of it: `SINTRAN\Devices\SCSI\CARVE-ANSWER-FS-RT-FLAG.md`. Read in
003-S3CP/013-S3SCP (identical copies):

- The main loop is **BLOGO @066663B** (background LOGOUT, SYMBOL-1-LIST),
  loop body 066671B; tail jumps to **XBLOG @041554B** (pointer cell 066754B = 041554B).
- The state flag is background-datafield word **,B -103**; complete writer sweep = 11 writers.
  1 <- login (CCCOM 061722B); 2 <- request posters (MODE 102677B, LOGDI 103001B);
  0 <- five sites ALL gated on flag==2/even; -1 <- BLOGO 066725B + abort path 067010B.
  **No -1 -> done writer exists**; -1 is the resting logged-out state. Re-runs are driven by
  the router **050045B-050053B** (flag 1 or -1 -> JMP I via ptr 050200B = BLOGO) on every
  activation.
- BLOGO gate-calls FILSYS **RLUSE @115020B** via inline-argument convention (JPL I through a
  pointer cell holding gate 016561B; next word = FILSYS target; inline args at 066734B /
  067005B / 067274B all = 115020B). RLUSE decrements user-entry word +25B once, NO zero
  guard (115057B-115066B); helper calls = TUSEN 053174B / RUSER 053246B / WUSER 053410B.
  RUSCN @106562B is the increment twin (106636B-106645B).
- The FILSYS symbol CHNUS has nothing to do with this loop: FILSYS symbols belong to 006-S3FS, and the loop bytes
  are not there.

### 1.7 MON 50B OPEN with a quoted file name

All of it: `SINTRAN\ND500\CARVE-ANSWER-OPEN-QUOTED-FILENAME.md`.
Read in 006-S3FS unless noted:

- `MCTAB[50B] = 103034B = OPFIL` (044-S3IDPIT; validated vs RDISK/MAGTP slots; slot 200B is 0
  in this build). Chain: OPFIL -> FCON@067002B -> FFILE@065144B -> **GCFIL@064670B**.
- **GCFIL** is the quote handler: first char '"' (test 064677B) -> strip-by-copy -> dispatch
  **CROBJ@063726B** (create); unquoted -> **GFILI@057173B** (lookup only, NO create path in
  its pointer pool). `NAME;"n"` -> **CRNEW@064410B**. No flag - routine dispatch.
- **CROBJ**: GOBJI error 056B/057B -> create (COBJE@061502B + CNEWV@063313B); lookup success
  T!=0 -> **error 076B "File already exists"** (064040B). Quoted = create ONLY if absent;
  existing quoted file is an ERROR, never truncate/overwrite/open-as-is.
- **Unquoted missing = 056B "No such file name" for EVERY access code** - write-open-creates
  does not exist in SINTRAN III. An emulator that creates the file is not doing what SINTRAN does.
- SEPUS@043100B skips one leading quote before `(USER)` (quote wraps the WHOLE spec);
  SEPFS@042622B treats any interior quote as error 021B.

### 1.8 Opening a file without a user name: own user first, then (SYSTEM)

All of it:
`tools\sintran-segment-carver\versions\L-VSX-500\re\segments-ref\006-S3FS\CARVE-ANSWER-UNQUALIFIED-OPEN-USER-SYSTEM-FALLBACK.md`.
Read in 006-S3FS:

- **An unqualified 50B OPEN does NOT search "current user only."** `GFILI@057173B` scans the
  caller's default directory first (filled by `GDEFD@055263B`), and on **56B "No such file name"**
  it walks the directory table via **`GDIRT@050124B`** and finally scans the **(SYSTEM)** directory
  via **`GSYSI@055540B`** (SYSTEM index resolved by NAME via `GMUSI@054527B`, not a hardcoded user
  number). `GFILI` calls `GOBJI@056326B` **twice**: first 057263B, again (under SYSTEM) 057443B.
- **The fallback is INTERNAL to the file system (GFILI in 006-S3FS), NOT the linker's job.** A caller
  does not prepend `(SYSTEM)`; SINTRAN does the second scan itself.
- **Gated by `,B40 == -1`** (057414B-057417B): if a user is named explicitly, `,B40 != -1` and the
  fallback is suppressed -> only that user's directory searched. [V structure; the exact SEPOB
  fallback is suppressed -> only that user's directory searched.
- `GFIAC@057771B` (friend/public/ring access) is a **post-resolution permission gate** run by the
  open worker AFTER the entry is found — it does NOT steer which user/dir is name-searched.
- The SINTRAN III Users Guide, ND-60.050.06, lines 1720-1724, gives the
  rule word for word (own directory first, then user SYSTEM; a named user restricts to that user).

**The whole GFILI body:**
`tools\...\re\segments-ref\006-S3FS\GFILI-COMPLETE-CARVE.md` - instruction by instruction,
`GFILI@057173B-057504B` (all pointer cells resolved, frame-local map, stage A-F flow):
- The `,B40` fallback gate: at `057213B-057217B` GFILI re-reads spec char[0] via
  `GETCH`, and if it is `'('` (a `(USER)` prefix) it zeroes `,B40`; the SYSTEM fallback at `057414B`
  runs only when `,B40 == -1`. This is the mechanism behind Users-Guide rule "named user -> only that
  user".
- **`GFIAC@057771B` is NOT referenced anywhere in GFILI's body** (every pointer cell listed) -
  GFILI only looks up, and access-checking is a separate caller stage.
- Also mapped: GFILI calls SPUSH/SEPOB/GETCH/SEPFS/GOBJI(x2)/GVERS/GNEXV/GDIRT/GSYSI/SPOP; version
  chain = GVERS(parse)+GNEXV(walk entry keys +41B/+44B). What the version numbers mean is not known.

---

### 1.9 DOMINO, NUCLEUS and the octobus driver

Everything in this section is described in
`tools\sintran-segment-carver\versions\L-VSX-500\re\domino-nucleus-io\` (README.md is the index).

**The NUCLEUS server, 105-S3INKSE [V]:**
the segment is a PLANC-compiled program (runtime lib at 112xxx; frame
stubs 112541 ENTER / 112576 LEAVE / 112570 ERRETURN - worker addresses
appear as data words after call sites, not jump operands). **doNuc
dispatcher @037033** [V]: linear SAT-ladder on request word +12,
functions 1..14B, full fn->worker table dd-verified; default ->
"doNuc: unknown func=" @040101 + "*** Nucleus FATAL Error" @040062.
**fn 10B = 047432 = descriptor CREATE/provision** [V] - the
port-number writer: sets port +20 (KICKDEST/remote station), +30
(OWNID/port-number identity block), +2 OWNER, +4 FREELINK via field-set
helpers 070345/070422/070477/070560 - offsets MATCH the kernel-verified
port layout (7-item coherence check vs NUCLEUS-PRIMITIVES-CARVE.md
section 4 PASSED, no divergence). ACONV number->ID = 056332
(ID = number<<6 + base, error 101004 ILLNO); validity/free walker
057631; allocator front-end 063371/063464; NCALL client wrappers
072263/073207/073266 confirm the request skeleton {state, word-count,
caller-id block, param, >=7-word reply}. Doc: `re\domino-nucleus-io\NKSE-SERVER-INTERIOR-CARVE.md`
(+ 6 a-nkse-105-*.txt listings). The host->remote NUCLEUS kick is
kick 1 (NUCKI); "kick 5" is only in the manual's table of kick names.

**CONKI / KICKENT [V]:** CONKI @040765
(SYMBOL-1-LIST; 017-S3SMPIT = 026-S3IMPIT, base 032000B) registers
KICKENT[T] := (DLEVE=A, DFADD=B) in the ring-X octobus INPUT controller's
kick table (pointer table at input-df[-13], bank at df[-14]). Arg
meanings: T = kick number (1..17B), A = DLEVE dispatch code =
octal PIL level (12B->lvl10, 13B->lvl11, 14B->lvl12), X = ring,
B = datafield. NKINI calls CONKI(T=1, A=14B, X=0, B=125144),
and the receive path (decoder 035555 -> kick dispatch 036047
KICKENT[frame & 17B] -> code-14B arm 036233) fires PIL level 12 with
P := mem[125143] = 044747 = DKICK — **incoming octobus KICK 1 dispatches
to DKICK**, matching the send side (NKICK -> SKICK kick 1) end to end.
Receiver masks the frame with 17B: kicks 20B-37B ALIAS 0-17B. Kick
dispatch codes: 0-2 datafield driver activation via 013552, 5 fire
level 5, 12B/13B/14B activate PIL 10/11/12. ECONID @040467 is a separate
body (ident lists at df[-7]), no shared helper. Cells
007341/007342 are the CBPOOL free-list head/count, NOT CONKI
registration cells. [OPEN]: cell 007347 level-pending mask
semantics; OLINK busy-chain drain point; which subsystems register DLEVE
codes 0-2/5. Doc: `re\domino-nucleus-io\CONKI-KICKENT-CARVE.md`
(+ a-conki-040765.txt).

**The DOMDF initializer [V]:** the initializer is
the FILSYS DOMINO pool/port module in **006-S3FS (= 012-S3SFS), VA
133203-137000, base 026000B** (35 FILSYS sibling symbols on parallel PROC
entries = overlay proof) - NOT resident init, NOT NUCST, NOT userland.
**QUINI @134206** (lazy, guard DOMDF+15) creates the local NUCLEUS port
via MON 347 fn 1 (DCRPR, T=3) -> DOMDF.DLPRT(041103); writes
DSVER(041104):=1, DOMDF+21:=30B; creates one NUCLEUS message per disk
queue element (BFQUE 033341..EFQUE 036350, stride 37B) storing DMSID at
elem+13. **PDF.DRPRT** written by GPOOL @133343 / RGPOO @133701 / RCPOO
@134516, value = **DOPPR @136352 = MON 347 fn 3 open-port-by-NAME** (pool
name lookup); same routines fill PDF.DIPOO/OPAIX/ARESZ from the connect
answer (answer layout [OPEN]). MON 347 wrapper
family byte-mapped (CRPRT/OPPRT/CRMSG/CLPRT T=1; DCRPR/DOPPR/DCRMS/DCLPR
T=3; SNMSG/RCMSG/REMSG/WRMSG X=1/2/3); GVACD scans devnos 2260B-2277B.
The words DSVER+32..67 are not a static header: they are the
generated zero tail + ADOML lock + NKMBU start, swept along because the
70B/76B transfer windows exceed the 32B-word record; DON'T CARE for the
DIOC. **The SCSI unit/LUN binding = PDF.DRPRT (per-pool named port) +
DXPOO/OPAIN in each message**, resolved DIOC-side. On-disk DOMDF is zero
except +2..3 and +6=074246 REBDIO pre-planted at generation [V].
BDTMU=075326/BDTMV=075356 bodies are in the RPIT
overlay (016-S3SRPIT), NOT MPIT (MPIT bytes there are XMSG code); they
queue the pool DF and start RT RECST @075225 -> FILSYS RGPOOL/RCPOOL.
Doc: `re\domino-nucleus-io\DOMDF-INITIALIZER-CARVE.md`
(+ a-domdf-init-006-s3fs.txt; 90 words dd-reproduced).

**PROMAN does not run by itself at boot [V].** On the system read, an emulated SCSI DIOC at stations 10B-13B gets
NO EchoTest/IdentY/SetBxP/BxDoLd/RegMod/Go-On traffic.
@LIST-RT-PROGRAMS shows PROMAN 14615B PASSIVE P-REG=0B (never executed;
same for NKSERV/NKNAME/EVMESG/BOPCOM/MTSERV; XROUT/XMFIDO
did run); the disc pack has NO (SYSTEM)PMA-CONFIG / PMA-* images /
DOMINO kit. Segment identity string-proven: 120/121 = PROMAN ("PROMAN
started", "(SYSTEM)PMA-CONFIG", boot-error ladder, module table incl.
"SCSI"), 124/125 = BOPCOM. [NPL-V] no kernel auto-start exists;
OCSTART/NUCST only allocate memory. [V, consumer OPEN]: a
server-start table in the command processor (003-S3CP @0xbb60 /
013-S3SCP @0xc360) = (RTdesc,flag) pairs NKSERV,2 NKNAME,0 PROMAN,2
EVMESG,0 BOPCOM,2 MTSERV,2 — its consumer/flag semantics/gate are
[OPEN]; it did not fire in that boot. PROMAN would matter only if it is
started by hand AND MF-bus crate interrogation (or PMA-CONFIG)
reports the DIOC AND PMA-* images are installed. Doc:
`re\domino-nucleus-io\PROMAN-AUTORUN-RECON.md`.

**BDIO / DOMINO block-I/O driver [V]:**
- Overlay: **017-S3SMPIT** (= 026-S3IMPIT, byte-identical, cmp = 0 diffs),
  base 032000B — NOT 065-S3SIPIT (decodes to garbage there). Proven by 9
  SUBR siblings (BDMTR 073454 / BDMFU 073565 / MBUIL 073700 / DCNVA 073750 /
  SSBDI 074000 / BDTRA 074012 / BD12T 074024 / STRBD 074072 / REBDI 074246,
  SYMBOL-2) + 40 literal-pool symbol hits, 13 anchors dd-reproduced.
- STRBDIO builds the BDIO message in the global **DOMDF=041064** record
  (body at DSVER = DOMDF+20 = 041104B), function codes read=166B (size
  74B) / write=167B (70B) / compare=213B (70B), sends via nucleus gates
  **NKWRI 043411 / NKSEN 042171**, waits WT12 033616 with DOMDF.NFUNC(+6)
  = REBDI as continuation; REBDIO drains NKREC 043076 / NKREA 043375
  (read-back max 76B), decodes DSSTS -> HSTAT (-2 nucleus reject SINEC
  1661, -4 device error SINEC 1662 + BDTMU retry, -5 = statuses
  104031B/104651B/104622B).
- **DCNVA 073750**: DOMINO byte addr = `((nd100_word_addr -
  (N500D.ADRZERO << 10dec)) << 1) | bit31`; bias cached by SELF-MODIFYING
  the entry word to 124012 (JMP). N500D=051767, ADRZERO=+60.
- NPL = MP-P2-DISK-START.NPL (different revision, +237B shift, logic 1:1).
- **BDIO record = ABSTrans message; address model**
  [`domino-nucleus-io/BDIO-ADDRESS-MODEL-FINDINGS-2026-07-23.md` +
  `QUDF-ABPA2-PRODUCER-CARVE-2026-07-23.md`]: record fields map to ABSTrans
  ABFUN/MEMA1/ABP21/ABP31 (ND-820023). (a) The DOMINO memory address DMYAD is
  window-relative once bit 31 is stripped -> `mpmByte = mpmStart + (DMYAD &
  0x7FFFFFFF)` (ADRZERO cancels since mpmStart = ADRZERO*2048) [V-derived].
  (b) The media address DSTBL (=ABP21) is copied VERBATIM into QUDF.ABPA2 by
  `GAPFU 000744B` / `GAPFD 034006B` (`LDD I,B 2 / STD ,X 17`, xxd-verified) and
  by MBUILD; the DOMINO `BDMTR` path SKIPS the SMD `TOSECT` geometry conversion
  -> DSTBL is a LOGICAL 2KB-page/block index, disk byte offset = DSTBL*2048,
  length = DNRPG*2048 [V driver path].

**Octobus driver routines [V]**:
SKICK/MBSEND/OMBREAD + XKICK500/5OMBREAD/MFPREPARE/CON5IDENT/5MTRANS/
5MRDTRANS byte-carved in 026-S3IMPIT. **MBSEND has NO IOXT** — it queues a
CBPOOL buffer and fires level 13 (P:=SOCTW 036342); 037320 is SKICK's
direct-TX IOXT block. Max multibyte length 255 bytes. L07 SAMSON stations
are **70-77B** (LN5DEST=77; M06's 73 is a different build).

**NUCLEUS kernel (DOMINO message passing) [V]:**
- Overlay: NK* primitives in **017-S3SMPIT = 026-S3IMPIT** (base 032000B),
  NOT 003-S3CP, NOT the NKSE segments (104/105 hold the server *program*).
  Proven by call-target density (21 family targets / 64 pointer hits) +
  uniform prologue.
- Byte-proven kernel structures (octal word offsets): master block (+2
  descr-table ID, +7 count, +20 kick-table ID, +25 version, +74/76 health
  flags); descriptors = 40B-word records (LOCK+0, TYPE+1, OWNER+2..3);
  port (+10 MESS HEAD, +12 MESS TAIL, +14 KICKLINK, +16 KICK HEAD,
  **+20 KICK DEST = octobus station**, +21 INQUEUE, +22 KICK PROC/EVENTS,
  +30 OWNID) — order matches ND-820026 fig 25 exactly; message (+10 LINK,
  +12 BUFFERPOINTER, +14 HOMEPORT, +21 OWNINDEX); buffer (+23 SIZE,
  +25 LENGTH, data +26B); kick table = 14B-word entries per octobus
  station (KHEAD+0, KTAIL+2, KLOCK+4).
- Kick path [V]: NKSEND -> port+20 == own station ? SETEV local (16-way)
  : NKICK enqueue + (only when queue was empty) SKICK(A=1=NUCKI kick, X=0,
  T=station). Receive: DKICK 044747 drains the own-station entry.
- **MON 347B = NUCLEUS**: MCTAB[347B]=047072 [V] = `SERVE`, in S3MPIT. The same number is `MGDAE` in S3RPIT, the worker of
  MON 230B; which one runs depends on the page table. 347B runs on MPIT (`OS/35-MON-CALL-LEVEL-AND-PAGE-TABLE.md`).
- Locking: physical TSET = opcode 140516 (nd100-dis "USER1"), lock value
  070000B, 020 retries with master+74/76 health-flag abort.
- [OPEN]: ENKIC=047526 (N500-SYMBOLS, ACCP family) resolves in NO carved
  overlay tried.

**LOAD-BINARY, the start state [V]:** `LOAD` (S3CP `071001`) sets `BACTP := 004214` (page
tables 1/1) and clears PTM in the saved block `ESCBL`; the program starts with
`PCR := BACTP` and all registers from `ESCBL` (only P rewritten). Page:
`tools/sintran-segment-carver/versions/L-VSX-500/re/CARVE-ANSWER-LOAD-BINARY-START-STATE-2026-12-25.md`.

### 1.10 Workers that older texts have wrong

`15B -> SETUP=103417` · `42B -> OLDOP=103037` ·
`45B -> BDBRK=002235` · `51B -> GBRKD=014263` · `120B -> XWFIL=026407` · `304B -> MAPSI=103675` ·
`313B -> IBRSI=110543` · `327B -> MFFSC=111563` · `312B -> MOINF=032600` · `317B -> UECOM=050701`.

---

## 3. Traps when reading the code

1. **VERSION <-> SYMBOL ALIGNMENT.** Binary and symbol table must be the same version or every name
   is wrong. An example of a set that fits: K-VSX-500 with `ENDIR=127774`/`RCBLO=032433`, which land
   on `STD I` prologues in K. **`L07` symbols do NOT fit K** (`ENDIR=140176` lands on mid-routine junk).
   The symbol folders K03 and K05 give the same value for both names.
2. **NPL source is a DIFFERENT revision** than the carved L bytes. Use NPL for logic, never as
   authoritative bytes. **Carved bytes are ground truth.**
3. **Overlays: the same virtual address decodes in many segments.** An address is meaningless without
   knowing which segment is mapped. Pick the segment by *structural coherence* — take 2-3 sibling
   symbols and find the segment where ALL land on parallel entries. Never by "it disassembles to something".
4. **`nd100-dis` takes little-endian input** — byte-swap the big-endian carve first. Always confirm a
   disassembled opcode word equals the source word before trusting the mnemonic.
5. **Say how sure it is.** VERIFIED = read in the bytes; INFERRED = the rest. What the NPL source says is INFERRED for L07 until
   the bytes have been checked.
6. **A table is only "the" table if its known slots match.** Validate against 2-3 independently known
   entries first. GOTAB: slot 0 = `MFELL 072114B`, slot 1 = `M1 071633B`, slot 2 = `M2 071635B`.
   MCTAB: `MON 005B -> RDISK 102021B`, `MON 144B -> MAGTP 026354B`,
   `MON 347B -> SERVE 047072B` (NUCLEUS). `MCTAB[200B]` is 000000: MON 200B, XMSG `007516B`,
   is a GOTAB level-14 fast call.
7. **"Symbol lands on a `021xxx STD I` prologue" is NOT a universal entry test.** Handlers reached by
   a dispatch `JMP` have no link to save and no `STD I` (`UECOM=050701B` starts `146141 RADD CLD SL DD`).
   Use that test for JPL-called routines only.
8. **An address that is zero in one image is often in another.** See section 1.2.
9. **Check every offset with `dd` before you use it.**

---

## 3a. THE ND-100 MON DISPATCH MODEL

Texts that say `GOTAB[N]` -> CALLPROC -> worker are **wrong**. Every step is in the carved images. Example with all bytes:
`tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/317B-ExecuteCommand/README.md`.

```
MON N  ->  ENT14 072167B          level-14 entry (in 017-S3SMPIT / 026-S3IMPIT, NOT commoncode)
       ->  X := MEM[MGOTA + N]    MGOTA = 071233B ; 072256B LDX I ,X 20
       ->  JMP ,X   (072260B)     a DIRECT JUMP - no call, no bridge
       ->  GOTAB[N]:
             32 of 256 slots = resident fast handlers (MON 1B, 2B, 21B-24B, 63B,
                               163B, 200B XMSG, 310B, 346B-377B); arm B-level via IOB14=071660B
            224 of 256 slots = MFELL 072114B
       ->  MFELL: IRW 20 DX (pass MON number) ; IRW 20 DP := CALLP 032201B ; MST PID/PIE
                  == a program-LEVEL switch (this is the thing once called "CALLPROC")
       ->  CALLP on the monitor level
       ->  MCTAB[N]   MCTAB / 9MCTA = 005620B, in segment 044-S3IDPIT
       ->  worker
```

- **`MCTAB` @ `005620B` is the real monitor-call table**, one word per MON number, indexed by N.
  216 of 256 slots populated; every populated slot lands on a named L07 symbol.
- **`GOTAB` is NOT the monitor-call table** — level-14 fast path only. It is `MFELL` for 224 of 256
  calls, so it cannot identify a call.
- **Commoncode's `071233B` is NOT the GOTAB** (slot 0 = `000000`, slot 1 = `120303B`). Every `112xxx`/`120xxx`/`121xxx` "GOTAB entry"
  comes from there and is wrong.
- **MON 312B (MOINF) returns `MCTAB[N]`**, not `GOTAB[N]`.
- `ENT14`, `CALLP`, `MOINF` do not resolve in the commoncode carve but do in the PIT segments.
  SYMBOL-1-LIST `03xxxx`/`07xxxx` code addresses describe the PIT-mapped resident image, not that carve.

---

## 4. More results, by subject

### 4.1 Command processor (003-S3CP)

`tools/sintran-segment-carver/versions/L-VSX-500/re/command-processor/` (`README.md` is the
index, `ITEM1-MAIN-COMMAND-LOOP.md` .. `ITEM6-PROGRAM-START-RECOVER.md`).

- Main loop (`050316`, GCOM `035567`, dispatcher SINCO `051611`; parameter reader is
  SGPAR `035700`, not GPAR `035720`); name compare and abbreviation rule (COMAB `035344`, ABL1
  `035457`, CLASS `035434`); ILLEGAL COMMAND printer `066755`; MODE `102555` (stack at M[B-51],
  depth B-52, end of file pops at `042470`, abort `050040` closes all levels).
- Batch (`MODE-BATCH/README.md` there): B-103 = 1 at `061722`, end `066663`, abort text `067057`.
- An unknown word goes to RECOVER `070134` (reentrant
  table `044002`, class table `045503`, error 343B).
- CLASS, ABL1, COMAB, ABLOO `035351` and the
  S3IMED stack and read/write routines use no other code.

### 4.2 Time slicer RTSLI and the LIST-SERVERS table

- `tools/sintran-segment-carver/versions/L-VSX-500/re/RTSLI/README.md`: RTSLI's RT description `012351B`
  and the tables `006635B`-`007153B` in `044-S3IDPIT`, the slicer body `STSLI 042107B`-`042332B` in
  `025-S3IRPIT`, the per-program record (`GTSLT`, 5 words) and the list (`DTSLP`). The idle
  BAKnn priority 100B is the generated RT description's. S3CP 106260B starts RTSLI with MON 103 (INTV) on PARSL 146101B
  (RTSLI, 25, unit 1 = every 500 ms) and MON 100 (README section 5). The break limit is
  40B (section 6).
  40B (section 6). Open: the ND-100 break/escape setters' bodies, log-out, CPUTI in the L07 bytes.
- `.../re/command-processor/LIST-RT/README.md` section 4a: LSSRV's table at `106660B` is S3CP's server
  table (six RT descriptions), not XMSG's name table.

### 4.3 The time manager

- `tools/sintran-segment-carver/versions/L-VSX-500/re/time-manager/README.md` and `listings/`: ENT13
  (level 13: `ATIME`, CPUTI), ICLK (monitor level: KALDR, the time queue), KALDR/KALNX/MONTH/MNTH1 in
  **`061-S3IECOM`** (not in the resident image, which reads 0 there), the workers of 11B, 101B-104B,
  111B-114B, 267B on RPIT, TTIMQ/FTIMQ/RTENT/RTACT in the resident code. CLADJ moves only clock-time
  (ABSET, status bit 11) waits. DUMMY's code at 040441B is `WAIT`.

### 4.4 Monitor-call workers on RPIT: 52B, 306B, 16B/17B

Resident monitor-call workers at `044xxxB-047xxxB` (index column "(resident / 003-S3CP)") are
in **`025-S3IRPIT`** (RPIT image, load 032000B; `016-S3SRPIT` byte-identical), not in `003-S3CP`
and not in commoncode. Proof per call: the MCTAB word, the entry right after the worker's local
words, `GET0`-`GET3` (000366B-000374B) at the entry, `RET` (010341B) at the exit, and coherent
siblings. Folders `52B-TerminalMode/` (MTERM) and `306B-GetTerminalMode/` (GTMOD); RPIT
listing for 16B/17B in `16B-GetTerminalType/16B-17B-RPIT.ASM` (terminal type = datafield word
`CTTYP` -17B). Terminal mode lives in four words: `DFLAG` bit 13B, `TINFO` bit 7, `FLAGB` bit 5
(input datafield) and `SCREEN` (output datafield); MON 52B never writes `FLAGB` bit 5 in L07
(the block at 046646B-046657B is jumped over).
MON 227B (set) and 230B (get) the escape/local characters, datafield word `CESCP` -16B: `MSDAE` 047070B and `MGDAE` 047072B in RPIT,
folder `347B-GetEscLocalChars/`.
MON 315B: worker `MLAMU` 064224B in `025-S3IRPIT`, folder `315B-LAMUFunction/`.
MON 260B: `USCNT 047120B` is in `025-S3IRPIT` too, where it starts
`JPL I -> GET0`, `JPL I -> GZTRE`. In `003-S3CP` the same word is ASCII text (`042515B`); the folder `260B-UserControl/` reads it there, which is wrong.

### 4.5 Device interrupts: ident tables, device blocks, HDLC driver

Full text: [OS/36-DEVICE-INTERRUPTS-AND-BREAKPOINTS.md](OS/36-DEVICE-INTERRUPTS-AND-BREAKPOINTS.md), K05, L07 and M06.
Read in the bytes: `ID10`-`ID13`, the tables `ITB10`-`ITB13`, the lists of extra codes `ITE10`-`ITE13`, the rule that the word
at B-1 is where the driver goes on, and the HDLC request table (L07 `103626B`). The ident tables on disk are not final:
SINTRAN rewrites them at start, so read them from a running machine.
Seen running: disk, terminal and floppy on L07; clock and HDLC (set up, XMSG send and receive) on K05.

### 4.6 MON 233B SetTemporaryFile and the terminal ESCAPE routine

- MON 233B:
  [mon-analysis/233B-SetTemporaryFile/README.md](../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/233B-SetTemporaryFile/README.md).
  `MCTAB[233B]` = `STEFI` 106052B (not `SETTF`, which is MON 275B's). STEFI -> mode 3 -> `MSTMP` 120236B, a body
  shared with the terminal-file entries. The mark is bit 8 of the object entry's file type word, set with the indexed
  bit (word OR 000410B); any of bits 0-11 already set gives 103B. Not known: the close path that empties the file.
- ESCAPE, the terminal driver's break-or-byte routine: [re/kernel-carving/TERMINAL-ESCAPE/README.md](../tools/sintran-segment-carver/versions/L-VSX-500/re/kernel-carving/TERMINAL-ESCAPE/README.md).
  `ESCAP` 007050B in commoncode, called from `026-S3IMPIT` 055134B. It keeps the byte when DFLAG bit 13 (5IESC) is set at
  that moment; otherwise the escape character activates `MESCA` (or `USESC`). Not known: the B+1/B+24 test before it.

### 4.7 The file-system segment 006-S3FS

[re/file-system-s3fs/README.md](../tools/sintran-segment-carver/versions/L-VSX-500/re/file-system-s3fs/README.md)
(map, calling convention, data structures), `ROUTINE-INDEX.md` (all 894 labels with callers and
callees), one folder per label.

---

## 5. Disassembling a segment

`nd100-dis` takes **little-endian** input, so swap the bytes of the big-endian carve first:

```bash
# disassemble segment SEG (octal load base L, decimal Ld) around [lo..hi]
python3 -c "d=bytearray(open('SEG.bin','rb').read());d[0::2],d[1::2]=d[1::2],d[0::2];open('x.le','wb').write(d)"
nd100-dis -a -o -b Ld x.le | awk '$1>=lo && $1<=hi'
```

Listings made with an old `nd100-dis` lack the displacement of `LDATX / LDXTX / LDDTX / LDBTX / STATX / STZTX / STDTX` when it is not zero (word
`143330` is `LDATX 3`). The listings in this repository have been corrected. One line is not settled: `re/ND500-HANDLERS-OVERLAY.md` reads
`141634 143340` as `A := 5RECE`, but the displacement is 4, so the word loaded is `5RECE+4`.

The load address of `075-S3SXROU` is 0, not 120000B: it is the same as `077-S3XROU` byte for byte.

What the instructions do: `tools/sintran-segment-carver/versions/L-VSX-500/re/instruction-semantics/`.
