# MON call YAML - the `emulation:` block

**This document:** `Developer/MON/calls/SCHEMA-EMULATION-BLOCK.md`

The MON call YAMLs were extracted from the scanned manual
(`SINTRAN III Monitor Calls`, ND-860228.2 EN). They carry what the manual says.
They do **not** carry what we have since learned by actually implementing MON
emulation and watching real ND programs (the NC compiler, CAT-500, the ND linker)
issue these calls.

That knowledge is expensive - some of it took days of byte-level tracing - and it
currently lives scattered across emulator source comments, git commit messages
and handoff docs. This block brings it back into the YAML, which is the source of
truth both emulators work from.

## Rules (non-negotiable)

1. **The manual is the truth.** The `emulation:` block never contradicts the
   manual's own fields; it *adds* what the manual omits or what we proved.
2. **Never invent.** Every claim is either read from a primary source (cite doc +
   page + table), read from a carve (cite the segment + octal address), or
   observed in a real trace (cite the program + PC). If it is none of those, it
   goes under `unverified:` - or is left out.
3. **Label inference as inference.** "The linker's usage demands it" is not the
   same as "the manual says it". Say which.
4. **Do not touch existing fields.** Only append the `emulation:` block. If an
   existing manual field looks wrong, record the disagreement under
   `emulation.discrepancies:` - do not edit the manual field.
5. **Absent knowledge is fine.** A call we never implemented gets no block, or a
   minimal one with `status: not_implemented`. An empty block beats a fabricated
   one.

## Schema

```yaml
emulation:
  status: verified | implemented | partial | stub | not_implemented
  # verified        = implemented AND proven against a real program trace
  # implemented     = real logic, not yet proven end to end
  # partial         = some functions/paths real, others stubbed
  # stub            = returns success/error without doing the work (SAY SO)
  # not_implemented = dispatches to nothing

  nd500x_handler: nd500x:src/libmon/handlers/mon_<N>B_<Name>.c
  last_updated: 'YYYY-MM-DD'

  # OPTIONAL - only for multi-function calls (144B, 336B, 60B ...)
  function_codes:
    radix: octal | decimal          # SAY WHICH. Getting this wrong is a real bug.
    source:
      doc: 'ND-60.050.06 SINTRAN III Users Guide'
      page: 232
      table: '9.1'
    codes:
      - code: 0
        name: Read-Record
        description: ...
        param1: ...
        param2: ...
        status: implemented | stub | not_implemented

  # OPTIONAL - per-parameter facts the manual does not give
  parameter_notes:
    - name: Buffer
      note: ...
      verified: true | false

  # OPTIONAL but VALUABLE - real observed traffic. This is what lets an
  # implementer reproduce a case without re-deriving it.
  observed_calls:
    - caller: 'ND linker (linker-b01.dom) @0xB004E9BC'
      params:
        FunctionCode: 0
        DeviceNo: 65
      expectation: 'what the caller does with the result, and what breaks if wrong'
      note: ...

  return_contract:
    success: ...
    errors:
      - code: 56              # decimal as the emulator returns it
        octal: 056B
        meaning: 'No such file'

  # What is PROVEN, and by what evidence. Keep the evidence, not just the claim.
  verified:
    - claim: ...
      evidence: 'byte cite / trace cite / manual cite'

  # Honest gaps. These are as valuable as the proven facts - they stop the next
  # person presenting a guess as fact.
  unverified:
    - ...

  # Where the manual and reality disagree, or where an earlier belief was WRONG.
  discrepancies:
    - was: 'ambiguous file name is 0111'
      is: 'ambiguous is 057, no-such is 056'
      evidence: 'carve GOBJI @056326, terminal codes 056576-056607'

  sources:
    - doc: ...
      page: ...
      note: ...
```

## The `calling:` block (optional, added 2026-11-30)

How each CPU hands a call its parameters and gets the results back. ndmonlib's generator
(`tools/gen_mon_calling.py` in ndmonlib) turns it into plain C: one fetch and one return
function per call and CPU, and arrays indexed by the call number. It sits beside `emulation:`
and follows the same rules: the manual fields are not edited, every entry has a `source` (manual
page and which example, an NPL line or a carve address) or a `measured` entry, and anything
inferred says `inferred: true` or says so in its `note`. The JSON schema
(`../mon-call.schema.json`) checks it; a file without it still passes.

```yaml
calling:
  nd100:
    available: true
    list_reg: A                 # only when the parameters come as a list of addresses (form R3)
    params:
      - name: DeviceNo          # a name from parameters:, or a parameter only the ND-100 has (say so)
        loc: reg                # reg | reg_addr | reg_bytes | reg_field | list
        regs: [T]               # reg_bytes: the registers in byte order, left byte first
        index: 0                # list: the position in the list
        kind: int16             # int16 | int32 | text | bytes | buffer
        bytes: 8                # bytes: how many
        count: NoOfBytes        # text: the parameter that holds the byte count
        source: {doc: manual, page: 377, example: mac, note: 'LDT DEVNO'}
    result: [{name: ReturnStatus, reg: A}]
    return:
      form: skip_on_ok          # skip_on_ok (error: P+1 with the code in error_reg) | none | no_return
                                # | skip_kept (success: P+2, error: P+1, the registers as they
                                #   were either way - 205B, measured)
                                # | skip_on_nonzero (result: names one result, put in its register
                                #   whatever the answer; skip when it is not 0 - 312B)
                                # | no_skip (back at P+1, the registers as they were, no
                                #   error return - 12B, measured)
      error_reg: A              # skip_on_ok
      status_reg: A             # none: the register that carries the status
      error_status: '140002'    # none, optional: the octal value status_reg gets when the call fails;
      error_status_source: {...}  # measured only, cited here (162B: probes MONP1, MONP3)
    # an output buffer at the word address in a register (262B):
    #   {name: Buffer, loc: reg_addr, regs: [X], kind: buffer, bytes: 24, io: O, when: success}
      source: {...}
    measured:                   # an ND-100 probe under SINTRAN III
      - {what: ..., evidence: ...}
  nd500:
    available: true
    min_args: 2                 # fewer CALLG arguments is error 157B, as the handler does
    params:
      - {name: DeviceNo, index: 0, pass: address, kind: int32}
      - {name: OutData, index: 1, pass: address, kind: descriptor, bytes: 8}   # [count:4][address:4]
      - {name: ReturnStatus, index: 3, pass: address, kind: int32, io: O, optional: true, when: success}
      # when: success - an io O parameter written only when the call succeeds
    result: [{name: ReturnStatus, reg: W1, when: success}]
    # return error_map: a code of the shared work part that this CPU gets as another code, both
    # octal, measured (16B: the ND-100 got 33B and 2, the ND-500 1003B for the same devices):
    #   return: {form: k_flag, error_reg: W1, error_map: [{work: '33', code: '1003', source: {...}}]}
    return: {form: k_flag, error_reg: W1}
    measured: [...]
    handler_check: {ndmonlib: src/handlers/mon_22B_OutUpTo8Bytes.c, agrees: true, checked: 'YYYY-MM-DD', note: ...}
```

A CPU with no measured form is written `available: false` with a `note` that says why, and no
`params` or `return`; the schema asks for those two only when `available` is true, and the
generator makes no fetch or return for that CPU (`334B_GetErrorMessage.yaml` for the ND-100,
`7B_ReadBlock.yaml` for the ND-500):

```yaml
  nd100:
    available: false
    note: 'Not measured from an ND-100 program; ndmonlib has no ND-100 entry, so an ND-100 program stops by name.'
```

Worked examples: `2B_OutByte.yaml` (values in registers, skip return), `22B_OutUpTo8Bytes.yaml`
(bytes packed into A, D, L, X), `162B_OutString.yaml` (a list of addresses in A, status in A,
no skip; a different list length on the two CPUs). Each file logs the block in `changes:`.

## The `variants:` block (optional, added 2026-12-05)

One row per function code, device kind or named error case, **per CPU form** (an ND-100 row
and an ND-500 row are two rows). ndmonlib's `tools/generate_mon_catalogue.py` reads it into
`metadata/mon_catalogue.json` and the MON book. A call without the block shows "variants not
listed", never 100%. Every mark cites its evidence; a mark that is not known is left out
(the book shows it as "not checked"), never guessed.

```yaml
variants:
  - id: nd100_f2              # lower-case C name, unique in the file; starts with the CPU form
    cpu: nd100                # nd100 | nd500  (.snx follows nd500 until sintranx tests it)
    what: 'Function 2 (read current value), subindex 0, user SYSTEM'
    built: 'mon_work_343B_Configuration, confg_answers column 2'    # the code that does it
    stops: '...'              # instead of built: the case stops the program by name (why)
    measured: 'nd-lang probe MONIE on lane 2 (docs/measurements/...)' # lane 2 evidence
    note: '...'               # optional
```

- `built` and `stops` are text naming the code; at most one of them. The code carries a tag
  `/* V:<oct>B.<id> */` at that case; `generate_mon_catalogue.py --check` fails when a row
  marked built or stops has no tag, or a tag has no row.
- **tested** is not written here: it is a test function named `test_<oct>B_<id>` in ndmonlib
  `test/`, found by the script.
- `measured` is a lane-2 measurement only (SINTRAN III VSX/500 L on nd100x), probe and
  measurement file named.

## The `limits:` block (optional, added 2026-12-05)

ndmonlib's own limits, kept apart from the manual's. The manual's limits are the
`compatibility:` block (ND-100 / ND-500, user, RT and system programs) and are not repeated;
"no ND-100 form" is a `calling.nd100` that is missing or `available: false`.

```yaml
limits:
  shell_mode_only: true       # only reached in nd100x/nd500x --shell, or sintranx (no SINTRAN under it)
  ndmonlib:                   # what ndmonlib does not do that SINTRAN III does, each with its source
    - what: 'Only user SYSTEM is answered; another user stops by name'
      source: 'src/handlers/mon_343B_Configuration.c; BUGS.md M67'
```

## Reference example

See `144B_DeviceFunction.yaml` - it is the fullest worked example (function-code
table from primary source, observed linker traffic, an explicitly inferred
parameter-size decision, and honest unverified gaps).

## Where the knowledge lives (for backfilling)

- nd500x handlers: `nd500x:src/libmon/handlers/mon_*.c` - the
  comments carry carve citations and manual references.
- Handoff docs: `nd500x:docs/HANDOFF_*.md`,
  `nd500x:docs/MON_CSHARP_SYNC_HANDOFF.md`.
- Commit messages: `git -C ~/repos/nd500x log --oneline -- src/libmon/`
  - these are often the richest source; each fix records why.
- Carves: `tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/`
