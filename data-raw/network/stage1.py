import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from data import *
import sys
torch.set_num_threads(2)
M,i12,ann,cat,split=ext()
P=[Src(cv2.imread(i12[n]),M['i12'][n][1],M['i12'][n][0]) for n in cat if split[n]=='train' and n not in BAD]
def faw(x):
    im=cv2.imread(W+'/faw/all/'+x[:-3]+'jpeg');f=min(1,1600/max(im.shape));return cv2.resize(im,None,fx=f,fy=f,interpolation=cv2.INTER_AREA)
F_=[Src(faw(x),v[1],v[0]) for x,v in M['faw'].items()]
ncat=[n for n in i12 if split[n]=='train' and n not in cat and n in ann];random.Random(1).shuffle(ncat)
N=[Src(cv2.imread(i12[n]),[],[]) for n in ncat[:700]]
# exemplos negativos difíceis: caixas dos outros insetos
NB=[[((a[1])*s.w,(a[2])*s.h,max(a[3]*s.w,a[4]*s.h)) for a in ann[n]] for n,s in zip(ncat[:700],N)]
print(len(P),len(F_),len(N),flush=True)
def samp(S,r):
    u=r.random()
    if u<.42:im,m=pos(r.choice(P),S,r)
    elif u<.56:im,m=pos(r.choice(F_),S,r)
    elif u<.70:im,m=paste(r.choice(P if r.random()<.75 else F_),r.choice(N),S,r)
    else:
        i=r.randrange(len(N));at=r.choice(NB[i]) if NB[i] and r.random()<.6 else None;im,m=neg(N[i],S,r,at)
    return jitter(im,r),m
if __name__=='__main__':
    net=Net(W+'/mnv2.pth').to(memory_format=torch.channels_last)
    st=int(sys.argv[1]);net=fit(net,samp,st,8,320,3e-3,11);torch.save(net.state_dict(),W+f'/stage1.pt');print('fim',flush=True)
