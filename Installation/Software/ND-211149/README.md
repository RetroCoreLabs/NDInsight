# ND-211149 — ND C for ND-500/ND-5000

> Status: STUB — PI sheet only (feature description, no install procedure); no floppy located

| Field | Value |
|-------|-------|
| ND article number | `ND-211149` |
| Product name | ND C for ND-500/ND-5000 |
| Functional category | Programming Languages & Compilers |
| CPU target | ND-500 / ND-5000 |
| Related products | `ND-10760` C-Compiler for ND-100 (CC-100), `ND-210761` C-Compiler for ND-500 (CC-500) — this may be the same product under a later article number, or a distinct/later C compiler; not confirmed either way |

## What is known
A standard C compiler product for the ND-500/5000 line. The PI sheet is marketing/feature
material only — it does not carry an install procedure. No PD sheet and no floppy image (checked
against `floppies.json`, 899 entries) has been located for this article number.

## Documentation
- Product Information (PI-sheet): [../../Product-Info/ND-211149-A1-EN.md](../../Product-Info/ND-211149-A1-EN.md)

## Provenance
PI-sheet-only. No install procedure, no floppy. Not deep-documented — logged here so the article
number is indexed and searchable if a PD sheet or floppy surfaces later. The relationship to
`ND-210761` (already documented, install VERIFIED) has not been investigated.

## Files, install and state in the shells
Every file this product needs (source floppy or disk image, md5, parity), install and copy-out steps,
and how far it runs in the nd100x / nd500x shells: [TOOLCHAIN.md](TOOLCHAIN.md) (made from
[toolchain.yaml](toolchain.yaml)). All compilers and tools: [../toolchain/README.md](../toolchain/README.md).

---
**Parent:** [../README.md](../README.md) (Software catalog)
