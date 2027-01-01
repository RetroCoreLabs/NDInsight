# SINTRAN III Boot, Initial Commands & Mode Files — Setup Guide

> **Purpose.** Explain how a SINTRAN III machine boots, how the INITIAL-COMMAND chain and the
> `HENT-MODE` / `LOAD-MODE` mode files fit together, and give a **working, automated** startup
> (XMSG + network links + TADADM + COSMOS Basic) so the machine comes up ready with no manual
> typing.
>
> **Where the statements come from.** `[manual]` = taken verbatim/adapted from
> *ND-30.003.7 EN SINTRAN III System Supervisor* (sections 3.2–3.3 and Appendix H).
> `[obs]` = observed in real mode files from disk images (see
> [research/HDD-IMAGE-FINDINGS.md](research/HDD-IMAGE-FINDINGS.md)).
> `[seen]` = seen on a running SINTRAN, in an emulator.
> `[example]` = an example: the main directory `PACK-ONE` on `DISC-75MB-1`, project number `3200`, and a
> node with the neighbours D100, D102 and D103. **Put in the values of your own machine before use.**

Related: [08-AUTOMATIC-BOOT-INITIAL-COMMANDS.md](08-AUTOMATIC-BOOT-INITIAL-COMMANDS.md),
[06-STARTUP-AND-TERMINAL-CONFIG.md](06-STARTUP-AND-TERMINAL-CONFIG.md),
COSMOS Basic: [../Communication/COSMOS Basic/COSMOS-Basic-Install-Guide.md](../Communication/COSMOS%20Basic/COSMOS-Basic-Install-Guide.md).

> **Mode file templates** built from this guide live in
> [mode-files/](mode-files/README.md): `HENT-MODE.MODE`, `LOAD-MODE.BATC`, `LOAD-MODE.MODE`,
> `XMSG-START.MODE`, `DUMP-REENTRANT.MODE`. COSMOS boot wiring:
> [../Communication/COSMOS Basic/COS-BOOT-WIRING.md](../Communication/COSMOS%20Basic/COS-BOOT-WIRING.md).
> The sections below explain what those files do and why.

---

## 1. The two kinds of start `[manual]`

SINTRAN distinguishes **cold start** and **warm start**. Both end the same way — by running a
batch job called `LOAD-MODE` — but they differ in what precedes it.

### Cold start
A full reload of SINTRAN from disk (bootstrap / MACM → SINTRAN image). Everything that lives in
memory-resident segments must be rebuilt.

**Important: on a cold start the initial commands are NOT executed** `[seen]`. The
freshly loaded image has no usable initial-command buffer, so nothing auto-runs. An **operator must
manually** get the system back on its feet:

1. Enter the main directory:  `@ENTER-DIRECTORY PACK-ONE DISC-75MB-1 0`
2. Log in as SYSTEM:  `ESC` → `ENTER SYSTEM` → password.
3. Run the cold-start mode file by hand:  `@MODE (SYSTEM)HENT-MODE:MODE,,,`

`HENT-MODE:MODE` then does the actual cold-start work:

1. **Defines the initial commands** (`@INITIAL-COMMAND` / `@NEXT-INITIAL-COMMAND`) — these get
   stored inside the SINTRAN image and survive later **warm** starts. This is why subsequent warm
   starts *can* auto-run; the cold start is what populates the buffer in the first place.
2. Enters directories, defines the segment file, `INITIALIZE-BACKGROUND-PROGRAMS`, `RTENTER`.
3. Loads memory-resident drivers/subsystems reentrant (DMAC, XMSG, COSMOS `COS-HENT`, editors…).
4. Finishes with the same tail as a warm start: start batch processor 1 and append `LOAD-MODE`.

So cold start = **manual** (`ENTER-DIRECTORY`, log in, `@MODE HENT-MODE:MODE`); warm start =
**automatic** (SINTRAN runs the initial commands that HENT-MODE stored last time).

### In an emulator

Automatic start needs the disk image to be **written back**, because the initial commands are stored in
the SINTRAN image area on the disk `[seen]`:

- **The emulator keeps changes to the disk image:** run `HENT-MODE` once after a cold start. Every later
  launch is a warm start and runs `LOAD-MODE` by itself.
- **The emulator throws changes away at the end** (a demo in a web browser, for example): every launch is a
  warm start from the same image. Set the image up first, in an emulator that keeps the changes, and use
  that image; then every launch comes up by itself.

### Warm start
The bootstrap copies the saved SINTRAN **image area** into the **memory area** and starts it;
the segment file (with all the reentrant dumps from the last cold start) is still intact. SINTRAN
then automatically executes the **initial commands** stored in the image. `[manual, 3.2.1–3.2.2]`

So: **reentrant/segment loading happens at cold start (HENT-MODE); starting the already-loaded
subsystems happens on every warm start (LOAD-MODE).** This is why COSMOS ships two files —
`COS-HENT-*` (cold) and `COS-START-*` (warm).

---

## 2. The INITIAL-COMMAND chain `[manual]`

The initial commands are a small command buffer (**max 256 characters total** for all of them)
stored in the SINTRAN image. On a warm start SINTRAN runs them automatically. They are **defined**
by these commands (normally placed in `HENT-MODE:MODE`, but you can also type them live as SYSTEM):

```
@INITIAL-COMMAND      <command>        ← clears the buffer, defines command #1
@NEXT-INITIAL-COMMAND  <command>        ← appends the next command
@LIST-INITIAL-COMMANDS <output-file>    ← show what is currently defined
```

Notes `[manual, 3.2.2]`:
- The command after `@INITIAL-COMMAND` is **not** prefixed with `@`.
- `@INITIAL-COMMAND` **clears the whole buffer** — to change one entry you must retype the
  entire list.
- Keep it short (256-char limit); push everything else into `LOAD-MODE`.

### The canonical chain `[manual, 3.2.2 + Appendix H.3]`

```
ENTER-DIRECTORY <dir> <device> 0            ; enter the main/system directory
CONNECT-FILE SYSTEM-OUTPUT-1 105 W          ; open a log file for the batch output
CLOSE-FILE 105
SET-ERROR-DEVICE 1
BATCH 1                                      ; start batch processor 1
APPEND-BATCH 1 LOAD-MODE:BATC SYSTEM-OUTPUT-1  ; queue the warm-start job
```

### A chain that stops too early

A list with only this line:

```
ENTER-DIRECTORY PACK-ONE DISC-75MB-1 0
```

enters the disk and **stops**. It never starts a batch processor and never appends `LOAD-MODE`, so after a
boot the machine stands at a prompt and XMSG, TADADM, COSMOS and `SET-AVAILABLE` must be typed by hand.

**The full chain** (type these live as user SYSTEM once; they stay in the image across warm starts, and are
also written into `HENT-MODE:MODE` for cold starts) `[example]`:

```
@INITIAL-COMMAND ENTER-DIRECTORY PACK-ONE DISC-75MB-1 0
@NEXT-INITIAL-COMMAND CONNECT-FILE SYSTEM-OUTPUT-1 105 W
@NEXT-INITIAL-COMMAND CLOSE-FILE 105
@NEXT-INITIAL-COMMAND SET-ERROR-DEVICE 1
@NEXT-INITIAL-COMMAND BATCH 1
@NEXT-INITIAL-COMMAND APPEND-BATCH 1 LOAD-MODE:BATC SYSTEM-OUTPUT-1
```

Verify with `@LIST-INITIAL-COMMANDS,` (trailing comma = output to terminal). Character count is
well under the 256 limit.

> **Recovery if a warm start ever runs with no initial commands** `[manual, 3.2.2]`: log in as
> SYSTEM (you will see `NO MAIN DIRECTORY OK`), then `@ENTER-DIRECTORY PACK-ONE DISC-75MB-1 0`,
> `@LOGOUT`, log in again, `@BATCH`, `@APPEND-BATCH 1 LOAD-MODE:BATC SYS-OUTPUT-1`.

---

## 3. Mode file vs batch file — naming that matters

- A **mode file** (`:MODE`) is a script of `@`-commands run by `@MODE (user)file:MODE,,,`.
- A **batch file** (`:BATC`) is run by a batch processor. Its **first line must be
  `@ENTER SYSTEM,<password>,,<project>`** and it ends with the batch terminator. `[manual]`
- `LOAD-MODE` is appended to batch processor 1, so it must be a **batch job** — the manual always
  names it **`LOAD-MODE:BATC`**. A file named `LOAD-MODE:MODE` that starts with `@ENTER SYSTEM,...` is
  written as a batch job under the wrong type: save it as `LOAD-MODE:BATC`, or make the `APPEND-BATCH`
  line name the file you keep.

---

## 4. Common faults in a hand-made `LOAD-MODE`

An example that starts, but leaves work to do by hand:

```
@ENTER SYSTEM,xxxxxx,,3200,,,        ; OK — batch job must start with ENTER SYSTEM
@BATCH                               ; starts a batch processor (see point 3)
@BATCH
@MODE XMSG-START:MODE,,,             ; starts XMSG (see point 1)
@START-TADADM                       ; OK
@SET-AVAILABLE                      ; OK
@MAIL / @DIRECT-BROADCAST / @EXIT   ; OK — announces availability
@(UTIL)XMSG-COMMAND / LIST-ROUTING / EXIT
```

1. **XMSG is started but the network is never configured** if `XMSG-START:MODE` has no `DEF-REMOTE` and no
   `START-LINK`. Put them in `XMSG-START:MODE` (section 5).
2. **COSMOS Basic is never started** — there is no `@MODE (…)COS-START-…:MODE`. Add it (section 6).
3. `@BATCH` twice: batch processor 1 is already running this job; starting extra batch processors
   is only needed if batch numbers 2+ are used. `[manual, H.2 uses a single `@BATCH 2` for one extra
   processor]`
4. `@SET-AVAILABLE` should come **after** all subsystems are up, not before COSMOS.

---

## 5. A working `XMSG-START:MODE` `[example, modelled on XMSG-STARTEX:MODE + manual]`

`XMSG-STARTEX:MODE` is ND's own **example** file. Every configuration line in it is
apostrophe-commented (`'`), so it only starts XMSG and defines nothing. Below is an **active**
version for a node with three neighbour names (D100, D102, D103) and two HDLC links (1360 and 1362).

Save as `(SYSTEM)XMSG-START:MODE`:

```
@CC ================================================================
@CC (SYSTEM)XMSG-START:MODE — start XMSG and bring up the network.
@CC ================================================================
@CC
@CC --- Start the XMSG kernel and wait for its segments to fix ---
@SINTRAN-SERVICE-PROGRAM
@STOP-XMSG
@EXIT
@HOLD 0 0
@HOLD 2 2
@SINTRAN-SERVICE-PROGRAM
@START-XMSG
@EXIT
@HOLD 0 0
@HOLD 3 2
@CC
@CC --- Configure names, routing and links ---
@XMSG-COMMAND
DEF-REMOTE,,D100 100
DEF-REMOTE,,D102 102
DEF-REMOTE,,D103 103
START-LINK,1360,,,-1,,
START-LINK,1362,,,-1,,
LIST-ROUTING-INFO
LIST-LINKS
EXIT
@CC ================================================================
```

Notes:
- `HOLD 0 0` / `HOLD n 2` = wait *n* seconds (2 = the time-unit code) `[obs, matches STARTEX]`.
  The two-stage stop→start with holds is taken from `XMSG-STARTEX:MODE`.
- `@SINTRAN` / `@SIN` = `SINTRAN-SERVICE-PROGRAM`; `START-XMSG` / `STOP-XMSG` are its subcommands;
  `@EX` = `EXIT`. `@XMSG-COMMAND` = `@(UTILITY)XMSG-COMMAND` = `X-C:`. `[obs]`
- **XMSG-COMMAND verb aliases** (short form ⇄ long form) `[obs]`:
  | Short | Long form | Purpose |
  |---|---|---|
  | `DEF-REMOTE,,<alias> <node>` | `DEFINE-REMOTE-NAME` | map an alias to a node number |
  | `DEF-SYS-ROU,,<dest> <via>` | `DEFINE-SYSTEM-ROUTE` | reach `<dest>` indirectly via neighbour `<via>` |
  | — | `DEFINE-NETWORK-CONNECTION <alias>,ENNS0,,0,0,0,0` | attach an alias to an **Ethernet** driver |
  | `START-LINK,<lu>,,,-1,,` | — | bring up an **HDLC** link on logical unit `<lu>` |
  | `SET-PRI` | `SET-PRIVILEGED` | make the command task privileged (needed to configure) |
  | — | `ENABLE-ROUTE-THROUGH` | let THIS node forward/relay traffic for others |
  | `LIST-LINK` / `LIST-ROUTING-INFO` / `LIST-NAMES` | — | inspect link / route / name state |
- `<alias>` vs `<node>`: `D100`/`D102`/`D103` are **aliases**; `100`/`102`/`103` are the **node
  numbers in decimal** (not octal). HDLC logical units `1360B`=HDLC1, `1362B`=HDLC2 **are** octal.
- **HDLC vs Ethernet.** A neighbour reached over a serial **HDLC** line is brought up with
  `START-LINK,<lu>,...`. A neighbour reached over **Ethernet** (DLAN) is instead declared with
  `DEFINE-NETWORK-CONNECTION <alias>,ENNS0,,0,0,0,0` (`ENNS0` = the Ethernet driver) — no
  `START-LINK`. `[obs, in a DEFINE-ETH-DLAN:INCL file]`
- If this node relays traffic for others (a routing node), add `ENABLE-ROUTE-THROUGH` after the
  links are up, and `DEFINE-SYSTEM-ROUTE,,<dest> <via>` for every non-neighbour. `[obs]`

---

## 6. Starting COSMOS Basic from `LOAD-MODE` `[example]`

The example has COSMOS Basic E04 installed on `PACK-ONE:COSMOS-BASIC` (see the COSMOS install guide). Two
things must be true for it to start:

1. The reentrant programs + segments must have been **dumped/loaded once** by
   `COS-HENT-E04:MODE`. This is cold-start work and it **persists in the segment file** — so run
   it once now (manually or via `HENT-MODE`), and thereafter warm starts only need `COS-START`.
2. **XMSG and TADADM must be running first** (LOAD-MODE order below guarantees this).

Add to `LOAD-MODE`, after XMSG is up:

```
@MODE (PACK-ONE:COSMOS-BASIC)COS-START-E04:MODE,,
```

`COS-START-E04:MODE` itself starts the file-transfer daemon, COSMOS spooling, the printer
definitions, and the file server (which runs `START-TADADM` internally). See the COSMOS guide for
the per-service breakdown and prerequisites (spooling configured, RFA option, TADs).

---

## 7. Complete, ordered `LOAD-MODE:BATC` — worked example `[example]`

> The **generic templates** (placeholder tokens + a substitution table) are in
> [mode-files/](mode-files/README.md). Note the templates split this into a thin batch **wrapper**
> [mode-files/LOAD-MODE.BATC](mode-files/LOAD-MODE.BATC) (login + `@MODE LOAD-MODE:MODE` + MAIL
> broadcast + terminator) and the real config [mode-files/LOAD-MODE.MODE](mode-files/LOAD-MODE.MODE)
> — so the password lives only in the `:BATC` and the config isn't duplicated. The single-file
> version below is the equivalent flattened out, to show the shape and order.

Replace `xxxxxx` with the real SYSTEM password and `3200` with your project number. This
merges: the floppy drive, XMSG + links (section 5), TADADM, COSMOS Basic (section 6), then
availability + broadcast — in the correct order.

```
@ENTER SYSTEM,xxxxxx,,3200
@CC =================================================================
@CC (SYSTEM)LOAD-MODE:BATC — warm-start job (runs subsystems).
@CC =================================================================
@SET-UNAVAILABLE $THE COMPUTER IS BEING STARTED$
@CC
@CC --- Directories & floppy drives (main dir already entered by INITIAL-COMMAND) ---
@DEFINE-MASS-STORAGE-UNIT FLOPPY-DISC-1 0
@CC
@CC --- Extra batch processors (only if you use batch 2+, else delete) ---
@CC @BATCH 2
@CC
@CC --- Start XMSG and bring up the network links ---
@MODE (SYSTEM)XMSG-START:MODE,,,
@CC
@CC --- Start COSMOS Basic Module (needs XMSG up; starts TADADM internally) ---
@MODE (PACK-ONE:COSMOS-BASIC)COS-START-E04:MODE,,
@CC
@CC --- If COSMOS file server did not already start it, ensure TADADM is running ---
@CC @START-TADADM
@CC
@CC --- Make the system available and announce it ---
@SET-AVAILABLE
@OPERATOR $ *** SYSTEM IS AVAILABLE *** $
@MAIL
@DIRECT-BROADCAST
$$
SYSTEM IS AVAILABLE
$$
&
EXIT
&&
```

> Order rationale `[manual, H.2]`: XMSG before COSMOS (COSMOS depends on it); `SET-AVAILABLE` last,
> after everything is up; broadcast the availability message at the very end. `COS-START-E04:MODE`
> runs `START-TADADM` itself, so the standalone `@START-TADADM` is commented out — uncomment it
> only if you are **not** installing the COSMOS file-server part.

---

## 8. `HENT-MODE:MODE` for cold start — skeleton `[manual H.3]`

Run this **by hand** in every **cold** start — the operator must first `@ENTER-DIRECTORY`, log in
as SYSTEM, then `@MODE (SYSTEM)HENT-MODE:MODE,,,` (the initial commands do **not** run on a cold
start; see section 1). It defines the initial commands (section 2), rebuilds the segment file,
loads reentrant subsystems, then hands off to `LOAD-MODE`. Adapt device/segment-file names to your
hardware.

```
@CC =================================================================
@CC (SYSTEM)HENT-MODE:MODE — cold start.
@CC =================================================================
@SET-UNAVAILABLE $THE COMPUTER IS BEING COLD-STARTED$
@CC --- Define the initial commands (persist in the image) ---
@INITIAL-COMMAND ENTER-DIRECTORY PACK-ONE DISC-75MB-1 0
@NEXT-INITIAL-COMMAND CONNECT-FILE SYSTEM-OUTPUT-1 105 W
@NEXT-INITIAL-COMMAND CLOSE-FILE 105
@NEXT-INITIAL-COMMAND SET-ERROR-DEVICE 1
@NEXT-INITIAL-COMMAND BATCH 1
@NEXT-INITIAL-COMMAND APPEND-BATCH 1 LOAD-MODE:BATC SYSTEM-OUTPUT-1
@CC --- Define segment file, background programs, RT ---
@SINTRAN-SERVICE-PROGRAM
@DEFINE-SEGMENT-FILE Y Y 0 SEGFILE0:DATA
@EXIT
@INITIALIZE-BACKGROUND-PROGRAMS
@RTENTER
@CC --- Load the DMA/comms driver into its segment (name/segment per your system) ---
@RT-LOADER
READ-BINARY (BPUN-FILES)DMAC-1915F:BPUN 7
YES
END-LOAD
EXIT
@CC --- Make editors/compilers reentrant (see section 12 for addresses) ---
@MODE (UTILITY)DUMP-REENTRANT:MODE,,,
@CC --- Initialise MAIL ---
@MAIL
@INITIALIZE 10
@RUN-MAIL
@EXIT
@CC --- Load XMSG reentrant (COSMOS needs the inter-system version) ---
@MODE (UTILITY)XMSG-LOAD:MODE,,,
@CC --- Load COSMOS Basic reentrant/segments (cold-start half) ---
@MODE (PACK-ONE:COSMOS-BASIC)COS-HENT-E04:MODE,,
@CC --- Hand off to the warm-start job ---
@CONNECT-FILE SYSTEM-OUTPUT-1 105 W
@CLOSE-FILE 105
@SET-ERROR-DEVICE 1
@BATCH 1
@APPEND-BATCH 1 LOAD-MODE:BATC SYSTEM-OUTPUT-1
```

> `[verify before use]` The DMAC binary name/segment (`DMAC-1915F:BPUN 7`), the segment-file name
> (`SEGFILE0:DATA`), and whether `XMSG-LOAD:MODE` exists on your disk under `(UTILITY)` are
> **different from system to system**. Confirm against your actual files (`@LIST-FILES (UTILITY)XMSG*` etc.)
> before running. The COSMOS line assumes the E04 install of the
> [COSMOS guide](../Communication/COSMOS%20Basic/COSMOS-Basic-Install-Guide.md).

---

## 9. Bring-up order (one-time, to get from "typing by hand" to "automated")

1. **Load COSMOS once** (cold-start half), if not already done:
   `@MODE (PACK-ONE:COSMOS-BASIC)COS-HENT-E04:MODE,,`
2. **Create/save** `(SYSTEM)XMSG-START:MODE` (section 5) and `(SYSTEM)LOAD-MODE:BATC` (section 7).
3. **Define the initial commands** (section 2) live as SYSTEM, and verify with
   `@LIST-INITIAL-COMMANDS,`.
4. **Test `LOAD-MODE` without rebooting**: `@BATCH 1` then
   `@APPEND-BATCH 1 LOAD-MODE:BATC SYSTEM-OUTPUT-1`; watch the job, read `SYSTEM-OUTPUT-1:SYMB` if
   it aborts.
5. **Save `HENT-MODE:MODE`** (section 8) for the next cold start.
6. Next **warm** start should now come up fully automatically. A **cold** start still needs the
   manual operator steps (`ENTER-DIRECTORY`, log in, `@MODE HENT-MODE:MODE`) — that is by design;
   HENT-MODE re-populates the initial-command buffer so warm starts stay automatic afterwards.

---

## 9a. Manual test workflow (iterate before wiring the auto path)

Because the config lives in `LOAD-MODE:MODE` (not the batch wrapper), you can exercise the whole
warm start by hand — no batch, no password:

1. Log in as SYSTEM.
2. Run the config directly:
   ```
   @MODE (SYSTEM)LOAD-MODE:MODE,,,
   ```
   No `@ENTER`/password needed (it runs in your logged-in context). The 'system available' MAIL
   broadcast does **not** fire — that is only in the `:BATC` wrapper.
3. Verify the network:
   ```
   @(UTILITY)XMSG-COMMAND
   LIST-LINKS,,,
   LIST-ROUTING-INFO,,,
   EXIT
   ```
4. Edit `XMSG-START:MODE` / `LOAD-MODE:MODE`, repeat step 2.

Re-run-safe: `XMSG-START` does `STOP-XMSG`→`START-XMSG` and `COS-START` aborts/restarts its
daemons, so re-running re-applies rather than stacking up. Note `LOAD-MODE:MODE` ends with
`@SET-AVAILABLE`. Only once the manual run is clean, save the `:BATC` wrapper + define the initial
commands (section 2) and test the full automatic warm-start path.

---

## 10. What to find out about your own machine

- SYSTEM password and project number in `LOAD-MODE`.
- Node aliases and numbers: in the example, alias `D100` = node `100`, `D102` = `102`, `D103` = `103` (node
  numbers are **decimal**).
- HDLC logical units (`1360B` / `1362B` in the example), and which links must come up at every boot.
- Whether any neighbour needs `DEF-SYS-ROU` (multi-hop routing) rather than a direct link.
- Which COSMOS parts are installed (file server present ⇒ TADADM handled by COSMOS; otherwise keep
  the explicit `@START-TADADM`).
- DMAC binary name/segment and segment-file name for the cold-start `HENT-MODE`.

---

## 11. Scaling XMSG config with include files (`.INCL`) `[obs]`

For a large network you do **not** inline dozens of `DEFINE-REMOTE-NAME` / `DEFINE-SYSTEM-ROUTE`
lines in `XMSG-START:MODE`. Instead factor them into **include files** and pull them in from
*inside* XMSG-COMMAND with its own `MODE` subcommand:

```
@(UTILITY)XMSG-COMMAND
SET-PRIVILEGED
MODE (UTILITY)DEFINE-REMOTE:INCL,1        ; all alias→node definitions
MODE (UTILITY)DEFINE-ETH-DLAN:INCL,1      ; Ethernet DLAN neighbours
MODE (UTILITY)DEF-ROUT-<node>:INCL,1      ; system routes for this node
START-LINK,1360,,,-1,,                    ; any HDLC links
ENABLE-ROUTE-THROUGH
LIST-ROUTING-INFO
EXIT
```

Include-file conventions `[obs]`:
- The `,1` after the name is the **file version** (`;1`).
- Inside an `.INCL` (which runs in the XMSG-COMMAND context, not SINTRAN), a leading **`'`**
  (apostrophe) comments out a line, and **`%`** starts a trailing comment. (In ordinary SINTRAN
  mode files the comment command is `@CC`.)
- Typical split seen in a real deployment: `DEFINE-REMOTE:INCL` (hundreds of alias→node lines),
  `DEFINE-ETH-DLAN:INCL` (`DEFINE-NETWORK-CONNECTION …,ENNS0,…`), and a per-node
  `DEF-ROUT-<node>:INCL` (`DEFINE-SYSTEM-ROUTE,,<dest> <via>` for every non-neighbour, plus
  `DEFINE-REMOTE,,REGION <node>` for the local region gateway).

> These `.INCL` files can be made by the ND network-management tool (`XNM0001L`) or kept by hand.
> They belong to `(UTILITY)` alongside `XMSG-START:MODE`.

---

## 12. Making subsystems reentrant — `DUMP-REENTRANT` `[manual 3.x + PD sheets]`

Editors/compilers (QED, PED, MAC, FMAC, NPL, …) are made shareable by **dumping them reentrant**
once per **cold** start, in a mode file conventionally named `(UTILITY)DUMP-REENTRANT:MODE` and
called from `HENT-MODE`. The reentrant segments live in the segment file and survive warm starts.

### Command forms `[manual]`
```
@DUMP-REENTRANT <name> <start-address> <restart-address> <file> [<segment name/number>]
@DUMP-PROGRAM-REENTRANT <name> <file> [<segment>]     ; for :PROG files (e.g. COSMOS programs)
```
- `<start-address>` / `<restart-address>` are **octal** and come from the product's **PD sheet**.
  `@CONTINUE` resumes a subsystem at its restart address. Negative values appear as octal
  16-bit: `-1` = `177777`, `-3` = `177775`.
- Empty addresses (`,,`) use the file's own defaults — this is what the manual shows for
  ASSEMBLER-500: `@DUMP-REENTRANT ASSEMBLER,,(BPUN-FILES)ASSEMBLER-500:BPUN`.

### Authoritative addresses for the standard SUBSYSTEM PACKAGE II `[PD sheet 210400B]`
See [SUBSYSTEM/ND0117.md](SUBSYSTEM/ND0117.md):

| Name | Start Restart | BPUN file |
|---|---|---|
| DITAP | `70 70` | (BPUN-FILES)DITAP-1880D |
| F32-FMAC-1920C | `-1 -3` | (BPUN-FILES)F32-FMAC-1920C |
| F32-MAC-1626C | `-1 -3` | (BPUN-FILES)F32-MAC-1626C |
| FMAC-1408D | `-1 -3` | (BPUN-FILES)FMAC-1408D |
| MAC-1415C | `-1 -3` | (BPUN-FILES)MAC-1415C |
| NPL | `0 1` | (BPUN-FILES)NPL-1896D |
| QED | `0 1` | (BPUN-FILES)QED-1644L |

### Faults to look for in a hand-made `DUMP-REENTRANT:MODE`

1. **A missing `@`.** In a mode/batch file every SINTRAN command line must start with `@`.
2. **The same product dumped more than once**, from two different homes (for example `NRL` from both
   `(PACK-ONE:SYSTEM)NRL-1935I` and `(PACK-ONE:BPUN-FILES)NRL-1935I`). Keep **one**: the directory that
   holds `NRL-1935I:BPUN`.
3. **`ASSEMBLER-500` with addresses `0 1`.** The manual dumps it with **empty** addresses (`,,`). Use the
   values of its PD sheet, or `,,` for the defaults, and confirm the BPUN is an ND-100 reentrant image.
4. **`FTN 0 1`** — check against the FORTRAN PD sheet; compilers sometimes need other addresses. `[unverified]`
5. Products whose PD sheet was not at hand here (`PED`, `GPM`, `FIL-EXTR`, `BRF`, `LOOK-FILE`, `PERFORM-E`,
   `NRL`, `BACKUP-SYSTEM-B`): a real file uses `0 1` / `0 0` for them. Plausible, but check each against its
   PD sheet. `[unverified]`
6. **Broken lines.** One command is one physical line; a file that was pasted through a terminal can have
   lines cut in two or joined.

The same real file has `DITAP 70 70`, `FMAC`/`MAC` `177777 177775` (= `-1 -3`) and `NPL`/`QED` `0 1`, which
agree with the PD sheet above `[obs]`.

> `DUMP-REENTRANT` is generic OS setup and belongs to the cold-start `HENT-MODE` chain (section 8),
> **not** to COSMOS. COSMOS uses `DUMP-PROGRAM-REENTRANT` for its `:PROG` files inside
> `COS-HENT-E04:MODE` — see the COSMOS guide.

---

## Sources
- *ND-30.003.7 EN SINTRAN III System Supervisor* — sections 3.2 (initial commands / warm start),
  3.3 (cold start), Appendix H.1–H.3 (STOP-MODE, `LOAD-MODE:BATC`, `HENT-MODE:MODE` examples).
  Path: [../../Operations/SINTRAN/ND-30.003.007 EN SINTRAN III System Supervisor.md](../../Operations/SINTRAN/ND-30.003.007%20EN%20SINTRAN%20III%20System%20Supervisor.md)
- Real extracted mode files: [research/HDD-IMAGE-FINDINGS.md](research/HDD-IMAGE-FINDINGS.md).
- XMSG commands: [../../SINTRAN/XMSG/DOC/XMSG-COMMAND-REFERENCE.md](../../SINTRAN/XMSG/DOC/XMSG-COMMAND-REFERENCE.md).
- `DUMP-REENTRANT` start/restart addresses: SUBSYSTEM PACKAGE II PD sheet
  [SUBSYSTEM/ND0117.md](SUBSYSTEM/ND0117.md) (210400B).
- Mode and include files of a real site: `XMSG-START`, `DEFINE-REMOTE:INCL`, `DEF-ROUT-D104:INCL`,
  `DEFINE-ETH-DLAN:INCL`, `COSMOS-HENT`, `LOAD-MODE` and a `DUMP-REENTRANT:MODE`. They are not in this
  repository.
