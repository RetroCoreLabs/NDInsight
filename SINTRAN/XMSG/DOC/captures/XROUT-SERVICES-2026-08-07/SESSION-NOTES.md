# The list commands of XMSG-COMMAND on a running machine

What the read-only commands of XMSG-COMMAND print on D100 (SINTRAN III VSX/500 K, RetroCore emulator), compared with the manual for the
same product, 210373L. `xrout-services.pcapng` was taken at the same time, but the local XROUT answers these commands itself, so they
do not show on the link.

## The program

```
XMSG command program (210373L) of 87.12.30 13:17
Compiled for version 1987.02.08 (Release L)
XMSG kernel version 1987.02.08 (Release L)
Options:
   ND-100/CX only. XPIT. Trace. Watchdog.
   Inter-system:  Network gateway/IOC.
```

`Watchdog` is printed when XMFIDO is included, `Network gateway/IOC` when the gateway code is (manual section 5).

## 1. The generation variables

`LIST-GENERATION-VARIABLES` prints **24** variables. The file `XMSG-SYS-DEF-L.SYMB` has 23, with the same values. The one it lacks is
`X3FSZ`:

```
X3FSZ, Maximum frame size in words (input)................:   312
X4FSO, Maximum frame size in words (output)...............:   312
```

So there are two limits for the size of a frame, one each way, both in **words**. Whether "frame" here is the same as the information
field of LAPB is not settled by this. See [XMSG-GENERATION-VARIABLES-2026-08-07.md](../../XMSG-GENERATION-VARIABLES-2026-08-07.md).

`LIST-UTILIZATION` shows the limits of the kernel's tables:

| Table | Limit | Variable |
|---|---:|---|
| Task | 80 | `X4TSK` |
| Port | 128 | `X5PRT` |
| Message | 256 | `X4MES` |
| Name | 768 | `X4NAM` |
| System | 512 | `X4SIR` |
| Link | 4 | `X5LNK` |
| Message buffer | 25 pages | `X4BPG` |

`X4LTO` is the right name of the variable that the manual prints as `X4TMO`.

## 3. `LIST-LINKS`

```
Link table status: 4 entries. 1 in use. Max 1 used.
```

Size of the table, in use, highest in use: the same three, in the same order, that section 7.5 of the manual gives for parameters 16, 17
and 18 of `XSLIN`. The 4 is `X5LNK`.

```
No  Addr. State Sysid Rcv Xmit  Lun Timeout  Soft-stat-hard TXData/Retry/RXBad
 1 152164  Run 19999 40RR 40RR 1362  10/Off       0       0         49/0/15
```

`State Run` is state 4. `Timeout 10` is `X4LTO`. `LIST-LINKS` asks `Record address?` in the local case, as section 5.11 says.

## 5. The new commands

`?` at the `X-C:` prompt prints what is new in this release:

```
New        Privileged         Enable-Route-Through
New            "              Disable-Route-Through
New            "              Define-Alternative-Link
New            "              Remove-Alternative-Link
New            "              Enable-Checksum
New            "              Disable-Checksum
New            "              List-Connections
New            "              List-Utilization
New            "              List-Generation-Variables
Modified       "              List-Network-Servers
Modified       "              List-Links
Modified       "              List-Systems
```

That is nine new commands. The text of manual section 5 says five; its own headings have all nine.

## 6. A system entry without a link

D100's table had 103 one LAN hop away, over an Ethernet that was not running:

```
Address  Sysno  State    Link Subaddr  ...  Hops WAN/LAN
1211535    103      4       0       0  ...   0/1
```

`Link 0` means that no link is given to it, and `0/1` one LAN hop. `LIST-LINKS` for system 103 then answers
`XMSG Kernel error: Remote system is not accessible` (`XERNA`).

## 7. A system must announce itself

A link that is up does not make the other system known. D103's table, for system 19999, before and after that node sent its announcement:

```
before:  State 0   Link 152164   Sequence 0/0      <- link up, but unknown to XMSG
after:   State 4   Link 152164   Sequence 3/2      <- registered and exchanging
```

State 4 is a link that runs. A node that relays between two links has to announce itself on both.

## 8. `DEFINE-SYSTEM-ROUTE`: which is which

```
XROUT system?          <- blank = configure the LOCAL XROUT
System?     D100       <- the DESTINATION
Via system? D19999     <- the NEXT HOP
```

**System is the destination, Via is the next hop.** In the one-line form, `DEFINE-SYSTEM-ROUTE,,D103,D19999`, the destination comes first.
Commands that ask for a system take its name, and also its number.

## The other files

| File | Shows |
|---|---|
| `d103-asks-us.pcapng`, `d103-asks-us.log`, `innak-run.log` | D100 and D103 answer the announcement of node 19999 with subtype `0x17`: [SUBTYPE-17-INIT-REJECT-2026-08-07.md](../../SUBTYPE-17-INIT-REJECT-2026-08-07.md) |
| `relay-transit.pcapng`, `relay-transit2.pcapng`, `relay-transit-run.log` | node 19999 passing datagrams from D100 on to D103. D103 does not answer here; a full round trip is in [TRANSIT-PROVEN-2026-08-08](../TRANSIT-PROVEN-2026-08-08/SESSION-NOTES.md) |
| `xslin-remote.pcapng` | a short capture, not described |
