# The last word of the FA connection confirmation is always `0x6400`

When the COSMOS file server (`*FA-SERVER`) accepts a connection it answers with eight bytes:

```
07D2 <word from the letter> <the server's connection number> 6400
```

`0x64` is 100, and node 100 is the server in most captures, so the last word looks like a system number. It is not:

| Capture | Server | Client | Confirmation |
|---|---|---|---|
| `claude-file-stat-102-to-100-2026-07-29` | D100 `0x64` | D102 `0x66` | `07D2 0002 0046 6400` |
| `claude-OPENONLY-102-to-100-2026-07-30` | D100 `0x64` | D102 `0x66` | `07D2 0002 0055 6400` |
| `claude-create-file-NAMELEN-102-to-100-2026-07-30` | D100 `0x64` | D102 `0x66` | `07D2 0002 004D 6400` |
| `ND-TO-ND-2026-08-08/nd-to-nd-scenarios` | D102 `0x66` | D103 `0x67` | `07D2 0008 003F 6400` |

In the last one neither side is node 100. The first three are in [captures/ARCHIVE-2026-07/](captures/ARCHIVE-2026-07/), the last in
[captures/ND-TO-ND-2026-08-08/](captures/ND-TO-ND-2026-08-08/RIG.md).

The connect letter has the same value at its end, `07E2 0000 <word> 6400`, also in a letter from node 103 to node 19999
(`fa-edge-cases.pcapng`):

```
07 e2 00 00 00 06 64 00
```

Counts:

```
nd-to-nd.pcapng                 6x ...0002 6400   6x ...0004 6400   3x ...0006 6400
nd-to-nd-scenarios.pcapng       3x ...0008 6400   3x ...000C 6400
verify-conversation-word.pcapng 3x ...0002 6400   3x ...0004 6400
nd-to-nd-fa-ops.pcapng          3x ...0002 6400   3x ...0004 6400
fa-edge-cases.pcapng            3x ...0006 6400
```

What `0x6400` means is not known. It is in a 16-bit field, and a system number would have 16 bits too; `0x6400` would be system 25600.
