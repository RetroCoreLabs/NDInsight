# STOP-SYSTEM with an ND-5000: what SINTRAN does, and what the ND-5000 must answer

What the command `stop-system` does in SINTRAN III L when an ND-5000 (SAMSON) is connected over the octobus: the NPL code, the
mailbox words it uses, and the answer the ND-5000 must give.

---

## 1. In short

- SINTRAN asks each ND-5000 to clear its cache and forget its process (`X5CLR := 0o77` and kick 3), and waits until `X5CLR` is zero.
- The wait is limited to 1000 turns. Without an answer SINTRAN calls `ERRFATAL`.
- Then the ND-5000 is reset, and a power failure is simulated. That stops the ND-100.
- **`stop-system` prints nothing.** The sign of success is that the ND-100 stops: on a real machine the RUN lamp goes out.

Seen on the RetroCore emulator, with an ND-5000 that did not yet answer kick 3:

```
before stop-system   X5CPU=0001 X5ACT=0001 X5PRO=FFFF X5CLR=0000 X5CCL=0000   ND-100 running
after stop-system    X5CPU=0001 X5ACT=0001 X5PRO=FFFF X5CLR=003F X5CCL=0000   ND-100 stopped
```

`X5CPU=0001` is `MPACTIVE`, so the wait loop was entered. `X5CLR` kept the `0o77` (`0x3F`) that SINTRAN wrote. The console was silent. With the answer described in
section 4, `X5CLR` ends 0000 and `X5CCL` 0001.

---

## 2. What

The monitor-level continuation of the command is `ST0PSYS`, `MP-P2-N500.NPL:3759` (octal
`147433`). Header comment: *"TERMINATE ALL ND-500S (IF ANY) AND SIMULATE POWER FAILURE"*.

```npl
ST0PSYS: *IOF                                          % interrupts off
   IF PN500D><0 AND 5MSINIT BIT 5INBUF THEN            % ND-500 present AND mailbox initialised
     CALL SLOCK; GO BYPASS                             % take the ND-500 semaphore
     "S5CPUDF"=:B
     DO WHILE B<<="E5CPUDF"                            % ---- loop 1: ask every CPU to clear ----
        IF CPUAVAILABLE BIT 5ALIVE AND A/\5CPUTYPE=SAMSON THEN
           T:=5MBBANK; X:=MAILINK; *AAX X5CPU; LDATX
           IF A><0 THEN                                % CPU active?
              77; *AAX X5CLR-X5CPU; STATX              % X5CLR := 0o77
              CLRKICK; CALL XKICK500                   % kick 3
           FI
        FI
        B+5CPUDFSZ
     OD
     "S5CPUDF"=:B
     DO WHILE B<<="E5CPUDF"                            % ---- loop 2: wait for them ----
        IF CPUAVAILABLE BIT 5ALIVE AND A/\5CPUTYPE=SAMSON THEN
           T:=5MBBANK; X:=MAILINK; *AAX X5CPU; LDATX
           IF A-MPACTIVE=0 THEN                        % CPU active?
              1000-=:L                                 % bounded: -1000 .. 0
              *AAX X5CLR-X5CPU
              DO  *LDATX
                  WHILE A><0 AND L><0                  % Functions executed ?
                  L+1
              OD
              IF L=0 THEN CALL ERRFATAL FI             % gave up
           FI
        FI
        B+5CPUDFSZ
     OD
     FOR X:=0 TO 10000 DO D+1; A:=A+C; OD              % delay reset-cpu
BYPASS: "RS5CPU"; *IRW LV12B DP                        % "reset cpu" to the ACCP
     LV12; *MST PID
     *ION
     FOR X:=0 TO 10000 DO D+1; A:=A+C; OD              % delay stop-system
     CALL SUNLOCK
   FI
   "PPWFAIL"; *IRW LV14B DP                            % continue in "power fail" on level 14
   LV14;      *MST PID
   *ION
   GO STUPR
```

The sequence is, in order:

1. **Interrupts off**, then gate on `PN500D != 0 AND 5MSINIT BIT 5INBUF` - an ND-500/5000 is
   configured AND its mailbox has been initialised. If not, everything below is skipped and it
   goes straight to the power-fail step.
2. **Take the ND-500 semaphore** (`SLOCK`).
3. **Loop 1 - request the clear.** For each CPU datafield between `S5CPUDF` and `E5CPUDF` whose
   `CPUAVAILABLE` has `5ALIVE` set and whose `5CPUTYPE` is `SAMSON`: read `X5CPU` from the
   per-CPU mailbox extension block; if it is non-zero, write `0o77` into `X5CLR` and send kick
   `CLRKICK` (=3) via `XKICK500`. The NPL comment spells out what `0o77` means:
   *"Clear data tsb+cache+dump+forget process"*.
4. **Loop 2 - wait for the clear.** Walk the same table again. This time the activity test is
   `X5CPU = MPACTIVE` (`MPACT=000001`, so **1**), not merely non-zero. If it matches, poll
   `X5CLR` up to 1000 times waiting for it to read **zero** - the NPL comment is
   *"Functions executed ?"*. If the counter runs out, `CALL ERRFATAL`.
5. **Reset the CPU.** After a spin delay, send `RS5CPU` to the ACCP on level 12.
6. **Simulate power failure.** `PPWFAIL` on level 14, then `GO STUPR`. The power-fail handler is
   what actually stops the processor. `PH-P2-RESTART.NPL:349` carries the matching note:
   *"CAN ALSO BE CALLED BY THE STOP-SYSTEM COMMAND"*.

**`stop-system` gives no message on the console.** Its successful outcome is the ND-100 halting. On real hardware that is the front-panel RUN indicator going out. A program that
waits for a text to see that SINTRAN has stopped will wait for ever; it must look at the run state of the CPU.

### 2.1 Mailbox words involved

Per-CPU extension block, word offsets from the L07 symbol tables
(`SINTRAN/NPL-SOURCE/SYMBOLS/L07/N500-SYMBOLS.SYMB.TXT`); byte offset = word * 2:

| Symbol | Word | Byte | Role in stop-system |
|---|---|---|---|
| `X5CPU` | 4 | 0x08 | activity test; loop 1 wants non-zero, loop 2 wants exactly `MPACTIVE`=1 |
| `X5ACT` | 5 | 0x0A | not used by stop-system (that is the activation work flag) |
| `X5PRO` | 6 | 0x0C | not used by stop-system |
| `X5CLR` | 0o10 = 8 | 0x10 | **the clear-function mask.** SINTRAN writes `0o77`, then polls for 0 |
| `X5CCL` | 0o11 = 9 | 0x12 | cache-clear counter, read/compared elsewhere |

Constants: `MPACT=000001`, `5ALIV=000015`, `STUPR=032034`.

---

## 3. The wait is limited

Loop 2's wait is **bounded**: `L` starts at `-1000` and increments, and the loop condition is
`A><0 AND L><0`. An ND-5000 that never clears `X5CLR` makes the loop run 1000 iterations and exit
with `L=0`, which calls `ERRFATAL` - it does not spin forever. A stop-system that hangs has another cause.

---

## 4. What the ND-5000 must answer

> After `CLRKICK`, the ND-5000 must make `X5CLR` read **zero** within 1000 ND-100 poll
> iterations, or SINTRAN calls `ERRFATAL`.

In the ND-5800 microcode (B30) kick 3 goes to `OCB_KICK03`, control-store address `025522`:

1. it reads `X5CLR` (extension block word `0o10`);
2. `MSG_CLEAR_1` clears the caches by the mask, and `X5CCL` is set to 1;
3. it writes `X5CLR := 0`, the acknowledge;
4. if bit 15 was set in the mask, it waits in `OCB_WAITSEX` until word `0o24` (byte 0x28) of the **global header** is zero, and calls `SCAN_ACCP` in each turn;
5. `X5PRO` is set to -1 (idle).

The writes were recorded by running the microcode, see
[OCTOBUS-KICK-AND-MAILBOX-GAP-REGISTER-2026-07-30.md](OCTOBUS-KICK-AND-MAILBOX-GAP-REGISTER-2026-07-30.md) section 3.
`ST0PSYS` never sets bit 15, so step 4 is not used at stop-system.

### 4.1 The other writer of X5CLR: the swapper's clear-function message

`MP-P2-N500.NPL:1222-1235`, label `LMPCLR`, comment **"Clear-function; ND5000 only"** - so this
path is octobus-specific by construction:

```npl
LMPCLR:
   T:=5MBBANK; X:=SWMSG; *AAX 5DP2; LDATX      % mask arrives in the swapper message, word 5DP2
   A=:SWPCLRMASK
   CALL SLOCK; 0/\0
   A:="S5CPUDF":=:B=:SWCPU
   DO WHILE B<<="E5CPUDF"
      IF B><SWCPU AND CPUAVAILABLE BIT 5ALIVE
      AND C5STAT NBIT BHPFAIL AND SPREF=0 THEN
         T:=5MBBANK; X:=MAILINK; *AAX X5CPU; LDATX; AAX -X5CPU
         IF A=MPACTIVE THEN
            SWPCLRMASK; T:=5MBBANK; *AAX X5CLR; STATX
            CLRKICK; CALL XKICK500
         FI
      FI
      B+5CPUDFSZ
   OD
   CALL SUNLOCK
```

Two things worth noting:

- The mask is **not** a constant here - it is `SWPCLRMASK`, taken from the swapper's own message
  at `SWMSG + 5DP2`. So bit 15 (the `OCB_WAITSEX` trigger) can be set on this path. An emulator must read the mask from `X5CLR`, and not assume
  `0o77`.
- `LMPCLR` **does not poll** `X5CLR`. It writes, kicks, and answers OK
  (`OKMONICO`/`XACTRDY`). Only `ST0PSYS` waits. So a missing clear handshake is silent on the
  swapper path and only becomes visible at shutdown.

## 5. Sources

- `SINTRAN/NPL-SOURCE/NPL/MP-P2-N500.NPL:3759` - `ST0PSYS`
- `SINTRAN/NPL-SOURCE/NPL/MP-P2-N500.NPL:1222` - `LMPCLR`
- `SINTRAN/NPL-SOURCE/NPL/PH-P2-RESTART.NPL:102,349` - `X5CLR` zeroing on restart; stop-system note
- `SINTRAN/NPL-SOURCE/SYMBOLS/L07/N500-SYMBOLS.SYMB.TXT` - `X5CPU/X5ACT/X5PRO/X5CLR/X5CCL`, `MPACT`, `5ALIV`
- `SINTRAN/ND5000/ND5800-MICROCODE-ACCP-OCTOBUS-CATALOG.md` - `OCB_DEC_K`, `OCB_KICK03` (025522)
- `SINTRAN/ND5000/CARVE-ANSWER-ND5000-ACTIVATION-WORKFLAG.md` - extension-block layout table
