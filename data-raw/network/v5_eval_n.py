
import sys;sys.path.insert(0,"CACHE/v5")
from stress import *
import json
W="CACHE/v7";tag=sys.argv[1]
if tag=="A":net=load("A")
elif tag=="pacote":
    net=Net().to(memory_format=torch.channels_last);net.load_state_dict(torch.load(V3+"/soup_all.pt"));net.eval()
else:
    al=dict(N=1.,NM=.7,NS=.5)[tag.replace('2','')];f=W+("/N2.pt" if tag.endswith("2") else "/N.pt");s=torch.load(f);a=torch.load(V3+"/stage1.pt");s={k:(al*v+(1-al)*a[k] if k in a and v.dtype.is_floating_point else v) for k,v in s.items()}
    m=Net2();m.load_state_dict(s);net=One(m.to(memory_format=torch.channels_last).eval())
Q=pd.read_csv(W+"/sel2.csv");part=sys.argv[2]
if part!="ext":
    ids=set(pd.read_csv(W+"/dev.csv").id) if part=="dev" else set(Q[Q.grupo=="teste"].id)
    O={}
    for r in Q[Q.id.isin(ids)].itertuples():
        im=cv2.imread(f"{W}/img/{r.foto}.jpg");O[int(r.id)]=[[round(float(v),1) for v in (d[8:12] if d[6]>0 else d[:4])]+[round(float(np.sqrt(max(d[4]*d[6],0))),3)] for d in I.run(net,im)]
    json.dump(O,open(f"{W}/q_{tag}_{part}.json","w"))
else:
    O=own();Rr=[]
    for k in sorted(O):Rr+=[["original","own",k]+[2*v for v in d[:4]]+d[4:8]+[2*v for v in d[8:]] for d in I.run(net,O[k][0])]
    for k in range(1,42):Rr+=[["original","web",k]+d for d in I.run(net,cv2.imread(V3+f"/new/{k:02d}.png"))]
    pd.DataFrame(Rr,columns=["cond"]+I.COL).to_csv(W+f"/st_{tag}.csv",index=False)
    M,i12,ann,cat,split=ext();Rr=[]
    for n in i12:
        if split[n]=="test" and n in ann:Rr+=[["original","ufgd",n]+d for d in I.run(net,cv2.imread(i12[n]))]
    pd.DataFrame(Rr,columns=["cond"]+I.COL).to_csv(W+f"/uf_{tag}.csv",index=False)
print(tag,part,"ok")
