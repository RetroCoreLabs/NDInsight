# A relay between two SINTRAN machines: D100 reaches D103 through node 19999

`transit-proof.pcapng` shows D100 and D103 (SINTRAN, on the RetroCore emulator) talking to each other through a node in software, 19999, that
passes the datagrams on between two HDLC links. `transit-run.log` is the log of that node. The TCP ports are 10364 (D100) and 10366
(D103).

D100's `LIST-ROUTING-INFO,,,D103`:

```
    103  L: *->19999->103
         T: *->19999->103
         A: *->19999->103
  19999  L: *->19999
         T: *->19999
         A: *->19999
```

`A:` is the way a live question took, not an entry in a table. The node counted:

```
[relay] hdlc-out:127.0.0.1:10364 -> hdlc-in:10366 for node 103     D100 to D103
[relay] hdlc-in:10366 -> hdlc-out:127.0.0.1:10364 for node 100     D103 to D100
...
[relay] relayed=10 forUs=7 dropped=0
```

Ten datagrams were passed on, in both directions, none was lost, and the capture has no FRMR.

## What the node must do

- Take in all frames that have arrived before it sends its announcement: see
  [../FRMR-ON-INNAK-2026-08-08/SESSION-NOTES.md](../FRMR-ON-INNAK-2026-08-08/SESSION-NOTES.md).
- Let its LAPB timers (T1, T3) run also when nothing arrives.
- Announce itself on both links. A SINTRAN machine does not know a system just because the link is up.

## The set-up on the two machines

As in the COSMOS Operator Guide ND-30.025.02, section 2.5. Section 2.5.4: **an adjacent system needs a name and no route**; only systems
further away get a `DEFINE-SYSTEM-ROUTE`.

```
D100:  DEFINE-REMOTE-NAME,,D100,100 / D19999,19999 / D103,103
       DEFINE-SYSTEM-ROUTE,,D103,D19999        (103 is NOT adjacent - it is behind 19999)
       START-LINK,1360,,,-1,,                   (no route to 19999 - it IS adjacent)
D103:  mirrored, with DEFINE-SYSTEM-ROUTE,,D100,D19999
```

## Not known

 - Both machines send an `INNAK` to every announcement, and the node did not answer it. The traffic goes through all the same.
 - Marker 2 is `0x12` on a datagram that the node has passed on. The machines accept it; whether a real node does the same was not seen
   here.
 - After a while `LIST-ROUTING-INFO` on D100 repeats one system's block for ever. ESC breaks it, and `STOP-XMSG`/`START-XMSG` clears it.
   The cause is not known.
