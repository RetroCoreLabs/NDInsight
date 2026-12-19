; RELQ at 026044B, 34 words (to the next FILSYS label 026106B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

026044  044021  	LDA 21
026045  153122  	MON 122		; ReserveResource / RESRV (122B)
026046  044035  	LDA 35
026047  153140  	MON 140		; ReservationInfo / WHDEV (140B)
026050  065034  	SUB I 34
026051  131406  	JAF 6		; -> 026057
026052  044031  	LDA 31
026053  153125  	MON 125		; ForceRelease / PRLRS (125B)
026054  172401  	AAA 1
026055  142005  	SKP IF DA UEQ 0
026056  125024  	JMP I 24		; -> 026102   ; ptr 026102 holds 026277 = UNLQ
026057  044006  	LDA 6
026060  153123  	MON 123		; ReleaseResource / RELES (123B)
026061  146404  	RADD AD1 0 DL
026062  125023  	JMP I 23		; -> 026105   ; ptr 026105 holds 026301 = UNLQ+2
026063  165120  	IOX 1120	; TERM39 Read Input Data (Read)
026064  165121  	IOX 1121	; TERM39 Write (No Operation) (Write)
026065  164632  	IOX 632
026066  004174  	STA 174
026067  004007  	STA 7
026070  000010  	STZ 10
026071  004321  	STA -57
026072  004320  	STA -60
026073  164000  	IOX 0	; RACK Read Data Register (Read)
026074  165122  	IOX 1122	; TERM39 Read Input Status (Read) [b0=Interrupt Enabled - data available gives interrupt; b1=(unused); b2=Device Activated; b3=Ready for Transfer - data available; b4=Error OR - inclusive OR of bits 5-7; b5=Framing Error; b6=Parity Error; b7=Overrun; b8-10=(unused); b11=Carrier Missing; b12-15=(unused)]
026075  000210  	STZ -170
026076  165117  	IOX 1117	; TERM38 Write Output Control (Write) [b0=Enable interrupt on ready for transfer; b1-15=(unused)]
026077  165116  	IOX 1116	; TERM38 Read Output Status (Read) [b0=Interrupt Enabled - ready gives interrupt; b1-2=(unused); b3=Ready for Transfer; b4-15=(unused)]
026100  165111  	IOX 1111	; TERM38 Write (No Operation) (Write)
026101  164645  	IOX 645	; TERM33 Write Output Data (Write)
026102  026277  	LDD ,X -101
026103  164635  	IOX 635
026104  164643  	IOX 643	; TERM33 Write Input Control (Write) [b0=Enable interrupt on data available; b1=(unused); b2=Activate Device; b3=Test Mode; b4=Device Clear; b5-10=(unused); b11-12=Character Length (0=8, 1=7, 2=6, 3=5); b13=Stop Bits (0=2 bits, 1=1 bit); b14=Parity (0=none, 1=even parity); b15=(unused)]
026105  026301  	LDD ,X -77
