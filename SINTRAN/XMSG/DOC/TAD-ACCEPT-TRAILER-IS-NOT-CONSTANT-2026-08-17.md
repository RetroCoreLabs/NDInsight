# The two parameters of a TAD accept are not constant

When a SINTRAN machine accepts a `CONNECT-TO`, its answer ends in two parameters, `01 02 <p1>` and `02 02 <p2>`. Two pairs of values occur
in the captures, so they say something. What they say is not known.

An accept from D100, in
[ethernet-conn-to-D100-from-102-WORKING-2026-08-01.pcapng](captures/ARCHIVE-2026-07/ethernet-conn-to-D100-from-102-WORKING-2026-08-01.pcapng):

```
2113 000E 0066 0064 0021 0400D9F3 2100 8640 0066 075E 0064 0215 04000041 0008 01020001 0202 0009
```

All accepts in the connect captures of that folder:

| capture | responder | trailer |
|---|---|---|
| ethernet-conn-to-D100-from-102-WORKING | 0064 | `0102 0001 0202 0009` |
| ALLTEST-fa-connectto-102-100-103 | 0064 | `0102 0001 0202 0009` |
| ethernet-hdlc-ROUTE-THROUGH-WORKING | 0067 | `0102 0001 0202 0009` |
| test1 | 0064 | `0102 0000 0202 000A` |
| li-syst-tad-103 | 0064 | `0102 0000 0202 000A` |
| li-rout-102-tree | 0064 | `0102 0000 0202 000A` |
| conn-to-d102-from-100 | 0066 | `0102 0000 0202 000A` |
| new-conn-to-102-from-100 | 0066 | `0102 0000 0202 000A` |
| conn-to-102-from103-via100 | 0066 | `0102 0000 0202 000A` |

The responder is not what makes the difference: **D100 (`0064`) sends both**.

```
p1=0, p2=10        p1=1, p2=9
```

**Both pairs add up to ten.** That would fit a count of sessions in use and sessions free, out of ten, and then the value would depend on
what was open when the connect came. This is a guess from two values; a third pair would tell.

In the accept above Flags 1 is `0021`, the same as in the connect it answers. Each side counts its own frames, so that is not a rule.
