# The SINTRAN `CM*` symbols are the ACCP octobus command codes

SINTRAN has a name for almost every command that the ACCP (the access processor of the ND-5000) takes over the octobus. The value of the
symbol is the command code. The symbols are in `SINTRAN/ND500/swapper/N500-SYMBOLS.SYMB`, and the codes were read out of the ACCP firmware
(`octo.bin`). All 46 codes are in [ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md](ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md).

---

## 1. The rule

**The command code tested in the ACCP firmware equals the SINTRAN `CM*` constant, same numbering space.**
`N500-SYMBOLS.SYMB` carries 61 `CM*` symbols; converting each octal value to hex lines them up
against the 46 commands in the firmware exactly.

Four independent checks:

| Check | Result |
|---|---|
| Code range | The firmware has `0x0D`-`0x3E`. `CM*` values in that window: 39 distinct codes, all inside it. |
| **The four holes** | The firmware has no command at exactly `0x19`, `0x1A`, `0x2E`, `0x2F`. **There is no `CM*` symbol at any of those four either.** |
| Accounting | 39 commands carry a `CM*` name + 7 commands with no symbol (`0x0D`, `0x17`, `0x18`, `0x34`, `0x35`, `0x3C`, `0x3E`) = **46**. |
| Known row | `0x13` = `0o23` = `CMWWC`, which the firmware code shows to be LOCSM. |

---

## 2. Four commands that are easy to mix up

| Claim | Code | Octal | Symbol |
|---|---|---|---|
| `0x1B` is **RUNTST**, not STARTMIC | `0x1B` | `0o33` | **`CMRUN`** ("run") |
| **STARTMIC is `0x36`** | `0x36` | `0o66` | **`CMMIC`** ("microprogram") |
| `0x2A` is **LCON**, not LOCSM | `0x2A` | `0o52` | **`CMLDC`** (load decoder) |
| LOCSM is `0x13` | `0x13` | `0o23` | **`CMWWC`** |

STOPMIC is `0o34` = `CMSTO`. The manual ND-05.020.01 describes STARTMIC (5.3.23) and STOPMIC (5.3.24) after each other, but their codes are not
neighbours. The order of the sections does not give the codes.

---

## 3. Two cautions

1. **Some codes carry several symbols** - `0o41` is `CMLMI`/`CMMAC`/`CMTMO`, `0o25` is
   `CMAD1`/`CMADR`/`CMRWC`, `0o43` is `CMAST`/`CMBUS`, `0o52` is `CMLDC`/`CMTMA`,
   `0o44` is `CMATE`/`CMR16`. One code with
   three names does not tell which is the command.
2. **A `CM*` name is only a name.** It is better evidence than the order of the sections in the manual, because it
   is SINTRAN's own name for the code. What the firmware does with the hardware is better still.

## 4. ENKICK and DISKICK

`CMENK = 0o61 = 0x31` and `CMDIS = 0o62 = 0x32` are ENKICK and DISKICK (enable and disable kicks). In these two commands the firmware uses
the ACON command `0x08`, which the manual does not describe. The names fit the reading of `0x08` as "unmask AIBF", the opposite of `0x07` (MASKAIBF).
