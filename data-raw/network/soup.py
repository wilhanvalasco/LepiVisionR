import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
# média de pesos de dois ajustes com a mesma origem: v3 (negativos difíceis) e ft (ajuste anterior, já em média com stage1)
from net import *
W=os.path.dirname(os.path.abspath(__file__));b=torch.load(W+'/stage1.pt')
for f in ['all']+list('ABCDEF'):
    a=torch.load(W+f'/v3_{f}.pt');c=torch.load(W+('/final.pt' if f=='all' else f'/fold_{f}.pt'))
    torch.save({k:(a[k]*.5+b[k]*.25+c[k]*.25 if a[k].dtype.is_floating_point else a[k]) for k in a},W+f'/soup_{f}.pt')
