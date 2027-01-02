# Files between a PC and a SINTRAN machine with COPY-FILE

A node in software on a Windows PC, with a COSMOS file server in it, can be used from a SINTRAN machine like any other system: `COPY-FILE` fetches
files from it and stores files on it. Seen with D102 (SINTRAN, on the RetroCore emulator) over the emulated COSMOS Ethernet, and node 19998 on
the PC.

## 1. Tell the SINTRAN machine about the node

```
@(UTILITY)XMSG-COMMAND
X-C: DEF-REMOTE,,D19998 19998
X-C: DEF-NETWORK-CONN D19998 ENNS0,,0,0,0,0
X-C: EXIT
```

## 2. From the PC to SINTRAN

```
COPY-FILE "ARBJOB9:SYMB",D19998(SYSTEM).ARBJOB9:SYMB
```

The quotes are on the local name, which is created. The remote file has none.

A text file written on the PC with CR LF at the end of each line arrives as separate lines:

```
@ENTER SYSTEM,,,1
@TIME
@CC hello from windows
```

Typing such a file in over a terminal does not work as well: a CR alone did not begin a new record.

## 3. From SINTRAN to the PC

```
COPY-FILE D19998(SYSTEM)."BATCHLOG:TXT",ARBOUTB:SYMB
```

Here the quotes are on the remote name, because that is the file that is created.

## 4. A batch job by this way

The file `ARBJOB9:SYMB` was fetched from the PC, run by batch processor 1 of D102, and its output sent back, 427 bytes:

```
 --- SINTRAN III BATCH PROCESSOR ---
 USER SYSTEM ENTERED AT 02.52.00      9 AUGUST   1998
MAXIMUM TIME IS      1 MINUTES
@TIME
 ND-100 CPU TIME USED IS    0 SECS
@CC hello from windows
 BATCH USER LOGGED OUT AT 02.52.00      9 AUGUST   1998
```

**The text has parity bits.** 229 of the 427 bytes have bit 7 set, and 17 do not follow even parity. A program on the PC has to clear bit 7.

## 5. Not known

`APPEND-REMOTE-BATCH` from D100 to D102 answers `OK`, but the output file `ARBOUT:SYMB` stayed empty and the batch processor `IDLE`, with the same
correct job file. So `OK` says that the letter was taken, not that the job ran. Where it stops is not known.

`NO ANSWER FROM REMOTE SYSTEM; FILE-ACCESS CONNECTION ABORTED` is what the user sees when the node on the PC is not running.
