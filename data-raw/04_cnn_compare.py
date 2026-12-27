"""Series-grouped nested CV: forest on appearance-free features and a small CNN on colour-difference patches."""
import sys,os,numpy as np,pandas as pd,cv2,json
import torch,torch.nn as nn,torch.nn.functional as F
torch.set_num_threads(2)
C=sys.argv[1];Q=pd.read_csv(C+'/cand.csv');TB=pd.read_csv(C+'/truth.csv');ks=sorted(Q.k.unique());ser={k:'ABCDEF'[i//10] for i,k in enumerate(ks)};serv=Q.k.map(ser).values
def iou(b,B):
    w=np.minimum(b[2],B[:,2])-np.maximum(b[0],B[:,0]);h=np.minimum(b[3],B[:,3])-np.maximum(b[1],B[:,1]);i=np.clip(w,0,None)*np.clip(h,0,None);A=lambda z:np.maximum((z[...,2]-z[...,0])*(z[...,3]-z[...,1]),1e-6);return i/(A(b)+A(B)-i),i/np.minimum(A(b),A(B))
BX=Q[['x0','y0','x1','y1']].values/Q.s.values[:,None];TT=TB[['x0','y0','x1','y1']].values.astype(float);I=np.zeros(len(Q));Kq=Q.k.values
for t,k in zip(TT,TB.k):
    m=np.nonzero(Kq==k)[0];I[m]=np.maximum(I[m],iou(t,BX[m])[0])
yy=(I>=.4).astype(int);us=(I>=.4)|(I<.1)
N=40
def patches():
    f=C+'/patches.npy'
    if os.path.exists(f):return np.load(f)
    P=np.zeros((len(Q),4,N,N),np.float32)
    for k in ks:
        a=cv2.imread(f'{C}/full/{k}.jpg');s=2016/max(a.shape[:2]);a=cv2.resize(a,None,fx=s,fy=s,interpolation=cv2.INTER_AREA);lab=cv2.cvtColor(a.astype(np.float32)/255,cv2.COLOR_BGR2LAB);L,A,B=cv2.split(lab)
        lf=((cv2.GaussianBlur(A,(0,0),1)<-8)&(B>5)&(L>12)).astype(np.uint8);lf=cv2.morphologyEx(lf,cv2.MORPH_OPEN,np.ones((5,5))).astype(np.float32);S=40.;w=np.maximum(cv2.GaussianBlur(lf,(0,0),S),1e-3);d=[v-cv2.GaussianBlur(v*lf,(0,0),S)/w for v in(L,A,B)]
        # contraste sem sinal: a mesma rede serve para lagartas claras e escuras
        M=np.dstack([np.abs(d[0])/30,np.clip(d[1],-10,40)/20,np.sqrt(d[0]**2+d[1]**2+d[2]**2)/40,lf])
        for i in np.nonzero(Kq==k)[0]:
            x0,y0,x1,y1=Q.loc[i,['x0','y0','x1','y1']];R=max(x1-x0,y1-y0,12)*1.0;z=N/(2*R);cx,cy=(x0+x1)/2,(y0+y1)/2;m=np.float32([[z,0,N/2-cx*z],[0,z,N/2-cy*z]]);P[i]=cv2.warpAffine(M,m,(N,N),flags=cv2.INTER_AREA if z<1 else cv2.INTER_LINEAR,borderValue=(0,0,0,0)).transpose(2,0,1)
    np.save(f,P);return P
P=torch.tensor(patches()) if __name__=='__main__' and (len(sys.argv)<3 or 'cnn' in sys.argv) else None;SZ=torch.tensor(np.log(np.maximum(Q.x1-Q.x0,Q.y1-Q.y0).values/40.),dtype=torch.float32)
class Net(nn.Module):
    def __init__(s):
        super().__init__();s.c1=nn.Conv2d(4,12,5,2,2);s.c2=nn.Conv2d(12,24,3,2,1);s.c3=nn.Conv2d(24,32,3,2,1);s.f1=nn.Linear(32*25+1,32);s.f2=nn.Linear(32,1);s.d=nn.Dropout(.4)
    def forward(s,x,z):
        x=F.relu(s.c1(x));x=F.relu(s.c2(x));x=F.relu(s.c3(x)).flatten(1);return s.f2(s.d(F.relu(s.f1(s.d(torch.cat([x,z[:,None]],1))))))[:,0]
def aug(x):
    if torch.rand(1)<.5:x=x.flip(3)
    x=torch.rot90(x,int(torch.randint(4,(1,))),(2,3));t=(torch.rand(len(x))-.5)*1.4;sc=.85+.35*torch.rand(len(x));A=torch.zeros(len(x),2,3);A[:,0,0]=A[:,1,1]=torch.cos(t)*sc;A[:,0,1]=-torch.sin(t)*sc;A[:,1,0]=torch.sin(t)*sc;A[:,:,2]=(torch.rand(len(x),2)-.5)*.15
    x=F.grid_sample(x,F.affine_grid(A,x.shape,align_corners=False),align_corners=False,padding_mode='border');g=.65+.8*torch.rand(len(x),3,1,1);return torch.cat([x[:,:3]*g,x[:,3:]],1)
def train_cnn(tr,seed,steps=500):
    torch.manual_seed(seed);rng=np.random.default_rng(seed);n=Net();o=torch.optim.AdamW(n.parameters(),2e-3,weight_decay=.02);sch=torch.optim.lr_scheduler.OneCycleLR(o,4e-3,total_steps=steps);pi=np.nonzero(tr&(yy==1))[0];ni=np.nonzero(tr&(yy==0))[0];hard=np.ones(len(ni));n.train()
    for st in range(steps):
        if st in(200,350):
            n.eval()
            with torch.no_grad():q=torch.sigmoid(torch.cat([n(P[ni[a:a+2000]],SZ[ni[a:a+2000]]) for a in range(0,len(ni),2000)])).numpy()
            hard=.02+q;n.train()
        ix=np.r_[rng.choice(pi,24),rng.choice(ni,72,p=hard/hard.sum())];l=F.binary_cross_entropy_with_logits(n(aug(P[ix]),SZ[ix]+.1*torch.randn(96)),torch.tensor(yy[ix]*.95+.025,dtype=torch.float32));o.zero_grad();l.backward();o.step();sch.step()
    return n.eval()
def pred_cnn(ns,ix):
    with torch.no_grad():return np.mean([torch.sigmoid(torch.cat([n(P[ix[a:a+2000]],SZ[ix[a:a+2000]]) for a in range(0,len(ix),2000)])).numpy() for n in ns],0)
def nms(ix,p):
    ix=ix[np.argsort(-p[ix])];keep=[]
    while len(ix):
        i=ix[0];keep.append(i);ix=ix[1:]
        if len(ix):a,c=iou(BX[i],BX[ix]);ix=ix[(a<.2)&(c<.6)]
    return keep
def dets(p,kset):
    o=[]
    for k in kset:
        used=set();tj=np.nonzero(TB.k.values==k)[0]
        for i in nms(np.nonzero((Kq==k)&(p>.02))[0],p):
            h,b=-1,0
            for j in tj:
                v=iou(TT[j],BX[i:i+1])[0][0]
                if j not in used and v>=.3 and v>b:h,b=j,v
            if h>=0:used.add(h)
            o.append((i,k,p[i],h,b))
    return pd.DataFrame(o,columns=['i','k','p','t','iou'])
def thr(d,n):
    d=d.sort_values('p',ascending=False);tp=(d.t>=0).cumsum().values;f=2*tp/(np.arange(1,len(d)+1)+n);return d.p.values[f.argmax()]
def summ(n,d):
    a=d[d.p>=d.thr];tp=(a.t>=0).sum();T=len(TB);q=d.sort_values('p',ascending=False);c=(q.t>=0).cumsum().values;pr=np.maximum.accumulate((c/np.arange(1,len(q)+1))[::-1])[::-1];ap=np.sum(np.diff(np.r_[0,c/T])*pr)
    print(n,'P %.3f R %.3f F1 %.3f AP %.3f FP %d IoU %.2f'%(tp/len(a),tp/T,2*tp/(len(a)+T),ap,len(a)-tp,a.iou[a.t>=0].mean()),'FP',a[a.t<0].k.map(ser).value_counts().to_dict(),'FN',TB[~TB.index.isin(a.t)].series.value_counts().to_dict(),flush=True)
FE=[c for c in Q.columns if c not in('k','s','x0','y0','x1','y1')];INV=[c for c in FE if c not in('da','abs_db','Lmean','amean','sdL')]
from sklearn.ensemble import ExtraTreesClassifier,RandomForestClassifier
def forest(cols,cls):
    X=Q[cols].values
    def f(tr,seed):
        w=np.ones(tr.sum());y=yy[tr];w[y==1]=(y==0).sum()/y.sum()/4;return cls(400,min_samples_leaf=2,max_features=5,n_jobs=2,random_state=seed).fit(X[tr],y,sample_weight=w)
    return f,lambda m,ix:m.predict_proba(X[ix])[:,1]
def cv(fit,pred):
    out=[]
    def go(trs,s,seed):
        m=fit(np.isin(serv,trs)&us,seed);p=np.zeros(len(Q));ix=np.nonzero(serv==s)[0];p[ix]=pred(m,ix);return p
    for si,s in enumerate('ABCDEF'):
        o=[a for a in 'ABCDEF' if a!=s];inn=pd.concat([dets(go([a for a in o if a!=v],v,si*10+j),[k for k in ks if ser[k]==v]) for j,v in enumerate(o)]);th=thr(inn,TB.k.map(ser).isin(o).sum())
        d=dets(go(o,s,si+90),[k for k in ks if ser[k]==s]);d['thr']=th;d['series']=s;out.append(d);print(s,round(th,3),flush=True)
    return pd.concat(out)
if __name__=='__main__':
    res={}
    only=sys.argv[2:]
    for nme,(f,p) in {'forest_all':forest(FE,RandomForestClassifier),'forest_invariant':forest(INV,RandomForestClassifier),'cnn':(lambda tr,sd:[train_cnn(tr,sd*10+r) for r in range(2)],pred_cnn)}.items():
        if only and nme not in only:continue
        res[nme]=cv(f,p);summ(nme,res[nme]);res[nme].assign(model=nme).to_csv(f'{C}/cv_{nme}.csv',index=False)
