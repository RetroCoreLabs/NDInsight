<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# ND compilers and tools: what each needs, where it comes from, how it runs

The guide for getting the Norsk Data compilers and tools to work on a new system: every file each one needs, the floppy or disk image it comes from, how to install it on SINTRAN III, how to copy it out to the folders the nd100x and nd500x shells use, the manuals, and how far it runs today.

- **Data:** one `toolchain.yaml` per product, beside its page, in the product folder (schema: [toolchain.schema.json](toolchain.schema.json)). A fact that is not known is written `not known`, never guessed.
- **Pages:** `TOOLCHAIN.md` in each product folder and this overview, made by [generate_toolchain_pages.py](generate_toolchain_pages.py). Do not edit them by hand.
- **Check:** [check_toolchain_files.py](check_toolchain_files.py) reads every data file and checks each file by md5 against the nd500x shell root (`ND500USERS`), the nd100x shell root (`ND100USERS`), the norskdata-software-archive, the owner's disk images and nd-lang. It reports missing and changed files. Run it in WSL; see its header for the folders it reads.
- **Rule:** whoever gets a compiler or tool working updates its `toolchain.yaml` and runs the generator in the same commit.

Two places a program runs here, neither real ND hardware: **the shell** (nd100x `--shell` or nd500x `--monitor`, no SINTRAN, ndmonlib answers the monitor calls) and **lane 2** (real SINTRAN III VSX/500 L booted on nd100x, with its emulated ND-5000).

## ND-500

| Product | Article | Versions | Files | In the shell | On lane 2 | Page |
|---|---|---|---|---|---|---|
| ND-Ada A00 | ND-10745 | A00 | 16 | runs, byte-equal | runs | [ND-10745](../ND-10745/TOOLCHAIN.md) |
| COBOL-85 | ND-210177 | K01 (installed on a lane-2 pack, runs there); J02 (floppy, not used) | 4 | runs | runs | [ND-210177](../ND-210177/TOOLCHAIN.md) |
| FORTRAN-500 K02 | ND-210190 | K02 | 7 | runs | runs | [ND-210190](../ND-210190/TOOLCHAIN.md) |
| PLANC-500 | ND-210310 | G00 (in use); H00 (floppy, not used) | 6 | runs, byte-equal | runs | [ND-210310](../ND-210310/TOOLCHAIN.md) |
| NOTIS-WP for ND-500 (WP-500) | ND-210526 | N08 (installed on HD00_imaged.img, user DOMAIN-USER) | 10 | stops | not tried | [ND-210526](../ND-210526/TOOLCHAIN.md) |
| AUTOMAKE-500 | ND-210887 | C00 (in use); B00 (PD sheet) | 1 | not tried | not tried | [ND-210887](../ND-210887/TOOLCHAIN.md) |
| ND C (NC-A06 + CAT-500) | ND-211149 | NC-A06, CAT-CAT5-B06 | 25 (1 not original) | runs, byte-equal | runs | [ND-211149](../ND-211149/TOOLCHAIN.md) |
| LED | ND-211160 | LED-B03, LED-FORTRAN-A01, LED-CONV (shell name LED-NEW), LED-DEBUGGER-B03 | 6 | runs | not tried | [ND-211160](../ND-211160/TOOLCHAIN.md) |
| ND Linker B01 | ND-211224 | B01 | 15 | runs | runs | [ND-211224](../ND-211224/TOOLCHAIN.md) |
| CONVERT-DOMAIN | ND-211229 | A03 | 3 | not tried | not tried | [ND-211229](../ND-211229/TOOLCHAIN.md) |
| FILE-COMPARE | not known | not known | 1 | not tried | not tried | [ND-FILE-COMPARE](../ND-FILE-COMPARE/TOOLCHAIN.md) |

## ND-100

| Product | Article | Versions | Files | In the shell | On lane 2 | Page |
|---|---|---|---|---|---|---|
| FTN (NORD FORTRAN) | ND-10023 | FTN-2090I (also FTN-2090H as :BPUN) | 2 | runs, byte-equal | runs | [ND-10023](../ND-10023/TOOLCHAIN.md) |
| PED | ND-10080 | J (PED-ENG-J, "Version J - 1983-06-30") | 5 | runs | runs | [ND-10080](../ND-10080/TOOLCHAIN.md) |
| PLANC-100 | ND-10309 | C (version E banner), F00, A-I01, B-I01 | 4 | runs, byte-equal | runs | [ND-10309](../ND-10309/TOOLCHAIN.md) |
| COB-GEN | ND-10536 | C00 | 3 | runs | runs | [ND-10536](../ND-10536/TOOLCHAIN.md) |
| CC-100 (ND-100 C) | ND-10760 | A | 6 | runs, byte-equal | runs | [ND-10760](../ND-10760/TOOLCHAIN.md) |
| FORTRAN-100 | ND-210191 | F02 (works), E00, E-FORTRAN-100, G02 | 3 | runs, byte-equal | runs | [ND-210191](../ND-210191/TOOLCHAIN.md) |
| BASIC (ND-100) | not known | not known (banner "BASIC COMPILER, JANUARY 85") | 1 | runs | runs | [ND-BASIC-100](../ND-BASIC-100/TOOLCHAIN.md) |
| GPM (macro processor) | not known | 2365B | 2 | runs, byte-equal | runs | [ND-GPM](../ND-GPM/TOOLCHAIN.md) |
| MAC (ND-100 assembler) | not known | MAC-1415C, MAC-1628C, FMAC-1408D, FMAC-1920C | 5 | runs, byte-equal | runs | [ND-MAC](../ND-MAC/TOOLCHAIN.md) |
| NDP compiler | not known | E (Version 5.3, AUGUST 1, 1986) | 3 | runs, byte-equal | runs | [ND-NDP](../ND-NDP/TOOLCHAIN.md) |
| NPL (NORD PL) | not known | 1896D | 2 | runs, byte-equal | runs | [ND-NPL](../ND-NPL/TOOLCHAIN.md) |
| PICASSO | not known | not known | 1 | runs, byte-equal | runs | [ND-PICASSO](../ND-PICASSO/TOOLCHAIN.md) |
| QED | not known | 1644L (QED 4.3) | 2 | runs | runs | [ND-QED](../ND-QED/TOOLCHAIN.md) |

## How to add or change a product

1. Edit or add `Installation/Software/<folder>/toolchain.yaml` (copy an existing one).
2. Full texts of job, mode and config files go into `<folder>/files/` (bit 7 cleared, LF line ends) and are named in `full_text`; the page shows them folded.
3. `python3 Installation/Software/toolchain/generate_toolchain_pages.py`
4. `python3 Installation/Software/toolchain/check_toolchain_files.py` (in WSL).
5. Commit the YAML, the made pages and any `files/` together.
