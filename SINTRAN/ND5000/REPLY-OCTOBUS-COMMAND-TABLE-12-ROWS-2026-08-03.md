# ACCP octobus commands whose names are less certain

Twelve of the 46 commands that the ACCP firmware takes over the octobus cannot be named from the hardware they use. This page shows what the SINTRAN
symbols (`SINTRAN/ND500/swapper/N500-SYMBOLS.SYMB`) say about them. The full table is
[ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md](ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md); `0x20`, `0x22` and `0x23` are treated in
[REPLY-OCTOBUS-0x22-0x23-RESOLVED-2026-08-03.md](REPLY-OCTOBUS-0x22-0x23-RESOLVED-2026-08-03.md).

[V] = read in the symbol file or the firmware, [I] = inferred.

---

## 1. `0x34` and `0x35` have no `CM*` symbol `[V]`

These are taken to be LAOB32M and RAIB32M, load AOB32 and read AIB32 via memory `[I]`. SINTRAN has no symbol for 000064 or 000065 octal,
which fits that SINTRAN never sends them. It does not prove which of the two is which.

---

## 2. `0x10` has a SINTRAN name, `0x17` has none `[V]`

```
0x10 = 000020o : CMREA
0x17 = 000027o : none
```

- **`0x10` is `CMREA`, and the command is RECO**, Read ECO Levels (ND-05.020.01 section 5.3.52). It returns sixteen words = 32 bytes from `0x00114550`, where the firmware keeps the print status of
  the sixteen modules; the manual gives RECO a reply of 32 bytes.
- **`0x17` has no name anywhere.** It is not in the manual. It enables the latch and sets the flag "microprogram running".

---

## 3. Eight commands named from a symbol

| Code | Symbols at that value | Taken as | |
|---|---|---|---|
| `0x20` | `CMLMA` | LMAR | |
| `0x22` | `CMACO`, `CMRMI` | RMIR, via `CMRMI` | two symbols |
| `0x23` | `CMAST`, `CMBUS` | TBUS, via `CMBUS` | two symbols |
| `0x2D` | `CMSET` | SETTRAC | |
| `0x33` | `CMBUF` | TBUF | |
| `0x38` | `CMSPE` | Set Clock Speed | |
| `0x3A` | `CMTES` | TESTMPPM | |
| `0x3D` | `CMRPR` | Read PROM Version | |

The symbol file is one table for all of SINTRAN, so a small number can have several names. When names from it are used, all symbols with the value must
be looked at, not only the first one: at `0x2A` the file has both `CMTMA` and `CMLDC`, and the command is LCON.

The values in the symbol file are written with six octal digits (`000020`).
