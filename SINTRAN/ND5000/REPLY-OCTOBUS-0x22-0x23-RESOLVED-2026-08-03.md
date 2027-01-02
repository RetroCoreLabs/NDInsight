# ACCP octobus commands `0x22` = RMIR and `0x23` = TBUS

Why the two codes are read as Read MIR and Test Bus, although SINTRAN has two symbols for each of them. The argument is the order of the codes, not
the names alone. [V] = read in `SINTRAN/ND500/swapper/N500-SYMBOLS.SYMB` and ND-05.020.01 section 5.3, [I] = inferred. The full list of commands:
[ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md](ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md).

---

## 1. Two symbols on each code

```
0o042 (0x22)  CMACO / CMRMI
0o043 (0x23)  CMAST / CMBUS
```

The symbol table is for all of SINTRAN, so any constant with a small value can get the same number as a command code. A name alone cannot decide.

---

## 2. The order of the codes `[V]`

From `0o040` to `0o054` the codes rise together with the sections of the manual:

| Code | `CM*` | Manual section | Command |
|---|---|---|---|
| `0o040` (0x20) | `CMLMA` | 5.3.27 | Load MAR (LMAR) |
| `0o041` (0x21) | `CMLMI` | 5.3.28 | Load MIR (LMIR) |
| **`0o042` (0x22)** | **`CMRMI`** | **5.3.29** | **Read MIR (RMIR)** |
| **`0o043` (0x23)** | **`CMBUS`** | **5.3.31** | **Test Bus (TBUS)** |
| `0o044` (0x24) | `CMR16` | 5.3.32 | Read AIB16 (RAIB16) |
| `0o045` (0x25) | `CMR32` | 5.3.33 | Read AIB32 Directly (RAIB32D) |
| `0o046` (0x26) | `CML16` | 5.3.35 | Load AOB16 (LAOB16) |
| `0o047` (0x27) | `CML32` | 5.3.36 | Load AOB32 Directly (LAOB32D) |
| `0o050` (0x28) | `CMRAS` | 5.3.38 | Read ASTS (RASTS) |
| `0o051` (0x29) | `CMLDM` | 5.3.39 | Load MODE (LMODE) |
| `0o052` (0x2A) | `CMLDC` | 5.3.40 | Load CON (LCON) |
| `0o053` (0x2B) | `CMWMP` | 5.3.41 | Write Multiport (WMPM) |
| `0o054` (0x2C) | `CMRMP` | 5.3.42 | Read Multiport (RMPM) |

Skipped in between are `RAIB32M` (5.3.34) and `LAOB32M` (5.3.37), the two commands via memory, which are taken to be
`0x35`/`0x34` and have no `CM*` symbol, and Test Buffer (section 3 below).

`CMRMI` at `0o042` fits in this run. For `CMACO` there would have to be a command between LMIR and TBUS, and there is none.
Two more signs:

- **The names come in pairs of load and read**: `CMLMI` = Load MIR at `0o041`, `CMRMI` = Read MIR at
  `0o042`, and the same with `CMR16`/`CML16`, `CMR32`/`CML32`, `CMWMP`/`CMRMP`. `CMACO`
  fits no pair.
- Every name in the run is a short form of the manual's name - `LMA`/LMAR,
  `LMI`/LMIR, `RMI`/RMIR, `RAS`/RASTS, `LDM`/LMODE, `LDC`/LCON, `WMP`/WMPM, `RMP`/RMPM. `ACO`
  and `AST` are not.

---

## 3. `0o043`: TBUS, not TBUF `[V]`

Two sections of the manual lie between RMIR and RAIB16, but only one code is free:

```
5.3.30  Test Buffer (TBUF)
5.3.31  Test Bus    (TBUS)
```

**`CMBUF` is at `0o063` (0x33)**, so TBUF has its own code there, and `0o043` is TBUS.

---

## 4. What `CMACO` and `CMAST` may be `[I]`

- `CMACO` reads as **ACON**, the ACCP control decoder.
- `CMAST` reads as **ASTS**, the A-status register that `RASTS` (`CMRAS`, `0o050`) reads.

---

## 5. Outside `0o040`-`0o054` the order does not hold `[V]`

| Code | `CM*` | Command | Manual section |
|---|---|---|---|
| `0o055` (0x2D) | `CMSET` | SETTRAC | 5.3.**44** |
| `0o061` (0x31) | `CMENK` | ENKICK | 5.3.**47** |
| `0o062` (0x32) | `CMDIS` | DISKICK | 5.3.**48** |
| `0o063` (0x33) | `CMBUF` | TBUF | 5.3.**30** |
| `0o067` (0x37) | `CMLOO` | LOOP | 5.3.**45** |
| `0o071` (0x39) | `CMCPU` | CPURES | 5.3.**49** |
| `0o072` (0x3A) | `CMTES` | TESTMPM | 5.3.**43** |
| `0o073` (0x3B) | `CMCCD` | DCCD | 5.3.**21** |

The names of these commands rest on other evidence: one `CM*` symbol each that is a short form of the manual's name, and for some of them what the firmware does.

Two symbols are not the short form of any of the 38 commands in sections 5.3.12-5.3.49:

```
0o070 (0x38)  CMSPE
0o075 (0x3D)  CMRPR
```

They are read as Set Clock Speed and Read PROM Version `[I]`.
