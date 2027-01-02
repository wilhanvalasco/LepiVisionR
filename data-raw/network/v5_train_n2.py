
import sys;sys.path[:0]=["CACHE/v5"]
from train_c import sets
from lib import *
import json,pandas as pd,types,time
torch.set_num_threads(2);W="CACHE/v7";st=int(sys.argv[1])
Q=pd.read_csv(W+"/sel2.csv");R=json.load(open(W+"/anot.json"));tr=Q[Q.grupo=="treino"]
au=sorted(tr.autor.unique());random.Random(5).shuffle(au);dev=set(au[:len(au)//5]);tr[tr.autor.isin(dev)].to_csv(W+"/dev.csv",index=False);tr=tr[~tr.autor.isin(dev)]
NP=[];NN=[]
for r in tr.itertuples():
    im=cv2.imread(f"{W}/img/{r.foto}.jpg")
    if r.fundo.startswith("neg"):NN.append(S2(im,[],[]));continue
    if r.id in(1253,1854):continue
    ms=[];bs=[]
    for o in R[str(r.id)]:
        m=np.zeros(im.shape[:2],np.uint8);cv2.fillPoly(m,[np.int32(c).reshape(-1,1,2) for c in o["c"] if len(c)>2],1);ms.append(m);bs.append(o["b"])
    NP.append(S2(im,ms,bs))
print("novas",len(NP),"sem lagarta",len(NN),flush=True)
P,F_,N,NB=sets(S2);print(len(P),len(F_),len(N),flush=True)
src=lambda r:(lambda u:r.choice(NP) if u<.5 else r.choice(P) if u<.85 else r.choice(F_))(r.random())
def bgd(S,r):
    u=r.random()
    return neg(r.choice(NN) if u<.4 else r.choice(N),S,r)[0]
def cluster(S,r):
    bg=bgd(S,r);o=[];L=r.uniform(50,150);cx,cy=S/2+r.uniform(-50,50),S/2+r.uniform(-50,50)
    for _ in range(r.randint(2,5)):
        s=src(r);b=r.choice(s.b);d=np.hypot(b[2]-b[0],b[3]-b[1]);im,m=s.warp((b[0]+b[2])/2,(b[1]+b[3])/2,min(L*r.uniform(.6,1.3)/d,2.6),r.uniform(0,6.28),r.random()<.5,S,cx-S/2+r.gauss(0,L*.35),cy-S/2+r.gauss(0,L*.35));im=color(im,m,r) if r.random()<.4 else im;o.append((im,m))
    return lay(o,bg)
def samp(S,r):
    u=r.random()
    if u<.42:im,m=pos(r.choice(NP),S,r,hi=330)
    elif u<.57:im,m=pos(r.choice(P),S,r)
    elif u<.64:im,m=pos(r.choice(F_),S,r)
    elif u<.72:im,m=lay([pos(src(r),S,r)],bgd(S,r))
    elif u<.80:im,m=cluster(S,r)
    elif u<.91:im,m=neg(r.choice(NN),S,r)
    else:
        i=r.randrange(len(N));at=r.choice(NB[i]) if NB[i] and r.random()<.6 else None;im,m=neg(N[i],S,r,at)
    return jitter(color(im,m,r) if r.random()<.6 else im,r),m
f=N0.fit;g=dict(f.__globals__);g["loss"]=loss2;fit2=types.FunctionType(f.__code__,g,"fit2",f.__defaults__)
net=Net2();net.load_state_dict(torch.load(W+"/N.pt"));net=net.to(memory_format=torch.channels_last);t=time.time()
net=fit2(net,samp,st,8,320,1.5e-3,41,enc_lr=.5);print("min",(time.time()-t)/60)
if st>100:torch.save(net.state_dict(),W+"/N2.pt")
print("fim",flush=True)
