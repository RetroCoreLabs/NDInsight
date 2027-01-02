# The two codes for the ND-5000 CPU model

The CPU model of an ND-5000 is sent in two different forms. The microprogram report to SINTRAN has model and CPU type packed in one byte
(`0x38` for an ND-5800). The reply that the ACCP gets from the MFbus controller has only the model digit (`0x08`). They must not be mixed.

---

## 1. `0x38` is a packed byte with two fields, not ASCII

Source: **ND-60230-5-EN, SINTRAN III Release Information K-version, Function 156a
`WRSYSINFO`** (`SINTRAN/Release-Documentation/`), the "ND-500 CPU and Microprogram version" INTEGER4:

```
bits  0-15   Microprogram version
bits 16-19   CPU model:  2=ND-5200  4=ND-5400  5=ND-5500  6=ND-5600  7=ND-5700  8=ND-5800
bits 20-21   CPU type:   1=ND-5200  2=ND-5400/5500/5600/5700  3=ND-5800
```

The byte is `(INTEGER4 >> 16) & 0x3F`:

```
  bits 0-3 = model digit
  bits 4-5 = CPU type
```

So `0x38` = `0b00111000` = **CPU type 3, model digit 8 = ND-5800**.

It is easy to take it for ASCII. ASCII `'0'`-`'9'` are `0x30`-`0x39`, and CPU
type 3 puts `0b11` in the same bit positions. Only the type-3 models look like digits:

| Model | Packed byte | As ASCII |
|---|---|---|
| ND-5800 | `0x38` | `'8'` |
| ND-5900 | `0x39` | `'9'` |
| ND-5700 | `0x27` | `'` (apostrophe) |
| ND-5500 | `0x25` | `%` |
| ND-5400 | `0x24` | `$` |
| ND-5200 | `0x12` | control character |

In the control store of an ND-5000 the same value is in word 7, and the microprogram version in word 1. The ND-5800 B30 control store has word 7 = `0x0038` and
word 1 = `0x2E9A`. The report seen on the octobus (202B) is `82 01 38 38 2E 9A`.

## 2. The reply to ACCP command 5 has only the digit

In the discovery reply that the ACCP gets, content byte 1 is the bare digit (`0x08` for ND-5800), and the firmware
computes `model = 0x5000 | (byte1 << 8)`. There is no CPU type in it; the ACCP finds the type from its signature matrix.

Put into this formula, `0x38` would give `0x7800`, which is not a model and would be refused.

Conversion, both directions:

```
  bare digit   =  packedByte & 0x0F            // 0x38 -> 0x08
  packed byte  =  (cpuType << 4) | digit       // type 3, digit 8 -> 0x38
  model word   =  0x5000 | (digit << 8)        // 0x08 -> 0x5800
```

## 3. The "class" in the ACCP and the "CPU type" in WRSYSINFO are the same field

| Class in the ACCP (signature matrix) | Accepts | WRSYSINFO CPU type |
|---|---|---|
| 1 | 5200 | 1 = ND-5200 |
| 2 | 5400, 5500, 5700 | 2 = ND-5400/5500/5600/5700 |
| 3 | 5800, 5900 | 3 = ND-5800 |

Two differences are not explained:

- **WRSYSINFO lists 5600 in type 2; the ACCP firmware does not accept it there.**
- **WRSYSINFO does not mention 5900.** The ACCP firmware does.

## Related documents

- [ANSWERS-TO-ND5000-TEAM-2026-07-30.md](ANSWERS-TO-ND5000-TEAM-2026-07-30.md) - how the ACCP gets the model
- [CARVE-ANSWER-OCTOBUS-CSLOAD-VERSION-CHECK-2026-07-19.md](CARVE-ANSWER-OCTOBUS-CSLOAD-VERSION-CHECK-2026-07-19.md) - where the model and version are compared
  (inside the ND-5000 microcode `CPU_READ`; there is no comparison in the ND-100)
- [ND5000-FAMILY-MODELS-REFERENCE.md](ND5000-FAMILY-MODELS-REFERENCE.md) - the models
