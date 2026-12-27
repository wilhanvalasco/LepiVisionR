import sys,os,pickle,json;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from stats import *
import random
rng=np.random.default_rng(2026);B=5000
T=pd.read_csv(C+'/truth.csv');KS=sorted(int(f[:-4]) for f in os.listdir(C+'/full'));SER={int(k):s for k,s in zip(T.k,T.series)};SER[1698]='F'
TO={k:T[T.k==k][['x0','y0','x1','y1']].values.tolist() for k in KS}
M,sc,i12,ann,cat,wb=pickle.load(open(W+'/masks.pkl','rb'));TW={k:wb[k] for k in wb}
tl=pd.read_csv(W+'/testlist.csv');te=tl[tl.src=='ufgd'].k.tolist();blk={n:(n-1)//50 for n in te};bs=sorted(set(blk.values()));r_=random.Random(99);sh=bs[:];r_.shuffle(sh);DEV=set(sh[:5])
if __name__=='__main__':print('blocos de calibração',sorted(DEV),'teste',sorted(set(bs)-DEV))
box=lambda n:M['i12'][n][0] if n in M['i12'] else []
TD={n:box(n) for n in te if blk[n] in DEV};TT={n:box(n) for n in te if blk[n] not in DEV}
def two(tag,src,score='pg'):
    d=pd.read_csv(f'{W}/p2_{tag}.csv');d=d[d.src==src].copy();d['p']=np.sqrt(d.p1*d.p2) if score=='pg' else d.p1
    if score=='pg':
        for a,b in(('x0','a0'),('y0','b0'),('x1','a1'),('y1','b1')):d[a]=np.where(d.p2>0,d[b],d[a])
    return d
def forest(src):
    if src=='own':
        d=pd.read_csv(C+'/cv_forest_all.csv');return d
    d=pd.read_csv(W+'/pred_forest_ext.csv').rename(columns={'score':'p'});return d[d.src==src]
nt=lambda t:sum(map(len,t.values()))
def cl_own(k):i=KS.index(k);return i//2          # pares do mesmo passo
def boot(tabs,truth,cl,thr,f=None):
    """reamostra grupos; devolve matrizes TP,FP,N por método"""
    g=sorted({cl(k) for k in truth});ix={c:i for i,c in enumerate(g)};G=len(g);N=np.zeros(G);[N.__setitem__(ix[cl(k)],N[ix[cl(k)]]+len(v)) for k,v in truth.items()]
    W_=rng.multinomial(G,np.ones(G)/G,B);o={}
    for m,d in tabs.items():
        t=thr[m];a=d[d.p>=(d.thr if t is None else t)];tp=np.zeros(G);fp=np.zeros(G)
        for k,h in zip(a.k,a.t>=0):(tp if h else fp)[ix[cl(k)]]+=1
        TP,FP,NN=W_@tp,W_@fp,W_@N;o[m]=dict(P=TP/np.maximum(TP+FP,1),R=TP/NN,F1=2*TP/(TP+FP+NN))
    return o
q=lambda v:[round(float(x),3) for x in np.quantile(v,[.025,.975])]
from scipy.stats import binomtest
from scipy.optimize import minimize
def tab(tag,src,truth,score='pg',iou=.3):
    d=two(tag,src,score);d=d[d.k.isin(truth)];return match(d,truth,iou)
SETS=dict(own=TO,web=TW,dev=TD,ufgd=TT);SRC=dict(own='own',web='web',dev='ufgd',ufgd='ufgd')
from data import webfold
TAB={};RES=dict(curves={},sum={},perseries={},n={s:[len(t),nt(t)] for s,t in SETS.items()})
NET={'v3':'soup_100','st':'stage1_100'}
grid=np.arange(.2,.96,.01)
def f1(d,n,t):a=d[d.p>=t];tp=(a.t>=0).sum();return 2*tp/(len(a)+n)
def choose(ds):# ds: lista de (tabela, n)
    s=[np.mean([f1(d,n,t) for d,n in ds]) for t in grid];s=np.convolve(np.r_[s[0],s,s[-1]],np.ones(3)/3,'valid');return float(round(grid[int(np.argmax(s))],2))
for m,tag in NET.items():
    for s in SETS:TAB[s,m]=tab(tag,SRC[s],SETS[s])
    full=[(TAB[s,m],nt(SETS[s])) for s in('own','web','dev')];RES.setdefault('thr',{})[m]=choose(full)
    # limiar aninhado: escolhido sem a série ou o grupo avaliado
    for s,g in(('own',lambda k:SER[k]),('web',webfold)):
        d=TAB[s,m];d['thr']=np.nan
        for u in {g(k) for k in SETS[s]}:
            keep={k:v for k,v in SETS[s].items() if g(k)!=u};o=[(d[d.k.isin(keep)],nt(keep))]+[(TAB[q,m],nt(SETS[q])) for q in('own','web','dev') if q!=s];d.loc[d.k.map(g)==u,'thr']=choose(o)
    TAB['ufgd',m]['thr']=RES['thr'][m]
def loc(d):# índice global da lagarta -> posição dentro da foto
    d=d.copy();pos=T.groupby('k').cumcount().values;d['t']=[pos[t] if t>=0 else -1 for t in d.t];return d
TAB['own','rf']=loc(forest('own'));TAB['own','cnn']=loc(pd.read_csv(C+'/round3/cv_cnn.csv'))
for s in('web','ufgd','dev'):
    d=forest(SRC[s]);d=d[d.k.isin(SETS[s])];d=match(d,SETS[s]);d['thr']=.365;TAB[s,'rf']=d
CL=dict(own=cl_own,web=lambda k:{7:1,18:2,35:11}.get(k,k),ufgd=lambda k:(k-1)//10)
BT={}
for s in('own','web','ufgd'):
    ms=[m for m in('v3','st','rf','cnn') if (s,m) in TAB];b=boot({m:TAB[s,m] for m in ms},SETS[s],CL[s],{m:None for m in ms});BT[s]=b;n=nt(SETS[s])
    for m in ms:
        d=TAB[s,m];r=pack(d,n,None);_,p,rc,_=prc(d,n);RES['curves'][f'{s}_{m}']=[rc.tolist(),p.tolist()]
        # reamostragem da precisão média
        g=sorted({CL[s](k) for k in SETS[s]});cnt=pd.Series({k:len(v) for k,v in SETS[s].items()});cg=np.array([CL[s](k) for k in cnt.index]);NG=np.array([cnt.values[cg==u].sum() for u in g]);dg=np.searchsorted(g,[CL[s](k) for k in d.k]);o=np.argsort(-d.p.values);h=(d.t.values>=0)[o];dg=dg[o];A=[]
        for _i in range(2000):
            w=np.bincount(rng.integers(0,len(g),len(g)),minlength=len(g));ww=w[dg];tp=np.cumsum(ww*h);al=np.cumsum(ww);N_=(w*NG).sum()
            if N_==0:continue
            pr=np.maximum.accumulate((tp/np.maximum(al,1))[::-1])[::-1];A.append(np.sum(np.diff(np.r_[0,tp/N_])*pr))
        r.update({k+'ci':q(b[m][k]) for k in('P','R','F1')},APci=q(A),FPimg=r['FP']/len(SETS[s]));
        if m in NET:
            for u in(.5,):r['AP50']=ap(tab(NET[m],SRC[s],SETS[s],iou=u),n)
            r['mAP']=float(np.mean([ap(tab(NET[m],SRC[s],SETS[s],iou=u),n) for u in np.arange(.5,.96,.05)]));r['AP1']=ap(tab(NET[m],SRC[s],SETS[s],'p1'),n)
        RES['sum'][f'{s}_{m}']={k:(round(v,4) if isinstance(v,float) else v) for k,v in r.items()}
    for m in ms[1:]:
        RES.setdefault('diff',{})[f'{s}_v3_{m}']={k:[round(float(b['v3'][k].mean()-b[m][k].mean()),3)]+q(b['v3'][k]-b[m][k]) for k in('P','R','F1')}
        F={u:{(k,t) for k,t,p,th in zip(TAB[s,u].k,TAB[s,u].t,TAB[s,u].p,TAB[s,u].thr) if t>=0 and p>=th} for u in('v3',m)};a,bb=len(F['v3']-F[m]),len(F[m]-F['v3']);RES.setdefault('mcnemar',{})[f'{s}_v3_{m}']=[a,bb,float(binomtest(min(a,bb),a+bb,.5).pvalue) if a+bb else 1.]
# por série e por lagarta
import cv2
con=pd.read_csv(C+'/contours.csv');rows=[]
found={m:{(k,t) for k,t,p,th in zip(TAB['own',m].k,TAB['own',m].t,TAB['own',m].p,TAB['own',m].thr) if t>=0 and p>=th} for m in('v3','st','rf','cnn')}
det=pd.read_csv(C+'/det_truth.csv')
for k in KS:
    g=T[T.k==k]
    if not len(g):continue
    im=cv2.imread(f'{C}/full/{k}.jpg').astype(np.float32)/255;L=cv2.cvtColor(im,cv2.COLOR_BGR2LAB)
    for j,r in enumerate(g.itertuples()):
        cc=con[con.id==r.annotation_id][['x','y']].values;ms=np.zeros(im.shape[:2],np.uint8)
        if len(cc)>5:cv2.fillPoly(ms,[np.round(cc).astype(np.int32)],1)
        else:cv2.rectangle(ms,(int(r.x0),int(r.y0)),(int(r.x1),int(r.y1)),1,-1)
        w=max(5,int(ms.sum()/max(r.length_px,1)*.8));x0,y0,x1,y1=[int(v) for v in(max(r.x0-3*w,0),max(r.y0-3*w,0),r.x1+3*w,r.y1+3*w)];m=ms[y0:y1,x0:x1];l=L[y0:y1,x0:x1];ring=(cv2.dilate(m,np.ones((2*w+1,)*2,np.uint8))>0)&(cv2.dilate(m,np.ones((5,5),np.uint8))==0);dE=float(np.linalg.norm(l[m>0].mean(0)-np.median(l[ring],0)))
        rows.append(dict(id=r.annotation_id,k=k,series=r.series,len=r.length_px,dE=round(dE,2),L=float(l[m>0,0].mean()),a=float(l[m>0,1].mean()),**{u:int((k,j) in found[u]) for u in found}))
PL=pd.DataFrame(rows);PL.to_csv(W+'/per_larva.csv',index=False);RES['perseries']={u:{s:[int(v.sum()),len(v)] for s,v in PL.groupby('series')[u]} for u in found}
for u in('rf','st','v3'):assert PL[u].sum()==RES['sum'][f'own_{u}']['TP'],(u,PL[u].sum(),RES['sum'][f'own_{u}']['TP'])
# classes de tamanho e de contraste
PL['cor']=np.where(PL.a<-6,'verde','não verde')
RES['bins']={'tam':{u:[[int(v.sum()),len(v)] for _,v in PL.groupby(pd.cut(PL.len,[0,100,200,2000]))[u]] for u in found},'dE':{u:[[int(v.sum()),len(v)] for _,v in PL.groupby(pd.cut(PL.dE,[0,15,30,200]))[u]] for u in found},'cor':{u:{c:[int(v.sum()),len(v)] for c,v in PL.groupby('cor')[u]} for u in found}}
# calibração da probabilidade: ajuste em próprias+culturas+blocos de ajuste, conferência nos blocos de teste
tr=pd.concat([TAB[s,'v3'] for s in('own','web','dev')]);tr=tr[tr.p>.3];te_=TAB['ufgd','v3'];te_=te_[te_.p>.3];y=(tr.t>=0).values*1.;x=tr.p.values;wt=np.concatenate([np.full(len(z[z.p>.3]),1/len(z[z.p>.3])) for z in(TAB[s,'v3'] for s in('own','web','dev'))]);wt/=wt.mean()
nl=lambda b:np.sum(wt*(np.logaddexp(0,b[0]+b[1]*x)-y*(b[0]+b[1]*x)))+1e-3*(b**2).sum();cb=minimize(nl,[-5,8]).x;pr=1/(1+np.exp(-cb[0]-cb[1]*te_.p.values));yt=(te_.t>=0).values*1.
RES['calibration']=dict(b=[round(float(v),4) for v in cb],n_fit=len(tr),n_test=len(te_),brier=float(np.mean((pr-yt)**2)),mean_pred=float(pr.mean()),obs=float(yt.mean()),bins=[[float(pr[i].mean()),float(yt[i].mean()),len(i)] for i in np.array_split(np.argsort(pr),5)])
# curva F1 x limiar para a escolha do usuário
RES['sens']={s:[[float(t),*(lambda a:[float((a.t>=0).sum()/nt(SETS[s])),float((a.t>=0).mean()) if len(a) else None])(TAB[s,'v3'][TAB[s,'v3'].p>=t])] for t in(.4,.5,.6,.7,.8,.85,.9)] for s in('own','web','ufgd')}
json.dump(RES,open(W+'/results.json','w'),indent=0)
if __name__=='__main__':
    for k,v in RES['sum'].items():print(k,{a:v[a] for a in v if a in('TP','FP','FN','P','R','F1','AP','AP50','mAP','AP1','IoU','F1ci','Rci','Pci','APci')})
    for k in('n','thr','diff','mcnemar','perseries','bins','calibration','sens'):print(k,json.dumps(RES[k]))
