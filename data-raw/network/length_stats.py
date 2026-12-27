import sys,os,json;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import pandas as pd,numpy as np
W=os.path.dirname(os.path.abspath(__file__));d=pd.read_csv(W+'/measure_net2.csv');d=d[d.length_usable.astype(str)=='True'];R=json.load(open(W+'/results.json'));rng=np.random.default_rng(2026)
h=d[d.method=='hib_z2.5'].set_index('annotation_id');o=d[d.method=='otsu'].set_index('annotation_id');n=d[d.method.str.startswith('net_z2.5')].set_index('annotation_id')
x=pd.DataFrame(dict(length_px=h.length_px,k=h.k,series=h.series,step=h.step_code,hyb=h.px,otsu=o.px,net=n.px,qh=h.q,qo=o.q,qn=n.q,dice=h.dice,dice_o=o.dice,dice_n=n.dice));x.reset_index().to_csv(W+'/length_final.csv',index=False)
def dem(a,b,l=1):
    a,b=np.asarray(a),np.asarray(b);sx,sy,sxy=a.var(ddof=1),b.var(ddof=1),np.cov(a,b)[0,1];s=(sy-l*sx+np.sqrt((sy-l*sx)**2+4*l*sxy**2))/(2*sxy);return b.mean()-s*a.mean(),s
def summ(v,q):
    e=np.log(v/x.length_px);ok=(q=='ok');z=e[ok].dropna();b=[rng.choice(z.values,len(z)).mean() for _ in range(5000)];full=np.abs(np.expm1(e))
    return dict(n=int(ok.sum()),bias=100*np.expm1(z.mean()),biasci=[100*np.expm1(v_) for v_ in np.quantile(b,[.025,.975])],loa=[100*np.expm1(z.mean()+s*1.96*z.std()) for s in(-1,1)],mae=100*np.abs(np.expm1(z)).mean(),max=100*np.abs(np.expm1(z)).max(),all_n=int(len(full)),bad10=int((full.fillna(9)>.1).sum()),bad10ok=int((full[ok].fillna(9)>.1).sum()),none=int(full.isna().sum()),all_mae=100*full.mean(),median=100*full.median())
L={m:summ(x[m],x[q]) for m,q in(('hyb','qh'),('otsu','qo'),('net','qn'))}
for m,c in(('hyb','dice'),('otsu','dice_o'),('net','dice_n')):L[m]['dice']=float(x[c].mean())
k=x[(x.qh=='ok')&x.hyb.notna()];a0,a1=dem(k.length_px,k.hyb);g=k.k.unique();B=[]
for _ in range(5000):
    u=k.iloc[rng.integers(0,len(k),len(k))];B.append(dem(u.length_px,u.hyb))
B=np.array(B);L['deming']=dict(d0=a0,d1=a1,d0ci=np.quantile(B[:,0],[.025,.975]).tolist(),d1ci=np.quantile(B[:,1],[.025,.975]).tolist())
R['len']=dict(d0=a0,d1=a1,d1ci=L['deming']['d1ci'],loa=L['hyb']['loa'],bias=L['hyb']['bias']);R['L']=L;json.dump(R,open(W+'/results.json','w'),indent=0);print(json.dumps(L,indent=0));print(x[(np.abs(x.hyb/x.length_px-1)>.08)|x.hyb.isna()].to_string())
