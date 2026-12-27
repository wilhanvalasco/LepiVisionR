import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from data import *
from prep import own
from stats import nms
import time,pandas as pd
torch.set_num_threads(2);SIDES=(320,768,1536)
def weights(n,a):
    s=torch.load(W+f'/{n}.pt')
    if a<1:
        b=torch.load(W+'/stage1.pt');s={k:(b[k]*(1-a)+v*a if v.dtype.is_floating_point else v) for k,v in s.items()}
    m=Net().to(memory_format=torch.channels_last);m.load_state_dict(s);return m.eval()
@torch.no_grad()
def second(net,im,boxes,zoom=2.5):
    X=[];G=[]
    for b in boxes:
        h=max(b[2]-b[0],b[3]-b[1])*zoom/2;cx,cy=(b[0]+b[2])/2,(b[1]+b[3])/2;f=160/h
        l=0;src=im;k=1.
        while f/k<.5:src=cv2.resize(src,None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA);k*=.5
        A=np.float64([[f/k,0,160-cx*f],[0,f/k,160-cy*f]]);X.append(cv2.warpAffine(src,A,(320,320),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE));G.append((cx,cy,f))
    o=[]
    for i in range(0,len(X),12):
        with torch.autocast('cpu',dtype=torch.bfloat16):z=net(tens(X[i:i+12]).to(memory_format=torch.channels_last))
        o+=list(z[:,0].float().sigmoid().numpy())
    R=[]
    for p,(cx,cy,f),b in zip(o,G,boxes):
        best=(0.,0.,*b[:4])
        for c in comps(p,.5,.2,20):
            q=[(c[0]-160)/f+cx,(c[1]-160)/f+cy,(c[2]-160)/f+cx,(c[3]-160)/f+cy];v=iou(q,b)
            if v>.25 and c[4]>best[0]:best=(c[4],v,*q)
        R.append(best)
    return R
def run(net,im):
    d=[]
    for s in SIDES:
        L=min(s,2.5*max(im.shape[:2]))
        p,f=prob(net,im,L);d+=[c[:5]+[s] for c in comps(p,f,.2)]
    d=[c for c in nms(d) if c[4]>.4];r=second(net,im,d) if d else []
    return [c+list(q) for c,q in zip(d,r)]
COL=['src','k','x0','y0','x1','y1','p1','side','p2','agree','a0','b0','a1','b1']
def main(tag,a,parts):
    M,i12,ann,cat,split=ext();R=[];t=time.time()
    if 'cv' in parts:
        O=own();O={k:(v if v[3] else v[:3]+('F',)) for k,v in O.items()}
        for i,f in enumerate('ABCDEF'):
            net=weights(tag if tag.startswith('stage1') else (f'{tag}_{f}' if tag in('v3','soup') else f'fold_{f}'),a)
            for k in sorted(O):
                if O[k][3]==f:R+=[['own',k]+[2*v for v in c[:4]]+c[4:8]+[2*v for v in c[8:]] for c in run(net,O[k][0])]
            for k in range(1,42):
                if webfold(k)==i:R+=[['web',k]+c for c in run(net,cv2.imread(W+f'/new/{k:02d}.png'))]
        print('cv',time.time()-t,flush=True)
    if 'test' in parts:
        net=weights(tag if tag.startswith('stage1') else (tag+'_all' if tag in('v3','soup') else 'final'),a)
        for n in i12:
            if split[n]=='test' and n in ann:R+=[['ufgd',n]+c for c in run(net,cv2.imread(i12[n]))]
    pd.DataFrame(R,columns=COL).to_csv(W+f'/p2_{tag}_{int(a*100)}.csv',index=False);print(tag,a,len(R),round(time.time()-t),flush=True)
if __name__=='__main__':main(sys.argv[1],float(sys.argv[2]),sys.argv[3].split(','))
