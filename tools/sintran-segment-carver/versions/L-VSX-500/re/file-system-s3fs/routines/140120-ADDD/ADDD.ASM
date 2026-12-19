; ADDD at 140120B, 9 words (to the next FILSYS label 140131B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

140120  135052  	JPL I 52		; -> 140172   ; ptr 140172 holds 035240 = CL1DB
140121  040404  	MIN ,B 4
140122  050430  	LDT ,B 30
140123  054030  	LDX 30
140124  135030  	JPL I 30		; -> 140154   ; ptr 140154 holds 050124 = GDIRT
140125  124007  	JMP 7		; -> 140134
140126  135031  	JPL I 31		; -> 140157   ; ptr 140157 holds 010506 = resident:UNLOC/XUNLO
140127  054031  	LDX 31
140130  135024  	JPL I 24		; -> 140154   ; ptr 140154 holds 050124 = GDIRT
