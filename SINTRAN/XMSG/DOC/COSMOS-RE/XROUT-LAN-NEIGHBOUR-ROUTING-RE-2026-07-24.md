# How XROUT decides LAN, WAN or "WAN?" for a system on the Ethernet, and how to define it

What `LIST-ROUTES` shows for a system on the same Ethernet, what `DEFINE-NETWORK-CONNECTION` does, and the commands
two ND-100s need to reach each other over Ethernet.

**[V]** = quoted from an ND manual, disassembly or a captured frame in this repository. **[I]** = inferred.

Sources:
- ND-60.134.02 SINTRAN III Communication Guide, the XROUT services
  (`Reference-Manuals/ND-60.134.2 EN SINTRAN III Communication Guide.md`).
- SINTRAN III Handbok for driftsansvarlig, ND-30.003.7 NO, section 5.1.2, the COSMOS Basic Module
  (`Reference-Manuals/SINTRAN III Håndbok for driftsansvarlig.md`).
- COSMOS Ethernet Option, ND-210580-02 (`Installation/Installation-Description/ND-210580-02-EN.md`).
- XMSG release notes ND-210373L (`Installation/Installation-Description/ND-210373L-EN.md`), section 5.9.
- [XMSG-PROTOCOL.md](../XMSG-PROTOCOL.md) section 9.1.

---

## In short

1. **`WAN?` means "route not used yet".** The release notes say it: the command program "will append a '?' after WAN
   if a route is not previously used. This denotes that it is unknown whether it is LAN or WAN" [V].
2. **`DEFINE-NETWORK-CONNECTION` does not make a neighbour.** It makes an entry "via network server" (connection
   type 3): reach that system through the ENNS0 server. A neighbour (type 1) is something XROUT learns by itself when
   the link to that machine starts [V].
3. The `?` goes away after traffic both ways. If it stays, the frames from the other system do not reach XROUT: look
   at the card, not at the routes.
4. **There is no COSMOS "network number" to set** (section 3).

---

## 1. LAN, WAN and "WAN?"

The route table is read with the XROUT service **XSGMC** ("Get Routing Information for a Machine", ND-60.134
4.4.2.14) or its newer form XSGSY. `LIST-ROUTES` makes its L:/T:/A: rows from the reply:

| Byte / param | Meaning (ND-60.134 4.4.2.14 `[V]`; enum extended in XMSG-PROTOCOL 9.1 `[V]`) |
|---|---|
| 1 | System number (or next higher known; 0 = none) |
| 2 | **Connection type: 0=Unavailable, 1=Neighbour, 2=Via (relay), 3=Via network server, 4=Local** |
| 3 | Extra info (link index / relay machine / server subaddress - depends on byte 2) |
| 4 | Network info: `<= 0377B` => hop count in low byte; `>= 0400B` => **#WANs in high byte**, #hops in low byte |

- **`LAN`** is printed when the destination resolves to a same-network reachable
  path with **zero WANs crossed** (param 4 high byte = 0) - typically
  connection-type **1 (Neighbour)** or a network-server route whose server is LAN.
- **`WAN`** is printed when the path crosses one or more wide-area gateways: param 4
  high byte `>= 1`, i.e. the route goes through a link/server flagged
  **`XL5WA = 14` "Wide area gateway"** (the `Y` answer to "Wide Area Network(Y/N)?"
  at `START-NETWORK-SERVER`). `[V]` XL5WA symbol + XSNSI "Network type 0=local,
  1=wide"; see `XMSG-COMMAND-START-NETWORK-SERVER-DECODE-2026-07-23.md` section 8a.
- **`WAN?`** is a route that has not been used yet (see above).

`[V]` The three `LIST-ROUTES` columns are three different lookups:
`L:` = local route table, `T:` = tables (what the queried XROUT holds),
`A:` = **actual path / liveness probe** ("is the system really reachable now") -
this mapping is verified live in XMSG-PROTOCOL section 9.1.1: `list-route` sends
**two** XSGSY datagrams, `Flags1=0000/ctr=0x13` drives L:/T:, and
`Flags1=0001/ctr=0x12` is the liveness probe that drives `A:`. If the second
(liveness) datagram is not answered, `list-route` prints the table rows but reports
**no live access** with `A:*->`.

---

## 2. What DEFINE-NETWORK-CONNECTION does

`[V]` ND-60.134 4.4.2.13 (XSDMC "Define Machine Routing") is the definitive text:

> "Whereas Define Remote Name (XSDRN) defines a mapping of a machine name to an
> XMSG machine number, Define Machine Routing (XSDMC) specifies **how to get to
> that machine. This is not necessary if the machine is directly connected, since
> XROUT will find out when the link to that machine starts up**, but is necessary
> ... for both the local machine and machines connected via neighbours."

`[V]` Driftsansvarlig 5.1.2 (Ethernet, page 195-196) confirms the same for the
Ethernet path and gives the canonical XMSG-START file:

```
DEFINE-REMOTE-NAME,,PARTNER-1,6888        <- name -> system number (XSDRN)
START-NETWORK-SERVER ENNS0,,,N            <- N = LAN (not WAN)
DEFINE-NETWORK-CONNECTION,PARTNER-1,ENNS0 <- reach PARTNER-1 *via the ENNS0 server*
```

and states: "Nar du definerer ruter til fjernmaskiner, er det **ikke** nodvendig a
definere ruter til **tilstotende** maskiner" = *you do NOT define routes to
adjacent (directly-connected) machines* - those are learned.
So for Ethernet the three commands above are the right ones. `DEFINE-NETWORK-CONNECTION` leaves an entry of
**connection type 3, "via network server"**. It says where the system is, not that it can be reached.

### DEFINE-SYSTEM-ROUTE is not for Ethernet

`[V]` Driftsansvarlig 5.1.2 (page 195): `DEFINE-SYSTEM-ROUTE <machine> {via machine}` is the **HDLC / Megalink**
command; its last parameter is **NONE = direct connection** if left out. `DEFINE-SYSTEM-ROUTE,,D102` therefore says that
102 is a neighbour on an HDLC cable, and without one the answer is "no route to system 102". It may be used to say that
a system lies behind a system that is on the Ethernet: `DEFINE-SYSTEM-ROUTE,,A101 D2XX`.

---

## 3. There is no "network number" [V]

ND-60.134, the driftsansvarlig chapter and ND-210580 have no number that two machines must share to be on the same
LAN. What there is:
- **System number** (`DEFINE-REMOTE-NAME name,number`): which machine it is.
- **LAN/WAN flag of the server**: `,,,N` / `,,,Y` at `START-NETWORK-SERVER` (`XL5WA`). `N` = LAN.
- **Connection type**: worked out by XROUT, not set.

---

## 4. The commands for two systems on one Ethernet

Per driftsansvarlig 5.1.2 + ND-210580 page 6, on **each** node (values shown for
node 100; mirror on 102):

```
'  --- in the XMSG-STARTUP mode file, BEFORE starting the server ---
@(UTILITY)XMSG-COMMAND
SET-PRIVILEGED
DEFINE-REMOTE-NAME,,D100,100        ' name -> system number, for EVERY node incl. self
DEFINE-REMOTE-NAME,,D102,102
'  --- then the server + connection declarations ---
START-NETWORK-SERVER ENNS0,,,N      ' N = LAN  (NOT Y - Y flags XL5WA = wide area)
DEFINE-NETWORK-CONNECTION D102 ENNS0,,0,0,0,0   ' reach 102 via the Ethernet server
EXIT
```
- `,,,Y` instead of `,,,N` would mark everything behind ENNS0 as WAN (`XL5WA`).
- `DEFINE-REMOTE-NAME` for BOTH systems, also the local one, comes before `START-NETWORK-SERVER`.
- After this `LIST-ROUTES` shows `WAN?` until the route has been used. Check with `LIST-ROUTES,,D102`: the `A:` row
  changes from `*->` (no access) to a LAN path.

If it does not change, the other system's frames are lost below XROUT. On the RetroCore emulator this happened when the
emulated LANCE counted the frame check sequence twice, so that the receiving firmware threw the frames away on their
length ([ENNS0-RX-FORWARD-ROOTCAUSE-2026-07-24.md](ENNS0-RX-FORWARD-ROOTCAUSE-2026-07-24.md)); with that right, `WAN?`
became `LAN` and `connect-to d102` worked.

LAN, WAN and `WAN?` are worked out by XROUT from its own tables. No status register of the card takes part.

---

## 5. Where each statement comes from

| Claim | Source |
|---|---|
| Direct-connected machine route learned dynamically "when the link starts up" | ND-60.134 4.4.2.13 (XSDMC) `[V]` |
| Connection-type enum 0/1/2/(3)/4 | ND-60.134 4.4.2.14 `[V]` + XMSG-PROTOCOL 9.1 `[V]` |
| Param 4 encodes #WANs crossed | XMSG-PROTOCOL 9.1 line 1006 `[V]` |
| Do NOT define routes to adjacent Ethernet machines; use DEFINE-NETWORK-CONNECTION | Driftsansvarlig 5.1.2 page 195-196 `[V]` |
| DEFINE-SYSTEM-ROUTE default via = NONE = direct (HDLC command) | Driftsansvarlig 5.1.2 page 195 `[V]` |
| `,,,N` = LAN, `,,,Y` = WAN gateway (XL5WA=14) | ND-210580 p.6 + START-NETWORK-SERVER decode section 8 `[V]` |
| L:/T:/A: = table / tables / liveness; two XSGSY datagrams | XMSG-PROTOCOL 9.1.1 `[V]` |
| "WAN?" = route not used yet | ND-210373L-EN section 5.9 `[V]` |
| No "network number" | not found in ND-60.134, driftsansvarlig or ND-210580 |
