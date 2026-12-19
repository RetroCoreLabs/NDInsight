; TSPON at 164660B, 12 words (to the next FILSYS label 164674B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164660  024407  	LDD ,B 7
164661  135050  	JPL I 50		; -> 164731   ; ptr 164731 holds 055750 = WOBJE
164662  124022  	JMP 22		; -> 164704
164663  044556  	LDA ,B 156
164664  131006  	JAZ 6		; -> 164672
164665  045045  	LDA I 45
164666  143050  	SKP IF 0 LST SA
164667  124003  	JMP 3		; -> 164672
164670  172777  	AAA -1
164671  005041  	STA I 41
164672  050406  	LDT ,B 6
164673  054040  	LDX 40
