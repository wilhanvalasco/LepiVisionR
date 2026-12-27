import sys,os,json;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
# modelo hierárquico probit: encontrada ~ método * (tamanho + corpo verde) + contraste + (1|série) + (1|lagarta); amostrador de Gibbs (Albert e Chib)
import numpy as np,pandas as pd
from scipy.stats import norm,truncnorm
W=os.path.dirname(os.path.abspath(__file__));p=pd.read_csv(W+'/per_larva.csv');n=len(p);z=lambda v:((v-v.mean())/v.std(ddof=1)).values
S=z(np.log2(p.len));C=z(p.dE);G=(p.a<-6).values*1.;G=G-.5;one=np.ones(n)
def design(m):return np.c_[one,m*one,S,C,G,m*S,m*C,m*G]
X=np.r_[design(-.5),design(.5)];y=np.r_[p.rf,p.v3];L=np.r_[np.arange(n)]*1;lar=np.r_[L,L];ser=np.r_[pd.factorize(p.series)[0]]*1;ser=np.r_[ser,ser]
def chain(seed,it=22000,burn=2000):
    r=np.random.default_rng(seed);b=np.zeros(X.shape[1]);u=np.zeros(6);v=np.zeros(n);su=sv=.5;P0=np.diag(np.r_[1/2.5**2,np.full(7,1/1.5**2)]);Vb=np.linalg.inv(X.T@X+P0);Lb=np.linalg.cholesky(Vb);o=[]
    def sd(x,s):# passo de Metropolis em log s, priori meio-normal(1)
        q=s*np.exp(r.normal(0,.5));lp=lambda a:-len(x)*np.log(a)-(x@x)/(2*a*a)-a*a/2+np.log(a);return q if np.log(r.random())<lp(q)-lp(s) else s
    for i in range(it):
        m=X@b+u[ser]+v[lar];w=r.random(len(m));pr=norm.cdf(-m);t=np.where(y==1,m+norm.ppf(np.clip(pr+w*(1-pr),1e-12,1-1e-12)),m+norm.ppf(np.clip(w*pr,1e-12,1-1e-12)))
        b=Vb@(X.T@(t-u[ser]-v[lar]))+Lb@r.normal(size=len(b));e=t-X@b
        k=np.bincount(ser,minlength=6);a=1/(k+1/su**2);u=a*np.bincount(ser,e-v[lar],6)+np.sqrt(a)*r.normal(size=6);k=np.bincount(lar,minlength=n);a=1/(k+1/sv**2);v=a*np.bincount(lar,e-u[ser],n)+np.sqrt(a)*r.normal(size=n);su=sd(u,su);sv=sd(v,sv)
        if i>=burn and i%10==0:
            # efeitos marginais médios em probabilidade, integrando os efeitos aleatórios
            q=np.sqrt(1+su**2+sv**2);f=lambda A:norm.cdf(A@b/q);D={m:design(m) for m in(-.5,.5)};o_=[b.tolist(),su,sv,(f(D[.5])-f(D[-.5])).mean()]
            for m in(-.5,.5):
                for j,(c,cm) in enumerate(((2,5),(3,6),(4,7))):
                    A=D[m].copy();B=D[m].copy()
                    if c==4:A[:,4]=.5;B[:,4]=-.5
                    else:A[:,c]+=.5;B[:,c]-=.5
                    for Q in(A,B):Q[:,cm]=m*Q[:,c]
                    o_.append((f(A)-f(B)).mean())
            o.append(np.r_[o_[0],o_[1:]])
    return np.array(o)
K=[chain(s) for s in(1,2,3,4)];A=np.array(K);w=A.var(1,ddof=1).mean(0);bb=A.mean(1).var(0,ddof=1);rh=np.sqrt((w*(1-1/A.shape[1])+bb)/w);Z=A.reshape(-1,A.shape[2]);nm=['b0','b_met','b_tam','b_contr','b_verde','b_met_tam','b_met_contr','b_met_verde','dp_serie','dp_lagarta','EM_metodo','EM_tam_rf','EM_contr_rf','EM_verde_rf','EM_tam_v3','EM_contr_v3','EM_verde_v3']
R=json.load(open(W+'/results.json'));R['hier']={k:[round(float(v),3) for v in(Z[:,j].mean(),*np.quantile(Z[:,j],[.025,.975]),(Z[:,j]>0).mean())]+[round(float(rh[j]),3)] for j,k in enumerate(nm)};R['hier_sd']=dict(log2len=float(np.log2(p.len).std()),dE=float(p.dE.std()));json.dump(R,open(W+'/results.json','w'),indent=0)
for k,v in R['hier'].items():print(k,v)
