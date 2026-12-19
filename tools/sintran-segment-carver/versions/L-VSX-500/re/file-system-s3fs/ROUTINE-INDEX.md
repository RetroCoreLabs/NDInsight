# S3FS (segment 006, L07) - index of every label

Made by `tools/s3fs_gen.py` from `segments/006-S3FS.bin` and `segments-ref/006-S3FS/006-S3FS.asm`.
Do not edit by hand: run the tool again.

- Addresses are octal, read from FILSYS-SYMBOLS and checked to lie in the carved image (base 26000B, 54272 words).
- "Words" = distance to the next label. That is NOT proven to be the routine length.
- Callees: every `JPL` (direct or `I`) and every `JMP I` in the span, the pointer resolved one level from the bytes.
  `NAME+n` = the target is not on a label. `resident:NAME` = outside the segment, named from SYMBOL-2/1-LIST.
  Local `JMP` (no `I`) is a branch and is not listed. Calls through X or B (`JPL ,X` / `JPL I ,B`) are not resolved.
- Callers: labels whose span holds a resolved call or `JMP I` to this exact address.
- Status: "asm only" = cut, not yet read. A routine that has been read has a README.md and a .pseudo.c in its folder.

| Address | Label | Words | Kind | Status | Callees | Callers |
|---|---|---|---|---|---|---|
| 026000 | [FCSTA](routines/026000-FCSTA/) | 3 | code or table | asm only | - | - |
| 026003 | [INIQ](routines/026003-INIQ/) | 33 | code or table | asm only | JMP I UNLQ | INITQ |
| 026044 | [RELQ](routines/026044-RELQ/) | 34 | code or table | asm only | JMP I UNLQ, JMP I UNLQ+2 | - |
| 026106 | [WLOCQ](routines/026106-WLOCQ/) | 8 | code or table | asm only | - | - |
| 026116 | [LOCQ](routines/026116-LOCQ/) | 7 | code or table | asm only | - | LOCKQ |
| 026125 | [REAQ](routines/026125-REAQ/) | 3 | code or table | asm only | - | READQ |
| 026130 | [WRIQ](routines/026130-WRIQ/) | 4 | code or table | asm only | - | - |
| 026134 | [APPQ](routines/026134-APPQ/) | 2 | code or table | asm only | - | - |
| 026136 | [XTAKQ](routines/026136-XTAKQ/) | 8 | code or table | asm only | - | - |
| 026146 | [TAKQ](routines/026146-TAKQ/) | 89 | code or table | asm only | JMP I UNLQ | - |
| 026277 | [UNLQ](routines/026277-UNLQ/) | 3 | code or table | asm only | - | INIQ, RELQ, TAKQ, UNLCQ, XUNLQ |
| 026302 | [XUNLQ](routines/026302-XUNLQ/) | 23 | code or table | asm only | JMP I UNLQ | - |
| 026331 | [AMOFI](routines/026331-AMOFI/) | 3 | code or table | asm only | JPL I resident:7WHO/ER237/GET0/VDCSE | - |
| 026334 | [BMOFF](routines/026334-BMOFF/) | 13 | code or table | asm only | JPL I resident:7WHO/ER237/GET0/VDCSE, JPL I resident:LOGPH, JPL I resident:ER126/ERRFA, JMP I YFPUT+116 | - |
| 026351 | [500MT](routines/026351-500MT/) | 3 | code or table | asm only | - | - |
| 026354 | [MAGTP](routines/026354-MAGTP/) | 17 | code or table | asm only | JPL I resident:GAPIT/MTIM2, JPL I resident:ER221/GETMT, JMP I XMRW | - |
| 026375 | [500RF](routines/026375-500RF/) | 4 | code or table | asm only | - | - |
| 026401 | [500WF](routines/026401-500WF/) | 4 | code or table | asm only | - | - |
| 026405 | [XRFIL](routines/026405-XRFIL/) | 2 | code or table | asm only | - | - |
| 026407 | [XWFIL](routines/026407-XWFIL/) | 31 | code or table | asm only | JPL I resident:GAPIT/MTIM2, JPL I resident:ER219/GETRW, JMP I XMRW | - |
| 026446 | [XMRW](routines/026446-XMRW/) | 84 | code or table | asm only | JPL I resident:LOGPH, JMP I YFPUT+53, JPL I resident:RET | MAGTP, XWFIL |
| 026572 | [XRPAG](routines/026572-XRPAG/) | 2 | code or table | asm only | - | - |
| 026574 | [XWPAG](routines/026574-XWPAG/) | 2 | code or table | asm only | - | - |
| 026576 | [YFGET](routines/026576-YFGET/) | 2 | code or table | asm only | - | - |
| 026600 | [YFPUT](routines/026600-YFPUT/) | 174 | code or table | asm only | JPL I resident:7WHO/ER237/GET0/VDCSE, JPL I resident:LOGPH, JPL I resident:BRESE, JPL I resident:FREXQ, JPL I resident:TOWQU, JPL I resident:ANTIJ, JPL I resident:RETST, JPL I resident:WDATA, JPL I resident:RTENT, JPL I COMEN | - |
| 027056 | [COMEN](routines/027056-COMEN/) | 99 | code or table | asm only | JPL I resident:ESCOF/FCPUN/KABAC, JPL I resident:M1MEX/MTOMA, JPL I resident:PMRST, JPL I resident:ESCON/RRPOO, JMP I resident:FMORE, JPL I 7LOGG | YFPUT |
| 027221 | [SRRT1](routines/027221-SRRT1/) | 3 | code or table | asm only | - | - |
| 027224 | [SRRT2](routines/027224-SRRT2/) | 9 | code or table | asm only | - | - |
| 027235 | [SRRT4](routines/027235-SRRT4/) | 2 | code or table | asm only | - | - |
| 027237 | [COMMO](routines/027237-COMMO/) | 185 | code or table | asm only | JPL I resident:COLAM, JPL I resident:LOCK/XLOCK, JPL I resident:PMRST, JPL I resident:RDATA, JPL I resident:BRELE, JPL I resident:CLLAM, JMP I SRRT2+3, JPL I 7LOGG, JPL I resident:UNLOC/XUNLO, JMP I COMMO+7 | - |
| 027530 | [SLRMO](routines/027530-SLRMO/) | 10 | code or table | asm only | JPL I resident:7WHO/ER237/GET0/VDCSE, JMP I resident:RET | - |
| 027542 | [RSCAL](routines/027542-RSCAL/) | 28 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:M2MEX, JPL I resident:M1MEX/MTOMA, JMP I resident:SPOP | COPAG, FWRT, PCRMA, PIKEY, RNGCL, USCPS, WDPAG, WFILE |
| 027576 | [SVCAL](routines/027576-SVCAL/) | 20 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:M2MEX, JMP I resident:SPOP | COPAG, FWRT, PCRMA, PIKEY, USCPS, WDPAG, WFILE |
| 027622 | [GPHPA](routines/027622-GPHPA/) | 24 | code or table | asm only | - | TSEGN |
| 027652 | [INITF](routines/027652-INITF/) | 86 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I FUSEB, JPL I FOBJB | - |
| 030000 | [NXPIT](routines/030000-NXPIT/) | 16 | code or table | asm only | - | - |
| 030020 | [SPSRS](routines/030020-SPSRS/) | 34 | code or table | asm only | JPL I INITQ, JMP I resident:SPOP, JPL SETBL+1 | - |
| 030062 | [GETCH](routines/030062-GETCH/) | 6 | code or table | asm only | - | ACCSP, ADDTP, APPES, APPST, CLPAR, CMMON, COLFI, COLUN, COMPS, CRNEW, CRUSE, CURR, DEABB, DLPAR, DOPPR, DWOBJ, FFMCH, FORFN, FPOOL, GCFIL, GFILI, GFILN, GMUSI, GOBJI, GVERS, INSQB, MUIDI, NIPIT, OPPRT, PRFIN, REMCH, RNFIL, SEPFS, SEPOB, SEPPA, SEPST, SEPUS, SRTOU, STAPR |
| 030070 | [GTTCH](routines/030070-GTTCH/) | 8 | code or table | asm only | - | CLPAR, DLPAR |
| 030100 | [PUTCH](routines/030100-PUTCH/) | 4 | code or table | asm only | - | ACCSP, ADDTP, APPES, APPST, CLPAR, DEABB, DLPAR, DOPPR, FCON, FFMCH, FORFN, FPOOL, GCFIL, GFILN, GNAMR, MDATE, MDDEC, MDECI, MOCTA, MTWOD, OLDOP, OPPRT, SENDS, SEPFS, SEPPA, SEPST, SEPUS, STAPR, STRNG |
| 030104 | [COPYS](routines/030104-COPYS/) | 36 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | APPES, CHIGV, CHNAM, COBJE, CPTYP, CRDIR, CRUSE, DEABB, DLPAR, ENUSE, FCL2, FCON, FFMCH, FILST, HEAPR, MFFSC, NGUSN, RETDI, RNDIR, RNFIL, RNUSE, SPORT, SSPR1, UESUS |
| 030150 | [ACOPY](routines/030150-ACOPY/) | 12 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:COPFU, JMP I resident:SPOP | - |
| 030164 | [SETBL](routines/030164-SETBL/) | 17 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | 7LOGG, ACCSP, ALBIT, ALPOF, CHIGV, COBJE, CPOOL, CRUSE, DCPOO, DEPO, DLMST, DLOBJ, DLPAG, FINDX, FOFT, FORFN, RETDI, RINDX, RLPAG, STSPL, WINDX, WOBJE, WUSER |
| 030205 | [CPTYP](routines/030205-CPTYP/) | 16 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I COPYS, JMP I resident:SPOP | ALNVE, CRNVE, DEABF, EXFIL, FOPFN, OLDOP, RNFIL, SFLAC, SPERF, STMPF |
| 030225 | [GDIRA](routines/030225-GDIRA/) | 8 | code or table | asm only | - | ALNVE, CDDIR, CHANP, CHBIT, CHDAV, CHDUO, CHIGV, CHOBJ, CHPAG, CLPAS, CPUST, CRDIR, CRFRI, CRNEW, CRNVE, DATA, DCPOO, DEABB, DECTS, DEENT, DLFIL, DLFRI, DROBJ, DUBIT, DUPAG, ENDIR, ENTER, ENUSE, EXFIL, FCL2, FCON, FDWRT, FFILE, FILST, GCFIL, GDFKN, GMFKN, GNAEN, GPADR, GPAGE, GSSIZ, GUSNA, LIFRI, LIRTO, LSTFI, MFFSC, MGFNA, NIPIT, RELFI, RESFI, RESTU, RETDI, RLDIR, RLUSE, RNFIL, RUSCN, SDIUN, SFLAC, SFRIA, SOFT, SPERF, SRELD, STMPF, TER20, TUSRT, TUSSY, UNDIR, WBFBU, WDIRE, WDPAG, WHEFI |
| 030235 | [GNAMA](routines/030235-GNAMA/) | 8 | code or table | asm only | - | COLDE, DCPOO, DIRST, DLMST, DUDIR, FDWRT, GNAEN, GSSIZ, LIMAS, RBLOC, RCBLO, RGDIN, SMSSI, SOFT, WBLOC, WCBLO, WDPAG, WTAPE |
| 030245 | [EULOC](routines/030245-EULOC/) | 18 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:ESCON/RRPOO, JPL I resident:ESCOF/FCPUN/KABAC, JMP I resident:SPOP | ACLEA, COPAG, CPFIL, DIRST, FILST, GPAGE, LIALL, LIRTO, NDTPI, OLDOP, SAVDI, USEST |
| 030267 | [CABST](routines/030267-CABST/) | 47 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:MONAB, JPL I BIOAC, JMP I resident:SPOP | - |
| 030346 | [BABST](routines/030346-BABST/) | 146 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I DMULT, JPL I resident:MONAB, JPL I BIOAC, JMP I resident:SPOP | - |
| 030570 | [MABST](routines/030570-MABST/) | 54 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:MONAB, JPL I resident:LOGPH, JPL I resident:MERRC, JPL I BIOAC, JMP I resident:SPOP | - |
| 030656 | [FDABS](routines/030656-FDABS/) | 45 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:MONAB, JPL I resident:LOGPH, JPL I resident:MERRC, JPL I BIOAC, JMP I resident:SPOP | - |
| 030733 | [SABST](routines/030733-SABST/) | 37 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:MONAB, JPL I resident:LOGPH, JPL I resident:MERRC, JPL I BIOAC, JMP I resident:SPOP | - |
| 031000 | [SINBT](routines/031000-SINBT/) | 24 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | APPES, CHANG, STRNG |
| 031030 | [SOUTB](routines/031030-SOUTB/) | 28 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:SETPA, JMP I resident:SPOP | APPES, LSPOQ, OUTRC, OUTTX, PRFIN, SRTOU, STRNG |
| 031064 | [SUCPB](routines/031064-SUCPB/) | 3 | code or table | asm only | - | CPUST, DROBJ, GNAEN, MUIDI, RSPQE, SETUP, SETW, WCI |
| 031067 | [USCPB](routines/031067-USCPB/) | 3 | code or table | asm only | - | COPAG, CRALF, DELPG, DWOBJ, GNAEN, OLDOP, SETW, WCI |
| 031072 | [SUCPS](routines/031072-SUCPS/) | 3 | code or table | asm only | - | DEABF, FFMCH, GUIOI, GUSNA, MFFSC |
| 031075 | [USCPS](routines/031075-USCPS/) | 85 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I RSCAL, JPL I resident:CHRLI, JPL I resident:CHLIM, JPL I resident:COPTU, JPL I resident:COPFU, JPL I resident:COPYT/S1732, JPL I resident:COPYF/S1734, JPL I SVCAL, JMP I resident:SPOP | APSPF, CRALF, DEABF, DROBJ, DWOBJ, EDIER, FCL2, FDINA, FOPFN, GNAEN, GUSNA, MFFSC, MUIDI, OLDOP, SDRUS, SUSCN, USUNI |
| 031222 | [BIOAC](routines/031222-BIOAC/) | 76 | code or table | asm only | - | BABST, CABST, FDABS, MABST, SABST |
| 031336 | [7LOGG](routines/031336-7LOGG/) | 567 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I 7LOGG+252, JPL I resident:COPYB, JPL I 7MCTY, JPL I OUTRC, JPL I OCTAL, JPL I RDUMP, JPL I resident:EOPCA, JPL I resident:LOCK/XLOCK, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I GTYPR, JPL I resident:LOGPH, JPL I SETBL, JPL I MGFNA, JPL I FORFN, JPL I FORPR, JPL I PFINO, JPL I resident:9XFLE, JPL I POFIN, JPL I PFINA, JPL I PUSNA, JPL I PDINA, JPL I PDRIX, JPL I PPREF, JPL I PUSIX, JPL I POBIX | COMEN, COMMO |
| 032425 | [PFINO](routines/032425-PFINO/) | 11 | code or table | asm only | JPL I OUTRC, JMP I POBIX+16 | 7LOGG |
| 032440 | [POFIN](routines/032440-POFIN/) | 14 | code or table | asm only | JPL I OUTRC, JMP I POBIX+16 | 7LOGG |
| 032456 | [PFINA](routines/032456-PFINA/) | 10 | code or table | asm only | JPL I OUTRC | 7LOGG |
| 032470 | [PUSNA](routines/032470-PUSNA/) | 10 | code or table | asm only | JPL I OUTRC | 7LOGG |
| 032502 | [PDINA](routines/032502-PDINA/) | 24 | code or table | asm only | JPL I OUTRC, JPL I OUTST | 7LOGG |
| 032532 | [PPREF](routines/032532-PPREF/) | 16 | code or table | asm only | JPL I OUTRC | 7LOGG |
| 032552 | [PDRIX](routines/032552-PDRIX/) | 14 | code or table | asm only | JPL I OUTRC | 7LOGG |
| 032570 | [PUSIX](routines/032570-PUSIX/) | 14 | code or table | asm only | JPL I OUTRC | 7LOGG |
| 032606 | [POBIX](routines/032606-POBIX/) | 91 | code or table | asm only | JPL I OUTRC, JPL I OCTAL | 7LOGG |
| 032741 | [7MCTY](routines/032741-7MCTY/) | 38 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | 7LOGG |
| 033007 | [FORPR](routines/033007-FORPR/) | 2 | code or table | asm only | - | 7LOGG |
| 033011 | [FORFN](routines/033011-FORFN/) | 149 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SETBL, JPL I REMCH, JPL I GETCH, JPL I PUTCH, JPL I ADDTP, JMP I resident:SPOP | 7LOGG |
| 033236 | [ADDTP](routines/033236-ADDTP/) | 41 | code or table | asm only | JPL I GETCH, JPL I PUTCH | FORFN |
| 033307 | [FBRES](routines/033307-FBRES/) | 2 | code or table | asm only | - | SDATF |
| 033311 | [FBREL](routines/033311-FBREL/) | 30 | code or table | asm only | JPL I resident:BRELE, JPL I resident:BRESE | CDATF |
| 033347 | [CDATF](routines/033347-CDATF/) | 21 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JPL I FBREL, JMP I resident:SPOP | FCL2, FFILE, RELFI, RESFI |
| 033374 | [SDATF](routines/033374-SDATF/) | 72 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JPL I FBRES, JMP I resident:SPOP | FFILE, RESFI, SOFT |
| 033504 | [RESST](routines/033504-RESST/) | 32 | code or table | asm only | JPL I resident:LOGPH, JPL I resident:BRESE, JPL I resident:FREXQ, JPL I resident:TOWQU | GPAGE |
| 033544 | [CTOWQ](routines/033544-CTOWQ/) | 21 | code or table | asm only | JPL I resident:FREXQ, JPL I resident:TOWQU | GPAGE |
| 033571 | [COLFI](routines/033571-COLFI/) | 45 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I GETCH, JPL I resident:LOCK/XLOCK, JPL I FOPEN, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | DIRST, DUBIT, DUDIR, DUOBJ, DUPAG, DUUSE, FILST, LIALL, LIFRI, LIMAS, LIRTO, LSPOQ, USEST |
| 033646 | [CLOUT](routines/033646-CLOUT/) | 24 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOCK/XLOCK, JPL I FCLOS, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | DIRST, DUBIT, DUOBJ, DUPAG, DUUSE, FILST, LIALL, LIFRI, LIMAS, LIRTO, LSPOQ, MOVPP, USEST |
| 033676 | [MPYAT](routines/033676-MPYAT/) | 34 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | DMULT |
| 033740 | [ATMUL](routines/033740-ATMUL/) | 17 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I DDMUL, JMP I resident:SPOP | FDWRT, RSSPG, SBLOP, WDISK, WFILE, WPAGE |
| 033761 | [DMULT](routines/033761-DMULT/) | 15 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I MPYAT | ACLEA, BABST, CPFIL, DDMUL, FDWRT, NDTPI |
| 034000 | [NDPIT](routines/034000-NDPIT/) | 6 | code or table | asm only | JMP I resident:SPOP | - |
| 034006 | [DDMUL](routines/034006-DDMUL/) | 20 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I DMULT, JMP I resident:SPOP | ATMUL |
| 034032 | [LOCKQ](routines/034032-LOCKQ/) | 24 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:M1MEX/MTOMA, JPL I LOCQ, JMP I resident:SPOP | BSPRI, DELES, LSPOQ, MSPQE, RSPQE, SNSPC, SSFOR, STAPR |
| 034062 | [UNLCQ](routines/034062-UNLCQ/) | 18 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:M1MEX/MTOMA, JPL I UNLQ, JMP I resident:SPOP | BSPRI, LSPOQ, RSPQE, SENDS, SNSPC, SSDIS, SSFOR, STAPR, TUSE |
| 034104 | [APPEQ](routines/034104-APPEQ/) | 7 | code or table | asm only | JPL I resident:EMCOM/SPUSH | FCL2, FDSTA, GPAGE, STSPL |
| 034113 | [WRITQ](routines/034113-WRITQ/) | 28 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:M1MEX/MTOMA, JMP I resident:SPOP | FFILI, LSPOQ, SENDS, SNSPC, SSDIS, SSFOR |
| 034147 | [READQ](routines/034147-READQ/) | 27 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:M1MEX/MTOMA, JPL I REAQ, JMP I resident:SPOP | DELES, FFILI, LSPOQ, RSPQE, SNSPC, SSDIS, SSFOR |
| 034202 | [INITQ](routines/034202-INITQ/) | 17 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:M1MEX/MTOMA, JPL I INIQ, JMP I resident:SPOP | SPSRS |
| 034223 | [FINDQ](routines/034223-FINDQ/) | 36 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | APPES, BSPRI, DELES, DSCON, FCL2, GPAGE, LSFOR, LSPOQ, MSPQE, RSPQE, SNSPC, SSFOR, STAPR, STARS, STSPL |
| 034267 | [GSPQB](routines/034267-GSPQB/) | 14 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I G3BUF, JMP I resident:SPOP | - |
| 034305 | [RSPQB](routines/034305-RSPQB/) | 14 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I R3BUF | - |
| 034323 | [GDATE](routines/034323-GDATE/) | 38 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | ACCSP, CHIGV, COBJE, CRUSE, ENUSE, HEAPR, RETDI, TER20 |
| 034371 | [G3NWT](routines/034371-G3NWT/) | 118 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOCK/XLOCK, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | GDEVB, RBLOC, RCBLO |
| 034557 | [GDEVB](routines/034557-GDEVB/) | 44 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I COMPP, JPL I G3NWT, JPL I resident:UNLOC/XUNLO, JPL I resident:DBTRA, JMP I resident:SPOP, JPL I resident:ER126/ERRFA | ALBIT, COPAG, CRDIR, DEPO, DLPAG, FWRT, GPAGA, GSSIZ, ICHRE, NDTPI, RINDX, RLPAG, SAVDI, SSIZE, WDPAG, WINDX, WOBJE, WRBUF, WTAPE, WUSER |
| 034633 | [G3IBU](routines/034633-G3IBU/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | PIKEY |
| 034643 | [G3BUF](routines/034643-G3BUF/) | 159 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOCK/XLOCK, JMP I G3BUF+221, JPL I resident:UNLOC/XUNLO, JPL I resident:ER126/ERRFA, JMP I resident:SPOP | FREA, FWRT, GSPQB, PIKEY, SPORT |
| 035102 | [R3IBU](routines/035102-R3IBU/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | PIKEY |
| 035112 | [R3BUF](routines/035112-R3BUF/) | 79 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOCK/XLOCK, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | ESCMA, FREA, FWRT, PCRMA, PIKEY, RSPQB |
| 035231 | [CLADV](routines/035231-CLADV/) | 7 | code or table | asm only | JPL I resident:EMCOM/SPUSH | CHRON, ICHRE, RLDIR, SAVDI, SRELD, UNDIR |
| 035240 | [CL1DB](routines/035240-CL1DB/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | ADDD, COPAG, CPFIL, CRDIR, RBLOC, RCBLO, RLPAG, RXDIR, SBTPH, WDIRE, WOBJE, WTAPE, WUSER, WXDIR |
| 035250 | [CLRDB](routines/035250-CLRDB/) | 77 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOCK/XLOCK, JPL I CLRDP | WFILE |
| 035365 | [CLRDP](routines/035365-CLRDP/) | 52 | code or table | asm only | JPL I resident:UNLOC/XUNLO, JPL I resident:LOCK/XLOCK | CLRDB |
| 035451 | [RELRT](routines/035451-RELRT/) | 21 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOCK/XLOCK, JPL I resident:UNLOC/XUNLO | - |
| 035476 | [RELBU](routines/035476-RELBU/) | 27 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOCK/XLOCK, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | ACLEA, COPAG, COPBF, CPFIL, CPUST, CRDIR, DIRST, DUPAG, GOBJI, GPAGA, GSSIZ, ICHRE, MOVPP, NMPIT, NX5DP, PCRMA, PRKEY, RBFBL, REBUF, RINDX, ROBJE, RUSER, SRELD, SSIZE, VERSN, WBLOC, WCBLO, WDPAG, WINDX, WTAPE |
| 035531 | [RBLOC](routines/035531-RBLOC/) | 157 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GSIZE, JMP I RBLOC+217, JPL I GDIRT, JPL I GNAMA, JPL I COMPP, JPL I G3NWT, JPL I resident:UNLOC/XUNLO, JPL I resident:DBTRA, JMP I resident:SPOP, JPL I CL1DB | CHPAG, CHRON, COPAG, CPFIL, CPUST, DIRST, DUPAG, FWRT, GOBJI, ICHRE, MOVPP, NX5DP, PCRMA, PRKEY, REBUF, RINDX, RNDIR, ROBJE, RSSPG, RUSER, SAVDI, SRELD, STDTX, WDPAG, WINDX, WOBJE, WRBUF, WUSER |
| 035766 | [RCBLO](routines/035766-RCBLO/) | 155 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GSIZE, JMP I RCBLO+217, JPL I GDIRT, JPL I GNAMA, JPL I COMPP, JPL I G3NWT, JPL I resident:UNLOC/XUNLO, JPL I resident:DBTRA, JMP I resident:SPOP, JPL I CL1DB | CRDIR, GPAGA, RBFBL, RXDIR, WBFBL, WDIRE, WXDIR |
| 036221 | [WBLOC](routines/036221-WBLOC/) | 94 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GSIZE, JMP I WBLOC+114, JPL I GDIRT, JPL I GNAMA, JPL I RELBU, JMP I resident:SPOP | CHPAG, CHRON, COPAG, CPFIL, DEPO, DLPAG, FWRT, GPAGA, NDTPI, RINDX, RLPAG, RNDIR, SAVDI, STDTX, WDPAG, WINDX, WOBJE, WRBUF, WUSER |
| 036357 | [WCBLO](routines/036357-WCBLO/) | 90 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GSIZE, JMP I WCBLO+110, JPL I GDIRT, JPL I GNAMA, JPL I RELBU, JMP I resident:SPOP | ALBIT, CRDIR, WBFBL, WDIRE, WXDIR |
| 036511 | [WTAPE](routines/036511-WTAPE/) | 69 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDEVB, JPL I resident:UNLOC/XUNLO, JPL I GDIRT, JPL I GNAMA, JPL I RELBU, JMP I resident:SPOP, JPL I CL1DB | COPAG, CRDIR, GSSIZ, ICHRE, SAVDI, SSIZE |
| 036616 | [COMPP](routines/036616-COMPP/) | 92 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JPL I GNAMT, JMP I resident:SPOP | COPAG, CPFIL, DROBJ, FDWRT, GDEVB, RBLOC, RCBLO, SAVDI, WDPAG |
| 036752 | [SSIZE](routines/036752-SSIZE/) | 87 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JPL I GNAMT, JPL I WTAPE, JPL I GDEVB, JPL I RELBU, JMP I resident:SPOP, JPL I PDIRT | GSSIZ, MOVAP, RNDIR, STDTX |
| 037101 | [GSIZE](routines/037101-GSIZE/) | 46 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JPL I GNAMT, JPL I GDNMT, JPL I resident:ER126/ERRFA, JMP I resident:SPOP | ALBIT, ALNVE, CHBIT, CHPAG, CRDIR, CRNVE, DIRST, DUBIT, DUPAG, EXAM, EXFIL, NRPIT, RBLOC, RCBLO, REGDI, RETDI, RLPAG, RSPAG, SAVDI, WBLOC, WCBLO, WDIRS, WDPAG |
| 037157 | [RSSPG](routines/037157-RSSPG/) | 144 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JMP I RSSPG+105, JPL I ATMUL, JPL I GPREA, JPL I RBLOC, JMP I resident:SPOP, JPL I resident:FILUS, JMP I RSSPG+176, JPL I resident:M1MEX/MTOMA, JPL I resident:DBTRA, JPL I resident:COPYB, JMP I RSSPG+65, JMP I RSSPG+71 | ESCMA, R1PAG |
| 037377 | [GSSIZ](routines/037377-GSSIZ/) | 118 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRA, JPL I GNAMA, JPL I SSIZE, JPL I GDEVB, JPL I WTAPE, JPL I RELBU, JMP I resident:SPOP | CRDIR, DUDIR, ENDIR, SAVDI, UNDIR |
| 037565 | [CHDEN](routines/037565-CHDEN/) | 46 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JMP I resident:SPOP | NRPIT, SMSSI |
| 037643 | [RXDIR](routines/037643-RXDIR/) | 31 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I RCBLO, JPL I resident:COPYB, JPL I CL1DB, JMP I resident:SPOP | NRPIT, REENB |
| 037702 | [WXDIR](routines/037702-WXDIR/) | 49 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CL1DB, JPL I RCBLO, JPL I resident:COPYB, JPL I WCBLO, JMP I resident:SPOP, JPL I TSTWP | NRPIT, REENB, WDIRS |
| 037763 | [CHDSI](routines/037763-CHDSI/) | 13 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GNFLA | ICHRE |
| 040000 | [NRPIT](routines/040000-NRPIT/) | 114 | code or table | asm only | JPL I RXDIR, JPL I GSIZE, JPL I GDIRT, JPL I GNAMT, JPL I CHDEN, JPL I PDNMT, JPL I WXDIR, JMP I resident:SPOP | - |
| 040162 | [REENB](routines/040162-REENB/) | 31 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GNFLA, JPL I RXDIR, JPL I WXDIR, JMP I resident:SPOP | RLDIR, UNDIR |
| 040221 | [WDIRS](routines/040221-WDIRS/) | 36 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GNFLA, JPL I GSIZE, JPL I WXDIR, JMP I resident:SPOP | CRDIR |
| 040265 | [CHDAV](routines/040265-CHDAV/) | 19 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRA, JMP I resident:SPOP | ENUSE, SOFT |
| 040310 | [MOCTA](routines/040310-MOCTA/) | 22 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I PUTCH, JMP I resident:SPOP | GNAMR, OCTAL |
| 040336 | [OCTAL](routines/040336-OCTAL/) | 19 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I MOCTA, JPL I OUTST, JMP I resident:SPOP | 7LOGG, CHANG, CRDIR, DUMP, FILST, GPAGA, LIRTO, OPENF, OPENS, OPRTF, POBIX, WBDIO, WERRE, WNKER |
| 040361 | [MDECI](routines/040361-MDECI/) | 47 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I PUTCH, JMP I resident:SPOP | DECIM, DECIT, FFMCH, MDATE |
| 040440 | [ORTDE](routines/040440-ORTDE/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | SPFPR |
| 040450 | [DECIM](routines/040450-DECIM/) | 19 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I MDECI, JPL I OUTST, JPL I SRTOU, JMP I resident:SPOP | DIRST, FILST, LIFRI, LIMAS, LIRTO, LSFN, LSTFI, PRFIN, RESFI, USEST, WHEFI |
| 040473 | [DECIT](routines/040473-DECIT/) | 22 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I MDECI, JPL I OUTST, JMP I resident:SPOP | LSTFI |
| 040521 | [MDDEC](routines/040521-MDDEC/) | 53 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I PUTCH, JMP I resident:SPOP | DDECI |
| 040606 | [ORTDD](routines/040606-ORTDD/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | SPFPR |
| 040616 | [DDECI](routines/040616-DDECI/) | 28 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I MDDEC, JPL I OUTST, JPL I SRTOU, JMP I resident:SPOP | DEPO, DIRST, FDCLD, FILST, OUTFN, PRFIN, SAVDI, USEST |
| 040652 | [MTWOD](routines/040652-MTWOD/) | 26 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I PUTCH, JMP I resident:SPOP | MDATE, TWODE |
| 040704 | [TWODE](routines/040704-TWODE/) | 20 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I MTWOD, JPL I OUTST, JMP I resident:SPOP | - |
| 040730 | [OUTRC](routines/040730-OUTRC/) | 51 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SOUTB, JMP I resident:SPOP | 7LOGG, APPES, CHANG, CLEAS, CLPAR, COPFI, CRDIR, DEPO, DIRST, DPAGA, DUBIT, DUMP, DUOBJ, DUPAG, DUUSE, FDCLD, FILST, GPAGA, LACCW, LEASP, LIALL, LIFRI, LIMAS, LIRTO, LSFN, LSPOQ, LSTFI, MOVPP, OPENF, OPENS, OPRTF, OUTFN, PDINA, PDRIX, PFINA, PFINO, POBIX, POFIN, PPREF, PRFIN, PUSIX, PUSNA, RDUMP, REGDI, RESFI, SAVDI, SPOPL, STARS, STRNG, USEST, WBDIO, WERRE, WHEFI, WNKER |
| 041013 | [OUTST](routines/041013-OUTST/) | 7 | code or table | asm only | JPL I resident:EMCOM/SPUSH | COPFI, DDECI, DECIM, DECIT, DEPO, DIRST, FILST, LDATE, LIFRI, LIMAS, LIRTO, LSFN, LSFOR, LSTFI, OCTAL, PDINA, PRFIN, RESFI, TWODE, USEST, WHEFI |
| 041022 | [SRTOU](routines/041022-SRTOU/) | 39 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GETCH, JPL I SOUTB, JMP I resident:SPOP | DDECI, DECIM |
| 041071 | [OUTTX](routines/041071-OUTTX/) | 40 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SOUTB, JMP I resident:SPOP | CLPAR |
| 041141 | [MDATE](routines/041141-MDATE/) | 59 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I MTWOD, JPL I PUTCH, JPL I APPST, JPL I MDECI, JMP I resident:SPOP | HEAPR, LDATE |
| 041234 | [LDATE](routines/041234-LDATE/) | 26 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I MDATE, JPL I OUTST, JMP I resident:SPOP | FILST, USEST |
| 041266 | [LACCW](routines/041266-LACCW/) | 83 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I OUTRC, JMP I resident:SPOP | FILST, LIFRI, USEST |
| 041411 | [INSTR](routines/041411-INSTR/) | 2 | code or table | asm only | - | SAVDI |
| 041413 | [STRNG](routines/041413-STRNG/) | 70 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SINBT, JPL I PUTCH, JPL I SOUTB, JPL I OUTRC, JMP I resident:SPOP | OLDOP |
| 041521 | [APPST](routines/041521-APPST/) | 25 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GETCH, JPL I PUTCH, JMP I resident:SPOP | APPES, MDATE |
| 041552 | [COMPS](routines/041552-COMPS/) | 96 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GETCH, JMP I resident:SPOP | APPES, DELES, DIRST, DSCON, FFILI, FFMCH, FILOG, FILST, GDIRI, GNAMI, GNNAM, GOBJI, ICHRE, LEAVE, LIALL, LIFRI, MSPQE, NX5DP, RNDIR, TSTPR, USEST, WDIRE |
| 041712 | [RDUMP](routines/041712-RDUMP/) | 9 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I OUTRC | 7LOGG |
| 041723 | [BDUMP](routines/041723-BDUMP/) | 7 | code or table | asm only | JPL I resident:EMCOM/SPUSH | DUPAG |
| 041732 | [DUMP](routines/041732-DUMP/) | 41 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I OUTRC, JPL I OCTAL, JMP I resident:SPOP | DUBIT, DUOBJ, DUUSE, MOVPP |
| 042003 | [CHANG](routines/042003-CHANG/) | 156 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I OUTRC, JPL I SINBT, JMP I CHANG+214, JPL I OCTAL, JMP I resident:SPOP | CHBIT, CHOBJ, CHPAG, CHUSE, STDTX |
| 042237 | [SEPST](routines/042237-SEPST/) | 129 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GETCH, JMP I SEPST+171, JPL I PUTCH, JMP I SEPST+173, JMP I resident:SPOP | COLUN, CRUSE, GMUSI, MUIDI, SEPOB, USEST |
| 042440 | [SEPPA](routines/042440-SEPPA/) | 114 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GETCH, JPL I PUTCH, JMP I resident:SPOP | SEPOB |
| 042622 | [SEPFS](routines/042622-SEPFS/) | 174 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GETCH, JMP I SEPFS+246, JPL I PUTCH, JMP I SEPFS+250, JMP I resident:SPOP | CRNEW, FILST, GFILI, MFFSC, NIPIT, RNFIL |
| 043100 | [SEPUS](routines/043100-SEPUS/) | 81 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I REMCH, JPL I GETCH, JPL I PUTCH, JMP I resident:SPOP | CRALF, OLDOP |
| 043221 | [DDIRN](routines/043221-DDIRN/) | 10 | code or table | asm only | - | - |
| 043233 | [DOLDD](routines/043233-DOLDD/) | 12 | code or table | asm only | - | - |
| 043247 | [DNEWD](routines/043247-DNEWD/) | 12 | code or table | asm only | - | - |
| 043263 | [DDEVN](routines/043263-DDEVN/) | 8 | code or table | asm only | - | - |
| 043273 | [DLOGU](routines/043273-DLOGU/) | 8 | code or table | asm only | - | - |
| 043303 | [SDLOG](routines/043303-SDLOG/) | 10 | code or table | asm only | - | - |
| 043315 | [DFRFL](routines/043315-DFRFL/) | 15 | code or table | asm only | - | - |
| 043334 | [DUSEN](routines/043334-DUSEN/) | 7 | code or table | asm only | - | - |
| 043343 | [DSPAC](routines/043343-DSPAC/) | 10 | code or table | asm only | - | - |
| 043355 | [DNUSE](routines/043355-DNUSE/) | 9 | code or table | asm only | - | - |
| 043366 | [DUSEI](routines/043366-DUSEI/) | 8 | code or table | asm only | - | - |
| 043376 | [DPASS](routines/043376-DPASS/) | 7 | code or table | asm only | - | - |
| 043405 | [DOPAS](routines/043405-DOPAS/) | 9 | code or table | asm only | - | - |
| 043416 | [DNPAS](routines/043416-DNPAS/) | 9 | code or table | asm only | - | - |
| 043427 | [DFRIN](routines/043427-DFRIN/) | 8 | code or table | asm only | - | - |
| 043437 | [DACCE](routines/043437-DACCE/) | 22 | code or table | asm only | - | - |
| 043465 | [DFNAM](routines/043465-DFNAM/) | 7 | code or table | asm only | - | - |
| 043474 | [DFSNA](routines/043474-DFSNA/) | 7 | code or table | asm only | - | - |
| 043503 | [DPAGE](routines/043503-DPAGE/) | 12 | code or table | asm only | - | - |
| 043517 | [DNFIL](routines/043517-DNFIL/) | 14 | code or table | asm only | - | - |
| 043535 | [DDVNU](routines/043535-DDVNU/) | 12 | code or table | asm only | - | - |
| 043551 | [DPACC](routines/043551-DPACC/) | 26 | code or table | asm only | - | - |
| 043603 | [DFACC](routines/043603-DFACC/) | 26 | code or table | asm only | - | - |
| 043635 | [DOACC](routines/043635-DOACC/) | 24 | code or table | asm only | - | - |
| 043665 | [DOBJI](routines/043665-DOBJI/) | 9 | code or table | asm only | - | - |
| 043676 | [DACCM](routines/043676-DACCM/) | 20 | code or table | asm only | - | - |
| 043722 | [DFNUM](routines/043722-DFNUM/) | 11 | code or table | asm only | - | - |
| 043735 | [DBLSZ](routines/043735-DBLSZ/) | 11 | code or table | asm only | - | - |
| 043750 | [DBYTP](routines/043750-DBYTP/) | 12 | code or table | asm only | - | - |
| 043764 | [DBLOP](routines/043764-DBLOP/) | 9 | code or table | asm only | - | - |
| 043775 | [DOUTF](routines/043775-DOUTF/) | 3 | code or table | asm only | - | - |
| 044000 | [NSPIT](routines/044000-NSPIT/) | 5 | code or table | asm only | - | - |
| 044005 | [DSOUD](routines/044005-DSOUD/) | 11 | code or table | asm only | - | - |
| 044020 | [DDESD](routines/044020-DDESD/) | 13 | code or table | asm only | - | - |
| 044035 | [DSOUF](routines/044035-DSOUF/) | 8 | code or table | asm only | - | - |
| 044045 | [DDESF](routines/044045-DDESF/) | 11 | code or table | asm only | - | - |
| 044060 | [DSDEV](routines/044060-DSDEV/) | 12 | code or table | asm only | - | - |
| 044074 | [SCDEV](routines/044074-SCDEV/) | 9 | code or table | asm only | - | - |
| 044105 | [DPFNA](routines/044105-DPFNA/) | 13 | code or table | asm only | - | - |
| 044122 | [DNUCO](routines/044122-DNUCO/) | 11 | code or table | asm only | - | - |
| 044135 | [BFAD](routines/044135-BFAD/) | 22 | code or table | asm only | - | - |
| 044163 | [MNCHK](routines/044163-MNCHK/) | 9 | code or table | asm only | - | - |
| 044174 | [VONA](routines/044174-VONA/) | 8 | code or table | asm only | - | - |
| 044204 | [STYPE](routines/044204-STYPE/) | 8 | code or table | asm only | - | - |
| 044214 | [DSGEN](routines/044214-DSGEN/) | 10 | code or table | asm only | - | - |
| 044226 | [DTYPE](routines/044226-DTYPE/) | 11 | code or table | asm only | - | - |
| 044241 | [FINRD](routines/044241-FINRD/) | 22 | code or table | asm only | - | - |
| 044267 | [FINRS](routines/044267-FINRS/) | 20 | code or table | asm only | - | - |
| 044313 | [PRSFN](routines/044313-PRSFN/) | 18 | code or table | asm only | - | - |
| 044335 | [PSTSP](routines/044335-PSTSP/) | 28 | code or table | asm only | - | - |
| 044371 | [PNLPA](routines/044371-PNLPA/) | 15 | code or table | asm only | - | - |
| 044410 | [PNPAG](routines/044410-PNPAG/) | 10 | code or table | asm only | - | - |
| 044422 | [PANLI](routines/044422-PANLI/) | 10 | code or table | asm only | - | - |
| 044434 | [PIBSF](routines/044434-PIBSF/) | 12 | code or table | asm only | - | - |
| 044450 | [PAASF](routines/044450-PAASF/) | 11 | code or table | asm only | - | - |
| 044463 | [PINAP](routines/044463-PINAP/) | 11 | code or table | asm only | - | - |
| 044476 | [PPIAC](routines/044476-PPIAC/) | 28 | code or table | asm only | - | - |
| 044532 | [PFOID](routines/044532-PFOID/) | 17 | code or table | asm only | - | - |
| 044553 | [DUFQU](routines/044553-DUFQU/) | 3 | code or table | asm only | - | - |
| 044556 | [DRSND](routines/044556-DRSND/) | 12 | code or table | asm only | - | - |
| 044572 | [DRUND](routines/044572-DRUND/) | 11 | code or table | asm only | - | - |
| 044605 | [DPPAW](routines/044605-DPPAW/) | 11 | code or table | asm only | - | - |
| 044620 | [DNENT](routines/044620-DNENT/) | 11 | code or table | asm only | - | - |
| 044633 | [DNOBL](routines/044633-DNOBL/) | 14 | code or table | asm only | - | - |
| 044651 | [DPRTR](routines/044651-DPRTR/) | 27 | code or table | asm only | - | - |
| 044704 | [DPRTE](routines/044704-DPRTE/) | 29 | code or table | asm only | - | - |
| 044741 | [DAPRE](routines/044741-DAPRE/) | 30 | code or table | asm only | - | - |
| 044777 | [CLPAR](routines/044777-CLPAR/) | 593 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GTTCH, JPL I OUTRC, JMP I CLPAR+651, JPL I GETCH, JMP I CLPAR+1027, JPL I PUTCH, JMP I CLPAR+636, JMP I CLPAR+634, JMP I CLPAR+650, JMP I CLPAR+660, JMP I CLPAR+715, JMP I CLPAR+616, JMP I resident:SPOP, JMP I CLPAR+431, JMP I CLPAR+221, JPL I OUTTX, JPL I resident:OPCAL, JMP I CLPAR+146 | ALBIT, ALNVE, APPES, BSPRI, CDDIR, CHANP, CHBIT, CHOBJ, CHPAG, CHUSE, CLOSF, CLRTF, COLDE, COLFI, COLUN, CONNF, COPFI, CORTF, CRDIR, CRFRI, CRLDI, CRNVE, CRUSE, DELES, DIRST, DLFIL, DLFRI, DSCON, DUBIT, DUOBJ, DUPAG, DUUSE, ENDIR, EXFIL, FILOG, FILST, GIOBL, GIUSE, INPER, LIALL, LIFRI, MSPQE, OPENF, OPENS, OPRTF, OPSTR, REGDI, RELFI, RESFI, RETDI, RLDIR, RNDIR, RNFIL, RNUSE, RTSFA, SAVDI, SBLOC, SBLOS, SBYTP, SDDIR, SDFIA, SDIUN, SDRUI, SFLAC, SFRIA, SIFRI, SMSSI, SNSPC, SPERF, SPERO, SSFOR, STMPF, TAUSE, TINFI, UNDIR, USEST, WHEFI |
| 046120 | [FERRO](routines/046120-FERRO/) | 13 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:EOPCA, JMP I resident:SPOP | CPFIL, FILST, LSTFI, RETDI, SAVDI, SENDS |
| 046135 | [CMMON](routines/046135-CMMON/) | 60 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GETCH, JMP I resident:SPOP | - |
| 046231 | [FLPAR](routines/046231-FLPAR/) | 2 | code or table | asm only | - | ALNVE, CRNVE, DEABF, DLFIL, DROBJ, DWOBJ, EXFIL, FDINA, FOPFN, GNAEN, GUSNA, MUIDI, OLDOP, RNFIL, SFLAC, SPERF, STMPF, SUSCN |
| 046233 | [DLPAR](routines/046233-DLPAR/) | 489 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GTTCH, JPL I resident:ER126/ERRFA, JPL I GETCH, JPL I PUTCH, JPL I COPYS, JMP I DLPAR+576, JMP I DLPAR+574, JMP I DLPAR+577, JMP I DLPAR+607, JMP I DLPAR+635, JMP I DLPAR+556, JMP I resident:SPOP | APPES, INPER, NIPIT, RNFIL, SFLAC |
| 047204 | [GNAMR](routines/047204-GNAMR/) | 46 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I PUTCH, JMP I resident:SPOP, JPL I MOCTA | APPES, INSQB |
| 047262 | [SPACI](routines/047262-SPACI/) | 67 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:COPYB, JMP I resident:SPOP | APPES, FCL2 |
| 047365 | [TSTWP](routines/047365-TSTWP/) | 13 | code or table | asm only | - | WBFBL, WDIRE, WOBJE, WUSER, WXDIR |
| 047402 | [GDIRI](routines/047402-GDIRI/) | 92 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JPL I COMPS, JMP I resident:SPOP | CDDIR, CHBIT, CHPAG, CHUSE, COLUN, CRDIR, CRLDI, CRUSE, DUBIT, DUPAG, DUUSE, FDINA, GMUSI, ICHRE, MUIDI, REGDI, RETDI, RLDIR, RNDIR, SDDIR, SDIUN, SEPOB |
| 047536 | [GNAMI](routines/047536-GNAMI/) | 77 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GNAMT, JPL I COMPS, JMP I resident:SPOP | COLDE |
| 047653 | [GMAIN](routines/047653-GMAIN/) | 35 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GNEXM, JPL I GDIRT, JMP I resident:SPOP | APPES, CHANP, CRFRI, CRUSE, DEENT, DLFRI, GUSAC, LIFRI, NS5DP, RLUSE, SBTPH, SDFIA, SEPOB, SFRIA, UNDIR |
| 047716 | [WDIRE](routines/047716-WDIRE/) | 50 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JPL I CL1DB, JPL I RCBLO, JPL I GDIRA, JPL I COMPS, JPL I resident:COPYB, JPL I WCBLO, JMP I resident:SPOP, JPL I TSTWP | CRUSE, DEPO, GCFIL, GIUSE, GNAEN, RETDI, RLDIR, TAUSE, WOBJE, WUSER |
| 050000 | [NMPIT](routines/050000-NMPIT/) | 21 | code or table | asm only | JPL I RELBU | - |
| 050025 | [GNEXM](routines/050025-GNEXM/) | 60 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JMP I resident:SPOP | CHANP, GMAIN, GMUSI, SBTPH |
| 050121 | [GDDRT](routines/050121-GDDRT/) | 3 | code or table | asm only | - | ALPOF, CRDIR, DEPO, DIRST, DPAGA, GIOBL, GIUSE, GOBJI, GPAGA, GUSEI, PONN, RBFBL, ROBJE, RSPAG, RUSER, TAUSE, WBFBL, WOBJE, WUSER |
| 050124 | [GDIRT](routines/050124-GDIRT/) | 3 | code or table | asm only | - | ADDD, ALBIT, ALPOF, CHDEN, CHNUS, CHUSE, COLDE, COLUN, COMPP, CRDIR, CRUSE, DEABB, DEPO, DIRST, DIRUN, DLUSE, DUDIR, DUUSE, FCL2, FDINA, FDSTA, FOPFN, GDINA, GDIRE, GDIRI, GFILI, GFILN, GIUSE, GMAIN, GMUSI, GNEXM, GNFLA, GOBJI, GSIZE, GUSEI, INPER, LIALL, LSPOQ, NGUSN, NRPIT, PRFIN, RBLOC, RCBLO, REGDI, RGDIN, RLDIR, RNDIR, RNUSE, RSPAG, SAVDI, SBLSZ, SBTPH, SDDIR, SEPOB, SRELD, SSIZE, STDTX, TAUSE, TUSME, USEST, WBLOC, WCBLO, WDIRE, WTAPE |
| 050127 | [PDDRT](routines/050127-PDDRT/) | 3 | code or table | asm only | - | ALPOF, CRDIR, DEPO, DPAGA, GIUSE, TAUSE, WOBJE, WUSER |
| 050132 | [PDIRT](routines/050132-PDIRT/) | 54 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | DEPO, DLMST, REGDI, RLDIR, SDDIR, SSIZE |
| 050220 | [GDNMT](routines/050220-GDNMT/) | 3 | code or table | asm only | - | GSIZE, SMSSI |
| 050223 | [GNAMT](routines/050223-GNAMT/) | 3 | code or table | asm only | - | COLDE, COMPP, CRDIR, DIRST, ENDIR, GDIRE, GNAMI, GNFLA, GSIZE, LIALL, LIMAS, NRPIT, RLDIR, RNDIR, SBLSZ, SSIZE, UNDIR |
| 050226 | [PDNMT](routines/050226-PDNMT/) | 3 | code or table | asm only | - | NRPIT, SMSSI |
| 050231 | [PNAMT](routines/050231-PNAMT/) | 58 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | ICHRE |
| 050323 | [GNFLA](routines/050323-GNFLA/) | 25 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JPL I GNAMT, JMP I resident:SPOP | CDDIR, CHANP, CHBIT, CHDSI, CHNUS, CHOBJ, CHPAG, CHUSE, CLPAS, CRFRI, CRNEW, CROBJ, CRUSE, DLFRI, DLUSE, DROBJ, DWOBJ, ENDIR, FILST, FPUT, GDEFD, GIOBL, GIUSE, GMFKN, GNAEN, GUSAC, JNALL, MFFSC, MUIDI, NS5DP, REENB, REGDI, RETDI, RMVAL, RNUSE, SAVDI, SDDIR, SDIUN, SEPOB, SFLAC, SFRIA, SRELD, STDTX, TAUSE, WDIRS |
| 050354 | [FBFBU](routines/050354-FBFBU/) | 27 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP, JPL I resident:ER126/ERRFA, JPL WBFBL+22 | CHBIT, DUBIT, ICHRE, RBFBL, RLPAG, RSPAG, TPAGF, WBFBL, WBFBU |
| 050407 | [RBFBL](routines/050407-RBFBL/) | 55 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDDRT, JPL I FBFBU, JPL I RCBLO, JPL I resident:COPYB, JPL I RELBU, JMP I resident:SPOP | CHBIT, DUBIT, RLPAG, RSPAG, TPAGF |
| 050476 | [WBFBL](routines/050476-WBFBL/) | 55 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDDRT, JPL I FBFBU, JPL I RCBLO, JPL I resident:COPYB, JPL I WCBLO, JMP I resident:SPOP, JPL I TSTWP | CHBIT, DUBIT, RLPAG, RSPAG, TPAGF, WBFBU |
| 050565 | [WBFBU](routines/050565-WBFBU/) | 34 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRA, JPL I FBFBU, JPL I resident:LOCK/XLOCK, JPL I WBFBL, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | ALNVE, CRDIR, CRNVE, DEPO, DLFIL, DLPAG, EXFIL, FILST, GCFIL, GPADR, ICHRE, MASKE, PION, RINDX, RLDIR, SRELD, WOBJE, WUSER |
| 050627 | [ALPAG](routines/050627-ALPAG/) | 3 | code or table | asm only | - | ALNVE, CRDIR, CRNVE, DEPO, EXFIL, RETDI |
| 050632 | [XRLPA](routines/050632-XRLPA/) | 3 | code or table | asm only | - | - |
| 050635 | [RLPAG](routines/050635-RLPAG/) | 120 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GSIZE, JPL I GDEVB, JPL I SETBL, JPL I WBLOC, JPL I FBFBU, JPL I resident:LOCK/XLOCK, JPL I WBFBL, JPL I RBFBL, JPL I resident:UNLOC/XUNLO, JPL I CL1DB, JMP I resident:SPOP | DELPG, DLOBJ, DLPAG, GPADR, MASKE, WOBJE, WUSER |
| 051025 | [TPAGF](routines/051025-TPAGF/) | 59 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I FBFBU, JPL I resident:LOCK/XLOCK, JPL I WBFBL, JPL I RBFBL, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | ALNVE, CRNVE, DEPO, EXFIL, RETDI |
| 051120 | [RSPAG](routines/051120-RSPAG/) | 155 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I FBFBU, JPL I resident:LOCK/XLOCK, JPL I GDDRT, JMP I TESTP+67, JPL I GDIRT, JPL I GSIZE, JPL I TESTP, JPL I TESTB, JPL I WBFBL, JPL I RBFBL, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | GPAGE, RINDX, WINDX, WOBJE, WUSER |
| 051353 | [TESTB](routines/051353-TESTB/) | 2 | code or table | asm only | - | RSPAG |
| 051355 | [TESTP](routines/051355-TESTP/) | 60 | code or table | asm only | - | RSPAG |
| 051451 | [GP5IX](routines/051451-GP5IX/) | 2 | code or table | asm only | - | GPADR |
| 051453 | [RINDX](routines/051453-RINDX/) | 267 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I RINDX+407, JMP I RINDX+171, JPL I SETBL, JMP I resident:SPOP, JPL I RBLOC, JPL I RELBU, JPL I RSPAG, JPL I WBFBU, JPL I WBLOC, JMP I RINDX+72, JPL I GDEVB, JMP I RINDX+77 | DLPAG, DPAGA, GOBJI, GPADR, GUSEI, ROBJE, RUSER |
| 052066 | [FINDX](routines/052066-FINDX/) | 61 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SETBL, JMP I PRKEY+123, JMP I resident:SPOP | DLPAG, GIOBL, GPADR, GPAGA |
| 052163 | [PRKEY](routines/052163-PRKEY/) | 206 | code or table | asm only | JPL I RBLOC, JMP I PRKEY+301, JPL I RELBU, JMP I FINDX+62, JMP I FINDX+63 | - |
| 052501 | [WINDX](routines/052501-WINDX/) | 230 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I WINDX+162, JPL I RSPAG, JMP I WINDX+327, JPL I GDEVB, JPL I SETBL, JPL I WBLOC, JPL I RBLOC, JPL I resident:COPYB, JMP I resident:SPOP, JPL I RELBU, JMP I WINDX+137, JMP I WINDX+140 | DLPAG, DPAGA, GPADR, MASKE, WBACK, WOBJE, WUSER |
| 053047 | [TUSSY](routines/053047-TUSSY/) | 37 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GSYSI, JMP I resident:SPOP, JPL I GDIRA | BSPRI, CDDIR, CHBIT, CHOBJ, CHPAG, CHUSE, CLPAS, CRDIR, CRUSE, DLMST, DLUSE, DSCON, DUBIT, DUDIR, DUOBJ, DUPAG, DUUSE, ENDIR, ENUSE, FILOG, FILST, GIOBL, GIUSE, GPOOL, LIALL, MFFSC, MSPQE, OPSTR, REGDI, RETDI, RLDIR, RNDIR, RNUSE, SAVDI, SDDIR, SDFIA, SDIUN, SENDS, SIFRI, SMSSI, SNSPC, SPERF, SSFOR, STAPR, STARS, STATX, STMPF, STSPL, TAUSE, TINFI, UNDIR |
| 053114 | [TUSRT](routines/053114-TUSRT/) | 48 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GSYSI, JPL I GMUSI, JMP I FCCLD, JMP I resident:SPOP, JPL I GDIRA | BSPRI, CLRTF, CORTF, CRALF, CURR, DROBJ, DWOBJ, ENUSE, LIRTO, MFFSC, MUIDI, OLDOP, OPRTF, RSPQE, SRELD, STAPR, SUSCN |
| 053174 | [TUSEN](routines/053174-TUSEN/) | 19 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | APPES, CHANP, CRFRI, DEENT, DIRST, DLFRI, ENDIR, GUSAC, LIFRI, NS5DP, RLDIR, RLUSE, SDFIA, SFRIA, UNDIR, USEST |
| 053217 | [RUSPW](routines/053217-RUSPW/) | 20 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I RUSER, JPL I RUSEB, JMP I resident:SPOP | - |
| 053243 | [FUSEB](routines/053243-FUSEB/) | 3 | code or table | asm only | - | ICHRE, INITF, RUSEB, RUSER, SRELD, WUSER |
| 053246 | [RUSER](routines/053246-RUSER/) | 98 | code or table | read | JPL I resident:EMCOM/SPUSH, JPL I FUSEB, JPL I resident:LOCK/XLOCK, JPL I GDDRT, JPL I RINDX, JPL I resident:ER126/ERRFA, JPL I RBLOC, JPL I resident:COPYB, JPL I RELBU, JMP I resident:SPOP, JPL I resident:UNLOC/XUNLO | ALPOF, CHANP, CHDUO, CHUSE, CLPAS, COBJE, CRFRI, CRUSE, CUSED, DATA, DEABB, DEENT, DEPO, DLFRI, DLUSE, DUUSE, ENUSE, FILST, GDEFD, GDFKN, GIOBL, GIUSE, GMFKN, GOBJI, GPAGE, GUSAC, INSUS, JNALL, LBIT, LEAVE, LIFRI, MFFSC, MUIDI, NGUSN, NS5DP, REGDI, RETDI, RLUSE, RMUSF, RMVAL, RNUSE, RUSCN, RUSPW, SBTPH, SDFIA, SFRIA, SHRIN, STARS, TAUSE, USEST |
| 053410 | [WUSER](routines/053410-WUSER/) | 201 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I FUSEB, JPL I resident:ER126/ERRFA, JPL I RSPAG, JMP I WUSER+253, JPL I WBFBU, JPL I GDEVB, JPL I SETBL, JPL I WBLOC, JMP I WUSER+257, JPL I GDDRT, JPL I WINDX, JPL I PDDRT, JPL I WDIRE, JPL I RBLOC, JPL I resident:COPYB, JMP I WUSER+245, JMP I WUSER+212, JPL I CL1DB, JPL I RLPAG, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I TSTWP | ALPOF, CHANP, CHUSE, CLPAS, COBJE, CRFRI, CRUSE, CUSED, DEENT, DEPO, DLFRI, ENUSE, GIOBL, GIUSE, INSUS, JNALL, RETDI, RLUSE, RMUSF, RMVAL, RNUSE, RUSCN, SBTPH, SDFIA, SFRIA, TAUSE |
| 053721 | [RUSEB](routines/053721-RUSEB/) | 15 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I FUSEB, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | ALPOF, CHANP, CHDUO, COBJE, CRFRI, CRUSE, CUSED, DATA, DEABB, DEPO, DLFRI, DLUSE, DUUSE, ENUSE, FILST, GDEFD, GIOBL, GMFKN, GOBJI, GPAGE, GUSAC, INSUS, JNALL, LEAVE, LIFRI, MFFSC, MUIDI, NGUSN, NS5DP, REGDI, RETDI, RMUSF, RMVAL, RNUSE, RUSPW, SBTPH, SFRIA, SHRIN, STARS, TAUSE, USEST |
| 053740 | [GUSEI](routines/053740-GUSEI/) | 32 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JPL I GDDRT, JPL I RINDX | CHANP, CHNUS, COLUN, CRFRI, CRUSE, DLFRI, GDEFD, GMUSI, MUIDI, NS5DP, RETDI, RNUSE, SEPOB, SFRIA, VERSI |
| 054000 | [NX5DP](routines/054000-NX5DP/) | 88 | code or table | asm only | JPL I RBLOC, JPL I COMPS, JPL I RELBU, JMP I resident:SPOP | - |
| 054130 | [GMFKN](routines/054130-GMFKN/) | 128 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRA, JPL I GNFLA, JPL I RUSER, JPL I RUSEB, JPL I resident:COPYB, JPL I GMUSI, JMP I resident:SPOP | DROBJ, DWOBJ, MFFSC, MUIDI, SEPOB |
| 054330 | [SDATA](routines/054330-SDATA/) | 9 | code or table | asm only | - | - |
| 054341 | [GDFKN](routines/054341-GDFKN/) | 31 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRA, JPL I RUSER | ENUSE, FDINA, SEPOB |
| 054400 | [DATA](routines/054400-DATA/) | 52 | code or table | asm only | JPL I RUSEB, JPL I GDIRA, JPL I RUSER | AREST |
| 054464 | [ENTER](routines/054464-ENTER/) | 35 | code or table | asm only | JPL I GDIRA, JMP I resident:SPOP | - |
| 054527 | [GMUSI](routines/054527-GMUSI/) | 61 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SEPST, JPL I GETCH, JPL I GDIRI, JPL I GDIRT, JPL I GUSEI, JPL I GNEXM, JMP I resident:SPOP | BSPRI, COBJE, COLUN, CRFRI, CRUSE, DROBJ, DWOBJ, ENUSE, FDINA, FILST, GMFKN, GSYSI, MFFSC, MUIDI, RNUSE, SENDS, SEPOB, SNSPC, SSDIS, STAPR, SUSCN, TUSRT |
| 054624 | [LEAVE](routines/054624-LEAVE/) | 64 | code or table | asm only | JPL I GUSEN, JPL I RUSER, JPL I COMPS, JPL I RUSEB | - |
| 054724 | [ISTCK](routines/054724-ISTCK/) | 13 | code or table | asm only | - | - |
| 054741 | [COLUN](routines/054741-COLUN/) | 103 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I SEPST, JPL I resident:LOCK/XLOCK, JPL I GETCH, JPL I GMUSI, JPL I resident:UNLOC/XUNLO, JPL I GDIRI, JPL I GDIRT, JPL I GUSEI, JMP I resident:SPOP | CHOBJ, CLPAS, DLUSE, DUOBJ, GIOBL, GIUSE, RNUSE, TAUSE |
| 055110 | [MINBT](routines/055110-MINBT/) | 1 | code or table | asm only | - | - |
| 055111 | [GUSEN](routines/055111-GUSEN/) | 2 | code or table | asm only | - | APPES, CHANP, COBJE, CRUSE, DROBJ, DWOBJ, FILST, GDEFD, GUSNA, INSQB, LEAVE, LIFRI, LIRTO, LSTFI, MFFSC, MUIDI, NS5DP, RESFI, RETDI, RNUSE, SEPOB, VERSI, WHEFI |
| 055113 | [NGUSN](routines/055113-NGUSN/) | 45 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JPL I RUSER, JPL I COPYS, JPL I RUSEB | DEPO, LSFN |
| 055170 | [MOUTB](routines/055170-MOUTB/) | 14 | code or table | asm only | JMP I resident:SPOP | - |
| 055206 | [CUSED](routines/055206-CUSED/) | 45 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I RUSER, JPL I RUSEB, JPL I WUSER, JMP I resident:SPOP | ALNVE, CRNVE, DELPG, DLOBJ, EXFIL, FCL2, GPADR, GPAGE, MASKE, RETDI, VERSI, WOBJE |
| 055263 | [GDEFD](routines/055263-GDEFD/) | 87 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GUSEN, JPL I GNFLA, JPL I GUSEI, JPL I RUSER, JPL I RUSEB, JMP I resident:SPOP | ENUSE, FDINA, SEPOB |
| 055412 | [GUSAC](routines/055412-GUSAC/) | 86 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSEN, JPL I GMAIN, JPL I RUSER, JPL I GNFLA, JPL I RUSEB, JMP I resident:SPOP | CRNEW, CROBJ |
| 055540 | [GSYSI](routines/055540-GSYSI/) | 19 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GMUSI, JMP I resident:SPOP | GFILI, SUSCN, TUSRT, TUSSY |
| 055563 | [FOBJB](routines/055563-FOBJB/) | 3 | code or table | asm only | - | ICHRE, INITF, ROBJB, ROBJE, SRELD, WOBJE |
| 055566 | [ROBJE](routines/055566-ROBJE/) | 114 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I FOBJB, JPL I resident:LOCK/XLOCK, JPL I GDDRT, JPL I RINDX, JPL I RBLOC, JPL I resident:COPYB, JPL I RELBU, JMP I resident:SPOP, JPL I resident:UNLOC/XUNLO | ALNVE, CHIGV, CHOBJ, COBJE, CPFIL, CPUST, CRNVE, DEPO, DLOBJ, DPAGA, DROBJ, DUOBJ, DWOBJ, EXFIL, FCL2, FCON, FFILE, FFMCH, FILST, FOPFN, FPERI, GFILN, GNEXV, GPADR, GPAGA, GPAGE, GPREV, GTYPR, INPER, INSQB, LIRTO, LSFN, LSTFI, MFFSC, NS5DP, PRFIN, RELFI, RESFI, RETDI, RNFIL, SBTPH, SETPO, SFLAC, SHRIN, SOFT, SPERF, STARS, STMPF, VERSI, WHEFI |
| 055750 | [WOBJE](routines/055750-WOBJE/) | 223 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I FOBJB, JPL I resident:ER126/ERRFA, JPL I CUSED, JMP I WOBJE+306, JPL I RSPAG, JMP I WOBJE+312, JPL I WBFBU, JPL I GDEVB, JPL I SETBL, JPL I WBLOC, JPL I GDDRT, JPL I WINDX, JPL I PDDRT, JPL I WDIRE, JPL I RBLOC, JPL I resident:COPYB, JMP I WOBJE+300, JPL I CL1DB, JPL I RLPAG, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I TSTWP | ALNVE, CHIGV, CHOBJ, COBJE, CRNVE, DEPO, DLOBJ, DPAGA, DWOBJ, EXFIL, FCL2, FFILE, GPADR, GPAGE, MFFSC, RELFI, RESFI, RETDI, RNFIL, SBTPH, SFLAC, SOFT, SPERF, STARS, STMPF, TER20, TSPON |
| 056307 | [ROBJB](routines/056307-ROBJB/) | 15 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I FOBJB, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | CHIGV, COBJE, CPFIL, CPUST, DEPO, DLOBJ, DPAGA, DROBJ, DUOBJ, DWOBJ, EXFIL, FCL2, FCON, FFILE, FFMCH, FILST, FOPFN, FPERI, GFILN, GNEXV, GPAGA, GPAGE, GPREV, GTYPR, INPER, INSQB, LIRTO, LSTFI, MFFSC, NS5DP, PRFIN, RELFI, RESFI, RETDI, RNFIL, SBTPH, SETPO, SHRIN, SPERF, STMPF, TER20, WHEFI |
| 056326 | [GOBJI](routines/056326-GOBJI/) | 187 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JMP I GOBJI+271, JPL I RUSER, JPL I RUSEB, JMP I GOBJI+250, JPL I GDDRT, JPL I RINDX, JMP I GOBJI+225, JPL I RBLOC, JPL I COMPS, JPL I GETCH, JPL I TSTPR, JPL I RELBU, JMP I GOBJI+25, JMP I resident:SPOP | CRNEW, GFILI, NIPIT, RETDI, RNFIL |
| 056621 | [TSTPR](routines/056621-TSTPR/) | 20 | code or table | asm only | JPL I COMPS | GOBJI |
| 056645 | [SEPOB](routines/056645-SEPOB/) | 214 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SEPPA, JMP I SEPOB+310, JPL I SEPST, JPL I resident:LOCK/XLOCK, JPL I GETCH, JPL I GDIRI, JMP I SEPOB+304, JPL I GDIRT, JPL I resident:UNLOC/XUNLO, JPL I GMAIN, JPL I GUSEN, JPL I GUSEI, JPL I GMUSI, JPL I GDFKN, JPL I GNFLA, JPL I GMFKN, JMP I resident:SPOP, JPL I GDEFD | CRNEW, CROBJ, FILST, GFILI, MFFSC |
| 057173 | [GFILI](routines/057173-GFILI/) | 202 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SEPOB, JMP I GFILI+201, JPL I GETCH, JPL I SEPFS, JMP I GFILI+203, JPL I GOBJI, JMP I GFILI+212, JPL I GVERS, JPL I GNEXV, JMP I resident:SPOP, JPL I GDIRT, JPL I resident:UNLOC/XUNLO, JPL I GSYSI, JPL I resident:LOCK/XLOCK, JMP I GFILI+74 | CPUST, DEABB, DLFIL, EXFIL, FOPFN, GCFIL, INPER, PRFIN, RELFI, RESFI, RNFIL, SFLAC, VERSI, WHEFI |
| 057505 | [DIRUN](routines/057505-DIRUN/) | 18 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JPL I resident:ER126/ERRFA, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 057527 | [GPREV](routines/057527-GPREV/) | 32 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I ROBJE, JPL I ROBJB, JMP I resident:SPOP | FCL2, FFMCH, FILST, GFILN, LIRTO, LSFN, LSTFI, RETDI, SPERF |
| 057567 | [GNEXV](routines/057567-GNEXV/) | 32 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I ROBJE, JPL I ROBJB, JMP I resident:SPOP | ALNVE, CRNEW, CRNVE, DLFIL, EXFIL, FCL2, FFILE, FOPFN, GFILI, SFLAC, SPERF, STMPF, WHEFI |
| 057627 | [GVERS](routines/057627-GVERS/) | 98 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GETCH, JMP I resident:SPOP | CRNEW, FILST, GFILI, MFFSC, NIPIT |
| 057771 | [GFIAC](routines/057771-GFIAC/) | 7 | code or table | asm only | JPL I resident:EMCOM/SPUSH | DEABB, DLFIL, DROBJ, DWOBJ, EXFIL, FFILE, FFMCH, FILST, MFFSC, RNFIL, SFLAC, SPERF, STMPF |
| 060000 | [NS5DP](routines/060000-NS5DP/) | 103 | code or table | asm only | JPL I ROBJE, JPL I ROBJB, JPL I GNFLA, JPL I GMAIN, JPL I TUSEN, JPL I GUSEN, JPL I GUSEI, JPL I RUSER, JPL I RUSEB, JMP I resident:SPOP | - |
| 060147 | [DLSPA](routines/060147-DLSPA/) | 2 | code or table | asm only | - | FCL2, SHRIN |
| 060151 | [DLPAG](routines/060151-DLPAG/) | 279 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I DLPAG+357, JPL I FINDX, JMP I DLPAG+375, JMP I DLPAG+407, JPL I RLPAG, JPL I GDEVB, JPL I SETBL, JPL I WBLOC, JPL I WINDX, JPL I WBFBU, JPL I RINDX, JMP I DLPAG+24, JMP I resident:SPOP, JMP I DLPAG+214 | DLOBJ, VERSI |
| 060600 | [GFILN](routines/060600-GFILN/) | 150 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JMP I GFILN+214, JPL I ROBJE, JPL I ROBJB, JPL I GETCH, JPL I PUTCH, JPL I GPREV, JMP I resident:SPOP | DEABB, DEABF, FFMCH, FILST, INSQB, WHEFI |
| 061026 | [XDEAB](routines/061026-XDEAB/) | 14 | code or table | asm only | JPL I resident:EMCOM/SPUSH | MGFNA |
| 061044 | [MDEAB](routines/061044-MDEAB/) | 11 | code or table | asm only | JPL I resident:EMCOM/SPUSH | APPES, DEABF |
| 061057 | [IDEAB](routines/061057-IDEAB/) | 10 | code or table | asm only | JPL I resident:EMCOM/SPUSH | INSQB |
| 061071 | [SDEAB](routines/061071-SDEAB/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | DELES, FFILI, HEAPR, MSPQE, SNSPC |
| 061101 | [DEABB](routines/061101-DEABB/) | 232 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I REMCH, JMP I DEABB+272, JPL I GFILI, JMP I DEABB+266, JPL I GFIAC, JMP I DEABB+270, JPL I PUTCH, JPL I GDIRA, JPL I GETCH, JPL I RUSER, JPL I RUSEB, JPL I GFILN, JPL I GDIRT, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I resident:FILUS, JMP I DEABB+22, JPL I COPYS | PRFIN, STARS |
| 061451 | [REMCH](routines/061451-REMCH/) | 25 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GETCH, JMP I resident:SPOP | ALNVE, APPES, COPFI, CRNVE, DEABB, DLFIL, EXFIL, FCON, FDINA, FILST, FOPFN, FORFN, HEAPR, MFFSC, MUIDI, OLDOP, PRFIN, RNFIL, SEPUS, SPERF, STMPF |
| 061502 | [COBJE](routines/061502-COBJE/) | 155 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GUSEN, JPL I RUSER, JPL I RUSEB, JPL I GMUSI, JPL I ROBJE, JPL I ROBJB, JPL I SETBL, JPL I COPYS, JPL I GDATE, JPL I WOBJE, JPL I WUSER, JMP I resident:SPOP | NIPIT, RETDI |
| 061735 | [SHRIN](routines/061735-SHRIN/) | 84 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I RUSER, JPL I RUSEB, JPL I ROBJE, JPL I ROBJB, JPL I DLSPA, JMP I resident:SPOP | FCL2 |
| 062061 | [JNALL](routines/062061-JNALL/) | 85 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GNFLA, JPL I RUSER, JPL I resident:COPYB, JPL I WUSER, JPL I CHNUS, JPL I RUSEB, JMP I resident:SPOP, JPL I RMUSF | SBTPH |
| 062206 | [CHNUS](routines/062206-CHNUS/) | 70 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JPL I GNFLA, JPL I GUSEI, JPL I INSUS, JMP I resident:SPOP | CRUSE, JNALL, RMVAL, RNUSE |
| 062314 | [INSUS](routines/062314-INSUS/) | 162 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I INSUS+231, JPL I RUSER, JMP I INSUS+234, JPL I RUSEB, JPL I WUSER, JMP I resident:SPOP | CHNUS, RETDI |
| 062556 | [RMVAL](routines/062556-RMVAL/) | 80 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GNFLA, JPL I RMUSF, JMP I resident:SPOP, JPL I RUSER, JPL I resident:COPYB, JPL I WUSER, JPL I CHNUS, JPL I RUSEB | RLDIR |
| 062676 | [RMUSF](routines/062676-RMUSF/) | 84 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I RUSER, JPL I WUSER, JMP I resident:SPOP, JPL I RUSEB | ALPOF, JNALL, RMVAL, RNUSE |
| 063022 | [CPUST](routines/063022-CPUST/) | 185 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I CPUST+245, JMP I CPUST+243, JPL I GFILI, JMP I CPUST+255, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JPL I ROBJE, JPL I ROBJB, JPL I RBLOC, JPL I RELBU, JPL I SUCPB, JMP I resident:SPOP | - |
| 063313 | [CNEWV](routines/063313-CNEWV/) | 2 | code or table | asm only | - | CRNEW, NIPIT, RETDI |
| 063315 | [CHIGV](routines/063315-CHIGV/) | 265 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I ROBJE, JMP I CHIGV+317, JPL I ROBJB, JPL I resident:ER126/ERRFA, JPL I COPYS, JPL I WOBJE, JPL I SETBL, JPL I GDATE, JPL I GDIRA, JMP I resident:SPOP | CRNEW |
| 063726 | [CROBJ](routines/063726-CROBJ/) | 42 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SEPOB, JPL I GUSAC, JPL I GNFLA | ALNVE, CRNVE, GCFIL |
| 064000 | [NIPIT](routines/064000-NIPIT/) | 102 | code or table | asm only | JPL I SEPFS, JPL I GVERS, JPL I GETCH, JPL I DLPAR, JPL I GOBJI, JPL I COBJE, JPL I CNEWV, JMP I resident:SPOP, JPL I GDIRA, JPL I resident:UNLOC/XUNLO | - |
| 064146 | [DLOBJ](routines/064146-DLOBJ/) | 162 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I ROBJE, JMP I DLOBJ+234, JPL I ROBJB, JPL I SETBL, JPL I WOBJE, JPL I DLPAG, JPL I CUSED, JPL I RLPAG, JMP I resident:SPOP | ALNVE, CRNVE, DLFIL, FILST |
| 064410 | [CRNEW](routines/064410-CRNEW/) | 176 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SEPOB, JMP I CRNEW+231, JPL I SEPFS, JMP I CRNEW+233, JPL I GVERS, JPL I GETCH, JPL I GOBJI, JPL I GUSAC, JPL I GNFLA, JPL I GNEXV, JPL I CNEWV, JPL I CHIGV, JMP I resident:SPOP, JPL I GDIRA, JPL I resident:UNLOC/XUNLO | ALNVE, CRNVE, GCFIL |
| 064670 | [GCFIL](routines/064670-GCFIL/) | 172 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GETCH, JMP I GCFIL+231, JPL I PUTCH, JPL I CROBJ, JPL I CRNEW, JPL I GFILI, JPL I WBFBU, JPL I WDIRE, JMP I resident:SPOP, JPL I GDIRA, JPL I resident:UNLOC/XUNLO | FFILE, SPERF, STMPF |
| 065144 | [FFILE](routines/065144-FFILE/) | 470 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GCFIL, JMP I FFILE+670, JMP I FFILE+672, JPL I ROBJE, JPL I WOBJE, JPL I ROBJB, JPL I GFIAC, JPL I GNEXV, JMP I FFILE+46, JPL I resident:ER126/ERRFA, JPL I SDATF, JMP I FFILE+676, JPL I CDATF, JMP I resident:SPOP, JPL I GDIRA, JPL I resident:UNLOC/XUNLO | FCON |
| 066072 | [FOFT](routines/066072-FOFT/) | 25 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GBUF, JPL I SETBL, JMP I resident:SPOP | FCON, SOFT |
| 066123 | [SOFT](routines/066123-SOFT/) | 249 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CHDAV, JMP I TER20+152, JPL I FOFT, JPL I ROBJE, JMP I TER20+170, JPL I GDIRA, JPL I GNAMA, JPL I resident:LOGPH, JPL I RBUF, JPL I WOBJE, JMP I TER20+147, JMP I TER20+154, JPL I SDATF, JMP I TER20+15, JPL I GBUFS, JPL I REBUF, JPL I TER20 | FCON, OFRND |
| 066514 | [TER20](routines/066514-TER20/) | 145 | code or table | asm only | JMP I TER20+170, JPL I GDATE, JPL I WOBJE, JPL I GDIRA, JMP I resident:SPOP, JPL I RBUF, JPL I ROBJB | SOFT |
| 066735 | [OFRND](routines/066735-OFRND/) | 37 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SOFT, JMP I resident:SPOP | RETDI |
| 067002 | [FCON](routines/067002-FCON/) | 268 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I FCON+352, JPL I REMCH, JPL I FOFT, JPL I RBUF, JPL I COPYS, JPL I PUTCH, JPL I resident:FILUS, JMP I FCON+412, JPL I GBUFS, JMP I TST22+4, JPL I REBUF, JPL I TST22, JMP I FCON+333, JPL I FFILE, JMP I FCON+410, JPL I ROBJE, JPL I ROBJB, JPL I SOFT, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JMP I FCON+46 | CONNF, FOPEN, XFCNN |
| 067416 | [TST22](routines/067416-TST22/) | 12 | code or table | asm only | JPL I FCLOS | FCON |
| 067432 | [FOPEN](routines/067432-FOPEN/) | 96 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I FCON, JMP I resident:SPOP | COLFI, COPFI, OLDOP, OPENF, OPSCR, XFPEN |
| 067572 | [SPCLO](routines/067572-SPCLO/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | - |
| 067602 | [XFCLO](routines/067602-XFCLO/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | CLOFI |
| 067612 | [FCLOS](routines/067612-FCLOS/) | 84 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CHECP, JPL I FCL1, JMP I FCL2+1244, JMP I resident:SPOP | CLOFI, CLOSF, CLOUT, CLRTF, COPFI, OPSCR, RETDI, RLUSE, TST22 |
| 067736 | [CHECP](routines/067736-CHECP/) | 28 | code or table | asm only | JPL I resident:LOGPH | FCLOS |
| 067772 | [FCL1](routines/067772-FCL1/) | 96 | code or table | asm only | JPL I WRBUF, JPL I resident:FILUS, JPL I RBUF, JPL I FCL2 | FCLOS |
| 070132 | [FCL2](routines/070132-FCL2/) | 689 | code or table | asm only | JPL I GDIRT, JMP I FCL2+1244, JMP I FCL2+211, JPL I STDUO, JPL I ROBJE, JPL I resident:LOCK/XLOCK, JMP I FCL2+1207, JPL I ROBJB, JMP I FCL2+1240, JPL I CDATF, JPL I WRBUF, JPL I WBACK, JPL I RBUF, JMP I FCL2+1103, JPL I DLSPA, JPL I CUSED, JPL I resident:UNLOC/XUNLO, JMP I FCL2+663, JPL I INSQB, JMP I FCL2+1234, JPL I USCPS, JPL I COPYS, JPL I SPACI, JPL I FINDQ, JPL I APPEQ, JPL I SHRIN, JPL I GPREV, JPL I GNEXV, JPL I WOBJE, JPL I GDIRA, JMP I FCLOS+77 | FCL1 |
| 071413 | [STDUO](routines/071413-STDUO/) | 6 | code or table | asm only | - | CPFIL, DROBJ, FCL2, GPADR, GPAGE, GTYPR, INSQB, MGFNA, SETPO |
| 071421 | [GBUF](routines/071421-GBUF/) | 2 | code or table | asm only | - | FOFT, SSPR1 |
| 071423 | [GBUFS](routines/071423-GBUFS/) | 230 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I GBUFS+307, JPL I RBUF, JPL I WRBUF, JMP I resident:SPOP | FCON, SOFT |
| 071771 | [RBUF](routines/071771-RBUF/) | 19 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | FCL1, FCL2, FCON, GBUFS, SOFT, SSPR1, TER20 |
| 072014 | [RBYTE](routines/072014-RBYTE/) | 2 | code or table | asm only | - | REABT |
| 072016 | [RMAXB](routines/072016-RMAXB/) | 44 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JMP I resident:SPOP | RMAX |
| 072072 | [SBLOP](routines/072072-SBLOP/) | 55 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JPL I ATMUL, JPL I SBYTE, JMP I resident:SPOP | SBLOC, SETBC |
| 072161 | [DOPSC](routines/072161-DOPSC/) | 2 | code or table | asm only | - | - |
| 072163 | [OPSCR](routines/072163-OPSCR/) | 118 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOCK/XLOCK, JPL I MENSY, JPL I resident:UNLOC/XUNLO, JPL I FOPEN, JPL I resident:LOGPH, JPL I resident:ER126/ERRFA, JPL I FCLOS, JPL I DECTS, JMP I resident:SPOP | OLDOP, OPENS |
| 072351 | [SBLSZ](routines/072351-SBLSZ/) | 76 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JPL I resident:FILUS, JPL I GDIRT, JPL I GNAMT, JMP I resident:SPOP | COPFI, SBLOS, SBSIZ |
| 072465 | [SETPO](routines/072465-SETPO/) | 91 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I STDUO, JPL I ROBJE, JPL I ROBJB, JPL I resident:LOGPH, JMP I resident:SPOP | CLOFI, SPERO |
| 072620 | [SMAXB](routines/072620-SMAXB/) | 2 | code or table | asm only | - | SMAX |
| 072622 | [SBYTE](routines/072622-SBYTE/) | 176 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JMP I SBYTE+254, JPL I resident:FILUS, JMP I SBYTE+253, JPL I WRBUF, JPL I REBUF, JMP I resident:SPOP | SBLOP, SBYTP, SETBY |
| 073102 | [CPFIL](routines/073102-CPFIL/) | 446 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JMP I ACLEA+74, JPL I EULOC, JMP I ACLEA+76, JPL I FERRO, JMP I ACLEA+65, JPL I STDUO, JPL I ROBJE, JPL I ROBJB, JPL I resident:FILUS, JPL I GPREA, JPL I GPADR, JPL I RBLOC, JPL I CL1DB, JPL I COMPP, JPL I resident:LOCK/XLOCK, JPL I resident:UNLOC/XUNLO, JPL I WBLOC, JPL I FPUT, JPL I FGET, JPL I DMULT, JPL I resident:M1MEX/MTOMA, JPL I resident:DBTRA, JPL I resident:COPYB, JMP I ACLEA+70, JPL I RELBU | COPFI, RETDI |
| 074000 | [NDTPI](routines/074000-NDTPI/) | 127 | code or table | asm only | JMP I ACLEA+74, JPL I DMULT, JPL I resident:FILUS, JPL I GPADR, JPL I GDEVB, JPL I resident:M1MEX/MTOMA, JPL I resident:DBTRA, JPL I resident:COPYB, JPL I WBLOC, JPL I EULOC, JMP I ACLEA+65 | - |
| 074177 | [ACLEA](routines/074177-ACLEA/) | 79 | code or table | asm only | JPL I DMULT, JPL I resident:FILUS, JPL I EULOC, JMP I ACLEA+65, JMP I ACLEA+74, JMP I resident:SPOP, JPL I RELBU | - |
| 074316 | [INSQB](routines/074316-INSQB/) | 85 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I STDUO, JPL I GFILN, JPL I IDEAB, JPL I ROBJE, JPL I ROBJB, JPL I GUSEN, JPL I GNAMR, JPL I GETCH, JMP I resident:SPOP | FCL2, GPAGE |
| 074443 | [GPUPI](routines/074443-GPUPI/) | 37 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JMP I GPADR+1056 | - |
| 074510 | [DFPAG](routines/074510-DFPAG/) | 3 | code or table | asm only | - | COPAG, GPADR |
| 074513 | [GPCOP](routines/074513-GPCOP/) | 3 | code or table | asm only | - | COPAG, DELPG |
| 074516 | [GPREA](routines/074516-GPREA/) | 3 | code or table | asm only | - | CPFIL, PCRMA, RSSPG |
| 074521 | [GPADR](routines/074521-GPADR/) | 698 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:ER126/ERRFA, JMP I GPADR+1056, JMP I GPADR+1034, JPL I GDIRA, JMP I GPADR+374, JMP I GPADR+412, JPL I resident:LOCK/XLOCK, JPL I WBACK, JMP I GPADR+1042, JPL I GP5IX, JMP I GPADR+1036, JPL I RINDX, JMP I GPADR+1050, JPL I resident:UNLOC/XUNLO, JPL I RLPAG, JPL I CUSED, JMP I GPADR+1033, JMP I GPADR+1122, JPL I GPAGE, JPL I WINDX, JPL I WBFBU, JPL I STDUO, JPL I ROBJE, JPL I WOBJE, JMP I resident:SPOP, JPL I DFPAG, JPL I FINDX | COPAG, CPFIL, FPUT, FWRT, NDTPI, REBUF, WRBUF |
| 076013 | [WBACK](routines/076013-WBACK/) | 20 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I WINDX | FCL2, GPADR, GPAGE, MFFSC |
| 076037 | [MASKE](routines/076037-MASKE/) | 102 | code or table | asm only | JPL I CUSED, JPL I resident:LOCK/XLOCK, JPL I resident:UNLOC/XUNLO, JPL I WBFBU, JMP I resident:SPOP, JPL I RLPAG, JPL I WINDX | - |
| 076205 | [GPAGE](routines/076205-GPAGE/) | 379 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I GPAGE+534, JMP I GPAGE+444, JPL I resident:LOCK/XLOCK, JPL I RUSER, JPL I RUSEB, JPL I WBACK, JMP I GPAGE+551, JMP I GPAGE+556, JPL I STDUO, JPL I ROBJE, JPL I WOBJE, JPL I RESST, JPL I INSQB, JMP I GPAGE+545, JPL I ROBJB, JPL I FINDQ, JPL I APPEQ, JPL I resident:UNLOC/XUNLO, JPL I GDIRA, JPL I EULOC, JMP I GPAGE+17, JPL I resident:LOGPH, JPL I CTOWQ, JPL I CUSED, JPL I RSPAG, JMP I resident:SPOP | GPADR |
| 077000 | [REBUF](routines/077000-REBUF/) | 152 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:FILUS, JMP I REBUF+214, JPL I resident:M1MEX/MTOMA, JPL I resident:ER126/ERRFA, JPL I resident:FLYTT, JPL I GPADR, JPL I RBLOC, JPL I RELBU, JMP I resident:SPOP | FCON, FGET, FPUT, SBYTE, SOFT |
| 077230 | [WRBUF](routines/077230-WRBUF/) | 202 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I WRBUF+275, JPL I resident:M1MEX/MTOMA, JPL I resident:ER126/ERRFA, JPL I resident:FLYTT, JPL I resident:FILUS, JMP I WRBUF+300, JPL I GPADR, JPL I RBLOC, JPL I GDEVB, JPL I WBLOC, JMP I resident:SPOP | FCL1, FCL2, FGET, FPUT, GBUFS, SBYTE |
| 077542 | [FREA](routines/077542-FREA/) | 150 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:CHLAM, JPL I resident:CHLIM, JMP I PCRMA+116, JPL I G3BUF, JMP I PCRMA+117, JPL I R3BUF, JPL I resident:ER126/ERRFA, JMP I resident:SPOP, JPL I resident:FILUS, JMP I PCRMA+121, JPL I resident:M1MEX/MTOMA, JPL I resident:DBTRA, JPL I resident:COPYB | WDISK, WFILE, WPAGE |
| 077770 | [RNGCL](routines/077770-RNGCL/) | 7 | code or table | asm only | JPL I RSCAL, JPL I resident:DBTRA, JPL I resident:COPYB | - |
| 077777 | [PCRMA](routines/077777-PCRMA/) | 89 | code or table | asm only | JPL I SVCAL, JMP I PCRMA+67, JPL I GPREA, JPL I RBLOC, JPL I RSCAL, JPL I resident:DBTRA, JPL I resident:COPYB, JPL I RELBU, JMP I FREA+104, JMP I FREA+133, JPL I R3BUF, JPL I resident:ER126/ERRFA | - |
| 100130 | [FWRT](routines/100130-FWRT/) | 286 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:CHLAM, JPL I resident:CHRLI, JMP I FWRT+423, JPL I G3BUF, JMP I FWRT+424, JPL I R3BUF, JPL I resident:ER126/ERRFA, JMP I resident:SPOP, JPL I RSCAL, JPL I resident:DBTRA, JPL I resident:COPYB, JPL I SVCAL, JPL I resident:M1MEX/MTOMA, JPL I resident:FILUS, JPL I GPADR, JPL I GDEVB, JPL I RBLOC, JPL I WBLOC, JMP I FWRT+104, JMP I FWRT+160 | WDISK, WFILE, WPAGE |
| 100566 | [FDREA](routines/100566-FDREA/) | 2 | code or table | asm only | - | WFILE |
| 100570 | [FDWRT](routines/100570-FDWRT/) | 171 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRA, JPL I GNAMA, JMP I FDWRT+236, JPL I DMULT, JPL I ATMUL, JPL I CHSGM, JPL I COMPP, JMP I resident:SPOP | WFILE |
| 101043 | [FOPTB](routines/101043-FOPTB/) | 45 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | DROBJ, GUIOI |
| 101120 | [INCTS](routines/101120-INCTS/) | 7 | code or table | asm only | JPL I resident:EMCOM/SPUSH | RUSCN, SUSCN |
| 101127 | [DECTS](routines/101127-DECTS/) | 40 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRA, JPL I resident:LOCK/XLOCK, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | CRALF, OLDOP, OPSCR, RUSCN, SUSCN |
| 101177 | [INENT](routines/101177-INENT/) | 2 | code or table | asm only | - | SUSCN |
| 101201 | [DEENT](routines/101201-DEENT/) | 66 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSEN, JPL I resident:LOCK/XLOCK, JPL I GMAIN, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JPL I RUSER, JPL I WUSER, JMP I resident:SPOP | RUSCN, SUSCN |
| 101303 | [CHDUO](routines/101303-CHDUO/) | 54 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRA, JPL I RUSER, JPL I RUSEB, JMP I resident:SPOP | DEABF, DROBJ, DWOBJ, MFFSC |
| 101371 | [XCSGM](routines/101371-XCSGM/) | 2 | code or table | asm only | - | - |
| 101373 | [CHSGM](routines/101373-CHSGM/) | 46 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I TSEGN+43, JPL I resident:CHLAM, JPL I TSEGN | FDWRT, PIKEY, WDPAG, WFILE |
| 101451 | [TSEGN](routines/101451-TSEGN/) | 54 | code or table | asm only | JMP I TSEGN+44, JPL I GPHPA, JMP I resident:SPOP | CHSGM |
| 101537 | [CHLDN](routines/101537-CHLDN/) | 104 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JMP I resident:SPOP | COPAG |
| 101707 | [RPAGE](routines/101707-RPAGE/) | 2 | code or table | asm only | - | - |
| 101711 | [WPAGE](routines/101711-WPAGE/) | 72 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JPL I ATMUL, JPL I FWRT, JPL I FREA, JMP I resident:SPOP | - |
| 102021 | [RDISK](routines/102021-RDISK/) | 2 | code or table | asm only | - | - |
| 102023 | [WDISK](routines/102023-WDISK/) | 69 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I ATMUL, JPL I FWRT, JPL I FREA, JMP I resident:SPOP | - |
| 102130 | [RFILE](routines/102130-RFILE/) | 2 | code or table | asm only | - | - |
| 102132 | [WFILE](routines/102132-WFILE/) | 245 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JMP I WFILE+344, JPL I ATMUL, JPL I CLRDB, JPL I CHSGM, JPL I FDWRT, JPL I FWRT, JPL I FDREA, JPL I FREA, JPL I resident:GAPIT/MTIM2, JPL I RSCAL, JPL I resident:DALTO/UCACH, JPL I resident:ALTOF/SINAL, JPL I SVCAL, JMP I resident:SPOP | - |
| 102517 | [FGET](routines/102517-FGET/) | 70 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JPL I WRBUF, JPL I REBUF, JMP I resident:SPOP | CPFIL |
| 102625 | [FPUT](routines/102625-FPUT/) | 129 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JPL I resident:DFXER/XGTDF, JPL I GNFLA, JPL I WRBUF, JPL I GPADR, JPL I REBUF, JMP I resident:SPOP | CPFIL |
| 103026 | [DOPEN](routines/103026-DOPEN/) | 3 | code or table | asm only | - | - |
| 103031 | [SCROP](routines/103031-SCROP/) | 3 | code or table | asm only | - | - |
| 103034 | [OPFIL](routines/103034-OPFIL/) | 3 | code or table | asm only | - | - |
| 103037 | [OLDOP](routines/103037-OLDOP/) | 201 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I USCPB, JMP I OLDOP+254, JPL I USCPS, JPL I PUTCH, JPL I EULOC, JPL I STRNG, JPL I FLPAR, JPL I REMCH, JPL I TUSRT, JPL I SEPUS, JPL I resident:LOCK/XLOCK, JPL I MENSY, JPL I resident:UNLOC/XUNLO, JPL I DECTS, JPL I CPTYP, JPL I OPSCR, JPL I FOPEN, JMP I resident:SPOP | - |
| 103350 | [BCLOS](routines/103350-BCLOS/) | 3 | code or table | asm only | - | - |
| 103353 | [SPERM](routines/103353-SPERM/) | 2 | code or table | asm only | - | - |
| 103355 | [CLOFI](routines/103355-CLOFI/) | 34 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SETPO, JPL I XFCLO, JPL I FCLOS, JMP I resident:SPOP | - |
| 103417 | [SETUP](routines/103417-SETUP/) | 36 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SUCPB, JMP I resident:SPOP | - |
| 103463 | [WCI](routines/103463-WCI/) | 79 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I USCPB, JMP I resident:SPOP, JPL I SUCPB | - |
| 103602 | [SETW](routines/103602-SETW/) | 68 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I USCPB, JPL I SUCPB, JMP I resident:SPOP | - |
| 103706 | [SMAX](routines/103706-SMAX/) | 10 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SMAXB | - |
| 103720 | [SETBY](routines/103720-SETBY/) | 13 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SBYTE, JMP I resident:SPOP | - |
| 103735 | [SETBC](routines/103735-SETBC/) | 13 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SBLOP, JMP I resident:SPOP | - |
| 103752 | [SBSIZ](routines/103752-SBSIZ/) | 13 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SBLSZ, JMP I resident:SPOP | - |
| 103767 | [RMAX](routines/103767-RMAX/) | 14 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I RMAXB, JMP I resident:SPOP | - |
| 104005 | [REABT](routines/104005-REABT/) | 24 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I RBYTE, JMP I resident:SPOP | - |
| 104035 | [MROBJ](routines/104035-MROBJ/) | 2 | code or table | asm only | - | - |
| 104037 | [DROBJ](routines/104037-DROBJ/) | 233 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I USCPS, JMP I DROBJ+323, JPL I FLPAR, JPL I resident:FILUS, JMP I DROBJ+312, JPL I CHDUO, JPL I resident:LOGPH, JPL I FOPTB, JMP I DROBJ+322, JPL I STDUO, JPL I ROBJE, JPL I resident:COPYB, JPL I ROBJB, JPL I TUSRT, JPL I GNFLA, JPL I GUSEN, JPL I GMUSI, JPL I GMFKN, JPL I GFIAC, JPL I GDIRA, JPL I COMPP, JPL I SUCPB, JMP I resident:SPOP | - |
| 104410 | [DWOBJ](routines/104410-DWOBJ/) | 256 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CHDUO, JMP I DWOBJ+354, JPL I TUSRT, JPL I GNFLA, JPL I GUSEN, JPL I GMUSI, JPL I GMFKN, JPL I GFIAC, JPL I USCPB, JPL I USCPS, JPL I FLPAR, JPL I resident:FILUS, JPL I ROBJE, JPL I GETCH, JPL I resident:COPYB, JPL I WOBJE, JMP I resident:SPOP, JPL I ROBJB | - |
| 105010 | [MRUSE](routines/105010-MRUSE/) | 2 | code or table | asm only | - | - |
| 105012 | [MUIDI](routines/105012-MUIDI/) | 183 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I USCPS, JMP I MUIDI+231, JPL I REMCH, JPL I FLPAR, JPL I resident:FILUS, JMP I MUIDI+226, JPL I SEPST, JPL I GETCH, JPL I GMUSI, JPL I GDIRI, JPL I GUSEI, JPL I GNFLA, JPL I GUSEN, JPL I GMFKN, JPL I TUSRT, JPL I RUSER, JPL I resident:COPYB, JPL I RUSEB, JPL I SUCPB, JMP I resident:SPOP | - |
| 105301 | [GUSNA](routines/105301-GUSNA/) | 89 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I USCPS, JPL I FLPAR, JPL I resident:FILUS, JPL I GDIRA, JPL I GUSEN, JPL I SUCPS, JMP I resident:SPOP | - |
| 105432 | [GUIOI](routines/105432-GUIOI/) | 80 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JPL I FOPTB, JPL I resident:FILUS, JPL I SUCPS, JMP I resident:SPOP | - |
| 105552 | [SFACC](routines/105552-SFACC/) | 3 | code or table | asm only | - | - |
| 105555 | [EXPFI](routines/105555-EXPFI/) | 3 | code or table | asm only | - | - |
| 105560 | [CRALN](routines/105560-CRALN/) | 2 | code or table | asm only | - | - |
| 105562 | [CRALF](routines/105562-CRALF/) | 177 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I USCPS, JPL I USCPB, JPL I TUSRT, JPL I SEPUS, JPL I resident:LOCK/XLOCK, JPL I MENSY, JPL I resident:UNLOC/XUNLO, JPL I DECTS, JPL I MSFLA, JPL I MEXFI, JPL I MCRFI, JPL I MCRNW, JPL I MALFI, JPL I MALNE, JMP I resident:SPOP | - |
| 106043 | [SETTF](routines/106043-SETTF/) | 7 | code or table | asm only | JPL I resident:EMCOM/SPUSH | - |
| 106052 | [STEFI](routines/106052-STEFI/) | 3 | code or table | asm only | - | - |
| 106055 | [SPEFI](routines/106055-SPEFI/) | 3 | code or table | asm only | - | - |
| 106060 | [MRNFI](routines/106060-MRNFI/) | 3 | code or table | asm only | - | - |
| 106063 | [MDLFI](routines/106063-MDLFI/) | 16 | code or table | asm only | JPL I resident:EMCOM/SPUSH | - |
| 106103 | [UKPAR](routines/106103-UKPAR/) | 1 | code or table | asm only | - | - |
| 106104 | [UDDEV](routines/106104-UDDEV/) | 1 | code or table | asm only | - | - |
| 106105 | [USUNI](routines/106105-USUNI/) | 11 | code or table | asm only | JPL I USCPS | - |
| 106120 | [EWLIM](routines/106120-EWLIM/) | 1 | code or table | asm only | - | - |
| 106121 | [EDIER](routines/106121-EDIER/) | 15 | code or table | asm only | JPL I USCPS, JPL I MODLF | - |
| 106140 | [CLTHI](routines/106140-CLTHI/) | 12 | code or table | asm only | JPL I MRENF | - |
| 106154 | [DFCEN](routines/106154-DFCEN/) | 4 | code or table | asm only | JPL I MSPER | - |
| 106160 | [UKFNC](routines/106160-UKFNC/) | 1 | code or table | asm only | - | - |
| 106161 | [UKTAG](routines/106161-UKTAG/) | 1 | code or table | asm only | - | - |
| 106162 | [NWTAG](routines/106162-NWTAG/) | 1 | code or table | asm only | - | - |
| 106163 | [NAUT](routines/106163-NAUT/) | 1 | code or table | asm only | - | - |
| 106164 | [CLCNG](routines/106164-CLCNG/) | 4 | code or table | asm only | JPL I MSTMP, JPL I MSTRM | - |
| 106170 | [DTRER](routines/106170-DTRER/) | 1 | code or table | asm only | - | - |
| 106171 | [NOVAL](routines/106171-NOVAL/) | 1 | code or table | asm only | - | - |
| 106172 | [MBDCN](routines/106172-MBDCN/) | 1 | code or table | asm only | - | - |
| 106173 | [ILADR](routines/106173-ILADR/) | 1 | code or table | asm only | JMP I resident:SPOP | - |
| 106174 | [ILDWD](routines/106174-ILDWD/) | 2 | code or table | asm only | - | - |
| 106176 | [NOMIR](routines/106176-NOMIR/) | 12 | code or table | asm only | - | - |
| 106212 | [RSPQE](routines/106212-RSPQE/) | 61 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSRT, JPL I resident:CHLIM, JPL I FINDQ, JPL I resident:LOCK/XLOCK, JPL I LOCKQ, JPL I READQ, JPL I UNLCQ, JPL I SUCPB, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 106307 | [APSPF](routines/106307-APSPF/) | 46 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I USCPS, JPL I MAPST, JMP I resident:SPOP | - |
| 106365 | [UESUS](routines/106365-UESUS/) | 10 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I COPYS | - |
| 106377 | [SUSCN](routines/106377-SUSCN/) | 115 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSRT, JPL I USCPS, JPL I FLPAR, JPL I GMUSI, JPL I GSYSI, JPL I DECTS, JPL I DEENT, JPL I MRENU, JMP I resident:SPOP, JPL I INCTS, JPL I INENT | - |
| 106562 | [RUSCN](routines/106562-RUSCN/) | 104 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I DECTS, JPL I DEENT, JPL I INCTS, JPL I GDIRA, JPL I resident:LOCK/XLOCK, JPL I RUSER, JPL I WUSER, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 106732 | [FDFDI](routines/106732-FDFDI/) | 2 | code or table | asm only | - | - |
| 106734 | [FDINA](routines/106734-FDINA/) | 106 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I USCPS, JPL I FLPAR, JPL I resident:LOCK/XLOCK, JPL I GDIRI, JPL I resident:UNLOC/XUNLO, JPL I GDIRT, JPL I REMCH, JPL I resident:FILUS, JPL I GMUSI, JPL I GDFKN, JMP I resident:SPOP, JPL I GDEFD | - |
| 107106 | [WDIEN](routines/107106-WDIEN/) | 3 | code or table | asm only | - | - |
| 107111 | [GDIEN](routines/107111-GDIEN/) | 3 | code or table | asm only | - | - |
| 107114 | [GNAEN](routines/107114-GNAEN/) | 181 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I USCPS, JMP I GNAEN+250, JPL I FLPAR, JPL I resident:FILUS, JPL I SUCPB, JPL I GDIRA, JPL I GNAMA, JPL I resident:COPYB, JPL I GNFLA, JPL I resident:LOCK/XLOCK, JPL I resident:UNLOC/XUNLO, JPL I USCPB, JPL I WDIRE, JMP I resident:SPOP | - |
| 107401 | [RESDI](routines/107401-RESDI/) | 2 | code or table | asm only | - | - |
| 107403 | [RELDI](routines/107403-RELDI/) | 25 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SRELD, JPL I SRESD, JMP I resident:SPOP | - |
| 107434 | [500RD](routines/107434-500RD/) | 2 | code or table | asm only | - | - |
| 107436 | [500WD](routines/107436-500WD/) | 9 | code or table | asm only | JPL I resident:EMCOM/SPUSH | - |
| 107447 | [RDPAG](routines/107447-RDPAG/) | 2 | code or table | asm only | - | - |
| 107451 | [WDPAG](routines/107451-WDPAG/) | 255 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRA, JMP I WDPAG+254, JPL I resident:CHLIM, JPL I resident:CHRLI, JPL I resident:GAPIT/MTIM2, JPL I RSCAL, JPL I resident:DALTO/UCACH, JPL I resident:ALTOF/SINAL, JPL I SVCAL, JPL I GSIZE, JPL I CHSGM, JPL I COMPP, JPL I GNAMA, JMP I resident:SPOP, JPL I RELBU, JPL I RBLOC, JPL I resident:DBTRA, JPL I resident:COPYB, JPL I GDEVB, JPL I WBLOC | - |
| 110050 | [COPAG](routines/110050-COPAG/) | 274 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CHLDN, JMP I COPAG+326, JMP I COPAG+354, JPL I USCPB, JPL I GPCOP, JPL I GPADR, JPL I RBLOC, JPL I GDEVB, JPL I WTAPE, JMP I COPAG+362, JPL I RELBU, JPL I CL1DB, JPL I COMPP, JPL I resident:LOCK/XLOCK, JPL I resident:UNLOC/XUNLO, JPL I WBLOC, JPL I EULOC, JMP I resident:SPOP, JPL I DFPAG, JMP I COPAG+303, JPL I RSCAL, JPL I resident:DBTRA, JPL I resident:COPYB, JPL I SVCAL | - |
| 110472 | [DELPG](routines/110472-DELPG/) | 209 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JMP I DELPG+273, JPL I USCPB, JPL I resident:FILUS, JPL I GPCOP, JPL I RLPAG, JPL I CUSED, JMP I resident:SPOP | - |
| 111013 | [MGFIL](routines/111013-MGFIL/) | 2 | code or table | asm only | - | - |
| 111015 | [DEABF](routines/111015-DEABF/) | 123 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I USCPS, JPL I FLPAR, JPL I CPTYP, JPL I MDEAB, JPL I resident:FILUS, JPL I CHDUO, JPL I GFILN, JPL I SUCPS, JMP I resident:SPOP | - |
| 111210 | [FOBJN](routines/111210-FOBJN/) | 2 | code or table | asm only | - | - |
| 111212 | [FOPFN](routines/111212-FOPFN/) | 183 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I USCPS, JMP I FOPFN+251, JPL I FLPAR, JPL I CPTYP, JPL I REMCH, JPL I resident:FILUS, JPL I GFILI, JPL I ROBJE, JPL I ROBJB, JPL I GNEXV, JPL I GDIRT, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 111501 | [SDRUS](routines/111501-SDRUS/) | 50 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I USCPS, JPL I SRDUS, JMP I resident:SPOP | - |
| 111563 | [MFFSC](routines/111563-MFFSC/) | 451 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I MFFSC+432, JMP I MFFSC+224, JMP I MFFSC+455, JMP I MFFSC+235, JMP I MFFSC+240, JPL I MSDIU, JMP I MFFSC+222, JPL I MSDIA, JPL I GTOPF, JPL I GTYPR, JPL I resident:LOGPH, JPL I MGFNA, JPL I SUCPS, JPL I GDIRA, JPL I resident:LOCK/XLOCK, JPL I WBACK, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I TUSSY, JPL I USCPS, JPL I resident:FILUS, JMP I MFFSC+164, JPL I CHDUO, JPL I ROBJE, JPL I TUSRT, JPL I GMFKN, JPL I GFIAC, JPL I GNFLA, JPL I WOBJE, JPL I ROBJB, JMP I MFFSC+632, JPL I REMCH, JMP I FFMCH+343, JPL I SEPOB, JPL I COPYS, JPL I RUSER, JPL I RUSEB, JPL I GUSEN, JPL I GMUSI, JPL I SEPFS, JMP I MFFSC+635, JPL I GVERS, JPL I FFMCH, JMP I MFFSC+165 | - |
| 112466 | [FFMCH](routines/112466-FFMCH/) | 358 | code or table | asm only | JPL I ROBJE, JPL I COMPS, JPL I resident:COPYB, JPL I ROBJB, JPL I GPREV, JPL I GFILN, JPL I GFIAC, JPL I resident:UNLOC/XUNLO, JPL I GETCH, JPL I PUTCH, JPL I SUCPS, JMP I MFFSC+635, JMP I MFFSC+165, JMP I MFFSC+626, JPL I resident:FILUS, JMP I MFFSC+632, JPL I COPYS, JPL I MDECI, JMP I FFMCH+133 | MFFSC |
| 113234 | [MGFNA](routines/113234-MGFNA/) | 46 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:FILUS, JPL I GDIRA, JPL I resident:LOCK/XLOCK, JPL I STDUO, JPL I XDEAB, JMP I resident:SPOP | 7LOGG, MFFSC |
| 113312 | [GTYPR](routines/113312-GTYPR/) | 340 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JMP I GTYPR+504, JPL I STDUO, JPL I ROBJE, JPL I ROBJB, JPL I resident:FILUS, JMP I resident:SPOP | 7LOGG, MFFSC |
| 114036 | [GTOPF](routines/114036-GTOPF/) | 194 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:DFXER/XGTDF, JPL I resident:GET1L, JMP I GTOPF+262, JPL I resident:M2MEX, JMP I resident:SPOP | LIALL, MFFSC |
| 114340 | [ENFUS](routines/114340-ENFUS/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | - |
| 114350 | [MENSY](routines/114350-MENSY/) | 3 | code or table | asm only | - | CRALF, OLDOP, OPSCR |
| 114353 | [MRENU](routines/114353-MRENU/) | 3 | code or table | asm only | - | SUSCN |
| 114356 | [ENSYS](routines/114356-ENSYS/) | 3 | code or table | asm only | - | - |
| 114361 | [ENUSE](routines/114361-ENUSE/) | 285 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I COPYS, JPL I GMUSI, JMP I ENUSE+416, JPL I CHDAV, JMP I ENUSE+400, JPL I GDIRA, JPL I resident:LOCK/XLOCK, JPL I GDFKN, JMP I ENUSE+402, JMP I ENUSE+411, JPL I RUSER, JPL I RUSEB, JPL I GDATE, JPL I WUSER, JPL I TUSSY, JPL I TUSRT, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I GDEFD, JMP I ENUSE+101, JMP I ENUSE+56 | - |
| 115016 | [RRLUS](routines/115016-RRLUS/) | 2 | code or table | asm only | - | - |
| 115020 | [RLUSE](routines/115020-RLUSE/) | 135 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSEN, JPL I resident:LOCK/XLOCK, JPL I GMAIN, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JPL I RUSER, JPL I WUSER, JPL I FCLOS, JPL I resident:FILUS, JMP I resident:SPOP | - |
| 115227 | [SRDUS](routines/115227-SRDUS/) | 27 | code or table | asm only | JPL I resident:EMCOM/SPUSH | SDRUS |
| 115262 | [SDRUI](routines/115262-SDRUI/) | 29 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR | - |
| 115317 | [RDRUI](routines/115317-RDRUI/) | 70 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | - |
| 115425 | [CRFIL](routines/115425-CRFIL/) | 3 | code or table | asm only | - | - |
| 115430 | [MCRFI](routines/115430-MCRFI/) | 3 | code or table | asm only | - | CRALF |
| 115433 | [MCRNW](routines/115433-MCRNW/) | 3 | code or table | asm only | - | CRALF |
| 115436 | [CRNVE](routines/115436-CRNVE/) | 311 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I CRNVE+462, JPL I FLPAR, JPL I resident:COPYB, JPL I CPTYP, JPL I REMCH, JPL I resident:FILUS, JMP I CRNVE+374, JPL I CRNEW, JPL I CROBJ, JPL I GDIRA, JPL I GSIZE, JMP I CRNVE+460, JMP I CRNVE+370, JPL I CUSED, JPL I TPAGF, JPL I ALPAG, JPL I WBFBU, JPL I ROBJE, JPL I WOBJE, JPL I GNEXV, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I DLOBJ | - |
| 116125 | [ALFIL](routines/116125-ALFIL/) | 3 | code or table | asm only | - | - |
| 116130 | [MALFI](routines/116130-MALFI/) | 3 | code or table | asm only | - | CRALF |
| 116133 | [MALNE](routines/116133-MALNE/) | 3 | code or table | asm only | - | CRALF |
| 116136 | [ALNVE](routines/116136-ALNVE/) | 309 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I ALNVE+460, JPL I resident:COPYB, JPL I FLPAR, JPL I CPTYP, JPL I REMCH, JPL I resident:FILUS, JMP I ALNVE+372, JPL I CRNEW, JPL I CROBJ, JPL I GDIRA, JPL I GSIZE, JMP I ALNVE+456, JMP I ALNVE+366, JPL I CUSED, JMP I ALNVE+404, JPL I TPAGF, JPL I ALPAG, JPL I WBFBU, JPL I ROBJE, JPL I WOBJE, JPL I GNEXV, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I DLOBJ | - |
| 116623 | [MEXFI](routines/116623-MEXFI/) | 2 | code or table | asm only | - | CRALF |
| 116625 | [EXFIL](routines/116625-EXFIL/) | 341 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I EXFIL+521, JPL I resident:COPYB, JPL I FLPAR, JPL I REMCH, JPL I resident:FILUS, JMP I EXFIL+465, JPL I CPTYP, JPL I GFILI, JPL I GDIRA, JPL I GSIZE, JMP I EXFIL+462, JMP I EXFIL+461, JPL I GFIAC, JMP I EXFIL+517, JPL I ROBJE, JMP I EXFIL+516, JPL I ROBJB, JPL I CUSED, JMP I EXFIL+501, JPL I TPAGF, JPL I ALPAG, JPL I WBFBU, JPL I WOBJE, JPL I GNEXV, JMP I EXFIL+141, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 117352 | [MRENF](routines/117352-MRENF/) | 2 | code or table | asm only | - | CLTHI |
| 117354 | [RNFIL](routines/117354-RNFIL/) | 307 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I RNFIL+441, JPL I FLPAR, JPL I DLPAR, JPL I CPTYP, JPL I REMCH, JPL I resident:FILUS, JMP I RNFIL+434, JPL I GFILI, JPL I SEPFS, JMP I RNFIL+437, JPL I ROBJE, JMP I RNFIL+436, JPL I GETCH, JPL I COPYS, JPL I ROBJB, JMP I RNFIL+427, JPL I GOBJI, JMP I RNFIL+443, JPL I GFIAC, JPL I CHNAM, JPL I WOBJE, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 120037 | [CHNAM](routines/120037-CHNAM/) | 24 | code or table | asm only | JPL I COPYS | RNFIL |
| 120067 | [MODLF](routines/120067-MODLF/) | 2 | code or table | asm only | - | EDIER |
| 120071 | [DLFIL](routines/120071-DLFIL/) | 98 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I FLPAR, JPL I REMCH, JPL I resident:FILUS, JPL I GFILI, JPL I GNEXV, JPL I GFIAC, JPL I DLOBJ, JPL I WBFBU, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 120233 | [MSTRM](routines/120233-MSTRM/) | 3 | code or table | asm only | - | CLCNG |
| 120236 | [MSTMP](routines/120236-MSTMP/) | 3 | code or table | asm only | - | CLCNG |
| 120241 | [STERF](routines/120241-STERF/) | 3 | code or table | asm only | - | - |
| 120244 | [STMPF](routines/120244-STMPF/) | 148 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I FLPAR, JPL I CLPAR, JPL I CPTYP, JPL I REMCH, JPL I resident:FILUS, JPL I GCFIL, JPL I GFIAC, JPL I ROBJE, JPL I ROBJB, JPL I WOBJE, JPL I GNEXV, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 120470 | [MSPER](routines/120470-MSPER/) | 2 | code or table | asm only | - | DFCEN |
| 120472 | [SPERF](routines/120472-SPERF/) | 176 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JMP I SPERF+242, JPL I CLPAR, JPL I FLPAR, JPL I CPTYP, JPL I REMCH, JPL I resident:FILUS, JPL I GCFIL, JPL I GFIAC, JPL I ROBJE, JPL I ROBJB, JPL I WOBJE, JPL I GPREV, JPL I GNEXV, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 120752 | [MSFLA](routines/120752-MSFLA/) | 2 | code or table | asm only | - | CRALF |
| 120754 | [SFLAC](routines/120754-SFLAC/) | 190 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I SFLAC+230, JPL I FLPAR, JPL I DLPAR, JPL I CPTYP, JPL I GFILI, JPL I GFIAC, JPL I GNFLA, JPL I ROBJE, JPL I WOBJE, JPL I GNEXV, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 121252 | [MC144](routines/121252-MC144/) | 34 | code or table | asm only | JPL I resident:LOGPH, JMP I PIKEY+550 | - |
| 121314 | [PIKEY](routines/121314-PIKEY/) | 766 | code or table | asm only | JMP I PIKEY+550, JMP I PIKEY+547, JPL I resident:LOGPH, JPL I G3IBU, JMP I PIKEY+543, JPL I resident:LOCK/XLOCK, JPL I resident:UNLOC/XUNLO, JMP I PIKEY+551, JMP I PIKEY+1317, JPL I CHSGM, JPL I resident:MERRC, JPL I resident:GAPIT/MTIM2, JPL I XRSCA, JPL I resident:DALTO/UCACH, JPL I resident:ALTOF/SINAL, JPL I XSVCA, JPL I G3BUF, JMP I PIKEY+1355, JPL I CALAB, JPL I resident:CHLIM, JMP I PIKEY+1301, JPL I R3IBU, JPL I resident:ER126/ERRFA, JMP I PIKEY+541, JMP I PIKEY+1235, JPL I RSCAL, JPL I resident:DBTRA, JPL I resident:COPYB, JPL I SVCAL, JPL I R3BUF | - |
| 122712 | [CALAB](routines/122712-CALAB/) | 152 | code or table | asm only | JMP I RMAGT | PIKEY |
| 123142 | [RMAGT](routines/123142-RMAGT/) | 187 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I SPARM, JPL I resident:FILUS, JMP I RMAGT+253, JPL I resident:M1MEX/MTOMA, JPL I resident:DBTRA, JPL I resident:COPYB, JMP I resident:SPOP | CALAB |
| 123435 | [SPARM](routines/123435-SPARM/) | 30 | code or table | asm only | - | RMAGT |
| 123473 | [XRSCA](routines/123473-XRSCA/) | 13 | code or table | asm only | JPL I resident:M2MEX, JPL I resident:M1MEX/MTOMA | PIKEY |
| 123510 | [XSVCA](routines/123510-XSVCA/) | 13 | code or table | asm only | JPL I resident:M2MEX | PIKEY |
| 123525 | [OPENF](routines/123525-OPENF/) | 75 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I FOPEN, JPL I resident:UNLOC/XUNLO, JPL I OUTRC, JPL I OCTAL, JMP I resident:SPOP | - |
| 123640 | [CONNF](routines/123640-CONNF/) | 65 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I FCON, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 123741 | [CLOSF](routines/123741-CLOSF/) | 31 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I FCLOS, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 124000 | [LIOPF](routines/124000-LIOPF/) | 2 | code or table | asm only | - | - |
| 124002 | [LIRTO](routines/124002-LIRTO/) | 316 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I COLFI, JMP I LIRTO+255, JPL I TUSRT, JPL I resident:M2MEX, JPL I resident:LOCK/XLOCK, JMP I LIRTO+370, JPL I resident:UNLOC/XUNLO, JPL I GDIRA, JPL I resident:COPYB, JPL I GUSEN, JPL I ROBJE, JPL I ROBJB, JPL I GPREV, JPL I EULOC, JMP I LIRTO+267, JPL I OUTRC, JPL I CLOUT, JMP I resident:SPOP, JPL I OCTAL, JPL I OUTST, JPL I DECIM, JMP I LIRTO+214, JPL I resident:FILUS | - |
| 124476 | [SBLOS](routines/124476-SBLOS/) | 36 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I SBLSZ, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 124542 | [SPERO](routines/124542-SPERO/) | 22 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I SETPO, JMP I resident:SPOP | - |
| 124570 | [SBYTP](routines/124570-SBYTP/) | 37 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I SBYTE, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 124635 | [SBLOC](routines/124635-SBLOC/) | 36 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I SBLOP, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 124701 | [RELFI](routines/124701-RELFI/) | 90 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I GFILI, JPL I ROBJE, JPL I CDATF, JPL I WOBJE, JPL I ROBJB, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 125033 | [WHEFI](routines/125033-WHEFI/) | 301 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I WHEFI+431, JPL I GFILI, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JPL I ROBJE, JPL I ROBJB, JPL I GFILN, JPL I OUTRC, JPL I OUTST, JPL I resident:OPCAL, JPL I GUSEN, JPL I DECIM, JPL I GNEXV, JMP I WHEFI+46, JMP I resident:SPOP, JMP I resident:RLOCA | - |
| 125510 | [OPRTF](routines/125510-OPRTF/) | 102 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSRT, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I resident:COPYB, JPL I resident:M2MEX, JPL I XFPEN, JPL I resident:UNLOC/XUNLO, JPL I OUTRC, JPL I OCTAL, JMP I resident:SPOP | - |
| 125656 | [XFPEN](routines/125656-XFPEN/) | 27 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:COPYB, JPL I FOPEN, JMP I resident:SPOP | OPRTF |
| 125711 | [CORTF](routines/125711-CORTF/) | 95 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSRT, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I resident:COPYB, JPL I resident:M2MEX, JPL I XFCNN, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 126050 | [XFCNN](routines/126050-XFCNN/) | 28 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:COPYB, JPL I FCON, JMP I resident:SPOP | CORTF |
| 126104 | [CLRTF](routines/126104-CLRTF/) | 58 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSRT, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I resident:M2MEX, JPL I FCLOS, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 126176 | [OPENS](routines/126176-OPENS/) | 76 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I OPSCR, JPL I resident:UNLOC/XUNLO, JPL I OUTRC, JPL I OCTAL, JMP I resident:SPOP | - |
| 126312 | [COPFI](routines/126312-COPFI/) | 130 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I REMCH, JPL I FOPEN, JPL I resident:UNLOC/XUNLO, JPL I SBLSZ, JPL I CPFIL, JPL I FCLOS, JMP I resident:SPOP, JPL I OUTRC, JPL I OUTST | - |
| 126514 | [SAVDI](routines/126514-SAVDI/) | 440 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JMP I SAVDI+571, JPL I XCOLD, JPL I resident:LOCK/XLOCK, JPL I GDIRE, JMP I SAVDI+573, JPL I GDIRT, JMP I SAVDI+567, JPL I resident:UNLOC/XUNLO, JMP I SAVDI+552, JPL I GNFLA, JPL I GDEVB, JPL I WTAPE, JPL I CLPAR, JPL I GSSIZ, JPL I GSIZE, JPL I CLADV, JPL I RBLOC, JPL I COMPP, JPL I WBLOC, JPL I EULOC, JPL I OUTRC, JPL I FERRO, JPL I DDECI, JMP I resident:SPOP, JMP I SAVDI+353, JPL I INSTR, JMP I SAVDI+321 | - |
| 127404 | [COPDI](routines/127404-COPDI/) | 3 | code or table | asm only | - | - |
| 127407 | [BACDI](routines/127407-BACDI/) | 3 | code or table | asm only | - | - |
| 127412 | [RETDI](routines/127412-RETDI/) | 874 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JMP I RETDI+556, JPL I CLPAR, JPL I GDIRI, JPL I resident:LOCK/XLOCK, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JMP I RETDI+560, JPL I GNFLA, JPL I RUSER, JMP I RETDI+554, JPL I COPYS, JPL I RUSEB, JPL I GUSEI, JMP I RETDI+1337, JMP I RETDI+1345, JPL I FERRO, JPL I WUSER, JPL I ROBJE, JMP I RETDI+622, JPL I ROBJB, JPL I resident:COPYB, JPL I GUSEN, JPL I WDIRE, JMP I resident:SPOP, JMP I RETDI+1205, JPL I WOBJE, JPL I GOBJI, JMP I RETDI+1475, JMP I RETDI+1503, JMP I RETDI+1305, JMP I RETDI+1136, JPL I GSIZE, JMP I RETDI+1522, JPL I CUSED, JMP I RETDI+1524, JPL I TPAGF, JPL I ALPAG, JPL I OFRND, JPL I CPFIL, JPL I FCLOS, JMP I RETDI+347, JPL I GPREV, JPL I CNEWV, JMP I RETDI+714, JPL I SETBL, JPL I GDATE, JMP I RETDI+235, JPL I INSUS, JMP I RETDI+550, JPL I COBJE | - |
| 131164 | [RELTU](routines/131164-RELTU/) | 2 | code or table | asm only | - | - |
| 131166 | [RESTU](routines/131166-RESTU/) | 56 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I COLDE, JPL I resident:LOCK/XLOCK, JPL I GDIRE, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 131256 | [SRESD](routines/131256-SRESD/) | 2 | code or table | asm only | - | CRLDI, RELDI |
| 131260 | [SRELD](routines/131260-SRELD/) | 252 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSRT, JMP I SRELD+350, JPL I resident:LOCK/XLOCK, JPL I GDIRT, JMP I SRELD+352, JPL I GDIRA, JMP I SRELD+344, JPL I GNFLA, JPL I resident:M2MEX, JPL I FUSEB, JPL I resident:UNLOC/XUNLO, JPL I FOBJB, JPL I WBFBU, JPL I RBLOC, JPL I resident:COPYB, JPL I RELBU, JPL I CLADV, JMP I resident:SPOP | CRLDI, RELDI |
| 131654 | [CREDI](routines/131654-CREDI/) | 2 | code or table | asm only | - | - |
| 131656 | [CRLDI](routines/131656-CRLDI/) | 44 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I GDIRI, JPL I SRESD, JPL I SRELD, JMP I resident:SPOP | - |
| 131732 | [GDIRE](routines/131732-GDIRE/) | 86 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GNAMT, JPL I GDIRT, JMP I resident:SPOP | CRDIR, DLMST, DUDIR, ENDIR, RESTU, RNDIR, SAVDI, SMSSI, STDTX, UNDIR |
| 132060 | [XCOLD](routines/132060-XCOLD/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | SAVDI |
| 132070 | [DCOLD](routines/132070-DCOLD/) | 2 | code or table | asm only | - | DLMST |
| 132072 | [COLDE](routines/132072-COLDE/) | 585 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I COLDE+272, JMP I COLDE+307, JPL I GNAMI, JPL I GDIRT, JPL I GNAMT, JPL I resident:M1MEX/MTOMA, JMP I resident:SPOP, JPL I GNAMA, JPL I GNNAD, JPL I GNNAM, JPL I GPOOL, JPL I resident:LOGPH, JMP I COLDE+263, JPL I resident:PUT1L | CRDIR, DUDIR, ENDIR, RESTU, RNDIR, SMSSI, STDTX, UNDIR |
| 133203 | [GNNAD](routines/133203-GNNAD/) | 2 | code or table | asm only | - | COLDE |
| 133205 | [GNNAM](routines/133205-GNNAM/) | 94 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I COMPS, JPL I resident:COPYB, JMP I resident:SPOP | COLDE |
| 133343 | [GPOOL](routines/133343-GPOOL/) | 188 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I GPOOL+241, JPL I TUSSY, JPL I resident:LOGPH, JPL I resident:LOCK/XLOCK, JPL I GDINA, JMP I GPOOL+253, JPL I GVACD, JPL I INICO, JMP I GPOOL+250, JPL I FPOOL, JMP I GPOOL+255, JPL I CLCOM, JPL I CPOOL, JPL I AREST, JPL I OPARE, JPL I QUINI, JPL I DOPPR, JPL I resident:COPYB, JPL I CHRON, JPL GPOOL+237, JPL I WBDIO+51, JPL I PNLPA+15, JPL GPOOL+32, JPL I WNKER, JPL I ECLCO, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | COLDE |
| 133637 | [CHRON](routines/133637-CHRON/) | 34 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLADV, JPL I RBLOC, JPL I WBLOC, JMP I resident:SPOP | GPOOL |
| 133701 | [RGPOO](routines/133701-RGPOO/) | 87 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOCK/XLOCK, JPL I RGDIN, JPL I INICO, JPL I FPOOL, JPL I resident:COPYB, JPL I CLCOM, JPL I CPOOL, JPL I AREST, JPL I OPARE, JPL I DOPPR, JPL I ECLCO, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL RGDIN+11, JPL I ESCMA+671, JPL I DATA+12 | - |
| 134030 | [GDINA](routines/134030-GDINA/) | 58 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JMP I resident:SPOP | GPOOL |
| 134122 | [RGDIN](routines/134122-RGDIN/) | 52 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JPL I GNAMA, JMP I resident:SPOP | RCPOO, RGPOO |
| 134206 | [QUINI](routines/134206-QUINI/) | 61 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I DCRPR, JPL I DCRMS, JMP I resident:SPOP, JPL I WNKER, JPL I CLTOT, JPL RGDIN+63 | GPOOL |
| 134303 | [CLTOT](routines/134303-CLTOT/) | 35 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I DCLPR, JMP I resident:SPOP | DCPOO, QUINI |
| 134346 | [DCPOO](routines/134346-DCPOO/) | 104 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRA, JPL I GNAMA, JPL I resident:LOCK/XLOCK, JPL I resident:LOGPH, JPL I INICO, JPL I FPOOL, JPL I CLCOM, JPL I CLALL, JPL I DPOOL, JPL I DCLPR, JPL I CLTOT, JPL I SETBL, JPL I ECLCO, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I resident:?, JPL DCPOO+45 | DLMST |
| 134516 | [RCPOO](routines/134516-RCPOO/) | 66 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I RGDIN, JPL I resident:LOCK/XLOCK, JPL I INICO, JPL I FPOOL, JPL I CLCOM, JPL I DOPPR, JPL I DCLPR, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I ECLCO, JPL WNKER+4, JPL I LIRTO+6 | - |
| 134620 | [INICO](routines/134620-INICO/) | 31 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CRPRT, JPL I OPPRT, JPL I CRMSG, JMP I resident:SPOP, JPL I WNKER, JPL I CLPRT | DCPOO, GPOOL, RCPOO, RGPOO |
| 134657 | [CLCOM](routines/134657-CLCOM/) | 9 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPRT, JPL I WNKER | DCPOO, GPOOL, RCPOO, RGPOO |
| 134670 | [ECLCO](routines/134670-ECLCO/) | 25 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPRT, JMP I resident:SPOP | DCPOO, GPOOL, RCPOO, RGPOO |
| 134721 | [WNKER](routines/134721-WNKER/) | 55 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I OUTRC, JPL I OCTAL, JPL I resident:9FLEX, JMP I resident:SPOP | CLCOM, GPOOL, INICO, QUINI, RTDIS |
| 135010 | [WBDIO](routines/135010-WBDIO/) | 53 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I OUTRC, JPL I OCTAL, JPL I resident:9FLEX, JMP I resident:SPOP | AREST, CLALL, CPOOL, DPOOL, FPOOL, OPARE |
| 135075 | [WERRE](routines/135075-WERRE/) | 48 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I OUTRC, JPL I OCTAL, JMP I resident:SPOP | AREST, CLALL, CPOOL, DPOOL, FPOOL, OPARE |
| 135155 | [FPOOL](routines/135155-FPOOL/) | 85 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I DSHIN, JPL I GETCH, JPL I PUTCH, JPL I WSNRC, JMP I resident:SPOP, JPL I WBDIO, JPL I WERRE, JPL I USEST+547 | DCPOO, GPOOL, RCPOO, RGPOO |
| 135302 | [OZWN](routines/135302-OZWN/) | 4 | code or table | asm only | - | - |
| 135306 | [OZWNE](routines/135306-OZWNE/) | 1 | code or table | asm only | - | - |
| 135307 | [CPOOL](routines/135307-CPOOL/) | 69 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I DSHIN, JPL I SETBL, JPL I WSNRC, JMP I resident:SPOP, JPL I WBDIO, JPL I WERRE, JPL I FCON+162, JPL I USEST+547, JPL I SPORT+323, JPL I resident:? | GPOOL, RGPOO |
| 135414 | [AREST](routines/135414-AREST/) | 49 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I DSHIN, JPL I WSNRC, JMP I resident:SPOP, JPL I WBDIO, JPL I WERRE, JPL I SPORT+323, JPL I DATA | GPOOL, RGPOO |
| 135475 | [OPARE](routines/135475-OPARE/) | 50 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I DSHIN, JPL I WSNRC, JMP I resident:SPOP, JPL I WBDIO, JPL I WERRE, JPL I WBDIO+33, JPL I CLPAR+1013 | GPOOL, RGPOO |
| 135557 | [CLALL](routines/135557-CLALL/) | 47 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I DSHIN, JPL I WSNRC, JMP I resident:SPOP, JPL I WBDIO, JPL I WERRE, JPL I WBDIO+27, JPL I resident:9FSSG/CLADB/CURPR | DCPOO |
| 135636 | [DPOOL](routines/135636-DPOOL/) | 43 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I DSHIN, JPL I WSNRC, JMP I resident:SPOP, JPL I WBDIO, JPL I WERRE, JPL I USEST+553, JPL I USEST+437 | DCPOO |
| 135711 | [DSHIN](routines/135711-DSHIN/) | 18 | code or table | asm only | - | AREST, CLALL, CPOOL, DPOOL, FPOOL, OPARE |
| 135733 | [WSNRC](routines/135733-WSNRC/) | 37 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I WRMSG, JPL I SNMSG, JPL I RCMSG | AREST, CLALL, CPOOL, DPOOL, FPOOL, OPARE |
| 136000 | [RTDIS](routines/136000-RTDIS/) | 46 | code or table | asm only | JPL I REMSG, JMP I resident:SPOP, JPL I WNKER | - |
| 136056 | [GVACD](routines/136056-GVACD/) | 37 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:LOGPH, JMP I resident:SPOP | GPOOL |
| 136123 | [CRPRT](routines/136123-CRPRT/) | 31 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | INICO |
| 136162 | [OPPRT](routines/136162-OPPRT/) | 56 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GETCH, JPL I PUTCH, JMP I resident:SPOP | INICO |
| 136252 | [CRMSG](routines/136252-CRMSG/) | 32 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | INICO |
| 136312 | [DCRPR](routines/136312-DCRPR/) | 32 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | QUINI |
| 136352 | [DOPPR](routines/136352-DOPPR/) | 57 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GETCH, JPL I PUTCH, JMP I resident:SPOP | GPOOL, RCPOO, RGPOO |
| 136443 | [DCRMS](routines/136443-DCRMS/) | 35 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | QUINI |
| 136506 | [CLPRT](routines/136506-CLPRT/) | 30 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | CLCOM, ECLCO, INICO |
| 136544 | [DCLPR](routines/136544-DCLPR/) | 31 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | CLTOT, DCPOO, RCPOO |
| 136603 | [REMSG](routines/136603-REMSG/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | RTDIS |
| 136613 | [WRMSG](routines/136613-WRMSG/) | 29 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | WSNRC |
| 136650 | [SNMSG](routines/136650-SNMSG/) | 29 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | WSNRC |
| 136705 | [RCMSG](routines/136705-RCMSG/) | 28 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JMP I resident:SPOP | WSNRC |
| 136741 | [CRDIR](routines/136741-CRDIR/) | 351 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I CRDIR+513, JPL I COLDE, JPL I GNAMT, JPL I TUSSY, JPL I resident:LOCK/XLOCK, JPL I GDIRI, JMP I CRDIR+525, JPL I GDIRE, JPL I GDIRT, JMP I CRDIR+516, JPL I resident:UNLOC/XUNLO, JPL I GSSIZ, JPL I GDIRA, JPL I COPYS, JPL I GDEVB, JPL I WTAPE, JPL I CL1DB, JPL I PDDRT, JPL I ALBIT, JPL I GSIZE, JPL I WBFBU, JPL I RCBLO, JPL I RELBU, JPL I WCBLO, JPL I OUTRC, JPL I OCTAL, JPL I ALPAG, JPL I GDDRT, JPL I resident:COPYB, JPL I WDIRS, JMP I resident:SPOP | - |
| 137500 | [ALBIT](routines/137500-ALBIT/) | 153 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I GDIRT, JMP I ALBIT+220, JPL I CLPAR, JPL I GSIZE, JPL I GDEVB, JPL I SETBL, JPL I WCBLO, JMP I resident:SPOP | CRDIR |
| 137731 | [RNDIR](routines/137731-RNDIR/) | 119 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I VERSN+10, JPL I COLDE, JPL I GNAMT, JPL I TUSSY, JPL I resident:LOCK/XLOCK, JPL I GDIRI, JPL I GDIRE, JPL I GDIRT, JPL I resident:UNLOC/XUNLO, JPL I SSIZE, JPL I RBLOC, JPL I COMPS, JPL I COPYS, JPL I WBLOC | - |
| 140120 | [ADDD](routines/140120-ADDD/) | 9 | code or table | asm only | JPL I CL1DB, JPL I GDIRT, JPL I resident:UNLOC/XUNLO | - |
| 140131 | [MOVB](routines/140131-MOVB/) | 1 | code or table | asm only | - | - |
| 140132 | [MOVBF](routines/140132-MOVBF/) | 1 | code or table | asm only | - | - |
| 140133 | [VERSN](routines/140133-VERSN/) | 35 | code or table | asm only | JMP I resident:SPOP, JPL I RELBU, JPL I resident:UNLOC/XUNLO | - |
| 140176 | [ENDIR](routines/140176-ENDIR/) | 66 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSEN, JMP I SBTPH+253, JPL I CLPAR, JMP I SBTPH+301, JPL I COLDE, JPL I resident:LOCK/XLOCK, JPL I GDIRE, JMP I SBTPH+303, JPL I GDIRA, JMP I SBTPH+307, JMP I SBTPH+263, JPL I GNFLA, JPL I TUSSY, JPL I GSSIZ, JPL I GNAMT | - |
| 140300 | [ISETP](routines/140300-ISETP/) | 1 | code or table | asm only | JMP I SBTPH+303 | - |
| 140301 | [ICLEP](routines/140301-ICLEP/) | 1 | code or table | asm only | - | - |
| 140302 | [ICLNR](routines/140302-ICLNR/) | 1 | code or table | asm only | - | - |
| 140303 | [ICHRE](routines/140303-ICHRE/) | 125 | code or table | asm only | JPL I PNAMT, JMP I SBTPH+303, JPL I GDEVB, JPL I WTAPE, JMP I SBTPH+267, JPL I CLADV, JPL I RBLOC, JMP I SBTPH+263, JMP I SBTPH+256, JPL I COMPS, JPL I GDIRI, JPL I RELBU, JPL I resident:COPYB, JPL I CHDSI, JPL I FUSEB, JPL I resident:LOCK/XLOCK, JPL I resident:UNLOC/XUNLO, JPL I FOBJB, JPL I WBFBU, JPL I FBFBU, JMP I SBTPH+171 | - |
| 140500 | [WGLOB](routines/140500-WGLOB/) | 1 | code or table | asm only | - | - |
| 140501 | [RGLOB](routines/140501-RGLOB/) | 3 | code or table | asm only | - | - |
| 140504 | [CNREK](routines/140504-CNREK/) | 4 | code or table | asm only | - | - |
| 140510 | [LBIT](routines/140510-LBIT/) | 1 | code or table | asm only | JPL I RUSER | - |
| 140511 | [LBITP](routines/140511-LBITP/) | 1 | code or table | asm only | JMP I SBTPH+263 | - |
| 140512 | [SBIT](routines/140512-SBIT/) | 1 | code or table | asm only | - | - |
| 140513 | [SBITP](routines/140513-SBITP/) | 1 | code or table | asm only | - | - |
| 140514 | [LBTPH](routines/140514-LBTPH/) | 1 | code or table | asm only | - | - |
| 140515 | [SBTPH](routines/140515-SBTPH/) | 213 | code or table | asm only | JPL I RUSEB, JPL I ROBJE, JMP I SBTPH+263, JPL I WOBJE, JPL I ROBJB, JPL I JNALL, JPL I RUSER, JPL I WUSER, JPL I resident:UNLOC/XUNLO, JPL I GNEXM, JMP I resident:SPOP, JPL I GMAIN, JMP I ENDIR+7, JPL I CL1DB, JPL I GDIRT | - |
| 141042 | [RLDIR](routines/141042-RLDIR/) | 146 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I RLDIR+174, JPL I resident:LOCK/XLOCK, JPL I GDIRI, JMP I RLDIR+164, JPL I GDIRA, JPL I TUSEN, JMP I RLDIR+170, JPL I GDIRT, JPL I GNAMT, JPL I TUSSY, JPL I RMVAL, JPL I resident:UNLOC/XUNLO, JPL I WBFBU, JPL I WDIRE, JPL I PDIRT, JPL I CLADV, JPL I REENB, JMP I resident:SPOP | - |
| 141264 | [SMDIR](routines/141264-SMDIR/) | 2 | code or table | asm only | - | - |
| 141266 | [SDDIR](routines/141266-SDDIR/) | 75 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I GDIRI, JPL I GNFLA, JPL I TUSSY, JPL I GDIRT, JPL I PDIRT, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 141401 | [CMDIR](routines/141401-CMDIR/) | 2 | code or table | asm only | - | - |
| 141403 | [CDDIR](routines/141403-CDDIR/) | 84 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I GDIRI, JPL I GDIRA, JPL I GNFLA, JPL I TUSSY, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 141527 | [LIDIR](routines/141527-LIDIR/) | 2 | code or table | asm only | - | - |
| 141531 | [DIRST](routines/141531-DIRST/) | 547 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSEN, JMP I DIRST+1014, JPL I CLPAR, JPL I COLFI, JPL I OUTRC, JMP I DIRST+1010, JPL I GDIRT, JMP I DIRST+776, JPL I COMPS, JPL I resident:COPYB, JPL I GNAMA, JPL I GSIZE, JPL I GDDRT, JPL I RBLOC, JMP I DIRST+1016, JPL I RELBU, JPL I EULOC, JPL I DECIM, JPL I OUTST, JPL I GNAMT, JMP I DIRST+767, JPL I CLEAS, JPL I DDECI, JPL I resident:UNLOC/XUNLO, JMP I DIRST+35, JPL I CLOUT, JMP I resident:SPOP, JMP I DIRST+332 | - |
| 142574 | [CLEAS](routines/142574-CLEAS/) | 16 | code or table | asm only | JPL I OUTRC | DIRST |
| 142614 | [LIMAS](routines/142614-LIMAS/) | 143 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I COLFI, JMP I LIMAS+201, JPL I OUTRC, JPL I GNAMA, JPL I DECIM, JPL I OUTST, JPL I GNAMT, JPL I CLOUT, JMP I resident:SPOP | - |
| 143033 | [DMSTU](routines/143033-DMSTU/) | 2 | code or table | asm only | - | - |
| 143035 | [DUDIR](routines/143035-DUDIR/) | 35 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I COLDE, JPL I GNAMA, JPL I GDIRE, JPL I GSSIZ, JPL I COLFI, JPL I GDIRT | - |
| 143100 | [MOVNN](routines/143100-MOVNN/) | 1 | code or table | asm only | - | - |
| 143101 | [MOVNA](routines/143101-MOVNA/) | 1 | code or table | asm only | - | - |
| 143102 | [MOVNP](routines/143102-MOVNP/) | 1 | code or table | asm only | - | - |
| 143103 | [MOVAN](routines/143103-MOVAN/) | 1 | code or table | asm only | - | - |
| 143104 | [MOVAA](routines/143104-MOVAA/) | 1 | code or table | asm only | - | - |
| 143105 | [MOVAP](routines/143105-MOVAP/) | 1 | code or table | asm only | JPL I SSIZE | - |
| 143106 | [MOVPN](routines/143106-MOVPN/) | 1 | code or table | asm only | - | - |
| 143107 | [MOVPA](routines/143107-MOVPA/) | 1 | code or table | asm only | - | - |
| 143110 | [MOVPP](routines/143110-MOVPP/) | 45 | code or table | asm only | JPL I RBLOC, JPL I resident:COPYB, JPL I RELBU, JPL I DUMP, JPL I OUTRC, JPL I CLOUT, JMP I resident:SPOP | - |
| 143165 | [DLMST](routines/143165-DLMST/) | 74 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I DCOLD, JPL I resident:LOCK/XLOCK, JPL I GDIRE, JPL I DCPOO, JPL I PDIRT, JPL I GNAMA, JPL I SETBL, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL DLMST+45 | - |
| 143277 | [CHDIR](routines/143277-CHDIR/) | 1 | code or table | asm only | - | - |
| 143300 | [LDATX](routines/143300-LDATX/) | 1 | code or table | asm only | - | - |
| 143301 | [LDXTX](routines/143301-LDXTX/) | 1 | code or table | asm only | - | - |
| 143302 | [LDDTX](routines/143302-LDDTX/) | 1 | code or table | asm only | - | - |
| 143303 | [LDBTX](routines/143303-LDBTX/) | 1 | code or table | asm only | JPL I resident:EMCOM/SPUSH | - |
| 143304 | [STATX](routines/143304-STATX/) | 1 | code or table | asm only | JPL I TUSSY | - |
| 143305 | [STZTX](routines/143305-STZTX/) | 1 | code or table | asm only | - | - |
| 143306 | [STDTX](routines/143306-STDTX/) | 77 | code or table | asm only | JPL I COLDE, JPL I resident:LOCK/XLOCK, JPL I GDIRE, JPL I GDIRT, JPL I resident:UNLOC/XUNLO, JPL I GNFLA, JPL I SSIZE, JPL I RBLOC, JPL I CHANG, JPL I WBLOC, JMP I resident:SPOP | - |
| 143423 | [CRUSE](routines/143423-CRUSE/) | 252 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I CRUSE+342, JPL I SEPST, JPL I resident:LOCK/XLOCK, JPL I GETCH, JPL I GMAIN, JMP I CRUSE+276, JPL I GDIRI, JMP I CRUSE+322, JPL I GDIRT, JPL I GNFLA, JPL I TUSSY, JMP I CRUSE+334, JPL I GMUSI, JPL I GUSEN, JPL I GUSEI, JMP I CRUSE+326, JMP I CRUSE+340, JPL I RUSER, JPL I RUSEB, JPL I SETBL, JPL I COPYS, JPL I GDATE, JPL I WUSER, JPL I CHNUS, JPL I resident:UNLOC/XUNLO, JPL I WDIRE, JMP I resident:SPOP, JMP I CRUSE+50 | - |
| 144017 | [RNUSE](routines/144017-RNUSE/) | 166 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I COLUN, JMP I RNUSE+241, JPL I GNFLA, JPL I TUSSY, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I GDIRT, JPL I GMUSI, JPL I GUSEN, JPL I GUSEI, JPL I RUSER, JPL I COPYS, JPL I WUSER, JPL I RMUSF, JPL I CHNUS, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I RUSEB | - |
| 144265 | [DLUSE](routines/144265-DLUSE/) | 75 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I COLUN, JMP I ALPOF+165, JPL I GNFLA, JPL I TUSSY, JPL I resident:LOCK/XLOCK, JPL I GDIRT, JMP I ALPOF+167, JPL I RUSER, JMP I ALPOF+173, JPL I RUSEB | - |
| 144400 | [ALPOF](routines/144400-ALPOF/) | 138 | code or table | asm only | JPL I RUSEB, JPL I RUSER, JPL I WUSER, JPL I RMUSF, JPL I resident:UNLOC/XUNLO, JPL I GDDRT, JPL I PDDRT, JPL I SETBL, JPL I GDIRT, JMP I resident:SPOP, JPL I resident:LOCK/XLOCK | - |
| 144612 | [GIUSE](routines/144612-GIUSE/) | 109 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I COLUN, JPL I GNFLA, JPL I TUSSY, JPL I CLPAR, JPL I GDIRT, JPL I resident:LOCK/XLOCK, JPL I GDDRT, JPL I PDDRT, JPL I WDIRE, JPL I RUSER, JPL I WUSER, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 144767 | [TAOBL](routines/144767-TAOBL/) | 2 | code or table | read | - | - |
| 144771 | [GIOBL](routines/144771-GIOBL/) | 147 | code or table | read | JPL I resident:EMCOM/SPUSH, JPL I COLUN, JMP I GIOBL+220, JPL I GNFLA, JPL I TUSSY, JPL I CLPAR, JPL I RUSER, JPL I GDDRT, JPL I FINDX, JPL I WUSER, JMP I resident:SPOP, JPL I RUSEB | - |
| 145214 | [TAUSE](routines/145214-TAUSE/) | 112 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I COLUN, JPL I GNFLA, JPL I TUSSY, JPL I CLPAR, JPL I GDIRT, JPL I resident:LOCK/XLOCK, JPL I RUSER, JPL I RUSEB, JPL I WUSER, JPL I GDDRT, JPL I PDDRT, JPL I WDIRE, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 145374 | [LIUSE](routines/145374-LIUSE/) | 2 | code or table | asm only | - | - |
| 145376 | [USEST](routines/145376-USEST/) | 404 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSEN, JMP I USEST+216, JPL I CLPAR, JPL I COLFI, JPL I SEPST, JPL I GDIRT, JPL I resident:LOCK/XLOCK, JPL I COMPS, JPL I RUSER, JMP I USEST+137, JPL I RUSEB, JPL I resident:UNLOC/XUNLO, JPL I CLOUT, JMP I resident:SPOP, JPL I resident:COPYB, JPL I EULOC, JPL I OUTRC, JPL I DECIM, JPL I OUTST, JMP I USEST+607, JPL I LDATE, JPL I LACCW, JPL I DDECI, JMP I USEST+140 | - |
| 146222 | [DUUSE](routines/146222-DUUSE/) | 82 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I CLPAR, JPL I COLFI, JPL I GDIRI, JPL I GDIRT, JPL I RUSER, JPL I resident:COPYB, JPL I RUSEB, JPL I DUMP, JPL I OUTRC, JPL I CLOUT, JMP I resident:SPOP | - |
| 146344 | [CHUSE](routines/146344-CHUSE/) | 98 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I GDIRI, JPL I GDIRT, JPL I resident:UNLOC/XUNLO, JPL I GNFLA, JPL I RUSER, JPL I CHANG, JPL I WUSER, JMP I resident:SPOP | - |
| 146506 | [CHANP](routines/146506-CHANP/) | 124 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSEN, JPL I CLPAR, JPL I GMAIN, JPL I GNFLA, JPL I RUSER, JPL I RUSEB, JPL I WUSER, JPL I GUSEN, JPL I GNEXM, JPL I GDIRA, JPL I resident:LOCK/XLOCK, JPL I GUSEI, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 146702 | [CLPAS](routines/146702-CLPAS/) | 49 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I COLUN, JPL I GDIRA, JPL I GNFLA, JPL I resident:LOCK/XLOCK, JPL I RUSER, JPL I WUSER, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 146763 | [CRFRI](routines/146763-CRFRI/) | 125 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSEN, JPL I CLPAR, JPL I GMAIN, JPL I GDIRA, JPL I GNFLA, JPL I resident:LOCK/XLOCK, JPL I GUSEI, JPL I RUSER, JPL I RUSEB, JPL I WUSER, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I GMUSI | - |
| 147160 | [DLFRI](routines/147160-DLFRI/) | 89 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSEN, JPL I CLPAR, JPL I GMAIN, JPL I GDIRA, JPL I GNFLA, JPL I resident:LOCK/XLOCK, JPL I GUSEI, JPL I RUSER, JPL I WUSER, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I RUSEB | - |
| 147311 | [SFRIA](routines/147311-SFRIA/) | 102 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSEN, JPL I CLPAR, JPL I GMAIN, JPL I GDIRA, JPL I GNFLA, JPL I resident:LOCK/XLOCK, JPL I GUSEI, JPL I RUSER, JPL I WUSER, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I RUSEB | - |
| 147457 | [SIFRI](routines/147457-SIFRI/) | 31 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I CLPAR, JPL I resident:PUT1L, JMP I resident:SPOP | - |
| 147516 | [LIFRI](routines/147516-LIFRI/) | 147 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSEN, JPL I CLPAR, JPL I COLFI, JPL I GMAIN, JPL I GDIRA, JPL I resident:LOCK/XLOCK, JPL I RUSER, JPL I resident:COPYB, JPL I RUSEB, JPL I GUSEN, JPL I COMPS, JPL I resident:UNLOC/XUNLO, JPL I CLOUT, JMP I resident:SPOP, JPL I OUTRC, JPL I DECIM, JPL I OUTST, JPL I LACCW, JMP I LIFRI+72 | - |
| 147741 | [TESDI](routines/147741-TESDI/) | 2 | code or table | asm only | - | - |
| 147743 | [REGDI](routines/147743-REGDI/) | 286 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JMP I DEPO+2052, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I GDIRI, JMP I DEPO+2060, JPL I GDIRT, JPL I resident:UNLOC/XUNLO, JPL I GNFLA, JMP I DEPO+2056, JMP I DEPO+2054, JPL I resident:M2MEX, JPL I RUSER, JPL I RUSEB, JPL I PDIRT, JPL I GSIZE, JPL I OUTRC | - |
| 150401 | [APIOF](routines/150401-APIOF/) | 1 | code or table | asm only | - | - |
| 150402 | [APION](routines/150402-APION/) | 3 | code or table | asm only | - | - |
| 150405 | [PIOF](routines/150405-PIOF/) | 1 | code or table | asm only | - | - |
| 150406 | [SEX](routines/150406-SEX/) | 1 | code or table | asm only | - | - |
| 150407 | [REX](routines/150407-REX/) | 1 | code or table | asm only | - | - |
| 150410 | [PONN](routines/150410-PONN/) | 2 | code or table | asm only | JPL I GDDRT | - |
| 150412 | [PION](routines/150412-PION/) | 3 | code or table | asm only | JMP I DEPO+2056, JPL I WBFBU | - |
| 150415 | [IOXT](routines/150415-IOXT/) | 1 | code or table | asm only | JMP I DEPO+2056 | - |
| 150416 | [EXAM](routines/150416-EXAM/) | 1 | code or table | asm only | JPL I GSIZE | - |
| 150417 | [DEPO](routines/150417-DEPO/) | 1091 | code or table | asm only | JMP I DEPO+2056, JPL I GDEVB, JPL I SETBL, JPL I WBLOC, JPL I ALPAG, JMP I DEPO+257, JPL I GPAGA, JMP I DEPO+323, JPL I TPAGF, JPL I OUTRC, JPL I OUTFN, JMP I DEPO+372, JMP I DEPO+563, JPL I RUSER, JPL I RUSEB, JMP I DEPO+104, JMP I DEPO+122, JMP I DEPO+533, JMP I DEPO+1001, JMP I DEPO+214, JPL I DPAGA, JMP I DEPO+1043, JMP I DEPO+1405, JPL I WUSER, JPL I NGUSN, JPL I OUTST, JPL I DDECI, JMP I DEPO+1464, JMP I DEPO+422, JMP I DEPO+1213, JMP I DEPO+1255, JPL I ROBJE, JPL I WOBJE, JPL I ROBJB, JPL I LSFN, JMP I DEPO+622, JMP I DEPO+627, JPL I GDDRT, JPL I PDDRT, JPL I WBFBU, JPL I WDIRE, JPL I GDIRT, JPL I resident:LOCK/XLOCK, JPL I PDIRT, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 152522 | [GPAGA](routines/152522-GPAGA/) | 379 | code or table | asm only | JPL I RCBLO, JPL I RELBU, JPL I GDEVB, JPL I WBLOC, JPL I OUTRC, JPL I OCTAL, JPL I GDDRT, JMP I DEPO+2056, JPL I ROBJE, JPL I ROBJB, JPL I FINDX, JPL I resident:ER126/ERRFA | DEPO |
| 153315 | [OUTFN](routines/153315-OUTFN/) | 96 | code or table | asm only | JPL I OUTRC, JPL I LSFN, JPL I DDECI | DEPO |
| 153455 | [LSFN](routines/153455-LSFN/) | 64 | code or table | asm only | JPL I NGUSN, JMP I DEPO+2056, JPL I OUTRC, JPL I OUTST, JPL I ROBJE, JPL I GPREV, JPL I DECIM | DEPO, OUTFN |
| 153555 | [DPAGA](routines/153555-DPAGA/) | 192 | code or table | asm only | JPL I OUTRC, JMP I DEPO+2032, JPL I GDDRT, JMP I DEPO+2056, JPL I ROBJE, JPL I ROBJB, JPL I RINDX, JPL I WINDX, JPL I PDDRT, JPL I WOBJE | DEPO |
| 154055 | [RSFAC](routines/154055-RSFAC/) | 2 | code or table | asm only | - | - |
| 154057 | [RTSFA](routines/154057-RTSFA/) | 109 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I resident:COPYB, JPL I resident:M2MEX, JPL I resident:LOCK/XLOCK, JPL I XRTRF, JPL I resident:UNLOC/XUNLO, JPL I resident:FILUS, JMP I resident:SPOP | - |
| 154234 | [XRTRF](routines/154234-XRTRF/) | 45 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:COPYB, JPL I resident:FILUS, JMP I resident:SPOP | RTSFA |
| 154311 | [RLFAC](routines/154311-RLFAC/) | 2 | code or table | asm only | - | - |
| 154313 | [RTLFA](routines/154313-RTLFA/) | 44 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I resident:M2MEX, JPL I resident:LOCK/XLOCK, JPL I resident:FILUS, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 154367 | [DUPAG](routines/154367-DUPAG/) | 103 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I CLPAR, JPL I COLFI, JPL I resident:LOCK/XLOCK, JPL I GDIRI, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JPL I GSIZE, JPL I RBLOC, JPL I resident:COPYB, JPL I RELBU, JPL I BDUMP, JPL I OUTRC, JPL I CLOUT, JMP I resident:SPOP | - |
| 154536 | [CHPAG](routines/154536-CHPAG/) | 93 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I GDIRI, JPL I GDIRA, JPL I GNFLA, JPL I resident:UNLOC/XUNLO, JPL I GSIZE, JPL I RBLOC, JPL I CHANG, JPL I WBLOC, JMP I resident:SPOP | - |
| 154673 | [DUBIT](routines/154673-DUBIT/) | 118 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I CLPAR, JPL I COLFI, JPL I resident:LOCK/XLOCK, JPL I GDIRI, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JPL I GSIZE, JPL I FBFBU, JPL I WBFBL, JPL I RBFBL, JPL I resident:COPYB, JPL I DUMP, JPL I OUTRC, JPL I CLOUT, JMP I resident:SPOP | - |
| 155061 | [CHBIT](routines/155061-CHBIT/) | 120 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I GDIRI, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JPL I GNFLA, JPL I GSIZE, JPL I FBFBU, JPL I WBFBL, JPL I RBFBL, JPL I CHANG, JMP I resident:SPOP | - |
| 155251 | [DUOBJ](routines/155251-DUOBJ/) | 70 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I COLUN, JPL I CLPAR, JPL I COLFI, JPL I ROBJE, JPL I resident:COPYB, JPL I ROBJB, JPL I DUMP, JPL I OUTRC, JPL I CLOUT, JMP I resident:SPOP | - |
| 155357 | [CHOBJ](routines/155357-CHOBJ/) | 71 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I COLUN, JPL I GDIRA, JPL I GNFLA, JPL I CLPAR, JPL I resident:LOCK/XLOCK, JPL I ROBJE, JPL I CHANG, JPL I WOBJE, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 155466 | [DEUFI](routines/155466-DEUFI/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | - |
| 155476 | [LIFIL](routines/155476-LIFIL/) | 2 | code or table | asm only | - | - |
| 155500 | [FILST](routines/155500-FILST/) | 844 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I FILST+370, JPL I COLFI, JPL I REMCH, JMP I FILST+1175, JPL I TUSSY, JPL I COMPS, JPL I SEPOB, JPL I GDIRA, JPL I COPYS, JPL I RUSER, JPL I RUSEB, JPL I GUSEN, JPL I GMUSI, JPL I SEPFS, JMP I FILST+373, JPL I GVERS, JPL I ROBJE, JPL I resident:COPYB, JPL I ROBJB, JMP I FILST+415, JPL I GPREV, JPL I resident:UNLOC/XUNLO, JPL I CLOUT, JMP I resident:SPOP, JPL I GFILN, JPL I EULOC, JMP I FILST+1442, JPL I GFIAC, JMP I FILST+351, JMP I FILST+1157, JPL I OUTRC, JPL I DECIM, JPL I OUTST, JMP I FILST+1423, JPL I GNFLA, JPL I LEASP, JPL I LACCW, JPL I DDECI, JPL I LDATE, JPL I OCTAL, JPL I resident:LOCK/XLOCK, JPL I resident:FILUS, JMP I FILST+1320, JMP I FILST+365, JMP I FILST+537, JMP I FILST+1202, JPL I DLOBJ, JPL I WBFBU, JPL I FERRO | - |
| 157214 | [LEASP](routines/157214-LEASP/) | 25 | code or table | asm only | JPL I OUTRC | FILST |
| 157245 | [SIFIA](routines/157245-SIFIA/) | 2 | code or table | asm only | - | - |
| 157247 | [SDFIA](routines/157247-SDFIA/) | 102 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSEN, JPL I TUSSY, JPL I CLPAR, JPL I GMAIN, JPL I RUSER, JPL I WUSER, JPL I resident:PUT1L, JMP I resident:SPOP | - |
| 157415 | [RESFI](routines/157415-RESFI/) | 203 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I RESFI+267, JPL I GFILI, JPL I ROBJE, JMP I RESFI+271, JMP I RESFI+260, JPL I SDATF, JPL I ROBJB, JPL I GDIRA, JPL I resident:UNLOC/XUNLO, JPL I OUTRC, JPL I GUSEN, JPL I OUTST, JPL I DECIM, JPL I WOBJE, JMP I resident:SPOP, JPL I CDATF | - |
| 157730 | [UNDIR](routines/157730-UNDIR/) | 96 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSEN, JPL I CLPAR, JPL I COLDE, JPL I resident:LOCK/XLOCK, JPL I GDIRE, JPL I GDIRA, JPL I GNAMT, JPL I TUSSY, JPL I GSSIZ, JPL I CLADV, JPL I REENB, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I GMAIN | - |
| 160070 | [SMSSI](routines/160070-SMSSI/) | 68 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I COLDE, JPL I GNAMA, JPL I GDIRE, JPL I CLPAR, JPL I CHDEN, JPL I GDNMT, JPL I PDNMT, JMP I resident:SPOP | - |
| 160174 | [MSDIA](routines/160174-MSDIA/) | 2 | code or table | asm only | - | MFFSC |
| 160176 | [MSDIU](routines/160176-MSDIU/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | MFFSC |
| 160206 | [SDIAV](routines/160206-SDIAV/) | 2 | code or table | asm only | - | - |
| 160210 | [SDIUN](routines/160210-SDIUN/) | 54 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JPL I GDIRI, JPL I GDIRA, JPL I GNFLA, JPL I TUSSY, JPL I resident:LOCK/XLOCK, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 160276 | [LIALL](routines/160276-LIALL/) | 113 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I CLPAR, JPL I COLFI, JPL I EULOC, JPL I GDIRT, JPL I COMPS, JPL I GNAMT, JPL I GTOPF, JPL I LSTFI, JPL I OUTRC, JPL I CLOUT, JMP I resident:SPOP | - |
| 160457 | [LSTFI](routines/160457-LSTFI/) | 145 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I OUTRC, JPL I DECIT, JPL I GDIRA, JPL I resident:COPYB, JPL I GUSEN, JPL I ROBJE, JPL I ROBJB, JPL I GPREV, JPL I OUTST, JPL I DECIM, JMP I resident:SPOP, JPL I FERRO | LIALL |
| 160700 | [FILOG](routines/160700-FILOG/) | 73 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I FILOG+66, JPL I COMPS, JPL I TUSSY, JMP I resident:SPOP | - |
| 161011 | [STARS](routines/161011-STARS/) | 286 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JMP I STARS+417, JPL I INPER, JPL I FPERI, JPL I FINDQ, JMP I STARS+426, JPL I resident:LOGPH, JPL I resident:DFXER/XGTDF, JPL I resident:M1MEX/MTOMA, JMP I STARS+412, JMP I STARS+375, JPL I RUSER, JPL I resident:ER126/ERRFA, JPL I OUTRC, JPL I RUSEB, JMP I STARS+421, JPL I ROBJE, JPL I WOBJE, JPL I DEABB, JMP I STARS+21, JMP I resident:SPOP | - |
| 161447 | [STSPL](routines/161447-STSPL/) | 81 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I INPER, JPL I FPERI, JPL I FINDQ, JPL I resident:LOCK/XLOCK, JPL I SETBL, JPL I APPEQ, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 161570 | [RESTS](routines/161570-RESTS/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | - |
| 161600 | [ABORS](routines/161600-ABORS/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH | - |
| 161610 | [STPRI](routines/161610-STPRI/) | 10 | code or table | asm only | JPL I resident:EMCOM/SPUSH | - |
| 161622 | [STAPR](routines/161622-STAPR/) | 192 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I INPER, JMP I STAPR+254, JPL I FPERI, JPL I FINDQ, JPL I LOCKQ, JPL I resident:LOGPH, JMP I STAPR+246, JPL I resident:M1MEX/MTOMA, JPL I GETCH, JPL I PUTCH, JPL I GMUSI, JPL I TUSSY, JPL I TUSRT, JPL I UNLCQ, JMP I resident:SPOP | - |
| 162122 | [LSPOQ](routines/162122-LSPOQ/) | 210 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I INPER, JMP I LSPOQ+263, JPL I FPERI, JPL I COLFI, JPL I FINDQ, JPL I resident:LOCK/XLOCK, JPL I LOCKQ, JPL I OUTRC, JPL I resident:M1MEX/MTOMA, JPL I SOUTB, JPL I PRFIN, JMP I LSPOQ+246, JPL I READQ, JPL I WRITQ, JPL I UNLCQ, JPL I CLOUT, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I GDIRT | - |
| 162444 | [PRFIN](routines/162444-PRFIN/) | 375 | code or table | asm only | JPL I REMCH, JPL I GETCH, JPL I SOUTB, JMP I PRFIN+465, JPL I OUTRC, JPL I DECIM, JPL I DEABB, JMP I PRFIN+365, JPL I GFILI, JPL I GDIRT, JPL I resident:UNLOC/XUNLO, JPL I ROBJE, JMP I LSPOQ+265, JPL I ROBJB, JPL I DDECI, JPL I OUTST, JMP I PRFIN+57, JMP I PRFIN+23 | LSPOQ |
| 163233 | [MAPST](routines/163233-MAPST/) | 2 | code or table | asm only | - | APSPF |
| 163235 | [APPES](routines/163235-APPES/) | 355 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I CLPAR, JMP I FDSTA+33, JPL I DLPAR, JPL I REMCH, JPL I INRPR, JPL I FPERI, JPL I SINBT, JPL I OUTRC, JPL I SOUTB, JPL I COMPS, JPL I COPYS, JPL I resident:LOCK/XLOCK, JPL I MDEAB, JPL I resident:FILUS, JPL I TUSEN, JMP I FDSTA+35, JPL I GMAIN, JPL I GUSEN, JPL I GNAMR, JMP I FDSTA+42, JPL I FINDQ, JMP I SSPR1+11, JPL I GETCH, JPL I APPST, JPL I PUTCH, JMP I SSPR1+13, JPL I SPACI | - |
| 164000 | [FDSTA](routines/164000-FDSTA/) | 35 | code or table | asm only | JPL I APPEQ, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JPL I GDIRT | - |
| 164043 | [SSPR1](routines/164043-SSPR1/) | 67 | code or table | asm only | JMP I APPES+447, JPL I GBUF, JPL I COPYS, JPL I resident:UNLOC/XUNLO, JPL I resident:FILUS, JPL I RBUF | - |
| 164146 | [RMSPF](routines/164146-RMSPF/) | 2 | code or table | asm only | - | - |
| 164150 | [DELES](routines/164150-DELES/) | 123 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I INPER, JMP I TUSE+1, JPL I FPERI, JPL I CLPAR, JPL I SDEAB, JMP I TUSE+10, JPL I FINDQ, JPL I resident:LOCK/XLOCK, JPL I LOCKQ, JMP I TUSME+10, JPL I READQ, JMP I TUSE+3, JPL I COMPS | - |
| 164343 | [CURR](routines/164343-CURR/) | 32 | code or table | asm only | JPL I TUSRT, JPL I GETCH | - |
| 164403 | [SENDS](routines/164403-SENDS/) | 51 | code or table | asm only | JPL I PUTCH, JPL I GMUSI, JMP I TUSE+3, JPL I TUSSY, JPL I FERRO, JPL I WRITQ, JPL I UNLCQ, JMP I TUSE+1 | - |
| 164466 | [VERSI](routines/164466-VERSI/) | 74 | code or table | asm only | JMP I TUSE+1, JMP I TUSME+3, JPL I GFILI, JMP I TUSME+10, JPL I GUSEN, JPL I GUSEI, JPL I ROBJE, JPL I DLPAG, JPL I CUSED, JPL I resident:LOCK/XLOCK, JPL I resident:UNLOC/XUNLO | - |
| 164600 | [PUSTX](routines/164600-PUSTX/) | 1 | code or table | asm only | - | - |
| 164601 | [FSPSM](routines/164601-FSPSM/) | 3 | code or table | asm only | - | - |
| 164604 | [SEMPL](routines/164604-SEMPL/) | 3 | code or table | asm only | - | - |
| 164607 | [SPSEM](routines/164607-SPSEM/) | 3 | code or table | asm only | - | - |
| 164612 | [USPSM](routines/164612-USPSM/) | 3 | code or table | asm only | - | - |
| 164615 | [IOPA1](routines/164615-IOPA1/) | 4 | code or table | asm only | - | - |
| 164621 | [IOPA2](routines/164621-IOPA2/) | 4 | code or table | asm only | - | - |
| 164625 | [EPHOL](routines/164625-EPHOL/) | 2 | code or table | asm only | - | - |
| 164627 | [EPHTI](routines/164627-EPHTI/) | 1 | code or table | asm only | - | - |
| 164630 | [BPHOL](routines/164630-BPHOL/) | 12 | code or table | asm only | - | - |
| 164644 | [ASTR](routines/164644-ASTR/) | 2 | code or table | asm only | - | - |
| 164646 | [SPDEV](routines/164646-SPDEV/) | 1 | code or table | asm only | - | - |
| 164647 | [WSWGP](routines/164647-WSWGP/) | 1 | code or table | asm only | - | - |
| 164650 | [XXREG](routines/164650-XXREG/) | 8 | code or table | asm only | - | - |
| 164660 | [TSPON](routines/164660-TSPON/) | 12 | code or table | asm only | JPL I WOBJE | - |
| 164674 | [TUSME](routines/164674-TUSME/) | 9 | code or table | asm only | JPL I GDIRT, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 164705 | [TUSE](routines/164705-TUSE/) | 9 | code or table | asm only | JPL I UNLCQ | - |
| 164716 | [TAPPB](routines/164716-TAPPB/) | 8 | code or table | asm only | - | - |
| 164726 | [T4SPA](routines/164726-T4SPA/) | 3 | code or table | asm only | JMP I DELES+44 | - |
| 164731 | [TCOPS](routines/164731-TCOPS/) | 4 | code or table | asm only | - | - |
| 164735 | [TCOPY](routines/164735-TCOPY/) | 3 | code or table | asm only | - | - |
| 164740 | [TBYTS](routines/164740-TBYTS/) | 3 | code or table | asm only | - | - |
| 164743 | [GIVES](routines/164743-GIVES/) | 1 | code or table | asm only | - | - |
| 164744 | [TBYTE](routines/164744-TBYTE/) | 3 | code or table | asm only | - | - |
| 164747 | [TINFI](routines/164747-TINFI/) | 5 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I CLPAR | - |
| 164754 | [TKOMM](routines/164754-TKOMM/) | 2 | code or table | asm only | - | - |
| 164756 | [TWSTA](routines/164756-TWSTA/) | 17 | code or table | asm only | JPL I resident:LOCK/XLOCK | - |
| 164777 | [COMME](routines/164777-COMME/) | 18 | code or table | asm only | JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 165021 | [TOSTR](routines/165021-TOSTR/) | 2 | code or table | asm only | - | - |
| 165023 | [OFSTR](routines/165023-OFSTR/) | 2 | code or table | asm only | - | - |
| 165025 | [OUSTR](routines/165025-OUSTR/) | 5 | code or table | asm only | - | - |
| 165032 | [TAKES](routines/165032-TAKES/) | 3 | code or table | asm only | - | - |
| 165035 | [OPSTR](routines/165035-OPSTR/) | 11 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I CLPAR | - |
| 165050 | [GESTR](routines/165050-GESTR/) | 5 | code or table | asm only | JPL I resident:LOCK/XLOCK | - |
| 165055 | [PRSTR](routines/165055-PRSTR/) | 4 | code or table | asm only | - | - |
| 165061 | [RTACN](routines/165061-RTACN/) | 10 | code or table | asm only | JPL I resident:UNLOC/XUNLO | - |
| 165073 | [ACNAM](routines/165073-ACNAM/) | 13 | code or table | asm only | JMP I resident:SPOP | - |
| 165110 | [QUANT](routines/165110-QUANT/) | 3 | code or table | asm only | - | - |
| 165113 | [SPOPL](routines/165113-SPOPL/) | 8 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I OUTRC | - |
| 165123 | [FDCLD](routines/165123-FDCLD/) | 30 | code or table | asm only | JPL I DDECI, JPL I OUTRC, JMP I resident:SPOP | - |
| 165161 | [INRPR](routines/165161-INRPR/) | 6 | code or table | asm only | JPL I resident:EMCOM/SPUSH | APPES |
| 165167 | [MINPR](routines/165167-MINPR/) | 2 | code or table | asm only | - | - |
| 165171 | [INPER](routines/165171-INPER/) | 78 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I DLPAR, JPL I CLPAR, JPL I GFILI, JPL I GDIRT, JPL I resident:UNLOC/XUNLO, JPL I ROBJE, JPL I ROBJB, JMP I resident:SPOP | BSPRI, DELES, DSCON, LSFOR, LSPOQ, MSPQE, SNSPC, SSFOR, STAPR, STARS, STSPL |
| 165307 | [FPERI](routines/165307-FPERI/) | 42 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I ROBJE, JPL I ROBJB, JMP I resident:SPOP | APPES, BSPRI, DELES, DSCON, LSFOR, LSPOQ, MSPQE, SNSPC, SSFOR, STAPR, STARS, STSPL |
| 165361 | [FFILI](routines/165361-FFILI/) | 134 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I READQ, JPL I SDEAB, JPL I COMPS, JPL I resident:ER126/ERRFA, JPL I WRITQ, JMP I resident:SPOP | MSPQE, SNSPC |
| 165567 | [MSPQE](routines/165567-MSPQE/) | 137 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I INPER, JMP I SSDIS+173, JPL I FPERI, JPL I CLPAR, JPL I SDEAB, JPL I COMPS, JMP I SSDIS+172, JMP I SSDIS+223, JPL I FINDQ, JPL I resident:LOCK/XLOCK, JPL I LOCKQ, JPL I FFILI, JMP I SSDIS+214, JPL I TUSSY | - |
| 166000 | [SSDIS](routines/166000-SSDIS/) | 163 | code or table | asm only | JMP I SSDIS+213, JPL I GMUSI, JPL I READQ, JPL I WRITQ, JPL I UNLCQ, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JMP I MSPQE+100 | - |
| 166243 | [SNSPC](routines/166243-SNSPC/) | 183 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I INPER, JMP I SNSPC+234, JPL I FPERI, JPL I CLPAR, JPL I SDEAB, JMP I SNSPC+243, JPL I FINDQ, JPL I resident:LOCK/XLOCK, JPL I LOCKQ, JPL I FFILI, JMP I SNSPC+236, JPL I READQ, JPL I GMUSI, JPL I TUSSY, JPL I WRITQ, JPL I UNLCQ, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP, JMP I SNSPC+42 | - |
| 166532 | [FWSPR](routines/166532-FWSPR/) | 7 | code or table | asm only | JPL I resident:EMCOM/SPUSH | - |
| 166541 | [BSPRI](routines/166541-BSPRI/) | 169 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I INPER, JMP I BSPRI+220, JPL I FPERI, JPL I CLPAR, JPL I FINDQ, JPL I LOCKQ, JPL I resident:LOGPH, JPL I resident:M1MEX/MTOMA, JPL I TUSRT, JPL I GMUSI, JPL I TUSSY, JPL I UNLCQ, JMP I resident:SPOP | - |
| 167012 | [DSCON](routines/167012-DSCON/) | 120 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I INPER, JPL I FPERI, JPL I CLPAR, JPL I COMPS, JPL I FINDQ, JPL I resident:M1MEX/MTOMA, JMP I resident:SPOP | - |
| 167202 | [SSFOR](routines/167202-SSFOR/) | 101 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I TUSSY, JPL I INPER, JPL I FPERI, JPL I FINDQ, JPL I CLPAR, JPL I LOCKQ, JPL I resident:LOCK/XLOCK, JPL I resident:M1MEX/MTOMA, JPL I READQ, JPL I WRITQ, JPL I UNLCQ, JPL I resident:UNLOC/XUNLO, JMP I resident:SPOP | - |
| 167347 | [LSFOR](routines/167347-LSFOR/) | 76 | code or table | asm only | JPL I resident:EMCOM/SPUSH, JPL I INPER, JPL I FPERI, JPL I FINDQ, JPL I resident:LOCK/XLOCK, JPL I resident:M1MEX/MTOMA, JPL I resident:UNLOC/XUNLO, JPL I OUTST, JMP I resident:SPOP | - |
| 167463 | [SPORT](routines/167463-SPORT/) | 267 | code or table | asm only | JPL I resident:ER126/ERRFA, JPL I resident:LOGPH, JPL I resident:LOCK/XLOCK, JPL I resident:M2MEX, JPL I resident:OPCAL, JPL I COPYS, JPL I resident:UNLOC/XUNLO, JMP I ESCMA+703, JPL I OPQUE, JPL I FORMS, JPL I SPFPR, JPL I XCRLF, JPL I UTTEX, JPL I G3BUF, JMP I R1PAG+167, JPL I DO1SU, JPL I SETAL, JMP I R1PAG+174, JMP I ESCMA+317 | - |
| 170076 | [ESCMA](routines/170076-ESCMA/) | 462 | code or table | asm only | JPL I RSSPG, JMP I R1PAG+213, JPL I COPBF, JPL I resident:UNLOC/XUNLO, JPL I resident:LOGPH, JMP I ESCMA+317, JPL I resident:ER126/ERRFA, JPL I DO1SU, JMP I SPORT+367, JPL I SETAL, JPL I resident:LOCK/XLOCK, JPL I ACCSP, JMP I R1PAG+174, JMP I SPORT+323, JPL I R3BUF, JMP I R1PAG+167, JMP I SPORT+122, JMP I ESCMA+120, JMP I ESCMA+114, JPL I R1PAG, JPL I resident:DBTRA, JMP I ESCMA+60 | - |
| 171014 | [R1PAG](routines/171014-R1PAG/) | 161 | code or table | asm only | JMP I ESCMA+114, JPL I resident:LOCK/XLOCK, JPL I RSSPG, JPL I COPBF, JPL I resident:UNLOC/XUNLO, JMP I SPORT+367, JPL I OPQUE, JMP I ESCMA+212 | ESCMA |
| 171255 | [SETAL](routines/171255-SETAL/) | 25 | code or table | asm only | JPL I resident:LOGPH | ESCMA, SPORT |
| 171306 | [COPBF](routines/171306-COPBF/) | 54 | code or table | asm only | JPL I RELBU, JPL I resident:UNLOC/XUNLO | ESCMA, R1PAG |
| 171374 | [OPQUE](routines/171374-OPQUE/) | 9 | code or table | asm only | - | R1PAG, SPORT |
| 171405 | [SPFPR](routines/171405-SPFPR/) | 129 | code or table | asm only | JPL I XCRLF, JPL I UTTEX, JPL I XUTTE, JPL I resident:LOCK/XLOCK, JPL I ORTDE, JPL I resident:UNLOC/XUNLO, JPL I ORTDD | SPORT |
| 171606 | [UTTEX](routines/171606-UTTEX/) | 4 | code or table | asm only | - | SPFPR, SPORT |
| 171612 | [XUTTE](routines/171612-XUTTE/) | 13 | code or table | asm only | - | SPFPR |
| 171627 | [XCRLF](routines/171627-XCRLF/) | 8 | code or table | asm only | - | SPFPR, SPORT |
| 171637 | [DO1SU](routines/171637-DO1SU/) | 30 | code or table | asm only | JMP I R1PAG+174 | ESCMA, SPORT |
| 171675 | [SPRIN](routines/171675-SPRIN/) | 47 | code or table | asm only | JPL I resident:LOGPH, JMP I SSPRN | - |
| 171754 | [SSPRN](routines/171754-SSPRN/) | 20 | code or table | asm only | - | SPRIN |
| 172000 | [TLBUF](routines/172000-TLBUF/) | 93 | code or table | asm only | - | - |
| 172135 | [EPPRN](routines/172135-EPPRN/) | 71 | code or table | asm only | JPL I PRIFF, JPL I FDREL, JPL I FDRES, JPL TLBUF+70 | - |
| 172244 | [PRIFF](routines/172244-PRIFF/) | 11 | code or table | asm only | JPL I resident:LOGPH | EPPRN |
| 172257 | [FDRES](routines/172257-FDRES/) | 2 | code or table | asm only | - | EPPRN |
| 172261 | [FDREL](routines/172261-FDREL/) | 39 | code or table | asm only | JPL I resident:BRELE, JPL I resident:BRESE | EPPRN |
| 172330 | [HEAPR](routines/172330-HEAPR/) | 206 | code or table | asm only | JPL I TRAPR+104, JPL I TRAPR+122, JPL I APTXT, JPL I REMCH, JPL I COPYS, JPL I SDEAB, JPL I MDATE, JPL I GDATE | - |
| 172646 | [TRAPR](routines/172646-TRAPR/) | 102 | code or table | asm only | JPL I TRAPR+104, JPL I APTXT | - |
| 173014 | [APTXT](routines/173014-APTXT/) | 56 | code or table | asm only | - | HEAPR, TRAPR |
| 173104 | [FORMS](routines/173104-FORMS/) | 92 | code or table | asm only | - | SPORT |
| 173240 | [ACCSP](routines/173240-ACCSP/) | 201 | code or table | asm only | JMP I ACCSP+262, JMP I ACCSP+270, JMP I ACCSP+263, JMP I ACCSP+264, JPL I resident:LOCK/XLOCK, JPL I resident:COPYB, JPL I resident:UNLOC/XUNLO, JPL I SETBL, JPL I GETCH, JPL I PUTCH, JPL I GDATE | ESCMA |
| 173551 | [FCCLD](routines/173551-FCCLD/) | 151 | code or table | asm only | JMP I TUSRT+30, JMP I TUSRT+21, JMP I TUSRT+46 | TUSRT |
| 174000 | [1BANK](routines/174000-1BANK/) | 128 | code or table | asm only | - | - |
| 174200 | [2BANK](routines/174200-2BANK/) | 1810 | code or table | asm only | - | - |
| 177622 | [CFLUN](routines/177622-CFLUN/) | 1 | data cell | asm only | - | - |
| 177623 | [ENNNT](routines/177623-ENNNT/) | 1 | data cell | asm only | - | - |
| 177624 | [DOORL](routines/177624-DOORL/) | 1 | data cell | asm only | - | - |
| 177625 | [DINCR](routines/177625-DINCR/) | 1 | data cell | asm only | - | - |
| 177626 | [FLMQU](routines/177626-FLMQU/) | 1 | data cell | asm only | - | - |
| 177627 | [FLMFA](routines/177627-FLMFA/) | 1 | data cell | asm only | - | - |
| 177630 | [FRTPR](routines/177630-FRTPR/) | 1 | data cell | asm only | - | - |
| 177631 | [WDCNT](routines/177631-WDCNT/) | 1 | data cell | asm only | - | - |
| 177632 | [FCNT1](routines/177632-FCNT1/) | 1 | data cell | asm only | - | - |
| 177633 | [FCNT2](routines/177633-FCNT2/) | 1 | data cell | asm only | - | - |
| 177634 | [PRECP](routines/177634-PRECP/) | 1 | data cell | asm only | - | - |
| 177635 | [DATAF](routines/177635-DATAF/) | 1 | data cell | asm only | - | - |
| 177636 | [SECT](routines/177636-SECT/) | 1 | data cell | asm only | - | - |
| 177637 | [SCTIB](routines/177637-SCTIB/) | 1 | data cell | asm only | - | - |
| 177640 | [DTRCK](routines/177640-DTRCK/) | 3 | data cell | asm only | - | - |
| 177643 | [NEWTR](routines/177643-NEWTR/) | 1 | data cell | asm only | - | - |
| 177644 | [FCOMF](routines/177644-FCOMF/) | 1 | data cell | asm only | - | - |
| 177645 | [BFDEV](routines/177645-BFDEV/) | 1 | data cell | asm only | - | - |
| 177646 | [FMEMD](routines/177646-FMEMD/) | 1 | data cell | asm only | - | - |
| 177647 | [FMEML](routines/177647-FMEML/) | 1 | data cell | asm only | - | - |
| 177650 | [OPWCH](routines/177650-OPWCH/) | 1 | data cell | asm only | - | - |
| 177651 | [WCOUN](routines/177651-WCOUN/) | 1 | data cell | asm only | - | - |
| 177652 | [FSTA1](routines/177652-FSTA1/) | 1 | data cell | asm only | - | - |
| 177653 | [FSTA2](routines/177653-FSTA2/) | 1 | data cell | asm only | - | - |
| 177654 | [PYERA](routines/177654-PYERA/) | 1 | data cell | asm only | - | - |
| 177655 | [LASML](routines/177655-LASML/) | 1 | data cell | asm only | - | - |
| 177656 | [REMWO](routines/177656-REMWO/) | 1 | data cell | asm only | - | - |
| 177657 | [FDRIV](routines/177657-FDRIV/) | 1 | data cell | asm only | - | - |
| 177660 | [FRETU](routines/177660-FRETU/) | 1 | data cell | asm only | - | - |
| 177661 | [FDIMO](routines/177661-FDIMO/) | 1 | data cell | asm only | - | - |
| 177662 | [FDIFO](routines/177662-FDIFO/) | 4 | data cell | asm only | - | - |
| 177666 | [LFADD](routines/177666-LFADD/) | 3 | data cell | asm only | - | - |
| 177671 | [DED01](routines/177671-DED01/) | 1 | data cell | asm only | - | - |
| 177672 | [DED02](routines/177672-DED02/) | 1 | data cell | asm only | - | - |
| 177673 | [DED03](routines/177673-DED03/) | 1 | data cell | asm only | - | - |
| 177674 | [SCPMB](routines/177674-SCPMB/) | 1 | data cell | asm only | - | - |
| 177675 | [DED05](routines/177675-DED05/) | 1 | data cell | asm only | - | - |
| 177676 | [SCSSR](routines/177676-SCSSR/) | 1 | data cell | asm only | - | - |
| 177677 | [SCNIS](routines/177677-SCNIS/) | 1 | data cell | asm only | - | - |
| 177700 | [SCCCW](routines/177700-SCCCW/) | 1 | data cell | asm only | - | - |
| 177701 | [DED11](routines/177701-DED11/) | 1 | data cell | asm only | - | - |
| 177702 | [SCISR](routines/177702-SCISR/) | 1 | data cell | asm only | - | - |
| 177703 | [WATFS](routines/177703-WATFS/) | 1 | data cell | asm only | - | - |
| 177704 | [SPBU1](routines/177704-SPBU1/) | 1 | data cell | asm only | - | - |
| 177705 | [SPBU2](routines/177705-SPBU2/) | 1 | data cell | asm only | - | - |
| 177706 | [WDSCT](routines/177706-WDSCT/) | 1 | data cell | asm only | - | - |
| 177707 | [OSVWK](routines/177707-OSVWK/) | 1 | data cell | asm only | - | - |
| 177710 | [DWNLB](routines/177710-DWNLB/) | 1 | data cell | asm only | - | - |
| 177711 | [WNLBB](routines/177711-WNLBB/) | 1 | data cell | asm only | - | - |
| 177712 | [OCMD1](routines/177712-OCMD1/) | 1 | data cell | asm only | - | - |
| 177713 | [OCMD2](routines/177713-OCMD2/) | 1 | data cell | asm only | - | - |
| 177714 | [OSVBA](routines/177714-OSVBA/) | 1 | data cell | asm only | - | - |
| 177715 | [LMSGO](routines/177715-LMSGO/) | 1 | data cell | asm only | - | - |
| 177716 | [CMSGO](routines/177716-CMSGO/) | 1 | data cell | asm only | - | - |
| 177717 | [CMSGI](routines/177717-CMSGI/) | 1 | data cell | asm only | - | - |
| 177720 | [ADMIA](routines/177720-ADMIA/) | 1 | data cell | asm only | - | - |
| 177721 | [ADMIS](routines/177721-ADMIS/) | 1 | data cell | asm only | - | - |
| 177722 | [ALTPO](routines/177722-ALTPO/) | 1 | data cell | asm only | - | - |
| 177723 | [SCCD1](routines/177723-SCCD1/) | 1 | data cell | asm only | - | - |
| 177724 | [SCCD2](routines/177724-SCCD2/) | 1 | data cell | asm only | - | - |
| 177725 | [SCCB1](routines/177725-SCCB1/) | 1 | data cell | asm only | - | - |
| 177726 | [SCCB2](routines/177726-SCCB2/) | 1 | data cell | asm only | - | - |
| 177727 | [CPAT2](routines/177727-CPAT2/) | 1 | data cell | asm only | - | - |
| 177730 | [TYPEC](routines/177730-TYPEC/) | 1 | data cell | asm only | - | - |
| 177731 | [SVLBB](routines/177731-SVLBB/) | 1 | data cell | asm only | - | - |
| 177732 | [SHSTA](routines/177732-SHSTA/) | 1 | data cell | asm only | - | - |
| 177733 | [TINFO](routines/177733-TINFO/) | 1 | data cell | asm only | - | - |
| 177734 | [PECH7](routines/177734-PECH7/) | 1 | data cell | asm only | - | - |
| 177735 | [SRTRY](routines/177735-SRTRY/) | 1 | data cell | asm only | - | - |
| 177736 | [SCEM1](routines/177736-SCEM1/) | 1 | data cell | asm only | - | - |
| 177737 | [SCEM2](routines/177737-SCEM2/) | 1 | data cell | asm only | - | - |
| 177740 | [SCEM3](routines/177740-SCEM3/) | 1 | data cell | asm only | - | - |
| 177741 | [DMRET](routines/177741-DMRET/) | 1 | data cell | asm only | - | - |
| 177742 | [DERRC](routines/177742-DERRC/) | 1 | data cell | asm only | - | - |
| 177743 | [BUSFL](routines/177743-BUSFL/) | 1 | data cell | asm only | - | - |
| 177744 | [PBRK7](routines/177744-PBRK7/) | 1 | data cell | asm only | - | - |
| 177745 | [PNI](routines/177745-PNI/) | 1 | data cell | asm only | - | - |
| 177746 | [TADRG](routines/177746-TADRG/) | 1 | data cell | asm only | - | - |
| 177747 | [PNOME](routines/177747-PNOME/) | 1 | data cell | asm only | - | - |
| 177750 | [DRG](routines/177750-DRG/) | 1 | data cell | asm only | - | - |
| 177751 | [PNOTY](routines/177751-PNOTY/) | 1 | data cell | asm only | - | - |
| 177752 | [PILSL](routines/177752-PILSL/) | 1 | data cell | asm only | - | - |
| 177753 | [PSLBS](routines/177753-PSLBS/) | 1 | data cell | asm only | - | - |
| 177754 | [DFRDA](routines/177754-DFRDA/) | 1 | data cell | asm only | - | - |
| 177755 | [ESCBU](routines/177755-ESCBU/) | 1 | data cell | asm only | - | - |
| 177756 | [ERCNT](routines/177756-ERCNT/) | 1 | data cell | asm only | - | - |
| 177757 | [TADTY](routines/177757-TADTY/) | 1 | data cell | asm only | - | - |
| 177760 | [USTAT](routines/177760-USTAT/) | 1 | data cell | asm only | - | - |
| 177761 | [GPXTR](routines/177761-GPXTR/) | 1 | data cell | asm only | - | - |
| 177762 | [TACNS](routines/177762-TACNS/) | 1 | data cell | asm only | - | - |
| 177763 | [TACOU](routines/177763-TACOU/) | 1 | data cell | asm only | - | - |
| 177764 | [TSPEE](routines/177764-TSPEE/) | 1 | data cell | asm only | - | - |
| 177765 | [VDMAD](routines/177765-VDMAD/) | 1 | data cell | asm only | - | - |
| 177766 | [TRNSF](routines/177766-TRNSF/) | 1 | data cell | asm only | - | - |
| 177767 | [ECHOT](routines/177767-ECHOT/) | 1 | data cell | asm only | - | - |
| 177770 | [EFUNC](routines/177770-EFUNC/) | 1 | data cell | asm only | - | - |
| 177771 | [ERROR](routines/177771-ERROR/) | 1 | data cell | asm only | - | - |
| 177772 | [TMSUB](routines/177772-TMSUB/) | 1 | data cell | asm only | - | - |
| 177773 | [5TMR](routines/177773-5TMR/) | 1 | data cell | asm only | - | - |
| 177774 | [TDFPH](routines/177774-TDFPH/) | 1 | data cell | asm only | - | - |
| 177775 | [DMSTA](routines/177775-DMSTA/) | 1 | data cell | asm only | - | - |
| 177776 | [DMTRG](routines/177776-DMTRG/) | 1 | data cell | asm only | - | - |
| 177777 | [DRIVE](routines/177777-DRIVE/) | 1 | data cell | asm only | - | - |
