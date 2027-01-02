# What the ND-500 monitor commands send over the 3022 interface

For some commands of the ND-500 monitor: what the console shows, and which register traffic the command makes on the bus interface 3022. Useful for checking an emulated 3022.

**Where it comes from.** Runs of SINTRAN III L with the ND-500 monitor J04 on the RetroCore emulator, with every access to the 3022 registers logged. No real ND-500 was measured. The interface had no ND-500 that ran microcode behind it; the emulator answered the messages.
What the bytes of SINTRAN say about the same commands is in [CARVE-ANSWER-3022-FLAG-POLL-RING-2026-07-19.md](CARVE-ANSWER-3022-FLAG-POLL-RING-2026-07-19.md); what was expected of each command is in
[DOMAIN-HANDLING-TWO-INTERFACE-EXPECTATION-TABLES-2026-07-19.md](DOMAIN-HANDLING-TWO-INTERFACE-EXPECTATION-TABLES-2026-07-19.md).

---

## 1. Command by command

| Command | Console | Traffic on the 3022 |
|---|---|---|
| `@ND-500` | banner, `N500:` | the control-store load when the store is not loaded; otherwise none |
| `VERSION` | `Subsystem 88.6.16 REV-J04` / `> Loading Control Store` / `System 88.8.17 Rev-L00` / `Micro program 11930` | about 8000 accesses: the control-store load with its check, then the message that reads the microprogram version |
| `WHO-IS-ON` | `===> 1 used by SYSTEM on terminal 1 cpu 1` | none; only tables in the ND-100 |
| `LIST-ACTIVE-PROCESSES` | `proc 1 / magic 0 / (no name)` | none of its own |
| `GET-FLAG 1` | `0B` | none of its own |
| `SET-FLAG 1 0` | nothing, back to `N500:` | none |
| `LOOK-AT-HARDWARE INTERFACE` | `N100 STATUS 001000` / `N500 MICRO PROGRAM STOPPED` / `N500 STATUS 040000` / `INPUT/OUTPUT NOT FINISHED` / `MAR 0  MICRO P: 0` | 295 accesses: it reads the registers directly |

`GET-FLAG` and `SET-FLAG` are MON 60B functions 100B and 101B. They read and write a word in the data segment of the process with ordinary memory instructions and do not use the interface (see the page named above, part a). The run does not show that `SET-FLAG` changes the flag: it was set to the value it had, 0.

While the control store is loaded, SINTRAN writes `LCON5 := 0x24` (activate) many times with the memory address register at 0. These are not messages, and an emulator must not treat them as such.

## 2. The background poll

Now and then a block of 17 accesses comes that belongs to no command. It is the same each time: the message `3RMICV` (read micro version), MICFU 1, which the timer part of SINTRAN sends to see that the ND-500 is alive. It can come in the middle of any command.

```
TERM5 := 0x0021                       ; lock the interface (status: interrupt enabled, locked)
LMAR5 := 0x0021                       ; address, high half
LMAR5 := 0x2098                       ; address, low half -> word 0x212098
LCON5 := 0x0005                       ; activate
  message at byte 0x424130: link 0xFFFFFFFF, N5STA = 1, MICFU = 1
  the ND-500 handles it and answers
TERM5 := 0x0028                       ; status: finished, locked
LCON5 := 0x0008 / LSTA5 := 0 / LCON5 := 1
TERM5 := 0x0020 / LCON5 := 0x0008 / LSTA5 := 0 / LCON5 := 1    ; unlock
```

- The address is a **word** address. Word 0x212098 = byte 0x424130, inside the shared memory of that run (start: byte 0x420000, word 0x210000).
- The order high half, low half, `LCON5 := 5` is the same as in the routine `ACT50`.

In the log of one run: 4 such polls and 14 messages that read resident memory.
