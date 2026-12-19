; MAGTP at 026354B, 17 words (to the next FILSYS label 026375B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

026354  002027  	STZ ,X 27
026355  046017  	LDA ,X 17
026356  006031  	STA ,X 31
026357  135063  	JPL I 63		; -> 026442   ; ptr 026442 holds 004141 = resident:GAPIT/MTIM2
026360  146115  	RADD CLD SD DA
026361  006017  	STA ,X 17
026362  135061  	JPL I 61		; -> 026443   ; ptr 026443 holds 000354 = resident:ER221/GETMT
026363  044431  	LDA ,B 31
026364  004417  	STA ,B 17
026365  170401  	SAA 1
026366  004421  	STA ,B 21
026367  044427  	LDA ,B 27
026370  174205  	BSET ONE 0 DA
026371  004427  	STA ,B 27
026372  170777  	SAA -1
026373  004423  	STA ,B 23
026374  125050  	JMP I 50		; -> 026444   ; ptr 026444 holds 026446 = XMRW
