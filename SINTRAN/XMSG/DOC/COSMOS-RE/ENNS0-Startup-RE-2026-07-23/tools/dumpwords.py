import sys
from brf_link import link
from pathlib import Path
# the .brf lives in this repository; parents[6] is the repository root
data=open(Path(__file__).resolve().parents[6]/"Installation/Communication/Ethernet/x/encos-err-i-b01.brf",'rb').read()
img,symbols,refs,main_sym,units=link(data)
a2s={v:k for k,v in symbols.items()}
start=int(sys.argv[1],8); n=int(sys.argv[2])
for a in range(start,start+n):
    w=img.mem[a]
    tgt=a2s.get(w,'')
    print("%06o: %06o  %s"%(a,w,("-> "+tgt) if tgt else ""))
