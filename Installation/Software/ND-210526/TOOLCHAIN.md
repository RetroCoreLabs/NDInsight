<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# NOTIS-WP for ND-500 (WP-500): files, install and state

NOTIS-WP for ND-500 (ND-210526), ND-500, versions N08 (installed on HD00_imaged.img, user DOMAIN-USER).

The NOTIS word processor for the ND-500, WP-500-N08: an old-format domain (:PSEG, :DSEG, :LINK and an entry in DOMAIN-USER's DESCRIPTION-FILE) that also uses the segments of WP-DUMMY-ENCRYPT and WP-PRINT-N08. It refuses to run unless the user logged in through User Environment (ND 210518).

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **stops**. nd500x --monitor (nd500x 0cffec9, ndmonlib 060a532), a private root with the HD00_imaged.img DOMAIN-USER files, run as DOMAIN-USER: it loads (all three domains' segments) and prints `You must log in via USER-ENVIRONMENT`, then ends with MON 0B. Its check is MON 321B UEADM function 1 (see faults); in the shell nobody logged in through User Environment, so that answer cannot be the one WP-500 wants, and the shell does not make it up. Evidence: nd-lang docs/measurements/user-environment-2026-12-02.md. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **not tried**. User Environment C02 was installed on a lane-2 pack with ND's installer (nd100x tools/installs/user-environment-c02) and its log-in works: as SYSTEM, the UE main menu, and "Go to SINTRAN". WP-500 was not run there: it is an old-format domain in DOMAIN-USER's DESCRIPTION-FILE, the UE personal user SYSTEM has only user area SYSTEM, and neither `WP-500-N08` nor `(DOMAIN-USER)WP-500-N08` is found from SYSTEM (NO SUCH FILE NAME; in the ND-500 monitor NO SUCH COMMAND OR DOMAIN). A UE personal user with user area DOMAIN-USER (Profile Manager) is the next step. Earlier, without UE, it printed `You must log in via USER-ENVIRONMENT` on lane 2 as in the shell. Evidence: nd-lang docs/measurements/user-environment-2026-12-02.md; nd-lang docs/measurements/fortran500-2026-12-02.md. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(DOMAIN-USER)WP-500-N08:PSEG` | 707625 | `0a79fb8241419193c32f79823bf2caf4` | binary | n/a | Program segment of WP-500. |
| `(DOMAIN-USER)WP-500-N08:DSEG` | 240641 | `5d6c1b65f9c19233ff2b744bc12bb9a8` | binary | n/a | Data segment of WP-500. |
| `(DOMAIN-USER)WP-500-N08:LINK` | 76065 | `ddd448fb17ffad4c29890d36c2e82443` | binary | n/a | Link information of WP-500. |
| `(DOMAIN-USER)WP-DUMMY-ENCRYPT:PSEG` | 71 | `5da6fc6fac63ffee782e94876c9d78dc` | binary | n/a | Program segment of the WP-DUMMY-ENCRYPT domain, a segment WP-500-N08 uses. |
| `(DOMAIN-USER)WP-DUMMY-ENCRYPT:DSEG` | 1029 | `b7828e604eee06af95b63535580f6d02` | binary | n/a | Data segment of WP-DUMMY-ENCRYPT. |
| `(DOMAIN-USER)WP-DUMMY-ENCRYPT:LINK` | 2113 | `9a0e7840e951d761e3081f7ffc8077bf` | binary | n/a | Link information of WP-DUMMY-ENCRYPT. |
| `(DOMAIN-USER)WP-PRINT-N08:PSEG` | 10807 | `9dbdbbd88c5ba183d63d3afaaf619dc7` | binary | n/a | Program segment of WP-PRINT-N08, which uses WP-500-N08's segment. |
| `(DOMAIN-USER)WP-PRINT-N08:DSEG` | 3239 | `87ecf493033d8dfce6b1d50c2a6f92be` | binary | n/a | Data segment of WP-PRINT-N08. |
| `(DOMAIN-USER)WP-PRINT-N08:LINK` | 3361 | `07a0bc66340776ec287a52f77d83435f` | binary | n/a | Link information of WP-PRINT-N08. |
| `(DOMAIN-USER)DESCRIPTION-FILE:DESC` (origin not known) | 22528 | `297dfdcb82da26041f48d051841e2664` | binary | n/a | The DESCRIPTION-FILE of DOMAIN-USER on HD00, which names the three WP domains (and others). |

### Where each file comes from and where the shell has it

- `(DOMAIN-USER)WP-500-N08:PSEG`
  - from image: `HDD/HD00_imaged.img`, as `DOMAIN-USER/WP-500-N08:PSEG`
  - shell root: not installed there
- `(DOMAIN-USER)WP-500-N08:DSEG`
  - from image: `HDD/HD00_imaged.img`, as `DOMAIN-USER/WP-500-N08:DSEG`
  - shell root: not installed there
- `(DOMAIN-USER)WP-500-N08:LINK`
  - from image: `HDD/HD00_imaged.img`, as `DOMAIN-USER/WP-500-N08:LINK`
  - shell root: not installed there
- `(DOMAIN-USER)WP-DUMMY-ENCRYPT:PSEG`
  - from image: `HDD/HD00_imaged.img`, as `DOMAIN-USER/WP-DUMMY-ENCRYPT:PSEG`
  - shell root: not installed there
- `(DOMAIN-USER)WP-DUMMY-ENCRYPT:DSEG`
  - from image: `HDD/HD00_imaged.img`, as `DOMAIN-USER/WP-DUMMY-ENCRYPT:DSEG`
  - shell root: not installed there
- `(DOMAIN-USER)WP-DUMMY-ENCRYPT:LINK`
  - from image: `HDD/HD00_imaged.img`, as `DOMAIN-USER/WP-DUMMY-ENCRYPT:LINK`
  - shell root: not installed there
- `(DOMAIN-USER)WP-PRINT-N08:PSEG`
  - from image: `HDD/HD00_imaged.img`, as `DOMAIN-USER/WP-PRINT-N08:PSEG`
  - shell root: not installed there
- `(DOMAIN-USER)WP-PRINT-N08:DSEG`
  - from image: `HDD/HD00_imaged.img`, as `DOMAIN-USER/WP-PRINT-N08:DSEG`
  - shell root: not installed there
- `(DOMAIN-USER)WP-PRINT-N08:LINK`
  - from image: `HDD/HD00_imaged.img`, as `DOMAIN-USER/WP-PRINT-N08:LINK`
  - shell root: not installed there
- `(DOMAIN-USER)DESCRIPTION-FILE:DESC`
  - from image: `HDD/HD00_imaged.img`, as `DOMAIN-USER/DESCRIPTION-FILE:DESC`
  - shell root: not installed there

## Install on SINTRAN III

Not installed from a floppy here. HD00_imaged.img has it on user DOMAIN-USER: WP-500-N08,
WP-PRINT-N08 and WP-DUMMY-ENCRYPT (:PSEG, :DSEG, :LINK each), WP-500-N:PTCH and WP-500-DUMP-N:MODE,
with the domains in `(DOMAIN-USER)DESCRIPTION-FILE:DESC`; user NOTIS has its Norwegian help and
example texts (NOTIS-WP-NO-N04:HELP, WP-EKS-*-NO-N04). WP-500-N08's own segment list names
WP-DUMMY-ENCRYPT and WP-PRINT-N08 (nd-lang docs/measurements/old-domain-segments-2026-12-01.md).

It needs User Environment (ND 210518, page ND-895256) installed and the user logged in through it.
For lane 2, nd100x `tools/installs/user-environment-c02/install.py` installs UE C02 English with
ND's own installer.

## Copy out to the shell root

In the shell it is started as `WP-500-N08` by a user whose DESCRIPTION-FILE names it:

```
ndtool -x -o /tmp/ndl-x -F 'DOMAIN-USER/WP-*' <ND images>/HDD/HD00_imaged.img
ndtool -x -o /tmp/ndl-x -F 'DOMAIN-USER/DESCRIPTION-FILE:DESC' <ND images>/HDD/HD00_imaged.img
```

## Manuals

- not known

## Known faults and open questions

- How WP-500 decides it was not started through User Environment, read in an nd500x trace of WP-500-N08 (2026-12-02): it asks MON 312B whether MON 321B exists, then calls MON 321B (UEADM) function 1 with a 48-byte (30B words) area, the size of the user's UE record UEDAT that function 1 copies out on SINTRAN (nd-lang probe MONQH). It copies ten halfwords of that area into a record of its own and tests bit 1 of the record's halfword 8 (taken from halfword 16B of the area); when that bit is 0 it opens UE-ERMSG-EN-C:ERR and prints `You must log in via USER-ENVIRONMENT`. No XMSG call is made before the message. Which program sets that bit, and how (UE-LOGIN with MON 321B function 2 is the expected one), is not measured.
- In the shell, ndmonlib's ND-500 entry for 321B function 1 does not write the caller's area at all (it only clears K), so WP-500 reads whatever its stack held. Not changed: the ND-500 call's argument contract (which argument is the area) is not measured on lane 2.

## Notes

User Environment itself is not a compiler or tool and has no page in this list; its install is in nd100x tools/installs/user-environment-c02 and the kept lane-2 pack ~/lane2-packs/user-env.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
