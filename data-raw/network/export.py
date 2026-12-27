import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from net import *
import json
def fuse(c,b=None):
    w=c.weight.detach().numpy().astype(np.float64);bi=c.bias.detach().numpy().astype(np.float64) if c.bias is not None else np.zeros(w.shape[0])
    if b is not None:
        g=b.weight.detach().numpy()/np.sqrt(b.running_var.numpy()+b.eps);w=w*g[:,None,None,None];bi=b.bias.detach().numpy()+(bi-b.running_mean.numpy())*g
    return w,bi
def export(net,out):
    B=bytearray();L=[]
    def put(name,c,b=None):
        w,bi=fuse(c,b);n=w.shape[0]
        s=np.abs(w).reshape(n,-1).max(1)/127+1e-12;q=np.round(w/s[:,None,None,None]).astype(np.int8)
        L.append(dict(name=name,shape=list(w.shape),stride=c.stride[0],at=len(B)));B.extend(s.astype('<f4').tobytes());B.extend(bi.astype('<f4').tobytes());B.extend(q.tobytes())
    e=net.enc;put('stem',e.conv_stem,e.bn1);bl=[];ends={0,1,2,4,6}
    for i,st in enumerate(e.blocks):
        for j,b in enumerate(st):
            n=f'b{len(bl)}';out_=i in ends and j==len(st)-1
            if type(b).__name__.startswith('Depth'):put(n+'.dw',b.conv_dw,b.bn1);put(n+'.pr',b.conv_pw,b.bn2);bl.append(dict(expand=False,skip=bool(b.has_skip),out=out_))
            else:put(n+'.ex',b.conv_pw,b.bn1);put(n+'.dw',b.conv_dw,b.bn2);put(n+'.pr',b.conv_pwl,b.bn3);bl.append(dict(expand=True,skip=bool(b.has_skip),out=out_))
    for i in range(5):put(f'lat{i}',net.lat[i])
    for i in range(5):put(f'dec{i}.dw',net.dec[i][0],net.dec[i][1]);put(f'dec{i}.pr',net.dec[i][3],net.dec[i][4])
    put('head',net.head);open(out+'.bin','wb').write(B);json.dump(dict(layers=L,blocks=bl),open(out+'.json','w'));print(len(B)/1e6,'MB',len(bl),'blocos')
if __name__=='__main__':
    n=Net();n.load_state_dict(torch.load(sys.argv[1]));n.eval();export(n,sys.argv[2])
    im=cv2.imread(sys.argv[3])[:320,:320];cv2.imwrite(sys.argv[2]+'_t.png',im)
    with torch.no_grad():np.savetxt(sys.argv[2]+'_t.csv',n(tens([im]))[0,0].sigmoid().numpy(),delimiter=',')
