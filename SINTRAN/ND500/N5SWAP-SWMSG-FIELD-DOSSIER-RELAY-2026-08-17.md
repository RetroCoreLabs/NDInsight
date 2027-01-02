# The messages between SINTRAN and the ND-500 swapper: fields, function codes, errors

Word by word: the swapper's own message (`SWMSG`), the message of the process that asks, the function codes in both directions, the states, and the error codes. For SINTRAN III L07 and `SWAPPER-K01`.

**Where it comes from.** NPL source, symbol lists and the listings named in the tables. PROVEN = read at the place given, INFERRED = a conclusion from it, OPEN = not known. Offsets are octal 16-bit words unless a line says bytes.

Short names for the sources:

| Name | File |
|---|---|
| L07 | `SINTRAN/NPL-SOURCE/SYMBOLS/L07/N500-SYMBOLS.SYMB.TXT` (octal values, names cut to 5 characters); K03 and M06 are the folders beside it |
| MP, RP | `SINTRAN/NPL-SOURCE/NPL/MP-P2-N500.NPL`, `RP-P2-N500.NPL` |
| S3SM5 | [CARVE-S3SM5-MSWIN-STAMP-AND-FILL-2026-07-21.md](CARVE-S3SM5-MSWIN-STAMP-AND-FILL-2026-07-21.md) |
| CAT | [ND500-MAILBOX-MESSAGE-CATALOG.md](ND500-MAILBOX-MESSAGE-CATALOG.md) |
| DEEP | [swapper/swapper-k01-deep-analysis.md](swapper/swapper-k01-deep-analysis.md) |
| DSEG | [swapper/swapper-k01.dseg.md](swapper/swapper-k01.dseg.md) |
| ANL12 | [ND500-SWAPPER-ANALYSIS.md](ND500-SWAPPER-ANALYSIS.md) section 12 |
| *trace* | an instruction trace of the first start of the swapper on the RetroCore emulator, from 0x08000004 |

## 0. Two buffers

| Fact | Grade | Cite |
|---|---|---|
| TWO buffers: SWMSG = the swapper's OWN process-0 buffer; MSGTOSW = the REQUESTER's MESSBUFF | PROVEN | MP:2857-2859; RP:776 |
| SWMSG addr 0o53370 (K03) / 0x902C (L07 kallsyms) / 0o110054 (catalog; the same number as 0x902C) | PROVEN | K03\SYMBOL-2-LIST.SYMB.TXT:1015; L07\l07-kallsyms.txt:8838; CAT:137 |
| 55MESSIZE = 0o200 = 128 words | PROVEN | L07:277 |
| The 13 halfwords RIOM'd are the head of MSGTOSW, NOT SWMSG | INFERRED (strong) | MP:2861-2866; *trace*: the source of the RIOM is a MESSBUFF (link FFFFFFFF, N5STA at byte 4, MICFU at byte 0xC) |
| The number of half words in the RIOM is not always 13; it comes from a table of 29 words, one for each function, at 0x0802403C | PROVEN | `h riom $1000440264,$1000440274,$1000440074+`; `swapper/SWAPPER-K01.DSEG` at 0x2403C |

## 1. SWMSG / message field layout (octal word offsets)

### 1a. Header (RIOM window covers 0..0o14)

| Off | Sym | Meaning | Grade | Cite |
|---|---|---|---|---|
| -1 | 5MSFL=177777 | flags: 5IEXQUEUE b15, 5SYSRES, 5CPUBOUND, 5IBRK, S5IBRK, 52ESCSET | PROVEN | L07:1457; MP:380,939-944 |
| -3 | MAGNO=177775 | magic number; WRITER NOT FOUND in NPL | PROVEN val / OPEN writer | CAT:446 |
| -5 | 5PRIO=177773 | priority; swapper=300 | PROVEN | L07:1584; MP:439 |
| -6 | 5CPUN=177772 | CPU number | PROVEN | L07:1543; MP:440 |
| -10 | 500TU=177770 | ND-500 CPU time used | PROVEN | L07:505 |
| 0-1 | LINK/LINK2 | queue link (double), -1 sentinel | PROVEN | RP:794 |
| 2 | N5STA=2 | state word (1d) | PROVEN | L07:5746 |
| 3 | SENDE=3 | sender proc#; -1 = watchdog/HIMESS | PROVEN | L07:4596; RP:802,821 |
| 4 | 5RECE=4 | receiver; =5SWPROC for swapper | PROVEN | L07:1186; MP:437,875 |
| 5 | X5ACT | size/activation | PROVEN | CAT sec1 |
| 6 | MICFU=6 | the ND-500 microcode command (1c) | PROVEN | L07:5266 |
| 7 | SWFUN=7 / N500A=7 | two uses: if MICFU=3SWMESS this is the MSW* code; else ND-500 logical addr | PROVEN | L07:4986 / 5745 |
| 10 | SWRST=10 | swap restart status | PROVEN | L07:3481; MP:500 |
| 11 | N100A/STOPR/KFLIP/SKFLI=11 | OVERLAY: ND-100 phys addr / stop reason / error flag | PROVEN | L07:5743,6995,4836; MP:471 |
| 12 | NUMPA=12 | param count = WRITE-BACK MASK; 5ACTSWAPPER writes 6, MONICO writes 0 | PROVEN | L07:5744; MP:2884 |
| 12 | OLDMI=12 | saved MICFUNC (5MMESSAGE overlay) | PROVEN | L07:6136; MP:491,1176 |
| 13 | NRBYT/MCNO/FUNCV/5DP2=13 | OVERLAY: byte count / MON-call number / return value / param-2 value | PROVEN | L07:6046,5714,2127,3178 |
| 14 | MSWMC=14 | swapper-monitor-call subfield (symbol only, no NPL use) | PROVEN val / OPEN meaning | L07:5462 |
| 14 | 5DITN=14 | data-in-transfer flag | PROVEN | L07:1536; MP:1140 |
| 16 | TRAPN=16 | trap number (fault path) | PROVEN | L07:744; MP:864,2879 |
| 17 | 26NRB=17 | write-back byte count | PROVEN | L07:3185; MP:986 |
| 37 | SMCNO=37 | saved MON-call number | PROVEN | L07:5040; MP:1302 |
| 40 | PDR1=40 (padr2=42) | parameter descriptors | PROVEN | L07:1947; MP:1320,1136 |
| 74 | SM26A=74 | saved write-back logical addr | PROVEN | L07:4131; MP:987-988 |
| 100-120 | PAR1=100..PAR9=120 | MON-call parameter VALUES | PROVEN | L07:1937-2176 |
| 100-112 | RETP1=100,RETP2=102,RETP3=104,RETP4=106,RETP5=110,RETP6=112 | return-value slots (doubles) | PROVEN | L07:858,925,999,1081,1180,1268; MP:473-489 |
| 135 | SM26N=135 | saved write-back count | PROVEN | L07:4988; MP:985 |
| 140 | ABUFA=140 | aux (MON 60) buffer address | PROVEN | L07:2641; MP:1133,1312 |
| 143 | SPFLA=143 | NONZERO = ROUTINE ADDRESS DECOMESS jumps to | PROVEN | L07:4126; MP:1141,1149,1339 |
| 144 | XADPR=144 | process-descriptor address | PROVEN | L07:6717; MP:444,518,2895 |
| 147 | PLINK=147 | backward queue link | PROVEN | L07:2531; MP:1029 |

Requester-side return flags read by SWMESS: PRET1=12, PRET2=13, PRET3=14,
PRET4=15, PRET5=16, PRET6=17 (L07:1946,1987,2024,2060,2103,2126; MP:473-489).

### 1b. SWMSG high "administration" region

| Off | Sym | Meaning | Grade | Cite |
|---|---|---|---|---|
| 0o101 | SWPFU=101 | 5ACTSWAPPER writes SWACTIVE(=0) as STATE MARKER; SWAPPER writes its request code here; SWPDECODER dispatches on it | PROVEN | L07:3594,3479; MP:2867,914 |
| 0o102 | RETP2=102 | return value slot | PROVEN | L07:925 |
| 0o103 | SWPST=103 | BIDIRECTIONAL. ND-100->swapper: activation reason = MSGTOSW.SWFUN (MSW* code) or trap number. swapper->ND-100: ERROR CODE | PROVEN | L07:3480; MP:2883 (write), MP:952-961 (read as error) |
| 0o104 | HSWPI=104 | HIGH word of DOUBLE "SWPINFO" = phys addr of MSGTOSW; 0 = no process served | PROVEN | L07:6463; MP:2866,934-935,1062 |
| 0o105 | SWPIN=105 | LOW word of SWPINFO; also base of the parameter block (`SWMSG+"SWPINFO"`) | PROVEN | L07:4985; MP:1072; RP:22 |
| 0o143 | SPFLA=143 | error/flag word on the LNEWSWAP return path | PROVEN | L07:4126; MP:957 |
| 0o144 | XADPR=144 | proc-descr addr | PROVEN | L07:6717 |
| — | SWFMA(SWFMAX)=6 | SWPDECODER upper bound | PROVEN | L07:4127; MP:915 |

### 1c. MICFU values (all PROVEN, L07)

3RMICV=1 (:4373), 3SWMESS=5 (:4595), 3RMED=0o10 (:4475), 3WMED=0o11 (:4474),
3START=0o23 (:3191), 3MONCO=0o24 (:4372), 3TRACO=0o25 (:4371),
3WMONCO=0o26 (:4987), 3FITRNSF=0o27 (CAT sec2), 3RPREG=0o44 (CAT sec2; RP:803).

MICFU=3SWMESS=5 and SWFUN=MSWIN=5 are two different fields that both hold 5.

### 1d. N5STA values (PROVEN)

1 MSGN500 (L07:7064), 2 WAITING (:2180), 3 ANSWER (:2798), 4 5ERANSWER,
5 SWPWAIT (:4130), 6 SWPPING (:4837), 7 PSWWAIT (:2297), 0o15 PSW1WAIT (:2839),
0o21 5IALLOPAGE (:1456). High bits 160000B = power-fail, ALWAYS preserved
(`A/\160000\/MSGN500`, MP:992).

### 1e. Who fills the body: segment 030-S3SM5

The resident code only tests SWFUN and never stores it. The body is written by the system monitor `030-S3SM5`, whose source is not in the repository, so a search in the NPL source does not find it. All PROVEN in the bytes, S3SM5 sections 3 and 4:

- Short message, 062665B-062701B: base `X:=[B-67]`; if [B-61] is not 0 no message is made; SWFUN(7) := [B-77] from the caller (MSWIN=5 for a swap-in); word 2 := 1; word 4 := [B+72]; MICFU(6) := 5.
- Full message, 104054B-104110B: MICFU(6) := 5; SWFUN(7) := 24B; fills words 2, 3, 4, 10, 11, 12 (:= 23B), 13, 14, 15, 16 (:= 1), 17 and the double words at 110 and 112.
- It also reads SWMSG.SWPST(103B) at 106004B and calls MON 377B at 106006B.
- OPEN: what these words mean for each MSW code.

## 2. The swap functions MSW*, 0 to 34B: 21 symbols

All PROVEN; source L07 (line cited), cross-checked in L07\SYMBOL-1-LIST.SYMB.TXT
and L07\l07-kallsyms.txt:3521-3965.

0=MSWFI (:5612) | 1=MSWUF (:5550) | 2=MSWSO (:5713) | 3=MSWMI (:5611) |
4=MSWMD (:5494) | 5=MSWIN (:5680, "swap-IN" INFERRED) | 6=MSWPO (:5712) |
7=MSWST = **MSWSTART** PROVEN spelled out (:5224; MP:431) | 0o10=MSWFO (:5711) |
0o11=MSWIP (:5081) | 0o12=MSWPF = **MSWPFAULT** PROVEN spelled out (:5549;
MP:877) | 0o13=MSWME (:5531) | 0o14=MSWMC (:5462) | 0o15=MSWSP (:5080) |
0o16=MSWSG (:5571) | 0o17=MSWIS (:5181) | 0o20=MSWRS (:5180) |
0o23=MSWWB (:5430, "WriteBack" INFERRED) | 0o24=MSWSW = **MSWSWAIT** PROVEN
spelled out (:5296; MP:464; S3SM5 `SAA 24` @104100) | 0o33=MSWPR (:5134) |
0o34=MSWDO (:5710, = jump-table max index 0x1C).

NO SYMBOL for: 0o21, 0o22, 0o25, 0o26, 0o27, 0o30, 0o31, 0o32. (0o30/0o32 are
MSCRS/MSCRENEWVERS in a DIFFERENT namespace — L07:5179,5530; MP:974.)

Versions (PROVEN): K03\N500-SYMBOLS.SYMB.TXT:3480-3819 has
the same set MINUS MSWPR and MSWDO — codes 0o33/0o34 were ADDED between K03 and
L07. Matters when matching a SWAPPER-K01 (K-gen) domain to an L-gen 29-entry
table.

Nucleus tests only three things on SWFUN (PROVEN): `IF A=MSWSTART` MP:431,
`IF A=MSWSWAIT` MP:464, all else falls to `CALL 5ACTSWAPPER; GO TRACO`
MP:509-511.

## 3. What SINTRAN sends first

In the first exchange there is no function code. The first reply is a change of state: SWMSG.N5STA := PSWWAIT(7) = "swapper free".

1. LOAD-SWAPPER -> MON 60 subfn 0o7 SWLOD -> FUNCS[007] LDSWA @143551 in
   030-S3SM5; prints "> Loading Swapper". PROVEN — CAT:455-462; the text is at byte 0x071BF of the `.bin`.
2. START-SWAPPER -> MON 60 subfn 0o54 STSWP -> FUNCS[054] RUNSW @163621; posts
   SWFUN=MSWSTART(0o7). PROVEN — CAT:459-461.
3. SWMESS `IF A=MSWSTART`: SWPPING->N5STA; HSWPI:=CNVWADR(5MMESSAGE);
   MICFU:=3START(0o23); SENDE:=5SWPROC; 5RECE:=5SWPROC; SWPFU:=SWACTIVE;
   5PRIO:=300; 5CPUN:=CPUNO; 5SCPU bit->5CPUB; N5STA:=MSGN500; clears SLICE in
   PSTAT ("Swapper is not timesliced"); ITO500XQ; XACTRDY; LOWACT500.
   PROVEN — MP:431-461.
4. ND-500 runs process 0 from P=4 (MACRO_STARTL), build-tag self-check, zeroes
   DSEG 0x240B0/0x240B4, then MON 377B argc=4 selector value 1 = the announce.
   PROVEN — CAT:431-436; *trace* at 0x0800823F.
5. DECOMESS (MICFU=3START + STOPR=MOCALL(1)) -> MCHANDEL -> `IF A=N5SWAP AND
   X=SWMSG` -> SWPDECODER -> SWPFU=1 -> LNEWSWAP -> HSWPI==0 -> `SWPD4:
   PSWWAIT; X:=SWMSG; CALL WN5STATUS % Mark swapper free` -> drains empty
   swap-wait FIFO -> `EMPTY:` zeroes HSWPI+SWPIN+X5SWO -> NXTMSG. PROVEN —
   MP:1286,1346-1348,933,1031,1060-1065.
6. 5ACTSWAPPER hands work ONLY on PSWWAIT (`IF A=PSWWAIT THEN`). PROVEN —
   MP:2864.
7. First REAL work code in a normal boot->RUN flow is MSWPFAULT(0o12):
   TRAPDECODER trap 0o46 -> `MSWPFAULT SHZ 10+D` -> STA into TRAPN -> `CALL
   5ACTSWAPPER`. INFERRED (strong) — MP:868-879.
8. *trace*: at the first start the message buffer of the process is all zeros; SINTRAN writes it only later, during RUN.

Also PROVEN: RUN gives the swapper no work by itself; see
[CARVE-RUN-TO-WORK-POSTING-CHAIN-2026-07-20.md](CARVE-RUN-TO-WORK-POSTING-CHAIN-2026-07-20.md).

## 4. MON 377B

### 4a. Identity / authorisation (PROVEN)

`SYMBOL N5SWAP = 377 % MON.CALL USED BY THE SWAPPER.` MP:1273 (also
MP-P2-PERF-SAMP.NPL:1100). Ordinary MON-call mailbox path: STOPR=MOCALL(1),
MCNO(13)=0o377, NUMPA(12)=argc, param ADDRESSES at PDR1=0o40+, param VALUES at
PAR1=0o100+ (CAT:437-439). Authorised BY BUFFER IDENTITY — MP:1346-1356:
`IF A=N5SWAP THEN IF X=SWMSG THEN CALL SWPDECODER ELSE (5DBFLAG!=0 ->
E5DEBUG+XRSTARTALL) A:=25; CALL WN5STATUS % YOU ARE NOT AUTHORIZE TO DO THIS;
CALL 5RRTWT`.

SWMC is something else: the handler for ND-500 MON 510B, slot 8 of the table
L12MIN=500..L12MAX=523 (MP:1267,1382-1390); bytes 142153B (CAT:515), 0xC46B
(l07-kallsyms.txt:11254). It does not send MSWIN
([CARVE-MSWIN-MESSAGE-SENDER-2026-07-21.md](CARVE-MSWIN-MESSAGE-SENDER-2026-07-21.md) section 5).

### 4b. Sub-function selectors — SWPDECODER (MP:912-919)

Reads SWMSG.SWPFU, bound SWFMAX=6, 7-entry GOSW. All PROVEN:

| SWPFU | Handler | argc | SINTRAN action | Cite |
|---|---|---|---|---|
| 0 | ESWPFATAL | — | `X:=SWMSG; SWPFATAL` -> XRSTARTALL -> CALLID12 | MP:1192 |
| 1 | LNEWSWAP | 4 | start current work / find next requester; escape+error decode; SWPD4 mark PSWWAIT; drain FIFO | MP:933-1065 |
| 2 | LSWPAGE | 7 | DISK I/O, dominant. PSW1WAIT->N5STA; move 11 words from SWMSG+SWPINFO into ND-100 XSDUNIT ABSTR param array; disc-opt (XABSFUNC 60->66, Phoenix subunit bits); enqueue QP100.QP5SW or 5SWACTRT | MP:1070-1103 |
| 3 | LPRSUSPEND | (never used) | `GO FAR ESWPFATAL` — "Suspend proc. not implemented" | MP:1116 |
| 4 | LALLOPAGE | 6 | alloc new page to file; MICFU->OLDMI; copy 0o120 words SWMSG->requester msg; 5IALLOPAGE(0o21)->N5STA; 5RRTWT | MP:1170-1188 |
| 5 | LDATREADY | 3 | copy swapper msg->requester msg, restart ND-100 proc; saves doubles SWDD1/2/3 at N500A/+0o20/+0o40; builds 3RMED read of 0o400 bytes with SPFLA:=INLDATREADY; rebuilds SWMSG | MP:1124-1165 |
| 6 | LCLTSB | 2 | clear TSB multi-CPU; ND-5000 LMPCLR reads SWMSG.5DP2(0o103) as clear mask -> X5CLR -> CLRKICK | MP:1198-1240 |
| 0o2047 | SWPFA (>SWFMAX) | 2 | falls to ESWPFATAL | L07:4128; 5P-P2-MON60.NPL:79 |

PROVEN (DEEP:139-180): the 15 calls in the swapper carry 1(x1,argc4),
2(x8,argc7), 4(x1,argc6), 5(x1,argc3), 6(x3,argc2), 0o2047(x1,argc2) — argc
matches exactly; 3 never used because unimplemented.

### 4c. The four addresses in the first call

| Arg | Address | Meaning | Grade | Cite |
|---|---|---|---|---|
| 1 | 0x08012A28 | Address of a CONSTANT WORD whose VALUE IS 1 — the sub-function selector for LNEWSWAP. SINTRAN sees it as SWMSG.SWPFU after write-back | PROVEN | DEEP:153,175 |
| 2 | 0x080240B0 | OUT param: SINTRAN writes the next FUNCTION CODE here. Swapper copies [0x240B0]->[0x240B8] (pseg 10544-10545), bound-checks 0..0o34 (`w comp2 ...,$34`, pseg 10560-10566), jumpg via 29-entry table @0x26198 | PROVEN mechanism / INFERRED-strong content (=SWPST carrying MSW* code) | ANL12 12.4/12.5; DSEG:1097,1099,1197 |
| 3 | 0x080240B4 | OUT param: SINTRAN writes the ND-100 WORD ADDRESS of the requester's MSGTOSW = the SWPINFO double at SWMSG.HSWPI/SWPIN. Swapper `h riom`s from it into [0x240BC] | INFERRED (strong) | MP:2861-2866; *trace*: the source of the RIOM is a MESSBUFF |
| 4 | b.24 | A STACK LOCAL in the swapper's frame (result slot), NOT a DSEG cell | PROVEN | DEEP:153 |

0x080240BC = destination buffer / record base (`r:= $1000440274` x15) —
DSEG:1100,1198.

### 4d. NUMPA: which parameters are written back (PROVEN)

MONICO/MCCO, CC-P2-N500.md sec 359-372 quoted at CAT:120-128:
OKMONICO T:=0 / EMONICO T:=1; MONICO: FUNCV(13):=return value, KFLIP(11):=error
flag, NUMPA(12):=0, MICFU(6):=3MONCO(0o24); MCCO: N5STA(2):=MSGN500(1),
proc-desc:=[XADPR(144)], PSTAT:=5ACTIVE.

NUMPA = how many MON-call params the microcode writes back into the caller's
frame; 5ACTSWAPPER sets 6 with comment `% Par #2 & par #3 will be written into`
(MP:2884); trap-restart variant sets 4 (CAT:128). This is how 0x240B0 and 0x240B4
are filled: they are parameters of the swapper's monitor call.

NUMPA is genuinely a PER-PARAMETER BITMASK on the MSWSWAIT path (PROVEN,
MP:471-489): read SKFLI(0o11); if no error, for each of PRET2/PRET4/PRET5/PRET6
(requester offsets 0o13/0o15/0o16/0o17) that is nonzero, copy the double into
SWMSG.RETP2/RETP4/RETP5/RETP6 (0o102/0o106/0o110/0o112) and set bit 1/3/4/5 in
L; finally `X:=SWMSG; A:=L; *AAX NUMPA; STATX`.

## 5. What the swapper writes back

### 5a. SWPFU(0o101)

The request code from the swapper to SINTRAN (table 4b). The function code at 0x240B8 does not
come from here (ANL12 12.3/12.5).

### 5b. SWPST(0o103) on the return path = ERROR CODE (PROVEN, MP:952-961)

`*AAX SWPST; LDATX; A=:D; IF A><0 THEN` -> zero HSWPI+SWPIN -> read
CSWPM.SPFLA(0o143); nonzero -> EMONICO with SWPST as error code + XACTRDY; else
SWPD2 (restart ND-100 proc with the code in N5STA). **SWPST is used in both
directions.**

OK path (MP:968-1002): RN5STATUS(CSWPM); if A/\17777=SWPPING read MICFU;
3SWMESS -> restart ND-100 proc with ANSWER preserving A/\160000; 3START -> set
3TRACO; 3WMONCO -> restore write-back descriptor (SM26N->26NRB, SM26A->26ADD).
MSCRS(0o30)/MSCRENEWVERS(0o32): copy SWMSG.RETP4+1 into CSWPM[0o10]
(MP:974-977).

### 5c. The code 66B

Dispatch indices 6,7,16,25,26,27 share one shape — set a local to constant
0o66, zero+test an always-zero adjacent local, `call 1000003057`, which issues
MON 377B sub-fn 2 (LSWPAGE). Cite swapper-k01-handlers.md:298-302,305-309,
370-372,439-448,475-496; what 66B means is not known.

A possible answer (INFERRED): LSWPAGE MP:1077 reads `IF
XABSFUNC/\77=60 THEN XABSFUNC+6=:XABSFUNC FI % Use func=66 instead of 60` —
i.e. 0o66 is an ND-100 ABSTR (MON 131) DISC FUNCTION CODE (0o60 plain
transfer, 0o66 disc-optimised), and XABSFUNC is a word of the 11-word block
moved from SWMSG+SWPINFO (MP:1072). Whether the constant 66B becomes
parameter 2 of the LSWPAGE call with 7 parameters was not checked.

### 5d. Error codes

| Code | Symbol | Meaning | Grade | Cite |
|---|---|---|---|---|
| 0o2047 | SWPFA = SWPFATAL | FATAL ERROR FROM SWAPPER | PROVEN spelled out | L07:4128; 5P-P2-MON60.NPL:79 |
| 0o2067 | EILPH | UNIQUE symbol at 002067; truncated name | PROVEN val / INFERRED name | L07:1346 |
| 0o2070 | EPFIN = EPFINSWAP | PAGE FAULT IN SWAPPER — fatal, XRSTARTALL | PROVEN | L07:1535; MP:881 |
| 0o1030 | ILADS | UNIQUE resolution for 001030 ("illegal address") | PROVEN val / INFERRED name | L07:6266 |
| 0o1031 | — | **NO SYMBOL with value 001031 in L07 — OPEN** | OPEN | searched N500-SYMBOLS + SYMBOL-1-LIST |
| 0o55 | — | **AMBIGUOUS — 20+ symbols share 000055** (5BRKP:19, 5SERR:218, DALCD:415, UFRIE:1165, PAD7D:2396, FPAR1:2638, RESDB:3137, 5D52:3199, SSIXR:3207, CMSET:3469, 5DPA7:3746, BRKCH:3823, ER29:3863, SUNIH:4789, SEGFI:4816, SWATI:4820, XRRNL:6497, XFSFM:6552, XWAIT:6847, XXVSX:6928). Unresolvable from the symbol table alone | OPEN | L07 as listed |
| 0o1055 | SWDER = SWDERR | disc transfer error: `X:=SWMSG; A:=1055; CALL EMONICO % Error in transfer (swderr=1055)` | PROVEN | L07:3184; MP:1111 |
| 0o25 | — | "YOU ARE NOT AUTHORIZE TO DO THIS" (non-SWMSG MON 377B) | PROVEN | MP:1354 |
| 0o2005 | ILTRA | unknown trap (D>53) | PROVEN | L07:6680; MP:866 |
| 0o2142 | ESCST | escape typed while using swapper | PROVEN | L07:393; MP:947 |
| 0o2054 / 0o2103 | EIMDCONF / EILOCS | memory-pattern-test / CS-verify errors in 030-S3SM5 | PROVEN | CAT:467 |

Swapper error band (PROVEN, swapper\N500-SYMBOLS.SYMB): SWADE=2040 ...
NOMAS=2046, SWPFA=2047, MEMNA=2050, MICFA=2051.

## 6. The message of function 24 (30B): set up a segment

Function 24 of the swapper (the value 24 in `SWFUN`) makes the descriptor of a physical segment from the message. The routine is at 1000006134, the stores at 1000006253-1000006306 of `swapper/swapper-k01-pseg.asm`. The offsets in these instructions (`r.20`, `r.36`) are **bytes**, octal; the word offset of
section 1 is half of that.

| Byte offset | Word | Field | Seen in a run *(emulator)* |
|---|---|---|---|
| 0, 2 | 0, 1 | link | 0xFFFF |
| 4 | 2 | `N5STA` | 6 (`SWPPING`) |
| 6 | 3 | `SENDE` | 1 |
| 14 | 6 | `MICFU` | 5 (`3SWMESS`) |
| 16 | 7 | `SWFUN` | 0x18 = 24 |
| 20 | 10 | number of the physical segment (`h1 := r.20`) | 0x000E for segment 14 |
| 22, 26, 32 | 11, 13, 15 | double words, stored in the descriptor at 0, 26B and 62B | |
| 34 | 16 | first character of the file name | 0x41 `A`, 0x42 `B` |
| 36 | 17 | state word, stored in the descriptor at 4 | 0x8340, 0x8180, 0xDE00, 0xE580, 0xEB2C |
| 40 | 20 | | 0 |
| 42 | 21 | the logical device number of the swap file | 0x0240 |

**The state** is a number of 4 bits: `(state word >> 10) & 0xF`. In the descriptor that is bits 26-29 of the word at 4 (`getbf r.4,$32,$4`). The five values above give 0, 0, 7, 9 and 10.

**Tables of states.** The swapper tests the state in tables of one bit for each state, with `bi test` and the state as index. A `bi` operand is counted from the lowest bit of each byte, so the bytes `00 E0 00 00` mean the states 13, 14 and 15. Read in `swapper/SWAPPER-K01.DSEG`:

| Table | Bytes | States | Tested at |
|---|---|---|---|
| 1000224744 | 00 E0 00 00 | 13, 14, 15 (the segment may get new pages) | 4745, 22076, 35217 |
| 1000224754 | C0 00 00 00 | 6, 7 | 6357 |
| 1000224760, 1000224764 | 4F F8 00 00 | 0, 1, 2, 3, 6, 11-15 | 6412, 6445 |
| 1000224770 | 47 00 00 00 | 0, 1, 2, 6 | 6324 |

A page that is on disc is read with `LNEWSWAP` whatever the state is. A page that has never been written needs a state from the first table; then the swapper asks for a new page with `LALLOPAGE`. Otherwise the program gets `NO SUCH PAGE`.

*(emulator)* A new, empty file connected as a segment for writing with MON 412B had state 10, not in the first table, and no pages on disc. Whether a real machine gives that file the same state is not known.

## 7. Connecting a file as a segment (MON 60B function 13B) (PROVEN)

In `SINTRAN/NPL-SOURCE/NPL/5P-P2-MON60.NPL`:

- `N500M`, the entry of MON 60B, jumps through the table `5IFUNC` on the function number.
- `ICONNFI`, the part before: copies the file name from parameter `5P1` (200 bytes, `FRUSMOVE`) and the file type from `5P3` (4 bytes, `XFRUSMOVE`) into the buffer. For MON 412B `5P3` is the access type.
- `5NOPAR` then calls `FPT2ENTRY`, "ENTER ND-500 SYSTEM MONITOR". The connecting itself, with the descriptor and the message of section 6, is done in `030-S3SM5`.
- `FCONNFI`, the part after: gives the number of the open file back to the user.

The table of open files in SINTRAN L is `OPTAB` = 147515B = 0xCF4D, 2 words for each entry; the pool for the files is `BPOOL` = 0xCFCD. Word 5 of an entry there is the file type; bit 3 (10B) = indexed file.

## 8. Not known

1. What words 2, 3, 4, 10-17, 110 and 112 of the message mean for each MSW code. Two places to read: `60B-076B-ITOSWP.pseudo.c` and `510B-CallSwapper.pseudo.c` under `tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/`.
2. The ND-100 instruction that copies SWPST into the parameter at [0x240B0] (ANL12); perhaps in `030-S3SM5`, which reads SWPST at 106004B and calls MON 377B at 106006B.
3. The names of the error codes 1031B and 55B.
4. The full names of 17 of the MSW codes.
5. Which part of `030-S3SM5` chooses the state of a segment.
