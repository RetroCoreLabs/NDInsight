# The datagram sequence number between SINTRAN machines

Each datagram of XMSG carries a sequence number, Flags 1. These captures show how three SINTRAN III machines (D100, D102 and D103, on the
RetroCore emulator) count it: **one counter for each pair of sender and receiver, that starts at zero after a reachability exchange and is
never set back in use**. Several file listings were run one after the other with nothing restarted in between.

| File | Holds |
|---|---|
| `trio.pcapng` | 38410 frames, 2410 SINTRAN datagrams, over Ethernet |
| `allpairs.pcapng`, `threeway.pcapng` | the same pair later, and D100 with two systems |
| `hdlc-trio.pcapng` | D103 and node 19999 over HDLC |

`python seqtrace.py trio.pcapng` prints the numbers; `seq.txt`, `allpairs.txt` and `threeway.txt` are its output.

## 1. Each sender has its own counter

| | |
|---|---|
| Data frames D100 sent | **602** |
| Data frames D102 sent | **602** |
| Distinct Flags 1 values used | **602** (0x0000 .. 0x0259) |
| Total data frames on the wire | 1204 |

If the two machines shared one counter, 1204 frames would have consumed about 1204 values.
They consumed 602. So each machine ran its own counter 0..601 and sent exactly one frame per
value.

The two counters stay level for the whole capture, because there is one data frame each way per exchange:

```
100 -> 102  Data 0000      102 -> 100  Ack  0000
102 -> 100  Data 0000      100 -> 102  Ack  0000
100 -> 102  Data 0001      102 -> 100  Ack  0001
102 -> 100  Data 0001      100 -> 102  Ack  0001
```

From that alone one could think that there is one shared counter; the number of frames shows that there are two.

An acknowledgement carries the number of the data frame it answers, so acknowledgements are not counted above.

## 2. The end of a conversation does not reset it

Three `LIST-FILES` conversations ran in this capture:

| event | Flags 1 |
|---|---|
| link comes up, reachability exchange | `FFFF` both ways |
| first datagram after it | `0000` |
| end of conversation 1 | `0091` |
| end of conversation 2 | `0123` |
| end of conversation 3 | `01C7` |
| end of capture | `0259` |

No restart, no wrap, no gap.

## 3. It starts at zero after a reachability exchange

The capture has two `FFFF` frames, both at the very start:

```
100 -> 102  ReachReq    FFFF
102 -> 100  ReachReply  FFFF
100 -> 102  Data        0000     <- counting starts here
```

`FFFF` means "no sequence number". In the kernel the send path at `ram:b3d6` picks between `XMSEQ = 0xFFFF` and `XMSEQ = XNSEQ | 0x8000`, and
`XNSEQ` has one writer, an increment. So no message sets it to zero; it is zero when the block for that peer is made.

## 4. The rejects at the end of a conversation

In 2410 datagrams there are four places where a sender's number does not step by one:

```
0091 FFED   0123 FFED   01C7 FFED   0259 FFED
```

One for each conversation that ends: a network error (subtype 07) with `0xFFED` = XEIMA. That is normal. The error frame repeats the number of
the frame it answers.

## 5. And a counter for each peer

`threeway.pcapng`: D100 lists the files of D19999 and then of D102, with nothing restarted. Its two counters at the same time:

| D100 -> peer | first | last | data frames | check |
|---|---|---|---|---|
| D102 | `0x0410` | `0x04A1` | 146 | 145 steps + 1 = 146 |
| D19999 | `0x000E` | `0x0025` | 24 | 23 steps + 1 = 24 |

The `0x0410` goes on exactly where `allpairs.pcapng` ended, `0x040F`, across a twenty-minute gap, six conversations and a
`DEF-NETWORK-CONN`:

```
trio.pcapng      0x0000 .. 0x0259     (602 frames)
allpairs.pcapng  0x025A .. 0x040F     (438 frames)
threeway.pcapng  0x0410 .. 0x04A1     (146 frames)
```

## 6. The same over HDLC

`hdlc-trio.pcapng`, D103 and node 19999:

```
19999 -> 103   FFFF                  reachability
103 -> 19999   FFFF
103 -> 19999   0x0000 .. 0x0017      its own count, from zero
19999 -> 103   0x0000 .. 0x0017      its own count, from zero
```

19999 was at the same time in the middle of its count towards D100.

## What it means for a node

A node that restarts and begins at `0x0000`, while the other side goes on counting, is refused: its frames are lost without a word, or answered
with XENSE. It has to go on from its last number, as long as the other side has not been restarted. Whether sending `FFFF` makes the other side
begin again is not settled: D103 over HDLC did not, D100 over Ethernet did
([PULL-PROVED-AND-PUSH-XENSE-BURST-2026-08-11.md](../../PULL-PROVED-AND-PUSH-XENSE-BURST-2026-08-11.md)).

One thing in the capture is not explained: the third listing of D102 from D100 gave **one** file where the first two gave 67, without an
error.
