import torch,torch.nn as nn,torch.nn.functional as F,timm,numpy as np,cv2,random,pickle,glob,os
W=os.path.dirname(os.path.abspath(__file__))
MEAN=np.float32([0.485,.456,.406]);STD=np.float32([.229,.224,.225])
def load_weights(path):
    '''lê pesos no formato antigo do PyTorch sem executar código do arquivo: só tensores e dicionários são aceitos'''
    import pickle,struct,collections,torch._utils as U
    f=open(path,'rb');st={}
    ok={('collections','OrderedDict'):collections.OrderedDict,('torch._utils','_rebuild_tensor_v2'):U._rebuild_tensor_v2,('torch','FloatStorage'):torch.float32,('torch','LongStorage'):torch.int64}
    class R(pickle.Unpickler):
        def find_class(s,m,n):
            if (m,n) not in ok:raise pickle.UnpicklingError(f'{m}.{n} não permitido')
            return ok[m,n]
        def persistent_load(s,q):
            _,dt,key,loc,n,view=q
            if key not in st:st[key]=torch.zeros(n,dtype=dt).untyped_storage(),dt,n
            return torch.storage.TypedStorage(wrap_storage=st[key][0],dtype=dt,_internal=True)
    for _ in range(3):R(f).load()
    sd=R(f).load()
    for k in R(f).load():
        u,dt,n=st[k];n2=struct.unpack('<q',f.read(8))[0];assert n2==n
        b=torch.frombuffer(bytearray(f.read(n*(4 if dt==torch.float32 else 8))),dtype=dt);torch.tensor([],dtype=dt).set_(torch.storage.TypedStorage(wrap_storage=u,dtype=dt,_internal=True)).resize_(n).copy_(b)
    return sd
def ds(i,o):  # convolução separável em profundidade
    return nn.Sequential(nn.Conv2d(i,i,3,1,1,groups=i,bias=False),nn.BatchNorm2d(i),nn.ReLU6(True),nn.Conv2d(i,o,1,bias=False),nn.BatchNorm2d(o),nn.ReLU6(True))
class Net(nn.Module):
    def __init__(s,pre=None,w=48,ws=24):
        super().__init__()
        s.enc=timm.create_model('mobilenetv2_100',features_only=True)
        if pre: r=s.enc.load_state_dict(load_weights(pre),strict=False);print('faltam',r.missing_keys[:3],'sobram',r.unexpected_keys[:8])
        s.lat=nn.ModuleList([nn.Conv2d(c,o,1) for c,o in zip((16,24,32,96,320),(ws,w,w,w,w))])
        s.dec=nn.ModuleList([ds(ws,ws),ds(w,ws),ds(w,w),ds(w,w),ds(w,w)])
        s.head=nn.Conv2d(ws,1,1);nn.init.constant_(s.head.bias,-4.)
    def forward(s,x):
        f=s.enc(x);y=s.dec[4](s.lat[4](f[4]))
        for i in (3,2,1,0):
            y=s.dec[i](s.lat[i](f[i])+F.interpolate(y,scale_factor=2,mode='nearest'))
        return s.head(y)
def pyr(im):
    P=[im]
    while max(P[-1].shape[:2])>700:P.append(cv2.resize(P[-1],None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA))
    return P
def jitter(im,r):
    x=im.astype(np.float32)/255
    if r.random()<.8: x=np.clip(x,0,1)**np.exp(r.uniform(-.45,.45))
    if r.random()<.8: x=x*np.float32([r.uniform(.82,1.2) for _ in range(3)])*r.uniform(.75,1.3)
    if r.random()<.5: g=x.mean(2,keepdims=True);x=g+(x-g)*r.uniform(.5,1.4)
    if r.random()<.5: x=(x-.45)*r.uniform(.7,1.35)+.45
    if r.random()<.25: # sombra
        h,w=x.shape[:2];a=r.uniform(0,6.28);yy,xx=np.mgrid[0:h,0:w];d=(xx-r.uniform(0,w))*np.cos(a)+(yy-r.uniform(0,h))*np.sin(a);x=x*(1-r.uniform(.2,.6)/(1+np.exp(-d/r.uniform(3,40))))[...,None].astype(np.float32)
    x=np.clip(x*255,0,255).astype(np.uint8)
    if r.random()<.25: x=cv2.GaussianBlur(x,(0,0),r.uniform(.4,1.6))
    if r.random()<.25: x=np.clip(x+np.random.normal(0,r.uniform(2,9),x.shape),0,255).astype(np.uint8)
    if r.random()<.3: x=cv2.imdecode(cv2.imencode('.jpg',x,[1,r.randint(35,85)])[1],1)
    return x
class Src:
    """uma imagem: pirâmide, máscara somada, caixas"""
    def __init__(s,im,ms,bs):
        s.P=pyr(im);s.h,s.w=im.shape[:2];s.b=bs;m=np.zeros(im.shape[:2],np.uint8)
        for q in ms:m|=q.astype(np.uint8)
        s.m=[(cv2.resize(m*255,(p.shape[1],p.shape[0]),interpolation=cv2.INTER_AREA) if len(ms) else None) for p in s.P]
    def warp(s,cx,cy,sc,ang,flip,S,ox=0,oy=0):
        l=0
        while l+1<len(s.P) and sc<.6*(.5**l):l+=1
        k=s.P[l].shape[1]/s.w;c,q=np.cos(ang)*sc/k,np.sin(ang)*sc/k
        A=np.float64([[c,-q],[q,c]]);
        if flip:A[0]*=-1
        t=np.float64([S/2+ox,S/2+oy])-A@np.float64([cx*k,cy*k]);A=np.c_[A,t]
        bm=random.choice([cv2.BORDER_REFLECT_101,cv2.BORDER_CONSTANT]);im=cv2.warpAffine(s.P[l],A,(S,S),flags=cv2.INTER_LINEAR,borderMode=bm,borderValue=tuple(random.randint(0,255) for _ in range(3)))
        m=np.zeros((S,S),np.uint8) if s.m[l] is None else cv2.warpAffine(s.m[l],A,(S,S),flags=cv2.INTER_LINEAR,borderMode=bm)
        return im,m
def pos(s,S,r,lo=26,hi=300):
    b=r.choice(s.b);d=np.hypot(b[2]-b[0],b[3]-b[1]);L=np.exp(r.uniform(np.log(lo),np.log(hi)));sc=min(L/d,2.6);L=sc*d;fr=max(0,S/2-L*.45)
    return s.warp((b[0]+b[2])/2,(b[1]+b[3])/2,sc,r.uniform(0,6.283),r.random()<.5,S,r.uniform(-fr,fr),r.uniform(-fr,fr))
def neg(s,S,r,at=None):
    base=S/min(s.h,s.w)
    if at is not None: cx,cy,sz=at;sc=r.uniform(40,200)/sz
    else: sc=base*np.exp(r.uniform(0,1.4));cx=r.uniform(0,s.w);cy=r.uniform(0,s.h)
    return s.warp(cx,cy,min(sc,2.6),r.uniform(0,6.283),r.random()<.5,S)
def paste(a,b,S,r):
    """cola a lagarta de uma cena sobre a folha de outra"""
    im,m=pos(a,S,r);bg,_=neg(b,S,r);al=cv2.GaussianBlur(m,(0,0),.8).astype(np.float32)[...,None]/255
    if r.random()<.5: # aproxima a cor do corpo à do fundo: camuflagem
        q=m>128
        if q.sum()>30: im=np.clip(im+(bg[q].mean(0)-im[q].mean(0))*r.uniform(.2,.7),0,255)
    return (im*al+bg*(1-al)).astype(np.uint8),m
def loss(z,m):
    z=z[:,0].float();t=F.avg_pool2d(m[:,None],2)[:,0];p=z.sigmoid();w=1+3*t
    bce=(F.binary_cross_entropy_with_logits(z,t,reduction='none')*w*(1+3*(p-t).abs().detach())).mean()
    has=t.sum((1,2))>8;d=1-(2*(p*t).sum((1,2))+20)/((p*p).sum((1,2))+(t*t).sum((1,2))+20)
    return 4*bce+d.mean()
def tens(ims):
    x=np.stack(ims)[...,::-1].astype(np.float32)/255;return torch.from_numpy(((x-MEAN)/STD).transpose(0,3,1,2).copy())
def fit(net,sampler,steps,bs,S,lr,seed,log=100,enc_lr=.3,freeze_bn=False):
    r=random.Random(seed);np.random.seed(seed);torch.manual_seed(seed);random.seed(seed)
    from concurrent.futures import ThreadPoolExecutor
    ex=ThreadPoolExecutor(1);mk=lambda:[sampler(S,r) for _ in range(bs)]
    dec=[p for n,p in net.named_parameters() if not n.startswith('enc')]
    opt=torch.optim.AdamW([{'params':net.enc.parameters(),'lr':lr*enc_lr},{'params':dec,'lr':lr}],weight_decay=.02)
    sch=torch.optim.lr_scheduler.OneCycleLR(opt,[lr*enc_lr,lr],total_steps=steps,pct_start=.15);net.train()
    if freeze_bn:[q.eval() for q in net.modules() if isinstance(q,nn.BatchNorm2d)]
    import time;t0=time.time();ac=0;f=ex.submit(mk);ema={k:v.clone() for k,v in net.state_dict().items()}
    for i in range(steps):
        B=f.result();f=ex.submit(mk) if i+1<steps else None
        x=tens([b[0] for b in B]).to(memory_format=torch.channels_last);m=torch.from_numpy(np.stack([b[1] for b in B]).astype(np.float32)/255)
        with torch.autocast('cpu',dtype=torch.bfloat16):z=net(x)
        l=loss(z,m);opt.zero_grad();l.backward();nn.utils.clip_grad_norm_(net.parameters(),2.);opt.step();sch.step();ac+=l.item()
        with torch.no_grad():
            d=min(.99,(1+i)/(10+i))
            for k,v in net.state_dict().items():
                if v.dtype.is_floating_point:ema[k].mul_(d).add_(v,alpha=1-d)
                else:ema[k]=v.clone()
        if (i+1)%log==0:print(i+1,round(ac/log,4),round(time.time()-t0),flush=True);ac=0
    net.load_state_dict(ema);net.eval();return net
@torch.no_grad()
def prob(net,im,long):
    h,w=im.shape[:2];f=long/max(h,w);im=cv2.resize(im,(max(32,round(w*f)),max(32,round(h*f))),interpolation=cv2.INTER_AREA if f<1 else cv2.INTER_LINEAR);H,Wd=im.shape[:2]
    im=cv2.copyMakeBorder(im,0,-H%32,0,-Wd%32,cv2.BORDER_REPLICATE)
    with torch.autocast('cpu',dtype=torch.bfloat16):z=net(tens([im]).to(memory_format=torch.channels_last))
    return z[0,0].float().sigmoid().numpy()[:H//2,:Wd//2],f/2
def comps(p,s,lev=.4,hyst=.15,minpx=14):
    n,l,st,_=cv2.connectedComponentsWithStats((p>lev).astype(np.uint8));o=[]
    for i in range(1,n):
        x,y,w,h,a=st[i]
        if a<minpx:continue
        q=p[y:y+h,x:x+w][l[y:y+h,x:x+w]==i];o.append([x/s,y/s,(x+w)/s,(y+h)/s,float(q.mean()),a/s/s])
    return o
def iou(a,b):
    ix=max(0,min(a[2],b[2])-max(a[0],b[0]));iy=max(0,min(a[3],b[3])-max(a[1],b[1]));i=ix*iy;u=(a[2]-a[0])*(a[3]-a[1])+(b[2]-b[0])*(b[3]-b[1])-i
    return i/u if u>0 else 0
