import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from infer2 import *
M,i12,ann,cat,split=ext();R=[];t=time.time();net=weights('final',.5)
sys.path  # pesos médios do modelo final não viram o teste
for n in i12:
    if split[n]!='train' or n not in ann:continue
    im=cv2.imread(i12[n]);tr=M['i12'][n][0] if n in M['i12'] else []
    for s in(800,1536):
        p,f=prob(net,im,s)
        for c in comps(p,f,.2):
            if c[4]>.45 and all(iou(c,b)<.05 for b in tr):R.append([n,s]+c)
pd.DataFrame(R,columns=['n','side','x0','y0','x1','y1','p','area']).to_csv(W+'/hn_ufgd.csv',index=False);print(len(R),time.time()-t)
H=pd.DataFrame(R,columns=['n','side','x0','y0','x1','y1','p','area']).sort_values('p',ascending=False)
H=H[~H.duplicated('n')].head(132);S=np.full((11*150,12*150,3),255,np.uint8)
for i,(_,r) in enumerate(H.iterrows()):
    im=cv2.imread(i12[r.n]);p=.4*max(r.x1-r.x0,r.y1-r.y0)+4;a=[int(max(0,r.x0-p)),int(max(0,r.y0-p)),int(min(im.shape[1],r.x1+p)),int(min(im.shape[0],r.y1+p))];c=im[a[1]:a[3],a[0]:a[2]];f=min(132/c.shape[0],145/c.shape[1]);c=cv2.resize(c,None,fx=f,fy=f,interpolation=cv2.INTER_CUBIC);y,x=divmod(i,12);S[y*150+15:y*150+15+c.shape[0],x*150:x*150+c.shape[1]]=c;cv2.putText(S,f'{int(r.n)} {r.p:.2f}',(x*150,y*150+11),0,.4,(0,0,0),1)
cv2.imwrite(W+'/hn.jpg',S)
from collections import Counter
print('gafanhoto por conjunto',Counter(split[n] for n in ann if any(int(a[0])==10 for a in ann[n])))
