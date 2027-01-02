# ND-500 monitor commands for domains: console answer, and traffic on the 3022 and on the octobus

For each monitor command on the way from `@ND-500` to a running domain: what the console shows, and what the command makes the ND-100 do on the two interfaces, the 3022 (ND-500) and the octobus (ND-5000). The console answer is the same on both. The commands with more on each are in
[ND500-DOMAIN-HANDLING-TEST-COMMAND-SEQUENCE.md](ND500-DOMAIN-HANDLING-TEST-COMMAND-SEQUENCE.md).

**Where it comes from.** SINTRAN III L07 code and NPL source through the pages named, and runs on the RetroCore emulator (marked *emulator*). `[V]` = read in code or seen in a run, `[?]` = a working model that was not checked. "Not known" stands where the traffic has not been read.

---

## 1. The two interfaces in short

- **3022** `[V]`: the control store counts as not loaded while `RSTA5` bit 9 (`5CLOST`) is set; `ECSLOAD = 2032B`. To start a message (`ACT50`): `LMAR5` := high half, `LMAR5` := low half, `LCON5 := 5`. To enable: `LCON5 := 10B`, `LSTA5 := 0`, `LCON5 := 1`, `SLOC5`. To stop the micro clock (`5MCST`): `UNLC5`,
  `LCON5 := 40B`, `RETG5 := 2`; to start it again: `RETG5 := 0`. The answer comes on level 12 (`N5MPA`). The address is an ND-100 **word** address.
- **Octobus** `[V]`: there is no 3022 and no bit 9. The ACCP of the CPU takes commands over OMD 3: `CMSYSPAR 016B`, `LPARP 021B`, `VPARP 022B`, `STOPMIC 034B`, `CMALI 037B`, `RTEST 060B`, `DISKICK 062B`, `STARTMIC 066B`, `CPURES 071B`, and the emergency codes `241B`, `242B`, `244B`. All codes:
  [ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md](../ND5000/ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md). Work is given by writing `X5ACT := 0` in the CPU's block in shared memory; a kick is used only to interrupt a running process. The CPU is station 70B (56 decimal).

## 2. Entering the monitor

| Command | Console | 3022 | Octobus |
|---|---|---|---|
| `@ND-500` | `ND-500/5000 MONITOR  Version J04 88. 6.16 / 88. 8.17`, then `N500:` `[V]` | after a cold start bit 9 is set -> `ECSLOAD` -> the monitor loads `(SYSTEM)CONTROL-STORE:DATA`, checks words, and starts the micro clock with `RETG5 := 0`. Then the swapper is placed and started `[V]` | `CMSYSPAR` -> MFACK, `RTEST` -> Messack, `CMALI` -> Messnak 7, `DISKICK`, `STOPMIC`, `CPURES` -> Messack, `LPARP(0x0800)` -> Messack, `VPARP` -> `00 65 96 9B 49` (a check of the parameter block, not a version). No command asks for a version or model `[V]` *(emulator)* |
| `EXIT`, then `@ND-500` | `@`, then the banner `[V]` | the process is released and taken again; the control store is not loaded again `[?]` | the same, without a new self-test `[?]` |

The version of the microcode **file** is checked by the load code (`030-S3SM5:154025`-`154044`): it must lie in `[026354B, 027337B]` = 11500-11999, or the answer is `EWRON 002203B`, "Wrong microprogram". The file `MICRO-5800-B30.DATA` has 11930 (`0x2E9A`); a file for the 5200 with 11030 (`0x2B16`) is refused. See
[CARVE-ANSWER-OCTOBUS-WRONG-MICROPROGRAM-2026-07-19.md](../ND5000/CARVE-ANSWER-OCTOBUS-WRONG-MICROPROGRAM-2026-07-19.md).

**For an emulated 3022:** a bare unlock (`TERM5`, when no message is being handled) must not set "ND-500 finished"; if it does, the control-store load never ends. During the load SINTRAN writes `LCON5 := 0x24` about 8000 times with address 0; these are not messages.

## 3. Status commands

| Command | Console | Traffic, both interfaces |
|---|---|---|
| `VERSION` | subsystem, system part, swapper, microprogram `[V]` | the microprogram version is read with the message `3RMICV` (MICFU 1); the others are kept in the ND-100 |
| `WHO-IS-ON` | list with own terminal `[V]` | none, ND-100 tables `[V]` |
| `LIST-ACTIVE-PROCESSES` | own process, and the swapper `[V]` | none `[?]` |
| `PROCESS-STATUS` | idle or active and CPU time of each process, user SYSTEM only `[V]` | none `[?]` |
| `LIST-STANDARD-DOMAINS` | empty on a new system `[V]` | none; where the table is, is not known |

## 4. Finding a domain

| Command | Console | Traffic, both interfaces |
|---|---|---|
| `LIST-DOMAIN`, a user with no description file | `DESCRIPTION FILE ERROR: DESCRIPTION-FILE` / `NO SUCH FILE NAME` `[V]` | none, file system only `[?]` |
| `ND-500-LINKAGE-LOADER` (more than 16 characters) | `TOO LONG PARAMETER` `[V]` | none `[?]` |
| `LIST-DOMAIN (...FLOPPY-USER)` | `LINKAGE-LOAD-H02` and its start address `[V]` | none, reads the description file `[?]` |

## 5. Placing and running

| Command | Console | 3022 | Octobus |
|---|---|---|---|
| `PLACE-DOMAIN ...LINKAGE-LOAD-H02` | nothing, the prompt comes back `[V]` | a row of MON 60B functions, see [ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md](ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md) section 1 | the same functions |
| `LIST-ACTIVE-SEGMENTS OWN` | the segments, logical and physical `[V]` | none `[?]` | none `[?]` |
| `LIST-PROCESS-TABLE-ENTRY OWN` | process description and capabilities `[V]` | none `[?]` | none `[?]` |
| `RUN` | `NLL:`, the prompt of the domain `[V]` | `ACT50` with the message; the answer on level 12; then the monitor calls of the domain | `X5ACT := 0`; the microcode finds the message in the queue, answers on level 12; then the monitor calls |
| `EXIT` at `NLL:` | `N500:` `[V]` | MON 0; the process stays | the same |
| `LINKAGE-LOAD-H02` | `NLL:` `[V]` | as `RECOVER-DOMAIN`, then as `RUN` | the same |

`RUN` with no domain placed gives `NO WELL DEFINED PROGRAM IN MEMORY` without any traffic.

## 6. Stopping and going on

| Command | Console | 3022 | Octobus |
|---|---|---|---|
| Escape while it runs | `N500:`, files stay open `[V]` | not known | not known |
| `CONTINUE` | the domain goes on `[V]` | not known | not known |
| `EXIT` | `@` `[V]` | not known | not known |

The ACCP has `CONTMIC 035B` and `RESTMIC 036B`; whether these commands use them is not known.

## 7. Supervisor commands

| Command | Console | 3022 | Octobus |
|---|---|---|---|
| `SET-ND-500-UNAVAILABLE`, `SET-ND-500-AVAILABLE` | nothing `[V]` | none, a flag `[V]` | none `[V]` |
| `STOP-ND-500` | nothing `[V]` | stops the CPU; the next start loads the microcode and the swapper again `[V]` | `STOPMIC`, `CPURES`; then the ACCP sequence of section 2 `[?]` |
| `MICRO-STOP` | nothing `[V]` | `MPSTO` (`FUNCS[034]`): `UNLC5`, `LCON5 := 40B`, `RETG5 := 2` `[V]` | `STOPMIC 034B` `[V]` |
| `MICRO-START <addr>` | nothing `[V]` | `MPSTA` (`FUNCS[025]`): the start address through `LLOW5` and `LTAG5`, then `RETG5 := 0` `[V]` | `STARTMIC 066B` `[V]` |
| `LOOK-AT-HARDWARE INTERFACE` | the interface registers `[V]` | reads the registers directly `[V]`. The manual wants a `MICRO-START` after it | not known |
| `LIST-TABLE LAST-N500-MSG` | the last 64 messages to the ND-500 `[V]` | the list is not in the shared memory; where it is, is not known | the same |
| `GET-FLAG`, `SET-FLAG` | the value `[V]` | none. MON 60B `100B` and `101B` read `166004B` and write `166002B` in the data segment of the process `[V]` | the same code |

`GET-FLAG`, `SET-FLAG`, the messages and the background poll `3RMICV`: [CARVE-ANSWER-3022-FLAG-POLL-RING-2026-07-19.md](CARVE-ANSWER-3022-FLAG-POLL-RING-2026-07-19.md). Measured traffic: [ND500-BUS-INTERFACE-COMMAND-LADDER-ANALYSIS-2026-07-19.md](ND500-BUS-INTERFACE-COMMAND-LADDER-ANALYSIS-2026-07-19.md).

## 8. Making a domain of one's own with the linkage loader

The linkage loader is a domain, so this is ordinary running with monitor calls.

```
N500: RECOVER-DOMAIN (...FLOPPY-USER)LINKAGE-LOAD-H02   -> NLL:
NLL:  COPY-DOMAIN (...FLOPPY-USER)LINKAGE-LOAD-H02,"LINKAGE-LOAD-H02"
NLL:  LIST-DOMAIN            the new domain is there
NLL:  EXIT                   the description file is finished
N500: LINKAGE-LOAD-H02       -> NLL:
```

`PLACE-DOMAIN` and `RUN` of a domain show placing, start and monitor calls together: `NLL:` comes only when all three work.
