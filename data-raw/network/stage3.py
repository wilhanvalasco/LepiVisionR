import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
# Rodada com negativos difíceis das fotos de treino de campo, seguida do ajuste por série e da média de pesos
from data import *
from prep import own
import stage1 as S1,pandas as pd
torch.set_num_threads(2)
H=pd.read_csv(W+'/hn_ufgd.csv');SKIP=set(map(int,open(W+'/hn_skip.txt').read().split()));H=H[~H.n.isin(SKIP)]
M,i12,ann,cat,split=ext();SRC={n:Src(cv2.imread(i12[n]),M['i12'][n][1] if n in M['i12'] else [],M['i12'][n][0] if n in M['i12'] else []) for n in H.n.unique() if n not in BAD}
HN=[(SRC[int(r.n)],((r.x0+r.x1)/2,(r.y0+r.y1)/2,max(r.x1-r.x0,r.y1-r.y0))) for r in H.itertuples() if r.n in SRC]
print('negativos dificeis de campo',len(HN),flush=True)
def hard(L,S,r):
    s,at=r.choice(L);return s.warp(at[0]+r.uniform(-60,60)*s.w/800,at[1]+r.uniform(-60,60)*s.w/800,min(2.6,np.exp(r.uniform(np.log(30),np.log(230)))/max(at[2],8)),r.uniform(0,6.283),r.random()<.5,S)
def common(S,r):
    if r.random()<.38:im,m=hard(HN,S,r);return jitter(im,r),m
    return S1.samp(S,r)
O=own();O={k:(v if v[3] else v[:3]+('F',)) for k,v in O.items()};WB=S1.M['web']
def websrc(k):return Src(cv2.imread(W+f'/new/{k:02d}.png'),WB[k][1],WB[k][0])
def tune(fold,steps,out):
    net=Net().to(memory_format=torch.channels_last);base=torch.load(W+'/stage1b.pt');net.load_state_dict(base);net.eval()
    OP={k:Src(*O[k][:3]) for k in O if O[k][3]!=fold};WP=[websrc(k) for k in WB if fold is None or webfold(k)!='ABCDEF'.index(fold)];h=[]
    for k,s in OP.items():
        p,f=prob(net,O[k][0],1536);h+=[(s,((c[0]+c[2])/2,(c[1]+c[3])/2,max(c[2]-c[0],c[3]-c[1]))) for c in comps(p,f,.25) if all(iou(c,b)<.05 for b in O[k][2])]
    A=[s for s in OP.values() if s.b];AN=list(OP.values());print(fold,len(OP),len(WP),len(h),flush=True)
    def samp(S,r):
        u=r.random()
        if u<.28:im,m=pos(r.choice(A),S,r)
        elif u<.42:im,m=pos(r.choice(WP),S,r,60,300)
        elif u<.54 and h:im,m=hard(h,S,r)
        elif u<.60:im,m=neg(r.choice(AN),S,r)
        else:return common(S,r)
        return jitter(im,r),m
    net=fit(net,samp,steps,8,320,1e-3,5,freeze_bn=True,enc_lr=.5);s=net.state_dict()
    torch.save({k:((base[k]+v)/2 if v.dtype.is_floating_point else v) for k,v in s.items()},W+f'/{out}.pt')
if __name__=='__main__':
    if not os.path.exists(W+'/stage1b.pt'):
        net=Net().to(memory_format=torch.channels_last);net.load_state_dict(torch.load(W+'/stage1.pt'));net=fit(net,common,900,8,320,1.5e-3,21,enc_lr=.5);torch.save(net.state_dict(),W+'/stage1b.pt')
    for f in [None]+list('ABCDEF'):
        o=f'v3_{f or "all"}'
        if not os.path.exists(W+f'/{o}.pt'):tune(f,300,o)
    print('fim')
