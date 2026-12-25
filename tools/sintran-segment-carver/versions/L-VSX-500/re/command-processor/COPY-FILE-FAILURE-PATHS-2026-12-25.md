# COPY-FILE (S3FS 126312): which files stay open on a failure

COPY-FILE is run by S3FS at 126312. That address comes from the L07 command table, by way of FILSYS 016561. The pointer words at 126470-126513 resolve, with FILSYS-SYMBOLS and SYMBOL-1-LIST, to SPUSH, CLPAR, XLOCK, REMCH, FOPEN, XUNLO, SBLSZ, CPFIL, FCLOS, SPOP, OUTRC and OUTST. All addresses are octal.

## The main path [V]

1. 126317-126335: CLPAR reads parameter 1 (the destination) and then parameter 2 (the source).
2. 126336: XLOCK on the open-file lock (OFLCK).
3. 126340-126351: REMCH on the destination name, then FOPEN with T=1. T=23B is used on REMCH's other return. The destination file number goes to ,B103.
4. 126352-126363: REMCH on the source name, then FOPEN with T=0. T=22B is used on REMCH's other return. The source file number goes to ,B102.
5. 126364: XUNLO, which releases the lock.
6. 126366-126375: SBLSZ on the source (,B102), then SBLSZ on the destination (,B103).
7. 126376: CPFIL (A = source, T = destination), which does the copy.
8. 126402-126416: XLOCK, FCLOS of the source, FCLOS of the destination, XUNLO, skip return, then SPOP.

## The failure paths [V]

| Fails at | Goes to | Closes |
|---|---|---|
| CLPAR of either parameter | 126417 / 126421 | nothing is open yet |
| FOPEN of the destination | 126436: XUNLO, then the error report | nothing is open |
| FOPEN of the source | 126457: FCLOS of the destination, then 126436 | the destination |
| SBLSZ of the source | 126417: the error report | **nothing: both files stay open** |
| SBLSZ of the destination | 126421: the error report | **nothing: both files stay open** |
| CPFIL | 126443: XLOCK, FCLOS of both, XUNLO | both |

## Applied to `COPY-FILE TERMINAL,<file>` (boot 16)

- [V] The destination TERMINAL is opened with T=1, and the source file is opened with T=0, that is for read.
- [I] TERMINAL is not a mass-storage file, so SBLSZ of the destination fails. The code takes 126421, and neither file is closed. This fits boot 16: after the COPY-FILE, FILE-STATISTICS shows the TEMP file "OPENED FOR READ" and the next LIST-USERS says FILE ALREADY OPEN. NOT VALIDATED: that SBLSZ is the routine that gives "NOT MASS STORAGE FILE" (its body was not read here), and that the 126421 report prints the destination name ("TERMINAL").
- Prediction for the lane-2 check: after `COPY-FILE TERMINAL,QLU:TEMP`, LIST-OPEN-FILES shows QLU:TEMP open for read. [OPEN] Whether a second entry for TERMINAL appears, open for write, depends on what FOPEN of TERMINAL returns. That was not read.

## SBLSZ gives the NOT MASS STORAGE FILE error (added 2026-12-25)

- [V] SBLSZ (S3FS 072351) looks up the open-file entry. With no open file it sets A=132B (072363). It then tests word 3 of the entry (072370 `BSKP ZRO 160`), and when that test fails it sets **A=133B** (072373) and takes the error exit.
- [V] The manual's error table (Monitor Calls, ND-860228) lists 133B as "Not mass storage file".
- [I] For TERMINAL, word 3 is the one that fails the mass-storage test. The bit itself was not decoded.

## Measured on lane 2 (MON lane low, boot 23, as SYSTEM)

- [V] `COPY-FILE TERMINAL,QLU:TEMP` printed `"TERMINAL"` and NOT MASS STORAGE FILE.
- [V] LIST-OPEN-FILES then showed `FILE NUMBER 000101 : (PACK-ONE:SYSTEM)QLU:TEMP;1`, still open, and **no TERMINAL entry**.
- [V] The next LIST-USERS into it gave FILE ALREADY OPEN, and FILE-STATISTICS showed OPENED 3 TIMES, with a new OPENED FOR READ time.
- [V] Two LIST-USERS runs before the COPY-FILE each reopened and wrote the file, with no error.
- This confirms the SBLSZ path that closes neither file. The open question above, whether TERMINAL shows as an open file, is answered: it does not.
