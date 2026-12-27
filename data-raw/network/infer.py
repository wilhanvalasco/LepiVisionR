import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from data import *
from prep import own
import time,pandas as pd
torch.set_num_threads(2)
def load(n):
    m=Net().to(memory_format=torch.channels_last);m.load_state_dict(torch.load(W+f'/{n}.pt'));return m.eval()
def run(net,im,sides):
    o=[]
    for s in sides:
        L=min(s,2.5*max(im.shape[:2]));p,f=prob(net,im,L)
        o+=[[s]+c for c in comps(p,f,.4)]+[[-s]+c for c in comps(p,f,.2)]
    return o
C=['src','k','fold','side','x0','y0','x1','y1','p','area']
def main(what,tag):
    R=[];M,i12,ann,cat,split=ext();t=time.time()
    if what in('cv','own1'):
        O=own();SER='ABCDEF'
        ks=sorted(O)
        for k in ks:
            if O[k][3] is None:
                j=min((q for q in ks if O[q][3]),key=lambda q:abs(q-k));O[k]=O[k][:3]+(O[j][3],)
        for f in SER:
            net=load(f'fold_{f}' if what=='cv' else tag)
            for k in ks:
                if O[k][3]==f:R+=[['own',k,f]+c for c in run(net,O[k][0],(768,1152,1536,2016))]
            for k in M['web']:
                if webfold(k)==SER.index(f):R+=[['web',k,f]+c for c in run(net,cv2.imread(W+f'/new/{k:02d}.png'),(512,768,1152))]
    else:
        net=load(tag)
        for n in i12:
            if split[n]=='test' and n in ann:R+=[['ufgd',n,'']+c for c in run(net,cv2.imread(i12[n]),(800,1152,1536))]
    pd.DataFrame(R,columns=C).to_csv(W+f'/pred_{what}_{tag}.csv',index=False);print(what,tag,len(R),round(time.time()-t))
if __name__=='__main__':main(sys.argv[1],sys.argv[2])
