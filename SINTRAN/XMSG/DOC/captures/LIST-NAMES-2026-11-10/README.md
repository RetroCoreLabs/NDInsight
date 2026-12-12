# LIST-NAMES across the network (2026-11-10)

`list-names-d102-asks-d100.pcapng`, captured on `\Device\NPF_Loopback`, `tcp port 5010`
(the COSMOS Ethernet hub, `xmsghub.exe --port 5010`). Members: D100 and D102 (RetroCore),
plus traffic D100 relayed for system 101 (XMSGGW, on HDLC). `decoded.txt` is every
datagram in order, decoded from the machine-to-hub direction only.

## What happened

On D102, in `XMSG-COMMAND`:

```
X-C:list-names
XROUT system? d100
System   Port  Free SPs   Name
   100     0             D100.
   100     3             *XM-FIDO.
   100     4       1     *XFTRA.
   100     5             *XM-ENNS0.
   100     7             *COSPO.
   100     8             *TADADM.
   100     9       2     *FA-FSA.
   100    10       0     *FA-FSA-I.
   101     0             D101.
   102     0             D102.
   103     0             D103.
   200     0             D200.
 19999     0             D19999.
```

D102 walked D100's XROUT with `XSGNI` (service 69, "get next name"): 14 requests and 14
replies, each one ACKed, in about 2.2 seconds. The format is written up in
[XMSG-PROTOCOL.md section 9.1.2](../../XMSG-PROTOCOL.md).

## What it settles [VERIFIED in the bytes]

- The request crosses the wire to the chosen machine's XROUT at port 0.
- The walk steps by the previous reply's magic number + 1, and ends with a reply whose
  parameter 1 is a 16-bit 0.
- A system name (an alias from `DEF-REMOTE`) is a row whose port word is `0x0001`.
- Odd-length names are padded with one `00`; the length byte keeps the real length.
- The free-seats parameter is present only for connection ports.
- Reply Flags1 is D100's own counter to D102 (0011..001E), not the request's (0012..001F).

## Also in this capture

At 10:45:55.905 D100 relays XMSGGW's (system 101) connect letter to D102's `*TADADM`
(hop `0x12`, Flags1 0001), and at 10:46:05.870 its reachability request (`0x19`).
D102 sends only the link-level ack for each and no XMSG answer. Why is not established;
the likely reason is that D102 has no route back to system 101 (not checked).
