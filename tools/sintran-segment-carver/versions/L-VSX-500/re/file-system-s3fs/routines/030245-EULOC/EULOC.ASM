; EULOC at 030245B, 18 words (to the next FILSYS label 030267B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

030245  021014  	STD I 14
030246  146145  	RADD CLD SL DA
030247  146131  	RADD CLD SB DD
030250  170006  	SAB 6
030251  135011  	JPL I 11		; -> 030262   ; ptr 030262 holds 003752 = resident:EMCOM/SPUSH
030252  054011  	LDX 11
030253  144037  	SWAP SB DX
030254  135010  	JPL I 10		; -> 030264   ; ptr 030264 holds 004273 = resident:ESCON/RRPOO
030255  135010  	JPL I 10		; -> 030265   ; ptr 030265 holds 004414 = resident:ESCOF/FCPUN/KABAC
030256  146173  	RADD CLD SX DB
030257  170772  	SAA -6
030260  125006  	JMP I 6		; -> 030266   ; ptr 030266 holds 003776 = resident:SPOP
030261  147417  	ROP NOOP
030262  003752  	STZ I ,B ,X -26
030263  144200  	SWAP CM1 0 0
030264  004273  	STA -105
030265  004414  	STA ,B 14
030266  003776  	STZ I ,B ,X -2
