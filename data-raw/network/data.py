import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from net import *
def ext():
    """conjuntos externos. Teste: blocos inteiros de 50 fotos consecutivas da UFGD, com faixa de 5 fotos descartada em cada borda"""
    M,sc,i12,ann,cat,wb=pickle.load(open(W+'/masks.pkl','rb'))
    rng=random.Random(2026);bl=list(range(36));rng.shuffle(bl);te=set(bl[:11]);split={}
    for n in range(1,1801):
        b=(n-1)//50;o=(n-1)%50;near=[b-1] if o<5 else [b+1] if o>=45 else []
        split[n]='test' if b in te else ('gap' if any(q in te for q in near) else 'train')
    return M,i12,ann,cat,split
# contornos automáticos que vazaram para a folha (conferidos um a um): fora do treino
BAD={47,102,219,248,281,284,293,294,355,356,359,408,427,434,472,488,510,543,544,550,551,553,631,765,780,809,826,838,864,867,915,950,984,997,1033,1064,1162,1254,1259,1266,1267,1297,1308,1336,1385,1445,1488,1630,1652}
# cenas repetidas das imagens novas ficam sempre no mesmo grupo
DUP={7:1,18:2,35:11}
def webfold(k):
    k=DUP.get(k,k);r=random.Random(7);u=[i for i in range(1,42) if i not in DUP];r.shuffle(u);return u.index(k)%6
