import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import pandas as pd,numpy as np
W=os.path.dirname(os.path.abspath(__file__));C=os.path.dirname(W)
def iou1(a,b):
    ix=max(0,min(a[2],b[2])-max(a[0],b[0]));iy=max(0,min(a[3],b[3])-max(a[1],b[1]));i=ix*iy;A=(a[2]-a[0])*(a[3]-a[1]);B=(b[2]-b[0])*(b[3]-b[1]);return i/(A+B-i) if i else 0,i/min(A,B) if i else 0
def nms(d):
    o=[]
    for c in sorted(d,key=lambda c:-c[4]):
        if all((lambda v:v[0]<=.2 and v[1]<=.6)(iou1(c,q)) for q in o):o.append(c)
    return o
def match(P,truth,m=.3,do_nms=True):
    """P: colunas k,x0..y1,p; truth: dict k->lista de caixas. Casamento guloso por escore"""
    R=[];g={k:v[['x0','y0','x1','y1','p']].values.tolist() for k,v in P.groupby('k')}
    for k,tr in truth.items():
        used=set()
        for c in (nms(g.get(k,[])) if do_nms else sorted(g.get(k,[]),key=lambda c:-c[4])):
            b=max([(iou1(c,q)[0],j) for j,q in enumerate(tr) if j not in used],default=(0,-1))
            ok=b[0]>=m
            if ok:used.add(b[1])
            R.append((k,c[4],b[1] if ok else -1,b[0] if ok else 0.,*c[:4]))
    return pd.DataFrame(R,columns=['k','p','t','iou','x0','y0','x1','y1'])
def prc(d,nt):
    d=d.sort_values('p',ascending=False);tp=(d.t>=0).cumsum().values;n=np.arange(1,len(d)+1);return d.p.values,tp/n,tp/nt,2*tp/(n+nt)
def ap(d,nt):
    if not len(d) or not nt:return np.nan
    _,p,r,_=prc(d,nt);p=np.maximum.accumulate(p[::-1])[::-1];return float(np.sum(np.diff(np.r_[0,r])*p))
def bestthr(d,nt):
    p,_,_,f=prc(d,nt);return float(p[np.argmax(f)])
def pack(d,nt,thr):
    a=d[d.p>=thr] if np.isscalar(thr) else d[d.p>=d.thr];tp=int((a.t>=0).sum());fp=len(a)-tp
    return dict(TP=tp,FP=fp,FN=nt-tp,P=tp/max(1,len(a)),R=tp/nt,F1=2*tp/(len(a)+nt),AP=ap(d,nt),IoU=float(a.iou[a.t>=0].mean()))
