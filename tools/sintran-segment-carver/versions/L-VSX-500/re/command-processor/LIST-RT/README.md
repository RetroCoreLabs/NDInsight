# LIST-RT-PROGRAMS, LIST-SERVERS and LIST-RT-ACCOUNT (S3CP) - L07

Carve 2026-12-09, with measurements on lane 2 (SINTRAN III VSX/500 L on nd100x, nd-lang
`docs/measurements/list-rt-commands-2026-12-09.md`, command file `tools/image/lane2-commands/LRT1.cmds` as SYSTEM on
terminal 1). All numbers octal. Marks as in `../ITEM1-MAIN-COMMAND-LOOP.md`: **[byte]** read in the carved words,
**[measured]** seen on lane 2, **[not read]** not carved.

Files read: `../../003-S3CP.dis` (S3CP, base 030000B) and the segment `../../../segments/003-S3CP.bin` for the
texts. A cell is written "cell -> value". The disassembler's "; -> address" after `JPL I ,B -nn` / `JMP I ,B -nn` is
wrong for these (they go through frame cells: B-37 the routine entry, B-36 the routine exit, B-35 the text writer,
as in the other carves); the P-relative ones are right.

## 1. The command table [byte]

| Record | Name | Word 1 | Routine | Class (word 3) | Label |
|---|---|---|---|---|---|
| 052643 | LIST-RT-PROGRAMS | 000000 | 072744 | 1 (RT and SYSTEM) | LRTPR |
| 053557 | LIST-SERVERS | 000000 | 107053 | 2 (SYSTEM) | LSSRV |
| 053713 | LIST-RT-ACCOUNT | 000000 | 122403 | 1 (RT and SYSTEM) | - |

(`../cmdtable-L07.generated.md` rows 89, 204, 227.) The manual ND-60.128.5 gives LIST-RT-PROGRAMS `<output file>`
(default TERMINAL), "all RT-programs known by name to the RT-Loader", and LIST-RT-ACCOUNT with no parameter.

## 2. Texts [byte]

| Word | Text (`'` ends it, `$` a line end) |
|---|---|
| 072657 | `  NAME  RT-DESC  PRIOR STATUS    P-REG  T.LEFT  INTERV   ACTUAL SEGM$$` |
| 031522 | ` RTWAIT ` |
| 031527 | ` PASSIVE` |
| 031534 | ` IO-WAIT` |
| 031541 | ` READY  ` |
| 031546 | ` W-QUEUE` |
| 031553 | 7 spaces |
| 031557 | ` RTOFF` |
| 107026 | `INDEX   START-CODE    PROGRAM    VERSION` (no line end) |
| 122135 | `$NOT IMPLEMENTED` |
| 121124 (odd byte) | `$ACCOUNTING ERROR: FILE SYSTEM ERROR:` |

## 3. LRTPR 072744B, LIST-RT-PROGRAMS [byte unless marked]

```
072744  D := L ; call B-37 (entry)
072746  call 036722 (cell 073110)          the output file: OUTPUT FILE:, open; P+1 error -> exit B-36   [036722 not read; its
                                           behaviour measured: question, NO SUCH FILE NAME, "NAME" a new file]
072750  A := 072657 (cell 073111) ; call B-35      the heading, two line ends
072752  B-200 := M[004020] (cell 073112 -> 004020, LDA I): the first RT description
072754  X := B-200 ; T := M[004323] (cell 073113)  ; if X >= T (unsigned) -> 073102: close (MON 43), exit
072760  A := X,1 (STATU) ; bit 9 set and bit 0 set -> 073076 (next)          [what bit 0 is: not read]
072765  call 040014 (cell 073115) with a name buffer ; P+1 (no name) -> 073076 (next)
        = only descriptions whose name the RT loader knows are listed (the manual says the same)
072771  call 004273, 004414 (cells 073116, 073117)  [not read]
072775  call 036530 (cell 073120): the name, 8 characters, a 0 character printed as a space
072776  A := B-200 ; call 040325 (cell 073121): the address, octal                   ("%7oB" [measured])
073000  call 006704 (cell 073122)  [not read]
073004  A := X,3 (PRITY) ; call 040413 (cell 073107)                               (decimal in 7 [measured])
073006  if X,13 (WLINK) == 0:
            STATU bit 13 set -> " RTWAIT ", else " PASSIVE"
        else:
            STATU bit 15 set -> " IO-WAIT"
            else B-176 (a value set at 073002) against M[004013] (cell 073127):
                 T >= A -> " READY  ", else " W-QUEUE"                       [what 004013 holds: not read]
073033  call B-35 (the state text)
073034  X := X,25 (RTDLG) ; A := physical word 0 there (LDATX 0) = P ; call 040325       (P-REG)
073041  if X,0 (TLINK) != 0 (in the time queue): D A := M[M[073133]] (the clock) ; X,4/5 (DTIM) ;
            call 072723 then 072734 (the time left)                            [072723/072734 not read]
        else the 7 spaces (031553)
073054  if STATU bit 12 set: X,6/7 (DTIN) ; call 072734 (the interval) ; else the 7 spaces
073064  A := X,15 (ACT2S) ; call 040325 ; A := X,14 (ACT1S) ; call 040325     (ACTUAL SEGM: ACT2S first)
073070  STATU bit 9 set -> " RTOFF" (031557)
073075  call 026750 (cell 073135): the line end
073076  B-200 := B-200 + 26B ; -> 072754                                      (5RTSI = 26B words a description)
```

## 4. LSSRV 107053B, LIST-SERVERS [byte unless marked]

```
107053  D := L ; call B-37
107055  call 036722 (cell 107166): the output file, as LRTPR ; P+1 -> exit
107057  A := 4 ; call 026736 (cell 107167): 4 spaces
107061  A := 107026 (cell 107170) ; call B-35: the heading, no line end
107063  X := M[106774] = 106660 : the table, 2 words an entry, read through the other page table (PTM bit cleared)
107064  loop: D A := X,0/1 ; A == 177777 -> 107161 (end) ; A == 0 -> next entry (107157)
107073  B-200 := X ; B-176 := D AND 77 (cell 107171)                       START-CODE
107077  call 106721 (cell 107172): MON 151 (GetRTAddress) on the entry ; -1 -> next entry
107100  B-177 := the RT description
107104  A := (X - M[106773]) / 2 ; B-173 := A                                INDEX
107113  B-174 := (RT description),11 (SEGM1) ; segment table entry M[004321] + 10B * SEGM1 ;
        word 2 there AND 77, shifted left 10, + 3 -> B-175                   (where the version text is)
107127  call 026750: the line end, before each server
107130  INDEX: call 040325 ; 1 space (026736) ; START-CODE: call 040325 ; 9 spaces
107140  A := B-177 ; call 036475 (cell 107200): the RT program's name, 0 characters NOT printed (no padding);
        no name: the address in octal (036525)
107142  5 spaces ; call 010500 with A := 000527 (cells 107201, 107202)          [not read]
107146  A := B-175, T := B-174 ; call 107237 (the version text from the segment) ; then B-35 (print it)
        or call 010506 with A := 000527                                        [which way gives "?": not read]
107156  next entry: X + 2
107161  call 026750: the line end after the last ; MON 43 close ; exit
```

## 4a. The server table at 106660B (carved 2026-12-09) [byte]

The table is NOT all 0: in `003-S3CP.bin` (load 030000B, nd100-dis -b 030000) it is

```
106660  014513 000002   NKSERV  (RT description in 044-S3IDPIT; LIST-RT-PROGRAMS on lane 2 names 14513B NKSERV)
106662  014541 000000   NKNAME
106664  014615 000002   PROMAN
106666  014643 000000   EVMESG
106670  014671 000002   BOPCOM
106672  014717 000002   MTSERV
106674  106716 100002   word 2 bit 15 set; 106716B holds 042120 030460 030047 - not decoded
106676  0 ... 0         free entries (an entry of 0 is passed over)
106714  177777          end
```

Pairs { RT description address, start code in bits 0-5 (LSSRV: D AND 77) }. The six RT descriptions are all
26B words apart, status 2, priority 36B (30), as LIST-RT-PROGRAMS printed them. Lane 2's LIST-SERVERS printed exactly
these six, INDEX 0B-5B, START-CODE 2 0 2 0 2 2 (nd-lang `docs/measurements/list-rt-commands-2026-12-09.md` section 2),
so this is the table LSSRV lists: a server table fixed when the system is generated, **not XMSG's name table**. The
entry at 106674B is not printed on lane 2; why (the bit-15 path at 106726B-106732B) is [not read].

LSSRV reads it with the PTM bit cleared (107064B `BSET ZRO SSPTM`, `LDD ,X 0`, `BSET ONE SSPTM`), i.e. through the
other page table. Which segment that page table maps at 106660B when S3CP runs is [not found]; the contents in the
S3CP image match lane 2 entry for entry. The routine at 106723B walks the same table and gives `MON 100` (RT) to each
entry whose RT description is passive (word 13B = 0), word 0 and word 1 tests at 106755B-106761B [not read in
detail]; that it is START-SERVERS is a GUESS, NOT VALIDATED.

## 5. 122403B, LIST-RT-ACCOUNT [byte]

```
122403  D := L ; call B-37
122405  A := M[007247] (cell 122462, resident) ; == 177777 : text 122135 "$NOT IMPLEMENTED" ; exit
122414  MON 122 (reserve; A := M[122464] = 005263)
122416  X := 146206 (cell 122465), T := 3, A := 145373 (cell 122466) ; MON 50 (open) ; error -> 122561
        146206 is all 0 in the carved image: the file name is put there at run time   [which file: not read]
122423  MON 76 (block size 14B) ; then MON 117 reads, entry by entry                [the listing: not read]
```

Lane 2: every form (no parameter, `DUMMY`, `TERMINAL`, `X,Y`) printed an empty line, `ACCOUNTING ERROR: FILE SYSTEM
ERROR:`, `NO SUCH FILE NAME`, an empty line [measured]. No question is asked.

## 6. What is measured on lane 2 (LRT1)

- LIST-RT-PROGRAMS and LIST-SERVERS ask `OUTPUT FILE: ` when no parameter is given; an empty answer is the terminal;
  `TERMINAL,X` lists the same (the second parameter passed over); `NOSUCHFILE`: empty line, `NO SUCH FILE NAME`,
  empty line; `"LRTX"` made LRTX:SYMB with the same text as the terminal, even parity; `LIST-RT-PRO` and `LIST-SERV`
  are taken.
- Columns (LIST-RT-PROGRAMS): name right-aligned in 8, address `%7o` + `B`, priority decimal in 7, the 8-character
  state text, P `%7o` + `B`, time left and interval decimal in 7 or 7 spaces each, ACT2S and ACT1S `%7o` + `B`,
  ` RTOFF`; the line end.
- Columns (LIST-SERVERS): 4 spaces and the heading; for each server a line end, INDEX `%7o` + `B`, a space,
  START-CODE `%7o` + `B`, 9 spaces, the name, 5 spaces, the version text; a line end after the last.
