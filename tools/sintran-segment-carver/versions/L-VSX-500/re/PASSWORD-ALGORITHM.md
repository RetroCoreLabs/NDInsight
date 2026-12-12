# SINTRAN III password algorithm (L-VSX-500 / L07) - VERIFIED

Full path: `tools/sintran-segment-carver/versions/L-VSX-500/re/PASSWORD-ALGORITHM.md`

Status: **VERIFIED** against several real stored account values (multiple
passwords, including letters, digits, and special characters, across two different
users to rule out any per-user salt) and against the ND-100 instruction reference.
This supersedes the earlier `README-password-login.md`, which was written on a
mis-based carve and is invalid.

---

## 1. The algorithm

SINTRAN stores each user's password as a single **16-bit word**. It is not a
cryptographic hash - the typed string is folded into one word:

```
acc = 0
for each typed password character, until CR (015B):
    c   = toupper(char)                 # ONLY a-z -> A-Z; digits and symbols unchanged
    acc = ( ROL16(acc, 3) + c ) & 0xFFFF
stored_password_word = acc
```

- `ROL16(x,3)` = rotate the 16-bit value left by 3 bits.
- `c` is the character's ASCII value after uppercasing **letters only**.
- The result is a pure function of the string: **case-insensitive** and **not
  salted** (independent of user id - two users with the same password get the same
  word).

### What is proven vs inferred (the facit is the disassembly)

- **PROVEN from the disassembly**: the fold loop is `acc = ROL16(acc,3) + char`,
  adding the character **unmasked** (`RADD SA DT` adds the full A register). See
  section 2.
- **PROVEN by test vectors**: letters are uppercased (`ford` == `FORD`), so the
  character-read path uppercases `a-z`.
- **NOT proven here**: whether the character is masked to 7 bits. The fold loop does
  not mask; the read routine (`JPL I 23 -> 027032`) would be the only place, but that
  routine is resident / runtime-linked and is not resolvable from the carved images
  (it reads as zero in the resident common-code image). A web description claims
  "value of character (7 bits)"; that is plausible (ND-100 terminals are 7-bit and
  drivers strip the parity bit) but it is NOT confirmed by our disassembly, so this
  implementation does NOT apply a 7-bit mask. It only matters for bytes >= 0x80,
  which cannot be typed on a normal terminal.

### 1.1 Character handling

The only transform is uppercasing of `a-z` (add nothing / clear bit 5 for letters
in 0x61-0x7A). Everything else is added to the fold by its raw ASCII value:

- **Digits `0-9`** (0x30-0x39): unchanged. (A blanket "clear bit 5" would be WRONG -
  digits have bit 5 set, so it would corrupt them.)
- **Special / punctuation** (e.g. `!`, `-`): unchanged and fully valid in passwords.
  So the usable password alphabet is much larger than just `[A-Z0-9]`.

### 1.2 Test vectors (all values DECIMAL) - illustrative words

These are freshly computed example strings (not any real account):

| Password    | Decimal | Octal    | Hex    | Note                          |
|-------------|---------|----------|--------|-------------------------------|
| `ORANGE`    | 14378   | 0o34052  | 0x382A | letters only                  |
| `TIGER42`   | 37323   | 0o110713 | 0x91CB | letters + digits              |
| `COFFEE7`   | 32983   | 0o100327 | 0x80D7 | letters + digit               |
| `sky-9`     | 56806   | 0o156746 | 0xDDE6 | lowercase + special char `-`  |

`ORANGE`, `orange`, `OrAnGe` all produce 14378 (case-insensitivity confirmed).
`sky-9` shows that lowercase is uppercased (`SKY`) while the `-` passes through.

### 1.3 IMPORTANT: the stored value is DECIMAL

When read back from the user table, the value is shown in **decimal**. Reading it as
octal is a trap: `ORANGE` = 14378 decimal, which is `0o34052` octal - NOT `0o14378`
(that would be 6664). An early brute force failed for exactly this base confusion.

---

## 2. Where it lives (verified disassembly)

Segment **S3CP** (command processor), loads at octal 030000 (hex `0x3000`).
Routine **`LOGIN`** at octal 060616 (hex `0x618E`).

The password is read with echo OFF and folded inline:

```
060750  STZ ,B -145
060751  STZ ,B -200          ; acc := 0
060752  SAA -1
060753  MON 3                ; ECHOM - turn echo OFF (hidden entry)
060754  JPL I 23             ; read one char -> A (read routine uppercases letters)
060755  SAT 15               ; T := 015B (CR)
060756  SKP IF DA UEQ ST     ; char == CR ?
060757  JMP 65               ; -> done (061044)
...
060766  RADD CLD ST DA       ; A := char
060767  LDT ,B -200          ; T := acc
060770  SHT ROT 3            ; T := ROL16(T,3)
060771  RADD SA DT           ; T := T + char
060772  STT ,B -200          ; acc := T
060773  JMP -17              ; -> next char (060754)
...
061044  SAA 1 / MON 3        ; ECHOM - echo back ON
```

### 2.1 Instruction decode (checked against `nd100-markdown/docs/cpu_documentation.md`)

- `SHT ROT 3` (155003B): shift T, shift_type = ROT (bits 10-9 = 01, most/least
  significant bits connected), count = 3, bit 5 = 0 => shift LEFT. So this is a
  16-bit rotate-left-by-3. VERIFIED.
- `RADD SA DT` (146056B): register add, source = A (SA), destination = T (DT), no
  CLD/CM1 => `T := T + A`. VERIFIED.
- `RADD CLD ST DA` (146165B): CLD clears the destination first, source = T =>
  `A := T`. VERIFIED.
- `LDT ,B -200` / `STT ,B -200`: load/store the accumulator from the stack frame.

Note on an earlier mistake: `RORA` (opcode 145400B) is **register inclusive-OR**,
NOT "rotate"; `REXO` (145000B) is XOR. A prior analysis mis-read `RORA` as rotate.
Rotation is only done by the shift instructions (`SHT`/`SHA`/`SHD`) with `ROT`.

---

## 3. The octal-digit fixed point (CONFIRMED login bypass)

**This is not a rumour - it is provably and confirmed true.** Feeding a stored value
back in as its own octal digits reconstructs that exact value, for EVERY 16-bit
value, and it has been confirmed to log in. The reason:

Because `ROL16(acc,3)` equals `acc*8` whenever the top 3 bits of `acc` are zero, the
fold is exactly **Horner's method in base 8**:

```
acc = acc*8 + digit
```

When you feed a stored value V back in as its own **octal digits** (as raw byte
values 0..7), every intermediate `acc` is a prefix of V's octal expansion. The
prefix before the final digit is `floor(V/8) <= 0o17777 = 8191 < 2^13`, so its top 3
bits are always zero - meaning `ROL16 = *8` at every step, with no wrap. The digits
therefore rebuild V exactly, for **any** 16-bit value.

Example (from the rumour): value `0o12345` -> feed bytes 1,2,3,4,5 ->
`((((1*8+2)*8+3)*8+4)*8+5)` = 5349 = `0o12345`. It comes back.

**Consequence (confirmed): anyone who can read the stored octal word can log in
without the original password**, by entering that word's octal digits as their raw
byte values 0..7. This always reconstructs the stored value - no cracking, no
wordlist, no search.

How it is entered (this is the mechanism, not a limitation):
- The digits are entered as their **raw byte values `0x00`-`0x07`** (control bytes
  NUL..BEL) - NOT the ASCII digit characters `'0'`-`'7'` (0x30-0x37, which fold to
  something else). On a terminal these are simply **Ctrl-A .. Ctrl-G** (Ctrl-A =
  0x01 ... Ctrl-G = 0x07; the digit 0 = NUL = Ctrl-@).
- The read path uppercases only `a-z`, so these control bytes pass straight into the
  fold unchanged, which is exactly why the reconstruction is exact.
- **The login read accepts them.** LOGIN sets break strategy 1 (`SAA 1 / MON 4`
  BRKM) which per the Monitor Calls manual = "break on control characters (ASCII <
  32 and DEL)". Control characters are therefore break characters that the driver
  delivers to the read - the same mechanism by which CR (015B) terminates input -
  so 0x01-0x07 are handed to the fold loop, which folds every char that is not CR.
  Caveat: byte 0x00 (NUL, the digit `0`) is commonly swallowed by the driver, and
  BEL (0x07) may be special on some setups; confirm end to end on the live system by
  logging in with the octal digits typed as Ctrl-A..Ctrl-G for a value with no 0
  digit.

### 3.1 Live confirmation on a real machine (2026-10-29)

Confirmed end to end on D100 (RetroCore emulated ND-120CX, SINTRAN III VSX/500 K),
terminal line on TCP port 9010.

- A throwaway user `BACKTEST` was created and given the password `AF`. `AF` folds
  to the 16-bit word **590 decimal = octal 1116** (`A`=65, then `ROL16(65,3)+70` =
  590).
- **Control:** logging in with the real password `AF` at the `PASSWORD:` prompt
  returned `OK` and reached the `@` command prompt.
- **Backdoor:** logging in again, but sending the raw bytes `01 01 01 06` (the
  octal digits of 1116) followed by CR at the `PASSWORD:` prompt, also returned
  `OK` and reached `@` - a login with no knowledge of the string `AF`. The
  octal-fixed-point reconstruction authenticates on the real machine.
- A wrong password gives a blank line and returns to a fresh `ENTER` prompt - no
  error text.

**The login is throttled, and that is the real limit on a terminal brute force.**
MEASURED on the same machine: each consecutive failed login on a line adds roughly
another second of delay before the next prompt - the per-attempt time climbed
`0.5, 1.7, 2.8, ... 9.5 s` over ten failures, then reset to ~0.35 s and climbed
again. A clean 20-sample window averaged **2.82 s per attempt** (floor without the
penalty ~0.35 s). From a count-up starting at 0, reaching word 590 is 591 attempts:
~28 min at the measured average, ~3 min at the no-penalty floor; the whole 65536-word
space is ~2.1 days at the average, ~6.4 h at the floor. Worse, the penalty
**persists per line**: after a run of dozens of failed logins closed its connection,
a newly attached line would not present `ENTER` for a long cool-down. And the NUL/BEL
caveat bites - octal digits `0` and `7` send raw NUL/BEL, which periodically desync
the login dialog. A terminal-side count-up to any specific word is therefore slow and
self-defending. **The practical attack is offline:** read the stored 16-bit word from
the user table on disk (see `../../../../SINTRAN/Filesystem/on-disk-format/user-entry.md`,
section 4.2) and invert it with `sintran-passcrack.c` below - instant, no login needed.

The terminal driver is `sintran-login-bruteforce.py` (same folder): it drives the
`ENTER` / `PASSWORD:` dialog over plain TCP, sends each candidate word's octal digits
as raw bytes, and recovers from a desync by re-anchoring the line. Options added while
running the experiments in this section:

- `--mode estimate --samples N [--known W]` - time N attempts and print the projections.
- `--mode run [--start W] [--max-attempts N]` - count up until the stored word logs in.
- `--reset-user SYSTEM --reset-pass "" --reset-every K` - every K failures, log a valid
  account in and out to re-zero the hard-lockout counter (§3.2); set K to
  max-enter-count minus 1.
- `--clean-only` - skip words whose octal form has a 0 or 7 digit; they are not
  enterable from a terminal and corrupt the line (§3.3).

It detects `OK` (hit), `*** TOO MANY ATTEMPTS TO ENTER ***` (lockout) and a fresh
`ENTER` (miss), and reports resets, desyncs and skips. NOTE from §3.3: even with
`--reset-every`, a long run degrades the line (the escalating delay a login does not
clear), so a full terminal sweep does not complete without operator `CLEAR-ENTER-COUNT`.

### 3.2 The failed-login delay and the enter-count lockout (carved 2026-10-29)

The delay and lockout that make the terminal brute force slow were carved from the
`LOGIN` routine in segment `S3CP` (`segments-ref/003-S3CP/003-S3CP.asm`), the same
routine that holds the fold loop (section 2). All addresses octal.

**The failed-login counter is PER TERMINAL, not per user.** The running count lives
in the LOGIN dialog frame (`,B -44`) and increments on every wrong attempt *before
any user is validated* - a different user name may be typed each attempt and the tally
still belongs to the line. When the max is reached the disable status is written to
the **terminal datafield** (`061067 LDX ,B -146` - that pointer is the terminal/device
datafield, as the nearby `IOXT` at `060721` confirms - then `STA ,X 22`). The operator
commands confirm it: `CLEAR-ENTER-COUNT <terminal number>` and
`SET-MAX-ENTER-COUNT <terminal number> ...` both take a TERMINAL number, and the
manual says "the terminal will be disabled" (ND-30.003.007, p.188-189). This is a
different counter from the per-USER "enter count" (byte 1 of the 64-byte user entry -
the number of concurrent sessions, incremented on successful entry and decremented at
logout); that one is not the failed-login lockout.

**The failed-attempt counter is a login-dialog-local word at frame offset `,B -44`.**
It is touched in exactly three places in all of S3CP (`grep ',B -44'`):

| Addr | Instruction | Meaning |
|------|-------------|---------|
| `060670` | `STZ ,B -44` | zeroed in LOGIN's setup block - the start of every login dialog |
| `061064` | `LDT ,B -44` then `SKP IF DT MGRE SA` | compare the count against the max |
| `061147` | `MIN ,B -44` | +1 on each wrong password |

**The delay** is `061145 LDA 112` / `061146 MON 104` (SuspendProgram / HOLD) /
`061147 MIN ,B -44` - the job is suspended on every wrong password, then the counter
is bumped. That `MON 104` HOLD is the per-attempt delay measured live in section 3.1.

**The max is `,B -43`** (the per-terminal maximum enter count, loaded into the login
frame). The gate at `061060`-`061066`: if `-43` is `-1` the check is off (unlimited
retries - the `SET-MAX-ENTER-COUNT ... <feature wanted?>` "off" option); otherwise,
when the count reaches the max, control falls through to a disable path at `061067`
(`SAA 13` / `LDX ,B -146` / `STA ,X 22` / `MON 261` SystemControl) that writes a
persistent status into the terminal datafield and stops offering attempts.

**Consequence - does a correct login reset the "too many attempts" count?** No
instruction on the success path (from `061156`) clears `,B -44`. But the counter is
dialog-local and is zeroed at the top of *every* login sequence (`060670`), so it
resets at the start of each new login dialog regardless of how the previous one ended
- not because a login succeeded, but because every fresh `ENTER` dialog starts at 0.
The persistent "terminal disabled / *** TOO MANY ATTEMPTS TO ENTER ***" state is the
separate thing written by the disable path; the success path does not clear it, and
only the Service Program command `CLEAR-ENTER-COUNT <termno> Y` resets it (manual
ND-30.003.007, p.188-189). `SET-MAX-ENTER-COUNT <termno> <feature?> [<max>]
<memory?> <save-area?>` sets the limit (recommended 5..20).

**Resetting the count without the Service Program.** Because `,B -44` is re-zeroed
only on entry to `LOGIN` (`060670`), and a wrong password loops back to `061001`
(past that `STZ`) while a *correct* login exits `LOGIN` and the following logout
returns to a fresh `ENTER` that re-enters at `060616`, a **valid login + logout
re-zeroes the per-terminal failed count on that same line**. So an actor who holds
any one valid account can keep the running count below `,B -43` indefinitely by
interleaving a login/logout before the limit, and never trip the persistent lockout.
Two limits on how much this matters: (1) it only avoids the lockout if the reset
happens *before* the count reaches the max - once the disable path at `061067` has
written the terminal-datafield flag, only `CLEAR-ENTER-COUNT` clears it; and (2) it
does not remove the per-attempt `MON 104` HOLD delay, so it converts "stops after N"
into "continues slowly", not into a fast attack. The practical attack remains offline
(read the stored word, invert with `sintran-passcrack.c`), not the terminal.

**Live confirmation (2026-10-29).** On D100, `SET-MAX-ENTER-COUNT` = 5 on the brute
line, target `BACKTEST` with password `N` (word 78, octal 116):

- Control, no reset: five wrong passwords (words 73-77, the HOLD delay climbing
  1.8 -> 4.8 s each), then the sixth attempt was refused with
  `*** TOO MANY ATTEMPTS TO ENTER ***` - locked, one guess short of the hit.
- Reset run: four wrong, then a real `SYSTEM` login+logout (counter zeroed), then
  two more - and the second logged in (word 78). 6 attempts, 1 reset, 26.7 s.

So the valid-login reset defeats the lockout in practice. It does NOT defeat the HOLD
delay (the run still averaged ~4.4 s/attempt), so it converts "stops at the max" into
"runs slowly", consistent with the two caveats above.

**Operational note:** `SET-MAX-ENTER-COUNT` and `CLEAR-ENTER-COUNT` take the LOGICAL
DEVICE NUMBER from `@WHO` (octal), not the RetroCore "TERMINAL n" label - a wrong
number gives `ILLEGAL PARAMETER`. On this machine the first telnet line (RetroCore
"TERMINAL 5") is logical `36B` and the second ("TERMINAL 6") is `37B`.

**PROVEN:** the `,B -44` counter (zeroed at dialog entry, +1 per failure, drives the
`MON 104` HOLD, compared against `,B -43` with `SKP IF DT MGRE SA`, disable path on
reaching the max; a valid login/logout re-enters `LOGIN` and re-zeroes it) - now also
confirmed live by the control-vs-reset runs above. **NOT byte-proven here:** that the disable path's datafield field
`,X 22` is the same persistent `ENTCT` (144134B) that `CLEAR-ENTER-COUNT` resets (it
is strongly implied, not confirmed); the `MON 261` subfunction detail; and why the
live delay appeared to reset about every ten attempts within one connection (needs
the HOLD-duration value `LDA 112` and the disable path traced further).

### 3.3 Full-run attempt, and the time to exhaust the space (2026-10-29)

Ronny asked to run the whole thing - crack `BACKTEST` (password `AF`, word 590) from
word 0 with the `SYSTEM`-login reset keeping the lockout at bay - and measure how long
to get in, and the max time to try all 16 bits. Two findings came out of it, one of
them unexpected.

**(1) Most of the 16-bit space is NOT enterable from a terminal.** A word is only
reachable if every octal digit is 1..6. A digit 0 is NUL and a digit 7 is BEL: the
driver swallows or mishandles them, so the word both cannot be entered AND corrupts
the login line for the following attempts (measured: an uncorrected run from 0 died
at ~word 11, inside the NUL/BEL-heavy low range). Counting the reachable words:

| | words |
|---|---|
| whole 16-bit space | 65536 |
| reachable (octal digits 1..6 only) | **17106** |
| not enterable (some digit 0 or 7) | 48430 |

So the terminal octal-backdoor can reach only ~26% of the stored-word space; a word
whose octal form contains a 0 or 7 (e.g. SYSTEM's blank = word 0) is not crackable
this way at all. The offline attack (read the word off disk, invert with
`sintran-passcrack.c`) has no such limit - it covers all 65536.

**Decimal-vs-octal trap (this bit us).** Reachability is about the OCTAL digits, which
is what the backdoor types as raw bytes - NOT the decimal spelling of the word. Example:
`AF` folds to word **590 decimal**, which ends in a `0`, so it *looks* unreachable. But
590 decimal = **1116 octal**, digits 1,1,1,6 - no 0, no 7 - so `AF` IS reachable, and
its backdoor keystrokes are `01 01 01 06`. Always decide reachability from `oct(word)`,
never from the decimal digits.

**(2) Even the reachable space could not be swept to completion live.** With the
unreachable words skipped (`--clean-only`) and a `SYSTEM` reset every 4 failures, the
run got 25 clean attempts in with ZERO desyncs and crossed the max-enter-count=5
lockout SIX times - so the reset reliably defeats the hard lockout. But the
per-attempt time kept CLIMBING regardless (25 attempts took 9.2 min, ~22 s each and
rising), and after ~word 33 a `SYSTEM` reset login itself failed and the line could
not be resynced - the connection had degraded to unusable. The crack to word 590 did
NOT complete.

**What that means (observation, not byte-proven):** the valid-login reset clears the
HARD-lockout counter (the dialog-local `,B -44`, §3.2) - that is why the lockout never
tripped across six resets - but it does NOT clear the escalating DELAY. The delay kept
growing across the whole connection despite the resets, which means it is driven by a
persistent per-terminal count that a successful login does not reset (the `ENTCT`
candidate), separate from `,B -44`. The line slows until a single `MON 104` HOLD
outlasts any reasonable read timeout, and then nothing on that line works. Only
`CLEAR-ENTER-COUNT` (or, presumably, a cold start) clears it.

**The time to try all 16 bits, honestly stated:**

- A terminal sweep of the 17106 reachable words, at the already-degrading ~22 s/attempt
  measured here, is on the order of **4+ days** - and that is a floor, because the rate
  was still rising and the line became unusable after ~25 attempts. In practice a
  terminal sweep does not complete at all without periodic `CLEAR-ENTER-COUNT` from a
  second (operator) session, which an attacker does not have.
- The 48430 non-reachable words cannot be tried from a terminal at any speed.
- The offline read-and-invert attack covers all 65536 words instantly (the stored word
  is a single 16-bit value; §4-§6). That - not the terminal - is the real exposure.

This is the empirical bottom line of the whole exercise: the SINTRAN login is slow and
self-defending enough that brute-forcing it through the terminal is not practical, even
with the lockout-reset trick; the password scheme's actual weakness is the 16-bit fold
being trivially invertible once the stored word is read.

---

## 4. Brute forcer

`sintran-passcrack.c` (same folder) inverts the fold by exhaustive search. Build and
run under Linux:

```bash
gcc -O2 -o passcrack sintran-passcrack.c
./passcrack
# Target password value (decimal, or octal with trailing b/B): 14378
# Max password length [10]: 6
# Include special characters (e.g. { [ ] } \ | ) ? [y/N]: <Enter>
# ... -> MATCH: "ORANGE"
```

Prompts:
- **Target value** - decimal (e.g. `14378`) or octal with a trailing `b`/`B`
  (e.g. `34052b`). Masked to 16 bits.
- **Max length** - press Enter for the default 10.
- **Special characters** - `y` extends the alphabet from `[A-Z0-9]` (36) to also
  include the punctuation set `!"#$%&'()*+,-./:;<=>?@[\]^_`{|}~` (68 total). Default
  is No. Real passwords can contain specials, so a `[A-Z0-9]`-only run will not find
  those.

Search space is `alphabet^L`, so short lengths finish quickly; long lengths may run a
very long time. A Unicode/ANSI progress bar shows coverage. Because the fold is
16-bit, many strings collide - the tool reports the FIRST match in search order,
which is not necessarily the original password.

## 5. Wordlist database (instant reverse lookup)

`sintran-passdb.c` (same folder) precomputes a reverse table from a wordlist such as
`rockyou.txt` (~14M entries). Because the fold output is only 16 bits, there are just
**65536 possible values**, so the "database" is a direct-indexed table of 65536 slots
(value -> one password producing it). Lookup is O(1) - a single 64-byte read at
`offset = 32 + value*64`.

```bash
gcc -O2 -o passdb sintran-passdb.c
./passdb build rockyou.txt rockyou.db          # fold every word, fill the table
./passdb lookup rockyou.db 14378               # decimal, or octal ending in b/B
#   found     -> prints the password, exit code 1
#   not found -> prints 'password not found', exit code 0
```

The DB is ~4 MB regardless of wordlist size (65536 x 64-byte slots + 32-byte header).
Per value it keeps the **most word-like** entry (most letters), then the **shortest**,
then the first seen - so a readable `FORD` is preferred over a numeric collision like
`032291`. If the only wordlist entry that folds to a value is numeric, that is what
you get. Any stored password is still just a **collision** (it folds to the value and
authenticates), not necessarily the original password.

Per value it keeps the most word-like entry (most letters), then shortest, then
first-seen, so a readable collision is preferred (see section 6).

### 5.1 Collisions are the whole point

Login compares only the 16-bit fold, never the original string, and ~14M passwords
map onto 65536 values (~214 per value on average). So **any** string with the
matching value logs in. `passcrack` and `passdb` therefore return *a* working
password, not necessarily the one that was set - and that is sufficient to
authenticate. This 16-bit fold offers no meaningful resistance to an attacker who can
read the stored value (or who can just try wordlist collisions).

## 6. Security assessment: a 16-bit "hash" is trivially reversible

The fold output is a single 16-bit word - only **65536 possible values** for the
entire password space. Two consequences:

1. **A wordlist database is not even needed.** Exhaustively folding short `[A-Z0-9]`
   strings covers the whole value space almost immediately:

   | Max length | Distinct values reachable | Strings folded |
   |------------|---------------------------|----------------|
   | <= 3       | 3,328  (5.1 %)            | 47,988         |
   | <= 4       | 26,870 (41.0 %)           | 1,727,604      |
   | <= 5       | ~65,500 (~100 %)          | ~60,000,000    |

   Every 16-bit value has a short `[A-Z0-9]` preimage, so `passcrack` inverts ANY
   stored value in well under a second on a modern CPU - no wordlist required.
   `passdb` is retained only because it returns a *recognizable* real word when one
   exists (a plausible-looking password), whereas `passcrack` returns the first
   preimage in search order (often gibberish).

2. **The scheme provides essentially no protection.** Anyone who can read the stored
   16-bit word (from the user table on disk, or via the octal-digit fixed point in
   section 3) can recover a working password instantly. There is no salt, the key
   space is 2^16, and collisions are dense (~214 per value against a 14M wordlist).
   In modern terms this is an obfuscation, not a hash.

This is a property of the design, verified end to end: the algorithm reversed from
the S3CP disassembly, the reversibility measured empirically, and both directions
checked against real stored values.
