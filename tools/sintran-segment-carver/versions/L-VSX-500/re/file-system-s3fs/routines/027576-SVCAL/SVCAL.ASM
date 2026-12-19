; SVCAL at 027576B, 20 words (to the next FILSYS label 027622B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

027576  021016  	STD I 16
027577  146145  	RADD CLD SL DA
027600  146131  	RADD CLD SB DD
027601  170006  	SAB 6
027602  135013  	JPL I 13		; -> 027615   ; ptr 027615 holds 003752 = resident:EMCOM/SPUSH
027603  055013  	LDX I 13
027604  002014  	STZ ,X 14
027605  002021  	STZ ,X 21
027606  045011  	LDA I 11
027607  131403  	JAF 3		; -> 027612
027610  171005  	SAT 5
027611  135007  	JPL I 7		; -> 027620   ; ptr 027620 holds 004762 = resident:M2MEX
027612  170772  	SAA -6
027613  125006  	JMP I 6		; -> 027621   ; ptr 027621 holds 003776 = resident:SPOP
027614  147417  	ROP NOOP
027615  003752  	STZ I ,B ,X -26
027616  004007  	STA 7
027617  004004  	STA 4
027620  004762  	STA ,B -16
027621  003776  	STZ I ,B ,X -2
