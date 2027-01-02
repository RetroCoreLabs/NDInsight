# An Ethernet card that stops listening: two captures of D100 and D102

Two emulated ND-100s with SINTRAN III and COSMOS, D100 and D102, on an Ethernet segment. During a file copy D100 went silent, and
SINTRAN said `NO ANSWER FROM REMOTE SYSTEM`, although the other machine answered all the time. The cause was in the RetroCore
emulator: its Ethernet card lost an interrupt, and the card's processor never read a received frame again. ND's own hardware was not
involved, but the captures show what each side does when one end goes deaf, and how a healthy card works.

| file | what it is |
|---|---|
| `segment.pcap` | every frame on the segment, from the start of both machines through the failure: 1074 frames in 6926 s |
| `after-fix.pcap` | the same machines with the emulator repaired: 73835 frames in 79103 s |

## The failure

```
D100:  X-C LIST-NAMES 102                           -> D102's whole table. Works.
D100:  COPY-FILE D102(SYSTEM).CHAT:PLNC,CHAT:PLNC   -> hangs ~150 s, then
                                                       NO ANSWER FROM REMOTE SYSTEM;
                                                       FILE-ACCESS CONNECTION ABORTED
```

The machines are `08:00:26:64:00:00` (D100 - `64` is 100) and `08:00:26:66:00:00` (D102). Every frame is 802.3 with the ND LLC header
`a8 a8 03`, then `0b 02 <kind>` and a sequence. The kinds are in [../../protocols/sintran-wire.json](../../protocols/sintran-wire.json), bitfield
`nd_link_frame_kind`:

0x0F  ConnectionRequest              MEASURED
0x1F  ConnectionConfirm              MEASURED
0x20  Data                           MEASURED
0x3F  Acknowledge                    MEASURED
0x60  DisconnectRequest60            MEASURED
0x6F  DisconnectRequestByNetworkService   MEASURED

**Healthy traffic goes both ways at once:**

```
 55.794 D100->D102  0b 02 20  seq  17  650 bytes      data
 55.794 D100->D102  0b 02 20  seq  18  480 bytes      data
 55.796 D102->D100  0b 02 20  seq 100   64 bytes      data the other way
 55.798 D100->D102  0b 02 3f  seq 101   60 bytes      ACK, carrying next-expected
 55.800 D102->D100  0b 02 3f  seq  19   60 bytes      ACK
```

**Then D100 goes silent.** Frame 950 is the last thing it says for about 40 s:

```
 55.955 D100->D102  0b 02 20  seq  19   60 bytes   <-- the last thing D100 says for 38.6 s
```

D102 sends the same three frames, sequences 101, 102 and 103, again and again over the next 1.3 seconds, and D100 acknowledges none of
them:

```
 55.962  56.424  56.552  56.675  56.824  56.944  57.065   D102->D100  seq 101, 102, 103
```

They are 60, 64 and 74 bytes, so not file content. They carry the system pair `00 64 00 66` (to 100, from 102): replies from D102's
file server.

**The file access layer on D100 tries three times, 40 seconds apart:**

```
 95.676 D100->D102  0b 02 20  seq 20  650 bytes    the push, resent
 95.677 D100->D102  0b 02 20  seq 21  480 bytes
 95.678 D102->D100  0b 02 6f  seq 16   60 bytes    <-- NOT the 0b 02 3f ack
 95.679 D102->D100  0b 02 6f  seq 17   60 bytes
 135.475 ... the same, sequences 22/23, answered 19/20
 175.286 ... the same, sequences 24/25, answered 20/16
```

The retried data frames are byte-identical except for the link sequence field at offset 21. D102 now answers with `6f`: it
disconnects.

**After that D102 tries to set up the connection again, and D100 does not answer:**

```
1255.077 .. 1256.485   D102 -> D100   ConnectionRequest  x11    D100 NEVER ANSWERS
1264.589 .. 1265.697   D102 -> D100   ConnectionRequest  x11    D100 NEVER ANSWERS
2093.632               D100 -> D102   Data                      (this was a LIST-NAMES 102 by hand)
2093.640               D102 -> D100   DisconnectByNetworkService
```

In a healthy set-up (at 29.747 in the same file) D100 sends the connection request and D102 answers with a confirm 3 ms later.

So `NO ANSWER FROM REMOTE SYSTEM` says the opposite of what happened. The remote system answered every time; the machine that prints
the message had stopped hearing.

## What D100 shows while its card is deaf

- Nothing on the console. `X-C LIST-NAMES 103` over HDLC answers at once, `LIST-NAMES 102` over Ethernet refuses.
- `LIST-UTILIZATION`: `Receive Frame table: 20 limit, 10 max used, 10 IN USE`. That is not a shortage: a machine holds 5 receive
  frames for each link (`X4NBF Default receive frames per link = 5` in `List-Generation-Variables`), and D100 has two links.
- `LIST-FRAMES`, Ethernet link 152164:

```
D100 (broken)   164457 152164 ----     0   100   102   111  ACK
                164512 152164 ----     0   100   102   113  * <->
                164545 152164 ----     0   100   102   112  * <->

D102 (healthy)  164457 152164 ----    41   100   102   115  * <->
                164512 152164 ----    41   100   102   114  * <->
                164545 152164 ----    41   100   102   114  ACK
```

  What the Status column means is not known. It was 41 on the healthy machine and 0 on the deaf one.
- `LI-RT-DES,ENNS0` is the same on both:

```
D100 (broken)   PASSIVE ... RTWT   ACTUAL 101B   LU 2240B INPUT   P=030440 X=000044 ...
D102 (healthy)  PASSIVE ... RTWT   ACTUAL 113B   LU 2240B INPUT   P=030440 X=000044 ...
```

  `RTWT` on an input wait from LU 2240B is what ENNS0 looks like between frames.
- `X-C LIST-LINK` shows the Ethernet row with `Rcv 0` and `Xmit 0` while `TXData` counts into the thousands. What these two columns
  count is not known.

The sequence number of the connection request does not matter: after `STOP-NETWORK-SERVER`, `START-NETWORK-SERVER` and
`DEF-NETWORK-CONN` on D102 it sent 22 new requests with sequence 00, and D100 answered none.

Restarting the network server alone does not make a machine try again. D102 sent nothing until `DEF-NETWORK-CONN` was given again.

## Inside the card

The card has a 68000 with its own program and an Am7990 LANCE. The emulator's counters on D100 agree with the capture over the same
span: 531 frames addressed to D100 on the segment and 531 accepted by the card; 496 sent and 496 seen; 1 with another address and 1
filtered; none missed for lack of a buffer. So the frames reached the card.

A trace of the 68000 on both machines shows where they stopped. The healthy card, D102:

```
[ID:102] [68K-RX] RCVCOMPLETE 0x5C42: pool $188C6 count=1 freeHead=0x01B22E
                  | stationMAC@1885E=08:00:26:66:00:00 promisc@18888=0x0001 mode8023@1888A=0x0001
[ID:102] [68K-RX] gate1 PASSED (dst MAC == station MAC 0x1885E) -> testing gate2 (802.3)
[ID:102] [68K-RX] gate2 PASSED (802.3 length-framed) -> testing gate3 (rx pool)
[ID:102] [68K-RX] DELIVERED: RCVCOMPLETE built a message -> jsr 0x134E6 (ND-100 ready-ring + SCIP)
[ID:102] [68K-RXPOOL] POST-BUFFER 0x6CEE entered (host opcode 0x12, #1): pool count=1 freeHead=0x01B268
[ID:102] [68K-RX] RCVCOMPLETE 0x5C42: pool count=1 freeHead=0x01B268 | stationMAC ...
```

Receive, pass the tests, hand the message to the ND-100 with an interrupt, get a new buffer from the ND-100, and round again.
(The word that the trace calls `count` is the switch that turns the pool on, not a count.)

| | D100 (deaf) | D102 (healthy) |
|---|---|---|
| idle PCs sampled | `02CBC 02CC4 02CC6 02CCC 02CD2 02CE0 02CEE` | the same set |
| receive complete, `0x5C42` | never | yes |
| post buffer, `0x6CEE` (host command 0x12) | never | yes |
| no buffer, frame thrown away, `0x5ECA` | never | no |
| LANCE interrupt due | 13 | 3 |
| LANCE interrupt given to the 68000 (level 2) | **0** | 2 |

The idle loop around `0x02CEE` is normal. The healthy card is taken out of it by the receive interrupt, and the deaf one never is.

The handshake on the healthy card:

```
LANCE RX accepted: 60 bytes dst=08:00:26:66:00:00 src=08:00:26:64:00:00
LANCE RX: ring[1] addr=0x018010 rmd1=0x8003 OWN=True
LANCE RX complete: result=60 ring[1] rmd1=0x0303
LANCE Interrupt Generated
LANCE Interrupt Asserted (level 2)                 <-- the CPU is told
LANCE Interrupt Acknowledged (level held until CSR0 write / LANRESET)
LANCE RDP Read CSR0 = 0x04F3                       <-- firmware services it
LANCE Interrupt Deasserted (level 2)
LANCE RDP Write CSR0 = 0x04F3                      <-- firmware clears the cause
```

On the deaf card the receive ring goes on (41, 42, 43, 44), each frame is written into card memory and marked complete, and the
interrupt is not given.

## The cause, and what an emulator has to do

The LANCE's interrupt is a **level**: it stays until the 68000 writes CSR0 or the card is reset. The interrupt acknowledge of the 68000
does not clear it. The emulator got this wrong:

1. Its 68000 clears a pending interrupt when it takes it, and expects the device to raise the line again if the cause is still there.
2. Its card did not raise the line again.
3. Its LANCE only reported a change of the line. In its own view the line was still high, so nothing changed, and it never reported
   again.

One entry of the interrupt routine in which the 68000's program does not clear the cause is then enough to make the card deaf for
good.

- When the 68000 acknowledges, an emulated card must raise level 2 again while the LANCE still has a cause that is not masked and
  interrupts are enabled (INEA).
- When the LANCE is stopped (CSR0 STOP) or reset, the line must be let go, also in the 68000's view.

With both in place:

```
X-C LIST-NAMES 102                                  -> D102's full table
@COPY-FILE D102(SYSTEM).CHAT:PLNC,CHAT:PLNC         -> done in 13.5 s
X-C LIST-NAMES 102                                  -> still answers
```

The copy has the same size as the original, 84 pages / 170712 bytes. Four more transfers (170712, 230583, 42572 and 170712 bytes) went
through as well.

| | `segment.pcap` | `after-fix.pcap`, first 248 s |
|---|---|---|
| frames | 1074 over 6926 s | 11046 |
| Data | 547 | 5914 |
| Acknowledge | 435 | 5125 |
| ConnectionRequest | 79 | 2 |
| DisconnectByNetworkService (`6f`) | 7 | 0 |
| ConnectionConfirm | 1 | 1 |

The whole of `after-fix.pcap` has 40426 Data, 33229 Acknowledge and 157 ConnectionRequest frames, and no `6f`.

The card's pool of receive buffers, at `$188C6`, is not filled when the card's program starts. It is enabled by a host command and filled by the host's post-buffer command, `0x12`. A card that is enabled and has no
buffer throws the frame away at `0x5ECA` without an interrupt to the ND-100. That did not happen here.
