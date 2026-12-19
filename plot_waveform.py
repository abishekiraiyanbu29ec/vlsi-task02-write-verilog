# Renders results/waves.vcd to results/waveform.png (needs matplotlib).
import re, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
ids={}; hist={}; t=0; names=["reset","enable","input_a","input_b","out"]
for line in open("results/waves.vcd"):
    line=line.strip()
    m=re.match(r"\$var \w+ \d+ (\S+) (\w+)",line)
    if m and m.group(2) in names and m.group(2) not in ids.values():
        ids[m.group(1)]=m.group(2); hist[m.group(2)]=[]; continue
    if line.startswith("#"): t=int(line[1:]); continue
    m=re.match(r"^([01xz])(\S+)$",line)
    if m and m.group(2) in ids: hist[ids[m.group(2)]].append((t,m.group(1)))
end=200000
fig,ax=plt.subplots(5,1,figsize=(13,6),sharex=True)
for a,n in zip(ax,names):
    h=hist[n]
    for i,(tt,v) in enumerate(h):
        t2=h[i+1][0] if i+1<len(h) else end
        y={'0':0,'1':1}.get(v,0.5)
        a.hlines(y,tt/1000,t2/1000,colors='tab:red' if v in 'xz' else 'tab:blue',lw=2)
        if i+1<len(h): a.vlines(t2/1000,0,1,colors='gray',lw=.5)
        if v in 'xz': a.text((tt+t2)/2000,0.55,v.upper(),ha='center',va='bottom',color='red',fontsize=9)
    a.set_ylabel(n,rotation=0,ha='right',va='center'); a.set_yticks([0,1]); a.set_ylim(-.2,1.2)
for i in range(16): ax[0].text(i*10+5,1.35,f"T{i+1:02d}",ha='center',fontsize=7)
for j,l in enumerate(["V01","V02","V02b","V03"]): ax[0].text(160+j*10+5,1.35,l,ha='center',fontsize=7,color='purple')
ax[-1].set_xlabel("time (ns)")
fig.suptitle("controller waveform: T01-T16 (CSV rows), then V01, V02 (out = X), V02b, V03",y=0.995)
plt.tight_layout(); plt.savefig("results/waveform.png",dpi=130)
