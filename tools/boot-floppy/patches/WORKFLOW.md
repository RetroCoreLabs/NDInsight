# How to find which patches a SINTRAN III system has, and how to apply a patch set

`README.md` in this folder holds the facts about the patch format that this page rests on. Each step is marked:

* **PROVEN** — done on real media; the output is in `samples/`.
* **PLAUSIBLE** — follows directly from proven facts, but has not been carried out.
* **GUESSWORK** — no evidence; test before trusting.

---

## Part A — Identify what was patched on an installed system

### A0. Read `REVLE`. Always do this first. — **PROVEN**

```
python3 tools/read_revle.py <carver-version-dir>
```

One word tells you the ND patch level the system was brought to, if any.

Read from the carved systems:

```
K-VSX-500  REVLE=010200   -> patch set K-10200
L-VSX-500  REVLE=000000   -> no ND patch level recorded
M-VSX-500  REVLE=003200   -> patch set M-3200
```

**Trap:** `REVLE = 0` is *not* proof of a virgin system. It only proves no ND
patch floppy wrote a level. Site patches leave no trace here.

**Trap 2:** `REVLE = X` is *not* proof that every report ≤ X is present.
H-series patch sets *withdrew* reports (README §7). It tells you which
**patch-set release** was applied, nothing finer.

### A1. Check the `S3PATCH` residue. — **PROVEN (weakly informative)**

`S3PATCH` all-zero (as on L-VSX-500) is corroborating evidence that no patch run
ever happened. Non-zero with `004057` at the segment's base word is the residue
of `PATCH-FILE:MODE`'s `)CLOAD S3PATCH` / `<base>/REVLE`. It carries **no list
of applied reports**. The rest is DMAC working data that is not decoded.

### A2. Diff against an as-shipped baseline. — **PLAUSIBLE, needs a baseline**

```
python3 tools/diff_system.py --dirs shipped/segments installed/segments \
        --symbols .../SYMBOL-1-LIST.SYMB.TXT
```

Emits every differing word run as a candidate patch record, annotated with the
nearest preceding symbol so the output reads like a `.PATC` address expression
(`XRTAC+6`, `FIXCL`, …). Demonstrated end-to-end on a real pair in
`samples/L-VSX-500-IDPIT-vs-SDPIT.json`.

**What it needs:** a *binary* as-shipped baseline of the same version. The shipped `SINTRAN-L-1:DATA` is a MACM
**source / generation stream**, not segment images. Two different SINTRAN versions are not
a substitute — `--dirs K-VSX-500 L-VSX-500` produces 12 100 diff runs /
491 328 words, i.e. noise. Two ways to get a baseline:

1. run the generation stream of that version on an ND-100 (or an emulated one) to produce virgin
   segments, then carve them the same way; or
2. carve a never-patched disk image of the same version *and the same
   generation options* — generation options (`8N500`, `8XMSG`, …)
   change the image, so the baseline must match the site's generation, not just
   its version letter.

**Trap:** even with a correct baseline, a diff picks up *runtime state*, not
just patches. The `samples/L-VSX-500-IDPIT-vs-SDPIT.json` run shows this
clearly: `LOADI`, `FIXCL`, `XTMRT` differ between the initial and current copies
of the same PIT purely because the system ran. Any diff-based identification
must exclude live data areas.

### A3. Fingerprint by `% OLD:` value. — **PLAUSIBLE**

This works **without** a baseline image.

60–70 % of the deposits in every patch file record the pre-patch word:

```
OPSYD+27/ JMP I *+1                % OLD: 142065
```

So for a candidate patch you have both the "before" word and (after
assembling) the "after" word, plus a symbolic address. Procedure:

1. `python3 tools/parse_patch.py PATCHES.PATC --deposits-only > deposits.json`
2. Resolve `address_expr` against the target system's `SYMBOL-1-LIST` /
   `SYMBOL-2-LIST` (this repo has K03, L07, M06 under
   `SINTRAN\NPL-SOURCE\SYMBOLS\`).
3. Assemble `new_expr` with `nd100-as` to get the expected word.
4. Read the actual word out of the carved segment named by the deposit's
   `context.coreload`.
5. Classify per deposit: **APPLIED** (actual == new), **NOT APPLIED**
   (actual == `% OLD:`), **UNKNOWN** (neither).
6. Roll up per report number → a per-report applied/not-applied verdict.

That produces the patch inventory the system itself does not store.

#### A3 pilot — what a first run showed

`tools/check_applied.py` does a cut-down version of steps 1–5. Its output for one pair is in
`samples/K-10200-vs-K-VSX-500-pilot.txt`: patch set **K-10200** (floppy `N-250306K05`) against the
carved **K-VSX-500** system, which reports `REVLE = 010200`.

It takes every `open`-kind deposit that (a) carries `% OLD:`, (b) has a
carved segment, and (d) whose symbol is in `SYMBOLS\K03\SYMBOL-1-LIST` +
`SYMBOL-2-LIST`. Resolve the address, read the word from the carved segment at
`meta.json`'s `load_address`, compare with `% OLD:`.

Result:

```
open-location deposits                       1875
  ... with a recorded % OLD:                 1251
      ... coreload not a carved segment       271
      ... address expression too complex      522
      ... symbol not in the symbol list       244
      ... resolvable                          214
            APPLIED                             1
            NOT-APPLIED                         8
            UNRESOLVED-NEW                    200   (new value is assembly)
            MISMATCH                            5
```

How to read it:

* 8 exact 16-bit hits on the `% OLD:` value out of 214 is far above chance
  (chance would be ~0.003 hits), so symbol resolution works at least
  partly.
* 200 of 214 cannot be decided without assembling `new_expr`. The run
  cannot say "these patches are applied", only "8 specific deposits
  appear NOT to be applied".
* The 5 outright mismatches look like the wrong symbol list (**GUESSWORK**). Symbol values are
  generation-specific, and a patch run uses `(SYSTEM)SYMBOL-1-LIST` **from the target machine**. The
  run used the `K03` lists, which come from an older K pack than the carved disk. The carved disk's own lists
  are in `SINTRAN/NPL-SOURCE/SYMBOLS/K05/`.

To decide every deposit, two things are needed: (i) an ND-100 assembler pass over `new_expr`, and (ii) the
*machine's own* symbol lists rather than a generic one for the version letter.

**Not verified**
* That `context.coreload` (`S3SSM5`, `S3SMPIT`, …) maps 1:1 onto the carver's
  segment files. The names match exactly — **GUESSWORK** beyond that.
* That the K-era segment save files on disk are what the carver extracted, i.e.
  that `)CLOAD S3SSM5` addresses the same bytes the carver calls `062-S3SSM5.bin`.
* Address base per segment: the carver's `.meta.json` `load_address` must be the
  same origin MACM uses. For `S3SDPIT`/`S3IDPIT` this is corroborated
  (`REVLE = 4057`, base `4000`, and the word read there matches the patch level
  of a known floppy). For other segments it is **unverified**.
* Symbolic addresses in H/J patch files often target `SINTRAN:DATA` /
  `MACM-AREA:DATA` (image files), not segments — those deposits cannot be
  checked against carved segments at all without knowing the image layout.

### A4. Site patches — **GUESSWORK**

Nothing in the format helps. A site patch applied by an engineer at a console
leaves no record anywhere. The only route is A2 (baseline diff), with everything
that is not attributable to A3 treated as a candidate site patch.

---

## Part B — Replay a patch set onto another system

### B1. Use the media as intended. — **PLAUSIBLE**

The floppy contains the complete, self-describing procedure:
`START-PATCH-FILE:MODE` → `PATCH-FILE:MODE` → `PATCHES:PATC`. Run
SINTRAN with DMAC loaded (`READ-BINARY DMAC-1915F 7`), mount
the patch floppy, **let ND's own tooling do it**, then
check by reading `REVLE`.

Prerequisites, all **PLAUSIBLE, none proven**:
* the target's `SYMBOL-1-LIST` / `SYMBOL-2-LIST` must be present under
  `(SYSTEM)` — `PATCH-FILE:MODE` `)9ASSM`s them explicitly;
* `SEGFIL0` must be definable (`DEF-SEG-FILE YES YES 0 SEGFIL0`);
* DMAC version matters — the floppies warn in a comment:
  `@@  If this job is aborted after calling DMAC / @@  your DMAC is probably
  older than version-F`;
* the target must be the same SINTRAN family (a SIN-K patch set on a J system is
  meaningless — the symbol values and segment layouts differ).

This route is **far safer** than reimplementing, because the patch scripts are
programs, not data: they read the target's segment table (`SG12S`, `SG13L`, …)
at run time and assemble new code into spare space with `)FILL`. A static
re-implementation would have to reproduce MACM/DMAC semantics faithfully.

### B2. The offline option: apply parsed records to segment files. — **GUESSWORK**

Technically possible for the *simple* deposits (single word, literal or
short-expression value, known symbol, `% OLD:` present so it can be verified
before writing). It is **not** possible for:

* any patch that assembles a block of new code into free space and then
  re-points the original code at it (the majority of the interesting ones —
  see SIN-K 449 in `samples/K-011411-report-449.json`, twelve sequential
  instruction words plus symbol redefinition `)KILL SG62F; SG62F=*; SG62F:`);
* anything using `^` (current contents) in the value expression;
* anything inside a conditional guard whose generation flag state is not known.

If it is ever attempted, the mandatory safety rule is: **refuse to write unless
the target word currently equals the `% OLD:` value.** That single check is what
makes the format tractable at all.

### B3. Cross-version replay — **do not**

A SIN-J patch on a SIN-K system is not merely risky, it is category-wrong: the
report numbering, the symbol values, the segment names and even the target
mechanism (image file vs segment save file) all changed between families.

---

## Directive meanings that are inferred

The meanings of `)KILL`, `)FILL`, `)RESSM` and `^` are inferred from how the patch files use them. The manuals are
`Reference-Manuals\ND-60.096.01 MAC Interactive Assembly and Debugging System User's Guide.md` and
`ND-60.009.02 MACM…`; they have not been checked against those.
