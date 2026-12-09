# cos-fa-serv-e04.prog — Reverse-Engineering Analysis (COSMOS File-Access Server)

**Program:** `Installation/Communication/COSMOS Basic/x/cos-fa-serv-e04.prog`
**Identity:** COSMOS **File-Access Server** (`*FA-SERVER` port 11, `*FA-FSA` port 7). ND-100 SINTRAN-III `:PROG`, **PLANC**, banked (BANK2), 329 functions.
**RT program:** launched by `cos-fa-serv-e04.mode` (`START-TADADM`, `FS-ADMINISTRATOR → SELECT-FSA, START-SERVER 1`).
**Status tags:** `[BIN]` decoded from binary in Ghidra · `[SYM]` ND symbol files · `[DOC]` XMSG/TAD specs · `[INF]` inferred.

> Instruction semantics checked against `E:\Dev\Ronny\nd100-markdown\docs\cpu_documentation.md`.
> ~179 functions named + commented in the Ghidra DB (all protocol-significant logic).

---

## 1. Role & startup `[BIN]`

The server registers **two service names with XROUT** and then loops receiving requests:

1. **`fa_init_global_registries`** (0x3fee) + **`fa_init_server_data_structures`** (0x2d68): build the file-entry table, the 8-word-block free-lists, and the global registries `g_fa_reg_904c/904d/904e/904f`; seed config (block size `g_fa_blocksize_9020` = 100).
2. **`fa_server_main`** (0x0500): build an XROUT letter (`byte[1]=0x45` = service request, bit 6 set = XSGNI-class), send it **routed + waited** (XFSND options `0x400`=XFROU, `0x8000`=XFWTF) to register `*FA-SERVER`(11)/`*FA-FSA`(7); then `XFOPN` the server port and `XFRCV` the first request.
3. **`cos_fa_serv_e04`** (0x23c3, program entry): init globals, run the request loop.
4. **`fa_recv_request_wait`** (0x8c5d): `XFRCV` (option XFWTF) → read the request; **`fa_request_engine_process`** (0x8c99) is the core engine (walks file-entry lists by session sequence, allocates/initialises the ~0x2e-word entry descriptor, drives the reply).

**Transport:** identical XMSG `MON 200B` API as the other COSMOS programs — one wrapper per XF function (`xmsg_XFOPN/XFCLS/XFGET/XFREL/XFGST/XFREA/XFWRI/XFSND/XFRCV/XFMST/XFSCM`, ram:a0bc–a1e7). Send = `XFGET→XFWRI→XFSND`; receive = `XFRCV→XFREA→XFREL`.

---

## 2. The file-access request protocol `[BIN]`

### 2.1 Request operations (the 13 ops)

Command-name table at `BANK2::8731`. Each op is decoded from the request and handled:

| Op | Handler | What it does |
|----|---------|--------------|
| Reserve-file-entry | `fa_reserve_file_entry` (2ca5) | find entry, set reservation bits `entry[+0xa]` |
| Release-file-entry | `fa_release_file_entry_op` (34cd) | type 2 → clear reservation bits |
| Change-file-entry-id | `fa_change_file_entry_id` (2e12) | type 8 → accumulate/replace `entry[+0xb]` id/attrs |
| Open-file | `fa_open_file_op` (2eae) | check lock bit + size, build access reply |
| Close-file | `fa_close_file_decrement_ref` (2f2d) | decrement refcount, free at 0 |
| Read-file / Write-file | `fa_file_data_transfer` (315b) | type 0x10 → position/count in entry data buffer (~0x800 B) |
| Create-file | `fa_create_file_entry` (3294) + `fa_process_named_file_entry` (3332) | validate limits, set reservation + name |
| Delete-file | `fa_delete_file_entry_op` (34f8) | type 1 → release all + reinit |
| Set-block-size | `fa_blocksize_config_op` (33d6) | return/negotiate `g_fa_blocksize_9020` |
| File-entry-disconnect | `fa_release_all_session_entries` (27f4) | free all entries for the session |
| SIII-special / Device-function | via the param dispatchers | (routed through `fa_process_params_dispatch`) |

**Entry type** (top-2-bits of `entry[+1]`): 1=deletable, 2=reserved, 8=change/data, 0x10=data-transfer, 0x80=named.
**Status/error codes:** 0=ok, 0x28=reserve, 0x29=release, 3=bad-type, 5=table-full, 8=already-free, 0xd=not-reserved.

### 2.2 The file-entry descriptor (~0x2e words) `[BIN][INF]`

```
[+0]      packed flags / link
[+1]      type (top-2-bits) + class
[+0xa]    reservation / owner-lock bits (SHA-rotated sub-field)
[+0xb..]  id / attributes / size / position counters
[+5],[+6] per-session sub-chains
[+8]      id / name handle
[+0x11]   result state (2=ok, 3/4=error)
[+~0x7ba] embedded data buffer (~0x800-byte page): position/count fields
[+~0x7bf] far status word (bit15 = valid/lock)
```
Entries live in bitmap-allocated slots (`fa_bitmap_find_free_slot` 26d9 / `fa_bitmap_free_slot` 271a) and are chained in the global registries `g_fa_reg_904c/904d/904e/904f`.

### 2.3 The wire body: QFORM typed-parameter list `[BIN]`

Both request and reply bodies are a list of **typed parameters** `[tag][value]`:

> **CORRECTION 2026-07-31 — this is NOT the same tag model as `cos-xftra`, and the two COLLIDE.**
> An earlier revision of this line said "same model as `cos-xftra`/`cos-file-tra`". They are two
> different encodings living at two different layers:
>
> | Layer | Tag rule | Examples |
> |---|---|---|
> | XROUT letter (the `*XFTRA` / `*FA-SERVER` opening letter, port 0) | integer param `n` → tag `n`; **string** param `n` → tag `256 - n` | `FF`=1, `FE`=2, `F8`=8, `F7`=9, `F4`=12, `F0`=16; `0x0A`=10, `0x0B`=11, `0x0D`=13 |
> | FA server QFORM body (this binary) | `(class << 4) \| length_in_bytes` | `0x92` word, `0x94` dword, `0xA2`, `0xF2` |
>
> The XROUT rule is verified byte-for-byte against captured letters - see
> `XMSG-XFTRA-FILE-TRANSFER-REQUEST-CAPTURED-2026-07-28.md` and the
> `APPEND-REMOTE-BATCH` decode in `XMSG-APPEND-REMOTE-BATCH-CAPTURED-2026-07-31.md`, where
> `FF 06 2A 58 46 54 52 41` is parameter 1 = `*XFTRA` and `F0 0B ...` is parameter 16.
>
> **They are ambiguous on the same byte.** `0xF2` is a class-F 2-byte value under the FA rule
> and string-parameter-14 under the XROUT rule; `0xF4` is likewise class-F 4-byte versus
> string-parameter-12. A parser MUST know which layer it is decoding - the opening letter to
> port 0 uses the XROUT rule, the FA request/reply body uses the QFORM rule. Do not build one
> decoder for both.

Tags in this binary:
- **Parse (request):** `fa_parse_request_params` (29c0) → per-field `fa_process_params_dispatch` (35da, table `g_fa_param_dispatch_table` 9039) / `_v2` (3b34, table 9044). Tags: `0x01`, `0x10`, `0x80`=STRING.
- **Emit (reply):** the emitter primitives write a **1-byte tag then the value**. The tag bytes are
  read directly from each emitter's tag word `[BIN-VERIFIED]`:

  | Emitter | Addr | Tag word | **Tag byte** | Value length |
  |---------|------|----------|-------------|--------------|
  | `msg_put_param_word`   | 7a55 | @0x7a8c | **`0x92`** | 2 bytes (INT16) |
  | `msg_put_param_dword`  | 7a91 | @0x7ac8 | **`0x94`** | 4 bytes (INT32) |
  | `msg_put_param_typed_b`| 7acd | @0x7b04 | **`0xA2`** | 2 bytes (class A) |
  | `msg_put_param_typed_c`| 7b45 | @0x7b7c | **`0xF2`** | 2 bytes (class F — string/name?) |

  Tag encoding appears to be `(type_class << 4) | length_in_bytes` `[INFERRED]` (class 9=integer,
  A/F = other classes; the exact class→type meaning needs the param-reader dispatch decode).
  Driven by the reply serializers `fa_build_entry_reply_fields` (36d1) / `_v3..v5` /
  `fa_build_full_entry_reply` (393a) / `fa_build_typed_reply_dispatch` (3808, table
  `g_fa_reply_emit_table` 903d).

  **CAVEAT — request-parse tags unverified:** `fa_parse_request_params` (0x29c0) compares the field
  tag against `0x01/0x10/0x80`. Those are the decoded *internal* type indices; whether they equal the
  raw wire tag byte (vs the emit-side 0x92/0x94/0xA2/0xF2) has NOT been byte-traced — tag as
  `[UNVERIFIED]` until the parser's tag-load instruction is read.

---

## 3. Support layers `[BIN]`

- **SINTRAN OS-call library** (ram:0x77f2–0x796e, 0xa6xx): file monitor calls — `mon_open_file` (OPEN 50), `mon_close_file` (CLOSE 43), `mon_create_file` (CRALF 221), `mon_direct_open` (DOPEN 220), `mon_expand_file` (EXPFI 231), `mon_get_dir_entry` (GDIEN 244), `mon_get_all_file_indexes` (GUIOI 217), `mon_new_file_version` (CRALN 253), `mon_get_file_size` (RMAX 62), `mon_get_user_name/entry`, `mon_new/old_user` (SUSCN/RUSCN), `mon_set_command_buffer` (SETCM), `mon_get_time` (TIME), `mon_exit_program` (LEAVE), etc.
- **Error/panic handlers** (0xa831–0xa894): `err_handler_walk_stack`, `err_print_routine_name`, `err_print_string_and_hexnum`, `err_handler_stack_overflow` — print `"NO ROUTINE ERROR HANDLER, ERRETURN='"` / `"STACK OVERFLOW AT '"` via OUTBT/QERMS.
- **Segment/overlay copy** (`fa_altpage_segment_copy_open` a792): ALTON/ALTOFF page-table mapping to copy between segments + OPEN with block size.
- **Operator status message** (`fa_format_server_status_msg` 2645): `"FA-server NN active/unavail/terminated"` (BANK2::842c).

---

## 4. Architecture notes `[BIN]`

- **Second subsystem copy:** `0x42xx–0x4e6f` is a duplicate of the `0x26xx–0x3fxx` entry-management logic (validate/alloc/free/serialize), operating on the secondary registry `g_fa_reg_904c` instead of the main entry table (`_v2` suffixed functions).
- **Ghidra fragment inflation:** many `FUN_ram_*` in the dense/garbled regions are mid-body fragments of large routines (e.g. `frag_of_fa_request_engine_8cd4`), not distinct functions — the real distinct-function count is well below 329.
- **Dispatch:** `fa_dispatch_by_type3bits` (08b1) computed-jumps on a 3-bit type via `BANK2::8477`; the per-op parameter and reply dispatchers use tag-indexed jump tables (9039/9044/903d/9046).

---

## 5. Open items

- The literal renaming of the `_v2` duplicate subsystem + BANK2 utility helpers + Ghidra fragments (mechanical; no new semantics).
- Exact per-op parameter schemas (which typed params each op carries) — inferable from the dispatch tables, would be confirmed by a capture of a live FA session.

---

## 6. Function-naming completeness (deliberately left)

**Status:** all *protocol-significant* functions are named + commented (~190). The remaining
`FUN_ram_*` are **intentionally left** — they add names, not understanding — and are documented here
so the region is mechanically completable later if desired.

### What remains, and why it's left
| Region | ~count | What it is | Why left |
|--------|-------:|-----------|----------|
| `0x42xx–0x4e6f` | ~34 | **`_v2` duplicate** of the `0x26xx–0x3fxx` entry/registry subsystem, operating on the secondary registry `g_fa_reg_904c` | byte-for-byte copies of already-decoded functions |
| BANK2 `0x82xx+` | some | utility helpers | non-protocol |
| dense/garbled areas | many | **Ghidra fragment inflation** — phantom splits of large routines (e.g. `frag_of_fa_request_engine_8cd4`) | not real functions |

### Mechanical completion recipe (`_v2` region)
Each `0x4xxx` function is `<0x2xxx-original>_reg2`. Correlate by structure and name accordingly.
Already named this way: `fa_bitmap_free_slot_reg2` (0x4391), `fa_init_entry_block_reg2` (0x43dd),
`fa_build_reply_from_list_reg2` (0x43eb), `fa_release_entry_slot18/19/1a/1b_reg2`
(0x4421/0x4447/0x446d/0x4493 — a run of release-entry-slot-N helpers, one per slot offset),
`fa_registry_helper_4056`, plus the earlier `fa_clear_reg_904c` (0x42ff),
`fa_validate_index_build_reply_v2` (0x4310), `fa_bitmap_free_slot_v2` (0x4350).

**To verify a `FUN_ram_*` is a fragment (skip it), not a real function:** check whether its decompile
is a byte-identical tail of a neighbouring routine. If so, it's a phantom split — do not name it as
independent logic.

---

## 6. Corrections and additions from the 2026-07-29 carve `[BIN]`

A second carving pass, run with a live wire capture as the oracle, corrected two claims above and
recovered the entry descriptor properly.

### 6.1 CORRECTION: the entry descriptor is ~0x752 words, not ~0x2e `[BIN-VERIFIED]`

Read off `fa_reinit_entry_block` (0x2817), which touches every live field in order, and cross-checked
against `fa_build_entry_reply_fields` (0x36d1).

| Offset (words) | Meaning |
|---|---|
| `+0x000` | packed; bits 14-15 cleared on reinit, 0-13 preserved |
| `+0x004` | packed; high byte cleared, low byte preserved |
| `+0x005`, `+0x006` | per-session sub-chain heads A and B |
| `+0x007` | flags; bit 15 set on reinit (free/valid) |
| `+0x008` | **entry id** - emitted as the leading `92 <id>` of every reply |
| `+0x00A` | packed tag word: bits 0-5 preserved, 6-10 = 5-bit tag, 11-15 cleared before serializing |
| `+0x011 .. +0x74B` | **the message/reply buffer, 1850 words = 3700 bytes** |
| `+0x74C` | reply body length in bytes, rounded up to even |
| `+0x74F`, `+0x750`, `+0x751` | buffer descriptor: offset, base (= entry + 0x11), flags |

Minimum size **0x752 words (3748 bytes)**. The arithmetic closes exactly: `0x11 + 1850 = 0x74B`, and
`+0x74C` is the next word. A 0x2e-word descriptor cannot hold the 3700-byte buffer this code sets up.

Unresolved: `+0x20` (a second packed tag word, per 0x3fa3) overlaps the buffer range. Either it
belongs to a different record type sharing the tag layout, or the buffer starts later on that path.
Not settled, not guessed.

### 6.2 CORRECTION: 0x8c99 is not the core request engine `[BIN]`

`0x8c5d`, `0x8c99`, `0x8cd4`, `0x8d26`, `0x8d74` are a uniform generated family of thin wrappers:
build an option word (bit 15 = XFWTF wait, set only by 0x8c5d), call one primitive, set
`g_fa_msgio_call_made_flag`, run a common status translation. `0x8c99` reads exactly ONE QFORM
parameter via `fa_read_typed_param` (0xA004). The engine proper is elsewhere.

### 6.3 The reply serializer, confirmed against live traffic `[BIN + CAPTURE]`

`fa_build_entry_reply_fields` (0x36d1) emits:

```
92 <entry[+8]>                 entry id
if error != 0:  F2 0001 ; A2 <errno>       e.g. 0x0030 = 48 = wrong password
else:           F2 0002 ; A2 <val> ; F2 0003 ; A2 <val>
F2 00FF                        end-of-list sentinel (literal at 0x3774)
```

The accept/reject fork is a single `JAZ` at 0x36e8 on the SINTRAN error number. This reproduces
instruction for instruction the diff measured on the wire in
`../../XMSG-FA-ACCESS-PASSWORD-ON-THE-WIRE-2026-07-29.md`: the rejected reply differs from the
accepted one only by an inserted `F2 0001 A2 0030`. Two independent sources, same answer.

### 6.4 A reliable fragment test for THIS binary `[BIN]`

A real PLANC routine here always opens with `RADD SL, DX` or `COPY SL, DX` (save return link).
Any `FUN_ram_*` lacking that is a phantom split, and should be named `frag_of_<parent>_<addr>`
rather than given an independent name. This is sharper than the byte-identical-tail test in
section 5 and was used to reclassify nine addresses, in both directions - `0x8cd4` was labelled a
fragment but has its own prologue and literal pool, so it is a real function.

### 6.5 Open question on 0x29c0's name `[BIN]`

`fa_build_entry_reply_fields` CALLS `0x29c0` at 0x375b, from inside a reply BUILDER, with
`(entry, cursor-triple, length, 1)`. That is hard to square with the name
`fa_parse_request_params`. It looks like a bidirectional tagged-field codec taking a direction or
mode flag, used for both parsing and emitting. Verify before relying on the current name.

## 7. The 8-byte message header and the "token" word (READ 2026-12-09)

Read in Ghidra (project MAC-BPUN, program COS-FA-SERV-E04.PROG; addresses are word addresses).

Every FA message starts with an 8-byte header of four words, H0..H3. The server builds it in a
local buffer, copies the 8 bytes into the message (`0x8b40`/`0x8bac`) and then sends with
`fa_send_message` (`0x8be7`) -> send wrapper (`0xa094`: XMSG function 8 XFSCM, then 12 XFSND at
`0xa15f`). XMSG function numbers are DECIMAL in `XMSG-VALUES-L.SYMB` (the table has 8 and 9).

H0 is always built the same way: byte 0 = 7, a 4-bit type nibble shifted in from A, and a low
nibble that is either cleared or taken from the entry:

| Builder | Type nibble | H0 | H3 | Matches capture |
|---|---|---|---|---|
| `0x891a` reply | F | `07F0` (low nibble cleared) | **not written** | reply `07F0 ...` |
| `0x8544` | D | `07Dn`, n = low nibble of entry[+0xF] | `6400` (0x64 in high byte) | ConnectConfirm `07D2` |
| `0x8702` | 8 | `078n`, n = old byte | `8000` | - |
| `0x9519` | 8 | `0780` (cleared) | caller byte 0x80 / 0x81, low byte 0 | Release shape `0782 .. 8000` (low nibble differs, OPEN) |

The reply builder at `0x891a`:

- H1 = entry[+6], the peer's conversation number.
- H2 bit 15 = 1 when local `-0x73,B` is non-zero AND the word at `-0x77,B` is 1, else 0;
  bits 8-14 = the low 7 bits of the HIGH byte of entry[+0xE]; low byte 0. This is the
  `8000` / `8100` seen on the wire.
- **H3 (the word captures show as `9081`, `90BB`) is never written.** The header buffer is at
  `B-0x68`, so H3 is `B-0x65`. No `STA -0x65,B` (`09 9B`), `STZ -0x65,B` (`01 9B`) or
  `STD -0x66,B` (`21 9A`) exists anywhere between `0x885f` and `0x8970` (byte search over the
  whole program, every hit listed and checked by address). The writes through the header
  pointer in `0x892c..0x8954` touch only H1 and H2.

So, as far as this read goes, the server sends whatever was left on its stack in that word.
That fits the captures: the same server sent `9081` in one session and `90BB` in another.
NOT VALIDATED: an indirect store to `B-0x65` through some other pointer was not ruled out by
reading every instruction of the routine; a live read of the stack before a reply would settle it.

## 8. Replies that carry left-over bytes, and the 42-byte directory entry (2026-12-09)

Worked with hdlcgw (libxmsg) from its captured vectors (`fa_list_d100_d102.h`, from RetroIO
capture `FA-READ-WRITE-2026-08-04/capture-list-files.txt`, D100 client listing user SYSTEM on
the D102 file server).

**Directory entry, index 0 (op 0x00A4), 42 bytes:**
`D001 0240 0000 0540 0000 | 5041434B2D4F4E4527 00000000000000 | 400048FC 400048FE 00004824 0000347E`

- Bytes 10-41 are the disk's master block in disk order (see
  `../../../../Filesystem/on-disk-format/directory-label.md` section 3, read off PACK-ONE):
  name (16, `PACK-ONE'`), object_file_ptr, user_file_ptr, bit_file_ptr - all byte-identical to the
  disk - then unreserved_pages (capture `347E`, our disk image `2CA4`; not the same disk at the same
  time, so the difference is expected but NOT VALIDATED).
- Bytes 0-9 do NOT match the 16-byte extended-info block before the master block. Meaning NOT
  KNOWN. `0240` also appears as hdlcgw's "device word" in the file-information reply.

**Left-over bytes (VALIDATED from the two hex strings):** the user-name-by-number reply (op
0x008C) right after it carries a 16-byte string `SYSTEM'` + `40 00 00 50 41 43 4B 2D 4F`. Those
last nine bytes equal positions 7-15 of the previous reply's 42-byte entry, at the same offsets. The
server reuses its reply buffer and sends a fixed length; bytes after the apostrophe are what the
last reply left there. Same family as section 7 (reply word H3 never written) and the byte after
the apostrophe in an open request (Ghidra 0x0F19). NOT VALIDATED: that the length is always 16.

**Bytes 0-9 of the directory entry, matched by VALUE (2026-12-09).** Read as words W0..W4 = `D001 0240 0000 0540 0000`:

- W3 = 0x0540 = **2500 octal**. Monitor Calls manual ND-860228.2, "Logical Device Numbers 2500 - 2577" (page 614):
  2500 = "Directory entry number 0, directory semaphore". The capture asked for directory index 0.
- W1 = 0x0240 = **1100 octal**. `SINTRAN Structures/logical-device-numbers.json`: 1100 = "ECC disk controller 1, data field".
- W0 = 0xD001, W2 = 0, W4 = 0: NOT KNOWN. norskdata-ndfs `docs/FSCK-ANALYSIS-AND-PLAN.md` records 0xD001 as an OBJECT
  entry header on disk; this is a different record, so that is not evidence here.

NOT VALIDATED: that W1 and W3 ARE the disk device and the directory semaphore fields. These are value matches from one
sample. A second sample (another directory index, expect W3 = 2502 octal = 0x0542 if the rule holds) or the kernel
GDIEN code (FILSYS 107111B) would settle it. The FA server does not build these bytes itself: none of D001/0240/0540
appears as a constant in COS-FA-SERV-E04 (byte search, 2026-12-09); earlier carving shows GDIEN moves the 42 bytes as
one block.

**Where the 42 bytes come from - READ in the kernel (2026-12-09).** L-VSX-500 carve, segment 006-S3FS:

- GDIRA (030225B): `RADD CLD SA DX` / `RADD CLD ST DA` / `MPY 4` / `ADD 4` / `SWAP SX DA` / `EXIT`, followed by the
  two constants 030233B = 000030B (24) and 030234B = 130143B. Address of directory entry n = n x 24 + 130143B. So SINTRAN
  holds an in-memory DIRECTORY TABLE of 24-word entries.
- GDIEN get-entry path (107213B-107215B): calls GDIRA then `SAT 25`, i.e. 21 words = 42 bytes. MON 244 returns the
  first 21 of the 24 words.
- So bytes 0-9 are kernel table words, not disk data; bytes 10-41 are the master-block copy the kernel keeps in the
  same entry. W3 = 2500B for entry 0 fits a per-entry semaphore number (2500B + 2n directory, +1 bit file - manual
  page 614), still NOT VALIDATED for n > 0. The table at 130143B is live memory, not in the carve; reading it on a
  running machine (`@LOOK-AT`) would settle every head word.

## 9. Error numbers and the data-transfer step (2026-12-09)

All addresses are Ghidra word addresses in COS-FA-SERV-E04.PROG; every point has a comment at that address.

**Data step (0x315B..0x323E).** The literal 0x0E74 = 3700 at 0x31A6 is the entry data buffer size (entry+0x11). One step
moves entry[+0x74C] minus entry[+0x74D], through the coder at 0x29C0. Result status (word 0xD of its block):
- 0: the whole buffer went; clear bit 15 of entry[+0x751] and zero the offset entry[+0x74D];
- 8: part of it went; entry[+0x74D] += amount done, so the next step continues from there;
- 9: return 1 to the caller with the entry;
- other: 0x321C, which may go on to 0x2E68.
What starts the next step is NOT READ.

**Error numbers.** Two separate reply paths.
- 0x1C4D/0x1C4F: slot -0x78,B = 0 or 0x4142 (0x1C81); the only caller of the reply builder 0x369F.
- 0x4E6F..0x5462: slot -0x57,B, inside the handler for one queued event. The event comes from 0x89DA, which takes the
  first non-empty of three lists (record +0x14, +0x13, +0x12) and returns the kind = high byte of item word 6.
  Its own status codes: 0x4328, 0x4329, 0x432F (nothing queued). In that handler, chosen by the entry STATE (top 3
  bits of entry word 1): state 3 -> 0x4104; state 4 -> jump table 0x53DA; any other -> 0x4102. Other branches give
  0x4117 (0x5306), 0x410D (0x5426) and 0x410C (0x542B).

VALIDATED: which constant goes with which branch (code read). Capture match only: state 3 = connected without a file,
because 0x4104 has been seen on the wire for that case. NOT KNOWN: the meaning of 0x4102, 0x4117, 0x410C, 0x410D,
0x4142 and of the event kinds; and what puts items on the three lists. The numbers belong to server branches, not to
request operations - do not build a per-request error table from them.

## 10. The SINTRAN monitor calls the file server makes (2026-12-09)

A run of small call routines at 0x77DB..0x7913 each issue one MON instruction (ND-100 encoding 0xD6nn, nn = call number).
Read from the bytes; each is labelled `mon_<number>B_<name>` in Ghidra, names from `Developer/MON/calls/`:

| MON | Name | Ghidra | | MON | Name | Ghidra |
|---|---|---|---|---|---|---|
| 44B | GetUserEntry | 0x77DB | | 233B | SetTemporaryFile | 0x7873 |
| 213B | GetDirUserIndexes | 0x77E8 | | 234B | SetPeripheralName | 0x7881 |
| 214B | GetUserName | 0x77F7 | | 235B | ScratchOpen | 0x7890 |
| 215B | GetObjectEntry | 0x7806 | | 240B | AppendSpooling | 0x78A3 |
| 216B | SetObjectEntry | 0x7815 | | 241B | NewUser | 0x78B3 |
| 217B | GetAllFileIndexes | 0x7822 | | 242B | OldUser | 0x78C1 |
| 220B | DirectOpen | 0x7833 | | 244B | GetDirEntry | 0x78CF |
| 221B | CreateFile | 0x7847 | | 250B | GetDefaultDir | 0x78DD |
| 231B | ExpandFile | 0x7858 | | 252B | BackupClose | 0x78ED |
| 232B | RenameFile | 0x7866 | | 253B | NewFileVersion | 0x78FF |
| | | | | 256B | FullFileName | 0x7913 |

There is also a MON 41B (0xD621) at 0xA6D6, not in this run. Not a complete list of every MON in the program: only this
run and one byte search were checked.

The file-information values 0240 and 45F0/45F1 are not constants in the program (section 9 searches). GUESS, NOT
VALIDATED: they are copied from the object entry that MON 215B GetObjectEntry returns. To check: trace the caller of
0x7806 into the reply builder.

## 11. The file-information reply carries the 64-byte object entry (2026-12-09)

In libxmsg's captured vectors the reply string `B0 40` (64 bytes) is the file's NDFS object entry, laid out as
`../../../../Filesystem/on-disk-format/object-entry.md` section 3 (name `PATCH-FILE'`, type `OUT'`, dates, pages, bytes-1 all
in place). Two samples of the same file (D102 server, 2026-08-04):

| Bytes | Field | Listing 02:20:10 | During read 02:29:13 |
|---|---|---|---|
| 0-1 | header word | `9000` | `9303` |
| 30-31 | device number | `0000` | `0240` (1100B) |
| 36-37 | current open count | `0000` | `0001` |
| 38-39 | total open count | `0001` | `0002` |
| 44-47 | last read date | `00000000` | `C20812A3` |
| 56-59 | bytes in file - 1 | `000045F0` | `000045F0` |
| 60-63 | file pointer | `400078DA` | `40008F82` |

All other bytes equal. The `45F1` seen after tag `A4 0000` elsewhere is the real byte count (stored value + 1).
The server reads entries with MON 215B (wrapper `fa_get_object_entry` 0x035E); that this wrapper feeds THIS reply is NOT
traced. Why the file pointer differs is NOT KNOWN. That opening the file is the only cause of the other differences is NOT
VALIDATED (9 minutes and other traffic between the samples) - but it gives live values for the fields object-entry.md
marks INFERRED (device number, open counts).

## 12. Data-step allowance and the event dispatcher (2026-12-09)

Read from the code (Ghidra comments at each address):

- **Way into the data step.** 0x2E12 tests word 1 ("kind") of its first parameter block: not 8, go to the data step 0x315B;
  8, go to 0x2E2E. 0x2E12 has three callers; 0x4081 and 0x40F6 only call it when the entry's block word 1 is already 8;
  0x427B passes a block filled by the event routine 0x7E51.
- **Kind 8 (0x2E2E).** The entry keeps a 4-word block at entry+0xB. If param1 is non-zero and that block is already kind 8,
  the request's words 2 and 3 are ADDED to block words 2 and 3; otherwise they are COPIED in. No data moves here.
- **After a send (0x2F34).** Block word 2 -= amount sent. In one branch (-0x6E = 1) bit 15 of entry word 7 is set and word 3
  -= 1. While word 2 stays above 0 the server goes to 0x2E68 (tail calling 0x2776, the next step); otherwise it sets the block
  kind to 1 (used up). Word 2 = an amount still allowed, word 3 = a count still allowed. UNITS and the wire message that
  supplies kind 8 are NOT VALIDATED. hdlcgw decoded the read capture: 9 client requests of op 8, each with one 4-byte number
  counting 0..8; no request carries two values. So "client op 8 = server kind 8" is a GUESS, NOT VALIDATED.
- **Event routine 0x7E51.** Calls 0x8C5D, takes four words, dispatches on the first through a table addressed at 0xC01D with
  limit at 0xC01C. Those addresses lie past the program image; in this Ghidra program's BANK2 block they read limit 4,
  table 80B1 8080 7F81 80B1 808F (type 0 and 3 -> 0x80B1, 1 -> 0x8080, 2 -> 0x7F81, 4 -> 0x808F). ASSUMPTION, NOT
  VALIDATED: that BANK2 is the bank these indirect reads use.
- **Type 2 (0x7F81)** checks the arrived buffer for the bytes 1B 41. VALIDATED against the read capture: 1B 41 appears once,
  as the start of the client's first message, the connect letter `1B41 0012 FF0A "*FA-SERVER" ... "D102"`. With 1B 41 it
  calls 0x9A9F. With first byte 0x24 and a non-zero second byte (0x805D) it takes another path; which message starts with
  0x24 is NOT FOUND.
- **Type 1 (0x8080)** calls the same 0x9A9F directly. **Type 4 (0x808F)** calls a different routine (*0x80E7). So 0x9A9F is
  the common message-intake routine; it is not read yet.

## 13. Message intake: XFRCV types, the 8-byte read, and the 07F0 case (read 2026-12-09)

Ghidra comments: 0x7F7B, 0x9ABC, 0xA004, 0x97A4, 0x97AA, 0x9519.

**The event types are XMSG message types (VALIDATED).** 0x8C5D calls the XFRCV stub (0xA175, function 13) at 0x8C70. The
dispatcher at 0x7E51 switches on the type XFRCV returns in T. The COSMOS Programmer Guide (ND-60.164.3, section 3.2.13)
names these types, and `xmsg-constants.json` gives their values:

| T | Name | Handler |
|---|---|---|
| 1 | XMTNO, a normal message | 0x8080, then 0x9A9F |
| 2 | XMROU, a message last sent by XROUT | 0x7F81: checks the connect letter `1B 41` |
| 3 | XMTIH, high priority (value NOT in the constants file) | 0x80B1 (default) |
| 4 | XMTRE, returned as undeliverable | 0x808F |

So the connect letter arrives through XROUT, as type 2.

**XMSG call stubs identified by their function code:**

| Address | Function code | Name |
|---|---|---|
| 0xA0E6 | 2 | XFGET |
| 0xA0FC | 3 | XFREL |
| 0xA111 | 15 | XFGST |
| 0xA127 | 6 | XFREA |
| 0xA143 | 7 | XFWRI |
| 0xA175 | 13 | XFRCV |
| 0xA19F | 9 | XFMST |
| 0xA1BD | 8 | XFSCM |
| 0xA1D4 | 0 | XFDUM |

**The 8-byte read does not necessarily start at message byte 0.** 0xA004 calls XFREA with X = -1. Section 3.2.8 of the
manual says that DISP = -1 resumes from the message's current displacement. Section 3.2.15 says XFRRH and XFRHD leave that
displacement at 6. Which calls run on the message before 0x9A9F is NOT READ, so the start position of the 8 bytes is OPEN.

**Contradiction at 0x97A4, still OPEN.** In the 07F0 case the server reads 8 bytes. If byte 6 of those 8 bytes is not 0x64, it:
- calls 0x8B7D;
- calls 0x9519, which builds an 8-byte reply: byte 0 = 7, bits 7..4 of byte 1 = 8, word 1 = the request's word 2, word 2 = 0, byte 6 = 0x82;
- calls 0x934F on the record.

No server message of type 078x appears in libxmsg's five FA capture files (hdlcgw counted all of them, 2026-12-09). Yet every
client 07F0 in those captures has 0xD7 or 0x00 at body byte 6. The only message with 0x64 there is the server's 07D2 confirm,
6400 in 5 of 5. So the 8 bytes the server tests are probably not the body bytes 0-7 that libxmsg decodes. This is NOT
VALIDATED, and it depends on the start position above.

### 13.1 MEASURED 2026-12-09: the 0x64 check is on the connect letter (contradiction resolved)

This was measured on a private copy of D100: its own ports, no Ethernet, the copy's boot log showing "Link started, LUN 1362B"
and "START COSMOS BASIC MODULE". hdlcgw's FA client sent the connect letter over HDLC-2, and a DAP breakpoint at 0x97A4 hit with:
- record 0x9081;
- message handle 0xE395;
- length 12;
- the 8-byte header **`07 E2 00 00 00 02 64 00`**.

These are the connect letter's body bytes 22-29, `07E2 | 0000 | 0002 (client word) | 6400`. What this settles:

- **0x97A4 handles the FA header that sits inside the connect letter.** It does not handle a 07F0 request. The letter's `6400`
  satisfies the 0x64 check. If the value is anything else, the server answers with the 078x / 0x82 message built at 0x9519
  (read from the code, not measured).
- **The intake read resumes at letter byte 22.** The XROUT path (message type 2, 0x7F81) had already read the start of the
  letter, so the XFREA with DISP = -1 continued from there. This is what the manual says that call does.
- **The jump table at 0x979E is indexed by nibble + 1 from BANK2:C033.** Nibble 14 (`E2`) reached C042 = 0x97A4, so the
  mapping in section 13 is wrong by one. By the same rule 07F0 (nibble 15) goes to C043 = 0x982A; that is NOT measured.
- **The `6400` in hdlcgw's connect letter is checked by the real server.** A client must send 0x64 at letter byte 28.

### 13.2 MEASURED 2026-12-09: the two dispatch tables, read live from the running server

The tables were read with DAP straight from the server's data memory, on a private D100 copy, while the server was stopped at
its receive routine (0x8C5D). N is the top nibble of header byte 1. The indexed jump takes entry = table base + N, which is
what the CPU manual says. **This corrects 13.1:** there is no "+1". My earlier table labels were shifted by one entry.

| N (header) | Intake table, entry C044+N | Header table, entry C033+N |
|---|---|---|
| 0 | 9B14 | 9A92 |
| 1 | 9AFE | 9A13 |
| 2 | 9AFE | 9A6B |
| 3-7 | 9B14 | 9A92 |
| 8 | 9AE1 | 994F |
| 9 | 9B14 | 9A92 |
| 10 | 9AFE | 98B1 |
| 11 | 9B14 | 9A92 |
| 12 | 9AFE | 99FF |
| 13 (07D2) | 9AD4 | 98DF |
| 14 (07E2) | 9AC8 | 97A4 (the 0x64 check, hit measured in 13.1) |
| 15 (07F0) | 9AFE | 982A |

Both table limits (C032 and C043) are 000F. What is measured is the words themselves. Which message kind takes which entry
follows from the code; only the 07E2 -> 97A4 entry has been seen taken.

### 13.3 The 07F0 header handler at 0x982A (read from the code, 2026-12-09; not yet seen running)

- It takes a 3-bit connection state from record word 0x0A, bits 15..13. Only some states get past the check at 982E-9833.
  Which states exactly is NOT VALIDATED; the skip senses still have to be checked.
- It compares a 7-bit field of the FA header (word 2, bits 14..8) with the high byte of record word 0x0F. It also requires
  the low byte of word 0x0F to be non-zero. If both hold, the request is accepted at 0x9852. Otherwise it goes to a refusal
  path at 0x9841; what that path sends is NOT READ.
- `conn_record_clear` (0x8F33) zeroes both bytes of word 0x0F when a connection record is set up. The code that later sets
  word 0x0F has NOT been found: there is no other word store to it, so a byte store is the next thing to look for.
- What the 7-bit number means is NOT VALIDATED. A sequence or conversation number is only a guess.
- **What happens to word 0x0F when a 07F0 is accepted** (0x9873, from the code; not yet seen running):
  - the high byte becomes (high byte + 1) MOD 128, using the divisor 0x0080 at 0x98E7, written with SBYT to byte 30;
  - the low byte drops by 1.

  So the high byte is the number the **next** 07F0 must carry in header bits 14..8, counting 0..127 and wrapping. The low byte
  is a count that must be non-zero for a request to be accepted, which reads like a credit (window). This meaning is NOT
  VALIDATED by a run. Where the low byte is filled is still to be found (an SBYT with X = 0x1F).
- **Where the request count (the low byte of word 0x0F) is filled and given back** (read from the code):
  - 0x839F and 0x8540 set it from a variable through a pointer. The one at 0x839F is D-space C2E3, which is 0 in the program
    file, so the value is set at run time. Its live value is NOT MEASURED.
  - 0x9737 adds 1 to it when the top 2 bits of record word 1 equal 1. In which situation that runs is NOT READ.

  So a client may have only a limited number of 07F0 requests outstanding at once. How many is not known until C2E3 is read
  from a running server.
- **How C2E3 (the request count) is computed** (0x7E08-0x7E3B, read from the code):
  - s = record[2] * 1032;
  - q = (2816 - s - 100) / s;
  - the count is q clamped to 2..15.

  So a connection is allowed between 2 and 15 outstanding 07F0 requests, depending on record[2]. NOT VALIDATED: which half of
  the multiply the code uses, the exact clamp edges, and what record[2] means. The live value has not been measured; one DAP
  read of D-space C2E3 on a running copy would settle it.
- **A refused 07F0 gets no reply** (0x9841, read from the code). The path calls `fa_release_message` (0x8B7D), which only
  does XFREL (XMSG function 3) on the message and returns. So a client that sends the wrong request number, or that has run
  out of its count, sees **silence**, not an error. This is the same symptom as a stall. Not seen running yet.
- **The skip senses are settled** by reading them against the ND-100 skip table (`UEQ` means *unequal*):
  - the 07F0 check goes on only in connection states **4 and 5** (record word 0x0A, bits 15..13); every other state is
    released with no reply;
  - the C2E3 clamp keeps q when it is 3..15, gives 15 when q is 16 or more, and gives 2 when q is 2 or less.
- **The field being checked** is FA header byte 4 (counting from 0 at the `07` of `07F0`), low 7 bits. Whether that is the
  byte a client puts its own request counter in depends on the client's layout. hdlcgw has been asked to print it on a run.
- **What moves a connection into the accepting states** (read from the code, not seen running). The state is written with one
  idiom (`SAA n; SAD SHR 3; LDA 0xa,X; SAD 3; SHA ROT 0xd; STA 0xa,X`). Three of those writes sit in the header handlers:
  - 0x97F8, in the 07E2 connect-header path, sets **state 3**;
  - 0x991D, in the N = 13 handler (headers 07Dx), sets **state 4**;
  - 0x99B1, in the N = 8 handler (headers 078x), sets **state 7**.

  So, as read: the connect letter's 07E2 leaves the connection in state 3, where a 07F0 is refused silently. A 07Dx header
  from the client moves it to state 4, and only then are 07F0 requests taken. Which client message carries a 07Dx header in
  a working transfer is still to be matched against a capture. There are many more writes to word 0x0A in the program, so
  this list is not complete.
- **Matching against the protocol registry** (`DOC/protocols/fa-qform.md`, `message_prefix`, measured):
  - byte 0 is the message type;
  - byte 2 is the conversation;
  - byte 4 is `session_header`.

  So the 7-bit field E04 checks on a 07F0 is the low 7 bits of the **`session_header` byte**. The 1032 in the C2E3 formula is
  the same number as the registry's data message size (1032 bytes). If record[2] is the blocks-per-read count (2), the formula
  gives q = (2716 - 2064) / 2064 = 0, which is clamped to 2. That would make the count 2. This is arithmetic on a guess of
  what record[2] is: NOT VALIDATED.
- **07Dx is the server's own confirmation type** (ConnectionConfirm 0x07D2 in the registry). Why the server's header table
  also handles a received 07Dx, and sets state 4 there, is NOT READ. It could be a second server or a forwarded confirm. Not
  known.
- **Reported by hdlcgw on 2026-12-09, NOT checked by me** (I have not seen their capture):
  - in a 255-file listing on a private D100 copy, the session_header low 7 bits of the client's 07F0s ran 00, 01, 02 ...
    for 260 requests with no gap, wrapping at 7F, and the server answered every one. That fits the request-number rule
    above;
  - 9 of 10 listings passed. Neither failure was a request-number fault:
    - one run broke at the link layer: the machine repeated its last frame four times and then sent SABM;
    - one run got no answer to the connect letter at all.
- **Correction to the state reading above: a received 07Dx moves state 2 -> 4, not 3 -> 4** (0x98DF, read from the raw
  words). It refuses silently in any state other than 2. The received connect letter sets state 3, so 07Dx cannot be the
  step that unlocks 07F0s for an incoming connection. This also explains why hdlcgw's clients (which never send 07Dx)
  are served.
  - Reading, NOT VALIDATED: state 2 is E04's own outgoing connect, where E04 acts as a client to another file server,
    and the 07Dx is that server's 07D2 confirm.
  - Still NOT FOUND: how an incoming connection goes from 3 to 4 or 5. There are no other `SAA 4/5; LDX -0x7A,B` writes,
    so it uses a different code form. The likely place is where E04 sends its own 07D2; that is a guess.
- **Every write of the connection state**, found by the store pattern `db 0d 0c 0a` (`SHA ROT 0xd; STA 0xa,X`). There are
  12 hits; the value is the `SAA n` just before each one.

  | Address | Function | State set |
  |---|---|---|
  | 0x8424 | FUN_8309 | 2 (probably E04's own outgoing connect; not validated) |
  | 0x85D4 | FUN_850D (called from 0x8506, which is called from 0x84E8) | **5** |
  | 0x8685 | FUN_85E3 (reached through a pointer at 0x32C8) | **5** |
  | 0x86FB, 0x8779 | FUN_86BB | 6 |
  | 0x929B, 0x9333 | FUN_9278, FUN_9322 | 1 |
  | 0x95C8 | FUN_95C0 | 7 |
  | 0x97FD | 07E2 header path | 3 |
  | 0x9922 | 07Dx header path | 4 |
  | 0x99B6 | 078x header path | 7 |
  | 0x8F48 | conn_record_clear | cleared |

  So an incoming connection reaches an accepting state through one of the two **state 5** writes. Which one, and on what
  event, is the next thing to read.
- **What moves an incoming connection from state 3 to state 5: the routine at 0x84DD** (read from the code). It takes 5
  parameters, the first being a connection id and the last a pointer to a result word. It looks the connection up (0x8FFE)
  and refuses with a result code if:
  - the connection is not found;
  - its state is 7;
  - its state is not 3;
  - its second parameter is non-zero.

  After further checks it sets state 5 (0x85D4). **Nothing in E04 calls it**: no pointer word 0x84DD exists in the file. So
  it is entered from outside, through an entry table or another program. A guess, NOT VALIDATED: this is where the
  FA-FSA file-system administrator (started by the same MODE file) grants the connection. A DAP breakpoint at 0x84DD on a
  private copy would show who calls it and when.
- **Correction to the bullet above:** the routine's real entry is **0x84D6**: a PLANC entry, with 0x84DD inside it. It is
  called **inside E04**, through the pointer word 0x5B90, at 0x5B6A, in the code Ghidra lists as FUN_ram_5A39. The 5-word
  parameter list is built at 0x5B5A-0x5B66. The claim "nothing in E04 calls it" was wrong: I had searched for the pointer
  0x84DD instead of 0x84D6. What leads to FUN_5A39 is the next thing to read.
- **MEASURED 2026-12-09: the connect letter itself moves the connection from state 3 to state 5.** This was on a private D100
  copy, with hdlcgw's client sending only the connect letter. A DAP breakpoint at 0x84D6 hit with:
  - L = 0x5B6B, so it was called from 0x5B6A;
  - X = 0x788E, the parameter list;
  - the FA header buffer at D-space C0E6 = `07 E2 00 00 00 02 64 00`, the letter's own header.

  The hit came before any 07D2 went out; the client saw no confirm only because the breakpoint paused the machine. So, in one
  pass over the connect letter, the server sets state 3 (0x97FD) and then state 5 (0x85D4, through 0x5B6A -> 0x84D6). A
  client needs no extra message before sending 07F0s. The 07Dx -> state 4 path (0x98DF) belongs to E04's own outgoing
  connections (reading, not validated).
- **READ 2026-12-09 (not measured): FUN_85E3 is the state 4 -> 5 step.** It is a PLANC entry with 6 parameters, and P1
  points to the result word. It refuses in these cases, with the result code shown:
  - D-word C2D7 is not 0xAAAA: 0x4328;
  - connection P0 is not found (lookup at 0x8FFE): 0x4329;
  - the state is 7: 0x4331;
  - the state is not 4: the code in the word at 0x866C;
  - record word 0x11 is not 0: the code in the word at 0x866E.

  If the checks pass:
  - *P2 = 1;
  - *P3 = the result of 0x93F2;
  - if record word 0x10 is not 0, the 3 words at that address + 3 are copied to *P4;
  - then state 5 is set (0x8685).

  State 4 is set only by the 07Dx handler (0x98DF), which runs when a confirm arrives on a connection E04 opened itself.
  So there are two ways to reach state 5:
  - a client's connect letter: state 3 -> 5 through 0x84D6, measured above;
  - E04's own outgoing connection, once confirmed: state 4 -> 5 through 0x85E3, read from the code only.
