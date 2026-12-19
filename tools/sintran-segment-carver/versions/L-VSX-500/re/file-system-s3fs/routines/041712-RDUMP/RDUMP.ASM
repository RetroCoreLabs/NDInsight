; RDUMP at 041712B, 9 words (to the next FILSYS label 041723B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

041712  021064  	STD I 64
041713  146145  	RADD CLD SL DA
041714  146131  	RADD CLD SB DD
041715  170011  	SAB 11
041716  135061  	JPL I 61		; -> 041777   ; ptr 041777 holds 003752 = resident:EMCOM/SPUSH
041717  000406  	STZ ,B 6
041720  135060  	JPL I 60		; -> 042000   ; ptr 042000 holds 040730 = OUTRC
041721  022047  	STD ,X 47
041722  124026  	JMP 26		; -> 041750
