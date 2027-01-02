# The machines behind the measurements

Most captures and measurements in these pages come from a small network of emulated ND-100s that run SINTRAN III on the RetroCore
emulator. This page tells how they are linked, how XMSG is brought up on them, and what is easy to read wrong. The same set-up for
programs is in `lab-topology.json` beside this file.

## 1. The machines

| Machine | Terminal (TCP port) | HDLC | Ethernet |
|---|---|---|---|
| **D100** (system 100) | 9010 | ctrl 1 listens on **10364**, ctrl 2 on 10362 | `tcp:127.0.0.1:5010` |
| **D102** (system 102) | 9102 | ctrl 1 dials `localhost:10362` | `tcp:127.0.0.1:5010` |
| **D103** (system 103) | 9003 | ctrl 1 dials `localhost:10366` | `tcp:127.0.0.1:5010` |

Two other names appear in the pages: **D19999** (system 19999) is a node in software on Windows, used as a relay and as a file server,
and **D200** (system 200) is an emulated Ethernet controller without SINTRAN.

The HDLC ports changed between measurements, so a capture can show another pairing.

Each emulator is started with its own folder as working directory; it reads `RetroCore.ini` and `MachineConfig.json` from there.

Only D100 has a working PLANC compiler. D102 and D103 get programs by `COPY-FILE` (destination first). `LIST-REENTRANT` on D102 shows a
`PLANC-100` row, but that is not a working compiler.

## 1b. A machine without ENNS0 cannot use the Ethernet

`LIST-RT-DESCRIPTION ENNS0` on D103 answered `ILLEGAL PARAMETER` when it had only HDLC. The same command on D100 returns a real
descriptor (`PASSIVE`, segment `101B`, start address `32241B`). Without the RT program, `START-NET-SERVER,ENNS0` and every
`DEF-NETWORK-CONN` fail with "Error in communicating with XROUT". That is a missing install, not a fault of routing or naming.

**XMSG's kernel tables can be empty.** `LIST-SYSTEMS` in X-C can print `XMSG kernel table area initialised.`: it makes the tables at
that moment. Every `DEF-REMOTE` given before that did nothing, and XROUT answers "Unknown name (of server or system)" for a name that
was just defined. Run a listing command in X-C first, then define again and look for `Ok`.

`START-LINK,1360` alone is refused, because the command asks for a time-out: give the full list, `START-LINK,1360,,,-1,,`, on both
ends.

## 2. A logical unit is one controller

XMSG runs a link on a logical unit, and a logical unit is one HDLC controller: `1360` is controller 1. If the cable (here a TCP
connection) ends at another controller than the one of the started link, the connection is there, the peer sends SABM for ever, and
`TXData/Retry/RXBad = 0/0/0`. It looks like a protocol fault and is not one.

The console log in [DOC/captures/XMSG-CRASH-2026-08-22/](DOC/captures/XMSG-CRASH-2026-08-22/README.md) shows D100 with its link on LUN
`1362B`, so `1360` is not the only one that can carry a link.

**The refusal text says nothing about the logical unit.** `START-LINK,1360` was refused with *"Illegal/Reserved Logical Unit Number
(LUN) for link"* while 1360 carried a running link. The same text appears when the link is already started. At other times the answer
was "Remote system is not accessible". `LIST-LINKS` shows what is running.

## 3. Bringing XMSG up

```
XMSG-COMMAND
DEFINE-REMOTE-NAME,,<name>,<number>      every system, including this machine's own name
DEFINE-SYSTEM-ROUTE,,<dest>,<nextHop>    NON-ADJACENT systems ONLY
START-LINK,1360,,,-1,,                   LU is OCTAL; -1 = retry forever
```

**COSMOS Operator Guide ND-30.025.02 section 2.5.4: a system on the far end of your own cable is
ADJACENT and must NOT be given a route.** Only systems reached *through* another node get one. With a
route to an adjacent system, every peer reports "not accessible". The COSMOS guides have no
`DEFINE-LINK` command.

For the D100 / D19999 / D103 chain:

```
D100:  names for D100, D19999, D103;  route D103 via D19999;  NO route to D19999
D103:  names for D103, D19999, D100;  route D100 via D19999;  NO route to D19999
```

`STOP-XMSG` / `START-XMSG` (from `SINTRAN-SERVICE`) **clears the entire name table, including the
machine's own name** - re-run the whole sequence afterwards. Note the XROUT name table survives a
machine restart while the XMSG kernel tables do not, so `LIST-NAMES` can look healthy while
`LIST-SYSTEMS` and `LIST-LINKS` are empty.

## 4. Reading the machine

All read-only and free: `LIST-NAMES`, `LIST-SYSTEMS`, `LIST-LINKS`, `LIST-FRAMES` (has a `Nettype`
column that names each frame - `INIT`, `INNAK`, `ACK`), `LIST-ROUTING-INFO`, `LIST-UTILIZATION`,
`LIST-GENERATION-VARIABLES`, `LIST-FRIEND-SYSTEMS`.

**`LIST-LINKS` health check - read `Sysid`, not `State`.** `State Run` with `Sysid` equal to the
machine's OWN system number means its HDLC has TCP-connected to ITSELF, which happens when the
listener it dials is down. Everything else in the row looks perfect. Only a machine restart clears
it.

`LIST-ROUTING-INFO` sometimes repeats one system's block for ever; ESC breaks it (`USER BREAK`), and `STOP-XMSG`/`START-XMSG` clears
it. The cause is not known.

## 5. A relay between two machines

With D19999 between D100 and D103, traffic for D103 goes through the node on Windows:
`A: *->19999->103`, 10 datagrams relayed in both directions, 0 dropped. See
[DOC/captures/TRANSIT-PROVEN-2026-08-08/](DOC/captures/TRANSIT-PROVEN-2026-08-08/). Two things matter for such a relay:

- It must not announce a system as reachable through the neighbour it is talking to. A relay that told D100 that node 103 was "via
  100" made D100 report `*Loop suspected*`.
- Its listener has to run before the machine that dials it.

## 6. Capturing

```
tshark -i \Device\NPF_Loopback -f "tcp port 10362 or tcp port 10364 or tcp port 10366" -w out.pcapng
tshark -r out.pcapng -Y hdlc_lapb                      # with the dissector below
```

The dissector is `SINTRAN/Devices/HDLC/WireShark/hdlc_tcp.lua`. A capture of a start-up has to begin before the machines do.

The manual for the start-up is the COSMOS Operator Guide ND-30.025.02, in `Operations/Cosmos/`, section 2.5.

## 8. Not known

 - The right answer to `INNAK` (subtype `0x17`) has not been captured. It is not fatal: a full round trip works when every one of them
   is ignored.
 - Marker 2 `0x12` on a relayed datagram is accepted; whether it is what a real node would send is not known.
