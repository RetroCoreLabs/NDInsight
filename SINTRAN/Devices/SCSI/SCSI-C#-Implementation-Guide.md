# The ND-3201 SCSI controller in interrupt mode: what an emulator must do

SINTRAN III runs a SCSI operation as a chain of interrupts. The driver programs the SCSI chip (NCR 5386) for one step, waits for the
level 11 interrupt, looks at the result and programs the next step. This page tells what the driver writes and reads at each step, and
what an emulated controller must do so that the driver works. It is written for an emulator in any language.

**Source:** `SINTRAN/NPL-SOURCE/NPL/IP-P2-SCSI-DRIV.NPL`. Line numbers below are lines of that file. Numbers in the NPL source are octal, so
`A BIT 11` there is bit 9 decimal. On this page bit numbers are decimal and register values are octal with the hexadecimal value beside.

**See also:** [IP-P2-SCSI-DRIV.md](IP-P2-SCSI-DRIV.md) (the driver), [nd-scsi-3201.md](nd-scsi-3201.md) (the card and its registers),
[SCSI-controller.md](SCSI-controller.md) (register list).

---

## 1. Registers used

### Control word, `WCONT`

| Bit | Meaning |
|---|---|
| 0 | enable interrupt |
| 2 | active |
| 3 | test mode |
| 4 | clear device |
| 5 | ND-100 DMA enable |
| 6 | write ND-100 memory (data goes from the SCSI bus to memory) |
| 10 | reset the SCSI bus |

Values the driver writes:

| Octal | Hex | When |
|---|---|---|
| 0 | 0x00 | first thing in the interrupt routine ("CLEAR TO MEMORY"), and before selection |
| 5 | 0x05 | enable interrupt + active, no data transfer set up |
| 40 | 0x20 | data to the device, and the command: sets the direction |
| 140 | 0x60 | data from the device: sets the direction |
| 45 | 0x25 | 40 + 5, at the end of the interrupt routine |
| 145 | 0x65 | 140 + 5, at the end of the interrupt routine |
| 150 | 0x68 | test mode, to force the last odd byte into memory |

### Status word, `RSTAU`

| Bit | Meaning | Use in the driver |
|---|---|---|
| 2 | busy | if set, the routine goes back to wait (line 125) |
| 4 | error | "initiator detected error" is set up (line 129) |
| 5 | reset on the SCSI bus | the operation is stopped with `SBRST` (line 126) |
| **9** | **interrupt from the NCR 5386** (`NCRIT=11` octal) | the rest of the routine runs only if it is set (line 133) |

All bits are in [nd-scsi-3201.md](nd-scsi-3201.md).

### Interrupt register of the chip, `RITRG`

The driver shifts the auxiliary status and the interrupt register into one word, with the interrupt register in the high byte. Its symbols are
therefore 8 higher than the bit number in the chip.

| Symbol | Octal | Bit in the chip's register | Value in the chip | Meaning |
|---|---|---|---|---|
| `FUCOM` | 10 | 0 | 0x01 | function complete |
| `BUSSI` | 11 | 1 | 0x02 | bus service: the device asks for a new phase |
| `DISCO` | 12 | 2 | 0x04 | disconnected |
| `CONEC` | 13 | 3 | 0x08 | connected |
| `RECON` | 14 | 4 | 0x10 | reconnected (reselected) |
| `ILCOM` | 16 | 6 | 0x40 | illegal command |

### Auxiliary status of the chip, `RAUXS`

| Bit | Meaning |
|---|---|
| 1 | transfer counter is zero (`TCZRO`) |
| 2 | paused (`PAUSE`) |
| 3-5 | phase on the SCSI bus |
| 6 | parity error (`PARIT`) |
| 7 | data register full (`DARGF`) |

Phase numbers, in the order of the driver's jump table (`NEWPH`, 070625): 0 data out, 1 data in, 2 command, 3 status, 4 and 5 illegal, 6 message out,
7 message in.

---

## 2. Start of an operation: selection

`SELEC` (lines 376-397) does this when a request is waiting:

1. writes 0 to `WCONT`;
2. writes the SCSI ID to `WDESI`, and the waiting time to the transfer counter (`WTCM`, `WTC2`, `WTCL`);
3. gives the chip command 10 octal (select with ATN), or 11 octal (select without ATN);
4. writes 5 to `WCONT`, and waits.

The chip does arbitration and selection by itself. The driver expects one interrupt for the two together: function complete if
the device answered ("ARBITRATION WON", line 161), or disconnected if nobody answered before the time was out. In the second case the driver counts retries and
at last ends the operation with the error `NESER`.

---

## 3. The interrupt routine `SCINT` (lines 123-188)

```npl
SCINT: T:=HDEV+RSTAU; *IOXT                 % READ DEVICE STATUS
...
       IF A=:SCSSR BIT 11 THEN              % INTERRUPT FROM NCR
          "0"; T:=HDEV+WCONT; *IOXT         % CLEAR TO MEMORY
          T+"RAUXS-WCONT"; *IOXT            % READ AUXILIARY STATUS
          AD SHZ -10
          T+"RITRG-RAUXS"; *IOXT            % READ INTERRUPT REGISTER
          AD SHZ -10
          A:=D=:SCNIS; 0=:SCCCW             % NEW STATUS
...
       5\/SCCCW; T:=HDEV+WCONT; *IOXT       % ACTIVATE+ENABLE INTERRUPT
       GO SCWTI
```

1. The status word is read. If the controller is busy the routine only waits again.
2. If bit 9 is set, 0 is written to `WCONT`, and the auxiliary status and the interrupt register are read.
3. The interrupt reason selects what is done. With bus service, `NEWPH` looks at the phase in the auxiliary status and programs the chip for it
   (section 4).
4. `5 OR SCCCW` is written to `WCONT`, and the routine waits for the next interrupt. `SCCCW` is the direction (40 or 140) if a transfer was set up, and
   otherwise 0.

**A bare 5 is not a request for a transfer.** It means "interrupt enabled, active", and the driver then waits. The controller must not raise an
interrupt for it when the chip has nothing to report.

---

## 4. What the driver sets up in each phase

| Phase | `WCONT` first | Memory address and counter | Chip command | Then |
|---|---|---|---|---|
| command | 40 | address of the command block, 14 octal = 12 bytes | 224 octal (0x94): DMA, transfer info | wait for interrupt |
| data out | 40 | address and byte count of the data | 224 | wait for interrupt |
| data in | 140 | address and byte count of the data | 224 | wait for interrupt |
| message out, after selection | 40 | address of the message, 2 bytes: IDENTIFY and one more message | 224 | wait for interrupt |
| other message out | - | - | 124 octal (0x54): transfer info, single byte | the byte is written to the data register |
| status, message in | - | - | 124 | the byte is read from the data register |

- The counter for the command is always 12 bytes. The device takes the length it wants (6 or 10 bytes) and changes phase before the counter is 0. The controller must
  stop there, and the chip gives a bus service interrupt.
- At the start of every new phase after a data phase, the driver reads the transfer counter and the memory address register, and compares the address with the one it
  expects. If they differ the operation ends with the error `ILMAR` (lines 659-700). Both registers must therefore count exactly as on the card.
- A data transfer that ends on an odd byte into ND-100 memory is finished with test mode: 150 octal to `WCONT`, a read of `RLMAR`, and 0 to `WCONT`.
  In test mode the controller must write the waiting word to memory. If a transfer starts on an odd address, the driver moves the first byte by program.

A read of a block goes through these phases. Each arrow is one wait for an interrupt:

```
selection -> message out (identify) -> command -> data in -> status -> message in -> bus free
```

The device may disconnect after the command and reconnect when the data is ready. The driver then sees a disconnect interrupt, and later a reconnect
interrupt (20 octal in the interrupt register).

---

## 5. Rules for an emulated controller

1. **Do one step at a time.** Do not run the whole SCSI command when `WCONT` is written. The driver must get the chance to read the registers and load new values
   before each phase.
2. **Interrupt when the chip has something to report** (bits of `RITRG`), if interrupt is enabled in `WCONT`. Set bit 9 in `RSTAU`, and give the level 11 interrupt to the
   ND-100.
3. **Take the interrupt away** when the driver writes 0 to `WCONT` and reads `RITRG`. If it stays, `SCINT` runs again and again.
4. **Use the register values as they are now.** The driver writes new address, count and command registers between the interrupts.
5. **Keep the phase readable.** The phase bits in `RAUXS` must show the phase that the device asks for when the interrupt comes.
6. **Support disconnect and reconnect**, and a select that nobody answers.
7. **A wait with a bare 5 has no time limit in the controller.** The driver has its own timers.
