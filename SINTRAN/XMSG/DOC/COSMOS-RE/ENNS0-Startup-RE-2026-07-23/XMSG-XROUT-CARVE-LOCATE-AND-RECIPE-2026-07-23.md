# XMSG and XROUT: the program files, and how to disassemble them

Which files hold XMSG, XROUT and the command program, what the service numbers are, and how to get from a
command name to its code. Copies of the L03 files and of the M command program are in
[xmsg-L-binaries/](xmsg-L-binaries).

No NPL source of XMSG or XROUT is in this repository: `SINTRAN/NPL-SOURCE/NPL/` is the resident SINTRAN III
kernel. XMSG is a separately loaded product. What exists is its symbol lists.

---

## 1. Files

### 1a. Symbols
- `SINTRAN/XMSG/nd-files/`: `XMSG-VALUES-M.SYMB` and `XMSG-PL-VALUES-M.INCL`, version M.
- `SINTRAN/NPL-SOURCE/SYMBOLS/L07/XMSG-SYMBOL-LIST.SYMB.TXT` (has `XSNAM=000102` (=66), `XSCRS=000120` (=80),
  `XSNET=000125` (=85), `XRUNN=000002`) and `SYMBOLS/M06/XMSG-SYMBOL-LIST.SYMB.TXT`.

### 1b. The XMSG L03 kit

| File | Size | What it is |
|------|------|-----------|
| `xmsg-command-l03.prog` | 90112 | **XMSG-COMMAND program** (DEFINE-NETWORK-* / START-NETWORK-SERVER handler). Primary carve target. |
| `xmsg-xrou-cx-l03.bpun` | 80450 | **XROUT kernel** (CX build) - the routing/naming server BPUN. |
| `xmsg-xrou-nx-l03.bpun` | 80076 | XROUT kernel (NX build). |
| `xmsg-kern-cx-l03.bpun` | 47666 | XMSG kernel (CX). |
| `xmsg-kern-nx-l03.bpun` | 25136 | XMSG kernel (NX). |
| `xmsg-fido-l03.prog` | 290816 | XMFIDO (the thing that self-registers `*XM-FIDO`). |
| `xmsg-in-l03.prog` | 180372 | XMSG install program. |
| `xmsg-library-l03.brf` | 31710 | XMSG relocatable library (BRF) - has ENTR symbols. |
| `xmsg-01-l03.xcom` | 66798 | XMSG :XCOM. |
| `xmsg-load-cx/nx-l03.mode`, `xmsg-startex-l03.{mode,batc}` | - | load/startup MODE scripts. |

With it: `xmsg-values-l.symb` (service numbers with comments), `xmsg-symb-cx-l03.symb`,
`xmsg-symb-nx-l03.symb`, `xmsg-poftabs-l03.symb`, `xmsg-systabs-l03.symb`, `xmsg-pl-values-l.incl`.

### 1c. How XROUT is loaded
`xmsg-load-nx-l03.mode` does `LOAD-BINARY (USER)XMSG-KERN..:BPUN`, then `XMSG-XROUT` and `XMSG-FIDO`, each onto
its own segment (numbers in the 33x range), and then defines the RT programs. So in a running system XROUT
lies on a loaded segment, not in resident SINTRAN.

### 1d. Versions
XMSG M announces itself as `XROUT: XMSG version M00 (88.03.25)` and `XMSG command program (210373M) of
88.08.18`. The kit above is **L03** (`210373L03`). The command program of version M is
`xmsg-L-binaries/XMSG-COMMAND.PROG`. The start of a network server is the same in the L03 and M command
programs; addresses differ.

---

## 2. XROUT service numbers and status codes (`xmsg-values-l.symb`)

```
XSNAM=66   % Give name to this port
XSGMG=71   % Get magic number from name (privileged)
XSCRS=80   % Create service (name, init no of SP's)
XSNET=85   % Start/stop gateway (network server) (privileged)
XSCMG=2    % Check magic number
XFM2P=22   % Magic number to system number and port id
XFP2M=23   % Port to magic number
XEIMA=-19  % Invalid magic number
XRUNM=7    % Unknown magic number
XRUNN=2    % Unknown name
```

---

## 3. From a command name to its code

1. Load the file. `:PROG` (the command program): 7 header words, image from file offset 0x200, see
   [XMSG-COMMAND-START-NETWORK-SERVER-DECODE-2026-07-23.md](XMSG-COMMAND-START-NETWORK-SERVER-DECODE-2026-07-23.md)
   section 1 and `tools/prog_load.py`. `:BPUN` (XROUT and the kernel): see
   [XROUT-XSNET-XRUNN-CONDITION-DECODE-2026-07-23.md](XROUT-XSNET-XRUNN-CONDITION-DECODE-2026-07-23.md)
   section 1 and `tools/bpun_load.py`.
2. Find the command name in the image. The names are plain text, 2 characters per word.
3. Find the word pair (name pointer, handler pointer) in the command table that points to it.
4. Disassemble the handler. The service number is loaded as a constant - `0102` (XSNAM=66), `0120`
   (XSCRS=80), `0125` (XSNET=85) - before the `MON 200` (`0153200`) that sends the message to port 0.
5. For the other side, XROUT finds the handler of a service in the table `RSTAB[0o2223 + service]`. Names come
   from the `XMSG-SYMBOL-L03.SYMB` list.

Loaded segments of a running system can be taken out with `tools/sintran-segment-carver/` (`carve.py`,
`EXTRACTING-SEGMENTS.md`). For XMSG the files above are simpler.

The command program has the commands `Define-Network-Connection`, `Define-Network-Local-Endpoint`,
`Define-Network-Remote-Endpoint`, `Define-Network-Direct-Connection`, `Define-Network-Remote-Groupnumber` and
`Start-Network-Server`; what they do is in `XMSG-COMMAND-REFERENCE.md`.
