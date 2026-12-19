; PION at 150412B, 3 words (to the next FILSYS label 150415B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

150412  125054  	JMP I 54		; -> 150466   ; ptr 150466 holds 152475 = DEPO+2056
150413  020443  	STD ,B 43
150414  135053  	JPL I 53		; -> 150467   ; ptr 150467 holds 050565 = WBFBU
