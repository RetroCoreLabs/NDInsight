; XUNLQ at 026302B, 23 words (to the next FILSYS label 026331B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

026302  146404  	RADD AD1 0 DL
026303  125025  	JMP I 25		; -> 026330   ; ptr 026330 holds 026277 = UNLQ
026304  164632  	IOX 632
026305  165110  	IOX 1110	; TERM38 Read Input Data (Read)
026306  026277  	LDD ,X -101
026307  164640  	IOX 640	; TERM33 Read Input Data (Read)
026310  004174  	STA 174
026311  164635  	IOX 635
026312  026277  	LDD ,X -101
026313  164643  	IOX 643	; TERM33 Write Input Control (Write) [b0=Enable interrupt on data available; b1=(unused); b2=Activate Device; b3=Test Mode; b4=Device Clear; b5-10=(unused); b11-12=Character Length (0=8, 1=7, 2=6, 3=5); b13=Stop Bits (0=2 bits, 1=1 bit); b14=Parity (0=none, 1=even parity); b15=(unused)]
026314  026277  	LDD ,X -101
026315  165113  	IOX 1113	; TERM38 Write Input Control (Write) [b0=Enable interrupt on data available; b1=(unused); b2=Activate Device; b3=Test Mode; b4=Device Clear; b5-10=(unused); b11-12=Character Length (0=8, 1=7, 2=6, 3=5); b13=Stop Bits (0=2 bits, 1=1 bit); b14=Parity (0=none, 1=even parity); b15=(unused)]
026316  164650  	IOX 650	; TERM34 Read Input Data (Read)
026317  165106  	IOX 1106	; TERM37 Read Output Status (Read) [b0=Interrupt Enabled - ready gives interrupt; b1-2=(unused); b3=Ready for Transfer; b4-15=(unused)]
026320  165107  	IOX 1107	; TERM37 Write Output Control (Write) [b0=Enable interrupt on ready for transfer; b1-15=(unused)]
026321  165116  	IOX 1116	; TERM38 Read Output Status (Read) [b0=Interrupt Enabled - ready gives interrupt; b1-2=(unused); b3=Ready for Transfer; b4-15=(unused)]
026322  000210  	STZ -170
026323  165122  	IOX 1122	; TERM39 Read Input Status (Read) [b0=Interrupt Enabled - data available gives interrupt; b1=(unused); b2=Device Activated; b3=Ready for Transfer - data available; b4=Error OR - inclusive OR of bits 5-7; b5=Framing Error; b6=Parity Error; b7=Overrun; b8-10=(unused); b11=Carrier Missing; b12-15=(unused)]
026324  165112  	IOX 1112	; TERM38 Read Input Status (Read) [b0=Interrupt Enabled - data available gives interrupt; b1=(unused); b2=Device Activated; b3=Ready for Transfer - data available; b4=Error OR - inclusive OR of bits 5-7; b5=Framing Error; b6=Parity Error; b7=Overrun; b8-10=(unused); b11=Carrier Missing; b12-15=(unused)]
026325  004007  	STA 7
026326  165111  	IOX 1111	; TERM38 Write (No Operation) (Write)
026327  164645  	IOX 645	; TERM33 Write Output Data (Write)
026330  026277  	LDD ,X -101
