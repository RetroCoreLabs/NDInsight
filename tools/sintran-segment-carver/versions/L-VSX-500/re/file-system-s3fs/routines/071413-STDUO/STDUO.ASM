; STDUO at 071413B, 6 words (to the next FILSYS label 071421B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

071413  046016  	LDA ,X 16
071414  146151  	RADD CLD SA DD
071415  046006  	LDA ,X 6
071416  156564  	SHA ZIN SHR 14
071417  052015  	LDT ,X 15
071420  146142  	EXIT
