; NXPIT at 030000B, 16 words (to the next FILSYS label 030020B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

030000  006003  	STA ,X 3
030001  146105  	RADD CLD 0 DA
030002  146101  	RADD CLD 0 DD
030003  022004  	STD ,X 4
030004  054051  	LDX 51
030005  045051  	LDA I 51
030006  131420  	JAF 20		; -> 030026
030007  044050  	LDA 50
030010  172766  	AAA -12
030011  141475  	SKP IF DA MGRE SX
030012  124014  	JMP 14		; -> 030026
030013  046002  	LDA ,X 2
030014  171377  	SAT -1
030015  142065  	SKP IF DA UEQ ST
030016  124006  	JMP 6		; -> 030024
030017  052003  	LDT ,X 3
