# NRF: the LDN group carries extra bytes after its header

In an NRF file (ND-500 relocatable code), every control group but one keeps its whole payload in the group header. The
exception is **LDN (control number 27)**: its numeric field is a byte **count**, and that many bytes of data follow. A parser that
does not skip them loses its place for the rest of the file. The format itself is in [NRF-FILE-FORMAT.md](NRF-FILE-FORMAT.md).

---

## The rule

Every other NRF control group's numeric field (NL bytes, 0-7) *is* its entire payload. LDN's numeric field is a
byte count N (unsigned), and **N more raw literal
bytes follow the header** that are not a second numeric field and not a symbolic field.

LDN is therefore not "LDI without a symbol": LDI's numeric field bytes *are* the
immediate data (at most 7). LDN's data comes after the field and has no such limit.

```c
if (cn == NRF_LDN) {
    uint64_t skip = 0;
    for (int j = 0; j < nl; j++) skip = (skip << 8) | group->numeric_raw[j]; /* unsigned! */
    if (p + skip > it->len) return -1;
    p += skip;
}
```

The count has to be made from the raw bytes as an unsigned number. In every other group the numeric field is signed
(two's complement), so a value that has been sign-extended is wrong here: an LDN with NL=1 and the top bit set, e.g. `0x80`, means
128, not -128.

## What goes wrong without it

The data bytes are read as the start of the next group. What follows is garbage symbol names, extra BEG/END pairs, and near
the end of the file a group whose field runs past the last byte.

An example in `NC-LIB-A06.NRF` (101,442 bytes, from the ND-500 C library set):

- Group 5961 is at offset `0x01818a`: `LDN NL=1 num=52`. The next 52 bytes (offset `0x01818c`..`0x0181c0`) are its data. Read as
  a group they give "LIB sym=67:'JHF IA'".
- Skipping exactly 52 bytes after the header lands on `DEF #.646`
  at offset `0x181c0`, a symbol (`#.646`) already met earlier in the
  same module (module 177, `DDF #.646`).
- A parser without the rule stops at its group 6098, offset `0x18c1e`: ctrl=25 (MSG),
  NL=5, with a 206-byte symbol that would run 182 bytes past the end of the file. It has then counted 180 modules; the file has 103.

## Files that parse to the end with the rule

| File | Groups | Modules |
|---|---|---|
| `NC-LIB-A06.NRF` | 8354 | 103 |
| `CAT-LIB-B06.NRF` | 21824 | |
| `USLIB3.NRF` | 74857 | |
| `nd-500-apf-lib-e.nrf` | 5716 | 53 |

Code that has the rule: `nrfReadGroup()` in `viewer/index.html`, and `nrf_read_group()` in `src/lib/nrf/nrf_utils.c` of the
`pcc-nd500` repository.
