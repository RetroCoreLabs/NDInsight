# From RUN to a running ND-500 program: how the swapper gets its work

What happens after `RUN` in the ND-500 monitor, step by step, and when `5ACTSWAPPER` gives the swapper something to do.

**Where it comes from.** The NPL source of SINTRAN L (`MP-P2-N500.NPL`, `RP-P2-N500.NPL`) for the logic, and the L07 symbol tables (`SINTRAN/NPL-SOURCE/SYMBOLS/L07/`) for the values. The NPL source is not of exactly the same revision as the L07 binaries. Related:
[ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md](ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md), [CARVE-SWAPPER-CONTEXT-BLOCK-BUILDER-2026-07-20.md](CARVE-SWAPPER-CONTEXT-BLOCK-BUILDER-2026-07-20.md).

`[V]` = read in the symbols or the source, `[I]` = inferred, `[OPEN]` = not known. Numbers are octal unless they start with `0x`.

---

## In short

1. **What calls `5ACTSWAPPER` / posts real `SWPINFO` work?** A **PAGE FAULT taken by a RUNNING ND-500
   process** (the domain, or any placed process). The fault arrives as a level-12 STOP message; SINTRAN's
   driver decodes it (`DECOMESS` -> `TRAPDECODER`) and, for trap 46 = PAGE FAULT, calls `5ACTSWAPPER`,
   which writes `SWMSG.SWPINFO` (`HSWPI=104`) to point at the faulting message. It is **NOT** an explicit
   activation issued by RUN, and RUN does **NOT** post swapper work directly. `[V]`

2. **What an emulator must do.** The domain must really start to run (`RUN` gives a `3START` = mailbox 23B) and then stop with a real level-12 message: a PAGE FAULT (`STOPR=TRAPCODE`, `TRAPN=46`), which goes to the swapper, or a MONITOR CALL (`STOPR=MOCALL`), which goes to `MCHANDLE`. `[V]`

3. **The swapper must be ready first.** As long as the swapper's own start (process 0) is not finished, `RUN` answers "NO WELL DEFINED PROGRAM" and the domain is never started (*emulator*).

---

## THE CHAIN (per-hop, graded)

```
operator RUN
  -> [H0] RUNN precondition (well-defined program)         [V]
  -> [H1] RUNN issues domain 3START (mailbox 23B)           [I]
  -> [H2] domain EXECUTES on the ND-500 CPU                 [I]
        |-- (a) MON call -> STOPR=MOCALL  -> DECOMESS -> MCHANDLE -> output "NLL:"   [V]
        `-- (b) page fault -> STOPR=TRAPCODE, TRAPN=46 -> DECOMESS -> TRAPDECODER    [V]
  -> [H3] TRAPDECODER: trap 46 = PAGE FAULT, not swapper's own -> CALL 5ACTSWAPPER   [V]
  -> [H4] 5ACTSWAPPER: SWMSG.SWPINFO := faulting message; reactivate swapper         [V]
  -> [H5] swapper wakes with REAL work, pages the fault in (5SWRT/MON 131), restarts [V/I]
        domain -> domain continues -> NLL:
```

### H0 - RUN precondition [V]
`RUN`/`GO`/`CONTINUE` all issue `RUNN` = MON 60 subfn `12B`; its "well defined program" runnable state is
set only on the all-success path of PLACE's `START-STANDARD-DOMAIN @043011`. Source:
`ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md` section 1.

### H1 - RUN starts the DOMAIN via mailbox `3START` [I]
The domain is activated by a mailbox message carrying `MICFU = 3START`. Symbol `[V]`: `3STAR=000023`
(= mailbox **23B StartProcess**, `SYMBOLS\L07\*`). The N5XXC driver dispatch has `3START` in slot 23
(`STAOPP`, `MP-P2-N500.NPL:398`). The exact `RUNN -> 3START` emission site is on the ND-100 monitor side
(`nd-500-mon` J04) and is `[I]` here.

### H2 - the domain executes and STOPS for service [V]
When the running ND-500 process needs the ND-100, the CPU stops and a level-12 message is delivered to
SINTRAN's driver kernel (`N500`, `NXTMSG` ex-queue loop). The **answer decoder** is `DECOMESS`
(`MP-P2-N500.NPL:803-819`, src `135161`):

```
135167  *MICFU@3 LDATX                                      % MIC.FUNC
135170  IF A=3MONCO OR A=3TRACO OR A=3START OR A=3WMONCO THEN
135204     *AAX STOPR; LDATX
135210     IF A=MOCALL     THEN CALL MCHANDLE               % STOP-REASON = MONITOR CALL
135214     ELSE IF A=5FMOCALL THEN CALL MCHANDLE            %              = file-transfer moncall
135221     ELSE IF A=TRAPCODE THEN CALL TRAPDECODER         %              = TRAP  (-> page-fault path)
135226     ELSE CALL 5RRTWT
```
Symbol pins `[V]`: `MOCAL=000001` (`MOCALL`), `TRAPC=000002` (`TRAPCODE`), `3MONC=000024`, `3STAR=000023`.
- **(a) MON-call sub-path** `[V]`: the LINKAGE-LOADER domain prints `NLL:` through terminal-output
  monitor calls; each stops the CPU with `STOPR=MOCALL` and is serviced by `MCHANDEL`
  (`MP-P2-N500.NPL:1267`, src `136764`), which does the I/O and restarts the domain. **This path never
  touches the swapper.**
- **(b) trap sub-path** `[V]`: a non-resident reference stops with `STOPR=TRAPCODE` -> `TRAPDECODER`.

(A second entry to the same code, `DECOERRMESS` `135240`, routes an error-answer with `TRAPN=46` and a
legal micro-func straight to `ITRAPDECODER` - same page-fault handling.)

### H3 - TRAPDECODER: page fault -> activate swapper [V]
`TRAPDECODER` (`MP-P2-N500.NPL:859-895`, src `135314`):

```
135320  *AAX TRAPN-1; LDDTX                 % D = TRAPNO
135324  IF D>53 THEN ... UNKNOWN TRAP
135327  ELSE IF D = 46 THEN                 % PAGE FAULT
135336  ITRAPDECODER: IF X >< SWMSG THEN
135354     *5RECE@3 LDATX                   % RECEIVER
135357     IF A-5SWPROC=0 GO ITRPERR        % page fault IN the swapper -> background monitor
135361     MSWPFAULT SHZ 10 + D             % pack reason
135364     *AAX TRAPN; STATX
135367     CALL 5ACTSWAPPER                 % <=== ACTIVATE THE SWAPPER
```
Symbol pins `[V]`: `TRAPN=000016` (trap-number field in the message), `MSWPF=000012` (`MSWPFAULT`),
`5SWPR=011254` (`5SWPROC` = swapper process descriptor / receiver id). The NPL comment names `D = 46`
as PAGE FAULT (octal-vs-decimal of the literal not resolved here; the comment is authoritative for
meaning). `[V for the branch, I for the literal base]`

`5ACTSWAPPER` is also called from three other sites, all "a process needs the pager":
`SWMC` (swapper monitor call, `141765`), the `LNEWSWAP` chain that serves the next FIFO waiter
(`136037`), and the resident-place path (`134154`). `[V - grep of MP-P2-N500.NPL]`

### H4 - 5ACTSWAPPER posts the work into SWPINFO [V]
`5ACTSWAPPER` (`MP-P2-N500.NPL:2851-2908`, src `144762`); entry `X = message requiring service`:

```
144766  X=:D=:MSGTOSW; A:=5MBBANK
144771  *NNC24,CNVWADR                       % multiport phys addr of the message
144774  AD=:CMSGTOSW
144775  SWPWAIT; CALL WN5STATUS              % mark faulting proc "waiting for swapper"
144777  X:=SWMSG; CALL RN5STATUS
145001  IF A=PSWWAIT THEN                    % swapper FREE?
145006     AD:=CMSGTOSW; *AAX HSWPI; STDTX   %   SWMSG.SWPINFO := &message   <=== REAL WORK POSTED
145011     SWACTIVE; *AAX SWPFU-HSWPI; STATX %   SWMSG.SWPFU := active
145054     X:=SWMSG; *AAX SWPST; STATX       %   SWMSG.SWPST := reason (page fault)
145071     3MONCO; *MICFU@3 STATX            %   MICFU := 3MONCO (restart swapper after moncall)
145073     CALL MCCO ; CALL XACTRDY          %   reactivate the ND-500 (the swapper)
145111  ELSE
145112     % swapper BUSY -> insert message into the Swap-wait FIFO (X5SWF), served later by LNEWSWAP
```
Symbol pins `[V]`: `HSWPI=000104` (`SWMSG.SWPINFO`), `SWPFU=000101`, `SWPST=000103`, `3MONC=000024`.
This is the write that makes `SWPINFO` non-zero. **It runs only because a running process faulted.**

### H5 - swapper services the fault, restarts the domain [V/I]
Parked process 0 (the swapper) wakes, reads `SWMSG.SWPINFO` to find its work, and pages the fault in.
The disk transfer is done by the ND-100 RT-program `5SWRT` (`RP-P2-N500.NPL:16-58`, src `126464`):
`A:=SWMSG+"SWPINFO"=:D:=5MBBANK; AD=:DSWMSG` (phys addr of `SWPINFO`), then `ABSLI; *MON 131` (ABSTR
disk read of the page). On completion `MONICO`/`5RRTWT` restarts the faulted domain, which resumes and
runs on toward `NLL:`. `[V for 5SWRT/MON 131; I for the full loop-back]`

### The cold-start init message is DISTINCT from fault work [V/I]
At swapper START, `SWMESS`/`MSWSTART` (`MP-P2-N500.NPL:428-462`, src `133635`) also writes
`SWMSG.SWPINFO` (`133654`), but to the swapper's own START message (`MSWST=000007`), not a page-fault
work item. So `SWPINFO` is written on two different occasions: cold-start init (SWMESS) and per-fault
work (5ACTSWAPPER). `[V/I]`

---

## What must be in place before the domain runs

1. **The swapper must finish its own start and wait.** At a cold start it gets its START message through `SWMSG.SWPINFO` (`SWMESS`/`MSWSTART`). It must be able to fetch it with `RIOM`; otherwise it stops with a fatal error, and `PLACE-DOMAIN` does not finish
   ([OCTOBUS-SWAPPER-HANDOFF-2026-07-25.md](OCTOBUS-SWAPPER-HANDOFF-2026-07-25.md) section 6). `[V]`
2. **`RUN` sends a `3START` (mailbox 23B) for the domain.** It does so only when the placing has succeeded (H0). `[V]`
3. **The domain runs, and each stop reaches SINTRAN as a message on level 12:**
   - **Monitor calls** (this is how `NLL:` is printed): stop with `STOPR=MOCALL`, then `DECOMESS -> MCHANDLE` does the output. This needs the swapper only if the domain has page faults. `[V]`
   - **Page faults**: stop with `STOPR=TRAPCODE` and `TRAPN=46`. Only that runs `TRAPDECODER -> 5ACTSWAPPER` and fetches the page with `5SWRT` (`MON 131`). `[V]`
4. `RUN` gives the swapper no work: it gets work only when a running process has a page fault (H2b -> H3 -> H4). A `SWPINFO` written by hand does not replace that. `[V]`

**Not known:** whether `LINKAGE-LOAD-H02` has page faults at all. If `PLACE-DOMAIN` has put all its segments in memory (many `14B RESIWR` messages were seen), it can come to `NLL:` with monitor calls only, and the swapper stays idle.

---

## Evidence index

| Claim | Source | Grade |
|---|---|---|
| DECOMESS routes STOPR=TRAPCODE -> TRAPDECODER, MOCALL -> MCHANDLE | `MP-P2-N500.NPL:803-819` (135161) | [V] |
| TRAPDECODER: trap 46 = PAGE FAULT -> CALL 5ACTSWAPPER | `MP-P2-N500.NPL:859-895` (135314) | [V] |
| DECOERRMESS: TRAPN=46 + legal micfunc -> ITRAPDECODER | `MP-P2-N500.NPL:836-844` (135240) | [V] |
| 5ACTSWAPPER writes SWMSG.SWPINFO := faulting msg, or FIFO-queues | `MP-P2-N500.NPL:2851-2908` (144762) | [V] |
| 5ACTSWAPPER call sites (TRAPDECODER/SWMC/LNEWSWAP/resident-place) | grep `MP-P2-N500.NPL` (510/879/1052/2050) | [V] |
| SWMESS/MSWSTART sets SWPINFO to the START message (cold-start) | `MP-P2-N500.NPL:428-462` (133635) | [V/I] |
| Domain start = mailbox 3START (=23B); N5XXC slot 23 = STAOPP | `MP-P2-N500.NPL:398`; `3STAR=000023` | [V/I] |
| MCHANDEL services domain monitor calls (NLL: output path) | `MP-P2-N500.NPL:1267` (136764) | [V] |
| 5SWRT pages the fault in via MON 131 ABSTR | `RP-P2-N500.NPL:16-58` (126464) | [V] |
| Field/code values HSWPI/TRAPN/SWPFU/SWPST/3MONCO/3START/MOCALL/TRAPCODE/5SWPROC/MSWPFAULT | `SYMBOLS\L07\*.TXT` | [V] |
| Whether LINKAGE-LOAD-H02 demand-faults or runs resident | not seen | [OPEN] |
