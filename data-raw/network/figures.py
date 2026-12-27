"""Figuras do artigo (português e inglês). uso: python figures.py <pasta de dados> <saída>"""
import sys,os,json,numpy as np,pandas as pd,cv2,matplotlib as mpl;mpl.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.colors import LinearSegmentedColormap,to_rgb
D,OUT=sys.argv[1:3];V=D+'/v3';sys.path.insert(0,V)
INK,TXT,MUT,LINE,GREEN,RED='#0B1512','#24302B','#5E6D66','#D9E1DD','#0B5D44','#E11D2E';AMB,COR,WIN,GRY='#F7B267','#EF5B4C','#8E1128','#8C9A93'
mpl.rcParams.update({'font.family':'Inter','font.size':7.5,'text.color':TXT,'axes.labelcolor':TXT,'xtick.color':MUT,'ytick.color':MUT,'axes.edgecolor':LINE,'axes.linewidth':.6,'xtick.major.width':0,'ytick.major.width':0,'xtick.major.pad':3,'ytick.major.pad':3,'xtick.labelsize':7,'ytick.labelsize':7,'axes.labelsize':7.5,'pdf.fonttype':42,'svg.fonttype':'none','axes.spines.top':False,'axes.spines.right':False})
mm=1/25.4;N=json.load(open(V+'/results.json'))
def num(s,l):return s.replace('.',',') if l=='pt' else s
def save(f,n,l):
    for k in('PNG','PDF','SVG'):os.makedirs(f'{OUT}/{l}/{k}',exist_ok=True)
    f.savefig(f'{OUT}/{l}/PNG/{n}.png',dpi=1000,transparent=True);f.savefig(f'{OUT}/{l}/PDF/{n}.pdf',transparent=True,dpi=1000);f.savefig(f'{OUT}/{l}/SVG/{n}.svg',transparent=True,dpi=600);f.savefig(f'{V}/view_{n}_{l}.png',dpi=220,facecolor='white');plt.close(f)
def tag(f,x,y,s):f.text(x,y,s,fontsize=10,fontweight='bold',color=INK,va='top')
t=lambda l,p,e:p if l=='pt' else e
def fig1(l,pick='LV_030_a'):
    P=pd.read_csv(D+'/midlines.csv');C=pd.read_csv(D+'/contours.csv');g=P[P.id==pick];c=C[C.id==pick][['x','y']].values;k=int(g.k.iloc[0]);a=cv2.imread(f'{D}/full/{k}.jpg')[...,::-1];pm=np.load(V+f'/prob_{k}.npy');q=np.load(V+f'/look_{pick}.npz')
    Hh,Ww=a.shape[:2];sc=pm.shape[1]/Ww;land=Ww>Hh;rt=(lambda q:np.rot90(q)) if land else (lambda q:q);xy=(lambda q:np.c_[q[:,1],Ww-1-q[:,0]]) if land else (lambda q:q)
    f=plt.figure(figsize=(160*mm,52*mm));H=.80;y=.14;hh=H*52
    # fotografia inteira com o mapa de probabilidade
    ax=f.add_axes([0,y,hh*.75/160,H]);g_=cv2.cvtColor(cv2.cvtColor(a,cv2.COLOR_RGB2GRAY),cv2.COLOR_GRAY2RGB)
    ax.imshow(rt(cv2.resize(a,(Ww//2,Hh//2),interpolation=cv2.INTER_AREA)));ax.axis('off');ctr=(c.min(0)+c.max(0))/2;h=(c.max(0)-c.min(0)).max()*.72
    x0,y0=np.maximum(ctr-h,0);x1,y1=ctr+h;bb=xy(np.array([[x0,y0],[x1,y1]],float));bb=np.r_[bb.min(0),bb.max(0)];ax.add_patch(plt.Rectangle(bb[:2]/2,(bb[2]-bb[0])/2,(bb[3]-bb[1])/2,fill=False,ec='white',lw=.9));f.text(hh*.75/320,.05,t(l,'fotografia','photograph'),ha='center')
    ax=f.add_axes([hh*.75/160+.018,y,hh*.75/160,H]);cm=LinearSegmentedColormap.from_list('n',['#0B1512','#0B5D44',AMB,'#FFF3E0']);ax.imshow(rt(pm**.8),cmap=cm,vmin=0,vmax=1,interpolation='bilinear');ax.axis('off');ax.add_patch(plt.Rectangle(bb[:2]*sc,(bb[2]-bb[0])*sc,(bb[3]-bb[1])*sc,fill=False,ec='white',lw=.9));f.text(hh*.75/160*1.5+.018,.05,t(l,'probabilidade','probability'),ha='center')
    L=2*(hh*.75/160)+.036;b=a[int(y0):int(y1),int(x0):int(x1)];cc=c-[int(x0),int(y0)];m=g[['x','y']].values-[int(x0),int(y0)];w=hh/160
    ms=np.zeros(b.shape[:2],np.uint8);cv2.fillPoly(ms,[np.round(cc).astype(np.int32)],1);iso=(cv2.cvtColor(cv2.cvtColor(b,cv2.COLOR_RGB2GRAY),cv2.COLOR_GRAY2RGB)*.6).astype(np.uint8);iso[ms>0]=b[ms>0];z=np.r_[cc,cc[:1]]
    ax=f.add_axes([L,y,w,H]);ax.imshow(iso,interpolation='lanczos');ax.plot(*z.T,color='white',lw=2);ax.plot(*z.T,color=RED,lw=1.15);ax.plot(*m.T,color='white',lw=1.3);ax.plot(*m[[0,-1]].T,'o',ms=3,mfc='white',mec='none');ax.set_xlim(0,b.shape[1]);ax.set_ylim(b.shape[0],0);ax.axis('off');f.text(L+w/2,.05,t(l,'contorno e linha central','outline and midline'),ha='center')
    F=pd.read_csv(D+'/final_mm.csv');Z=pd.read_csv(D+'/strips.csv');s=cv2.imread(f'{D}/strips/{pick}.png',-1)[...,[2,1,0,3]];M=F.mm[F.annotation_id==pick].iloc[0];wd=Z.wide[Z.id==pick].iloc[0];x=L+w+.03;ax=f.add_axes([x,y,1-x,H]);k_=M*1.02*(1-x)*160/hh;ax.imshow(s,extent=[0,wd,M,0],interpolation='lanczos');ax.set_ylim(M*1.01,-M*.01);ax.set_xlim(wd/2-k_*.35,wd/2+k_*.65);ax.axis('off')
    ax.plot([wd*1.18]*2,[0,M],color=INK,lw=.7);[ax.plot([wd*1.18-M*.012,wd*1.18+M*.012],[v,v],color=INK,lw=.7) for v in(0,M)];ax.text(wd*1.18+M*.035,M/2,num(f'{M:.1f} mm',l),rotation=90,va='center',fontsize=8,fontweight='semibold',color=INK);f.text(x+(1-x)*.42,.05,t(l,'corpo retificado','straightened body'),ha='center');save(f,'figura_1_metodo',l)
ME=[('v3','rede ajustada','tuned network',RED,1.6,'-'),('st','rede, só imagens externas','network, external images only',COR,1.1,(0,(4,1.6))),('rf','floresta aleatória','random forest',GREEN,1.1,'-'),('cnn','rede treinada do zero','network from scratch',GRY,1.,(0,(1,1.4)))]
def fig2(l):
    f=plt.figure(figsize=(160*mm,72*mm));y0,h=.15,.71
    for j,(S,ti) in enumerate((('own',t(l,'Soja em vaso','Potted soybean')),('ufgd',t(l,'Lavoura','Field')))):
        ax=f.add_axes([.075+j*.30,y0,.235,h]);R=np.linspace(.01,1,200)
        for f1 in(.2,.4,.6,.8):
            P=f1*R/(2*R-f1);k=(P>0)&(P<=1);ax.plot(R[k],P[k],color=LINE,lw=.6,zorder=0);ax.text(f1/(2-f1),1.035,num((('F1 ' if f1==.2 else ''))+f'{f1}',l),fontsize=6.3,color=MUT,ha='right' if f1==.2 else 'center',va='bottom')
        for m,_,_,c,lw,ls in ME:
            if (S+'_'+m) not in N['curves']:continue
            r,p=map(np.array,N['curves'][S+'_'+m]);ax.step(np.r_[0,r],np.r_[p[0],p],where='post',color=c,lw=lw,ls=ls,zorder=4 if m=='v3' else 3);o=N['sum'][S+'_'+m];ax.plot(o['R'],o['P'],'o',ms=6 if m=='v3' else 4.4,mfc='white',mec=c,mew=1.5,zorder=6)
        ax.set_xlim(0,1);ax.set_ylim(0,1.02);ax.set_xticks([0,.25,.5,.75,1],[num(v,l) for v in('0','0.25','0.5','0.75','1')]);ax.set_yticks([0,.25,.5,.75,1],[num(v,l) for v in('0','0.25','0.5','0.75','1')]);ax.set_xlabel(t(l,'Lagartas encontradas','Caterpillars found'));ax.set_title(ti,loc='left',fontsize=7.5,color=INK,pad=13)
        if j==0:ax.set_ylabel(t(l,'Marcações corretas','Correct marks'))
        tag(f,.02+j*.30,.995,'ab'[j])
    ax=f.add_axes([.80,y0,.195,h]);y=0;yt=[]
    for S,ti in(('own',t(l,'soja em vaso','potted soybean')),('web',t(l,'várias culturas','several crops')),('ufgd',t(l,'lavoura','field'))):
        ax.text(-.02,y+.75,ti,color=INK,fontsize=7,fontweight='semibold',va='center')
        for m,_,_,c,_,_ in ME:
            k=S+'_'+m
            if k not in N['sum']:continue
            o=N['sum'][k];ax.plot(o['F1ci'],[y,y],color=c,lw=1.5,solid_capstyle='round');ax.plot(o['F1'],y,'o',ms=4.6,mfc='white' if m!='v3' else c,mec=c,mew=1.3);y-=1
        y-=1.15
    ax.set_xlim(-.02,1);ax.set_ylim(y+1.3,1.3);ax.set_yticks([]);ax.set_xticks([0,.5,1],[num(v,l) for v in('0','0.5','1')]);ax.grid(axis='x',color=LINE,lw=.5);ax.set_axisbelow(True);ax.spines[['left','bottom']].set_visible(False);ax.set_xlabel('F1');tag(f,.655,.995,'c')
    for i,(m,p,e,c,lw,ls) in enumerate(ME):f.text(.672,.80-i*.115,t(l,p,e).replace(', ',',\n').replace(' treinada',' \ntreinada').replace('floresta ','floresta\n').replace('network from','network\nfrom').replace('random ','random\n').replace('rede ajustada','rede\najustada').replace('tuned network','tuned\nnetwork'),color=c if m!='cnn' else MUT,fontsize=6.6,va='center',fontweight='semibold' if m=='v3' else 'normal',linespacing=1.05)
    save(f,'figura_2_comparacao',l)
def fig3(l):
    d=pd.read_csv(V+'/per_larva.csv');f=plt.figure(figsize=(160*mm,64*mm));y0,h=.17,.70
    for j,(m,ti) in enumerate((('rf',t(l,'Floresta aleatória','Random forest')),('v3',t(l,'Rede ajustada','Tuned network')))):
        ax=f.add_axes([.075+j*.315,y0,.275,h]);k=d[m]==1;ax.scatter(d.len[~k],d.dE[~k],s=20,facecolors='white',edgecolors=GRY,linewidths=.9,zorder=2);ax.scatter(d.len[k],d.dE[k],s=22,color=RED,edgecolors='white',linewidths=.5,zorder=3);ax.set_xscale('log');ax.set_xlim(28,1500);ax.set_ylim(0,d.dE.max()*1.06);ax.set_xticks([50,100,200,500,1000],['50','100','200','500','1000']);ax.minorticks_off();ax.grid(color=LINE,lw=.4);ax.set_axisbelow(True);ax.set_title(f'{ti}: {int(k.sum())}/{len(d)}',loc='left',fontsize=7.5,color=INK,pad=6);ax.set_xlabel(t(l,'Comprimento (px)','Length (px)'));
        if j==0:ax.set_ylabel(t(l,'Contraste de cor com a folha (ΔE)','Colour contrast with the leaf (ΔE)'))
        else:ax.set_yticklabels([])
        tag(f,.02+j*.315+(j*.02),.995,'ab'[j])
    ax=f.add_axes([.74,y0,.2,h]);s=d.groupby('series')[['rf','v3']].mean()
    # rótulos do lado direito sem sobreposição
    yy=s.v3.sort_values();pos={};last=-1
    for i,v in yy.items():pos[i]=max(v,last+.062);last=pos[i]
    sh=max(0,last-1.02)
    for i,r in s.iterrows():ax.plot([0,1],[r.rf,r.v3],color=COR,lw=1.1,zorder=2);ax.plot(0,r.rf,'o',ms=4.6,mfc='white',mec=GREEN,mew=1.2,zorder=3);ax.plot(1,r.v3,'o',ms=4.8,color=RED,zorder=3);ax.text(1.12,pos[i]-sh,i,va='center',color=INK,fontweight='semibold');ax.plot([1.03,1.10],[r.v3,pos[i]-sh],color=LINE,lw=.6)
    ax.set_xlim(-.12,1.3);ax.set_ylim(0,1.03);ax.set_xticks([0,1],[t(l,'floresta','forest'),t(l,'rede','network')]);ax.set_yticks([0,.25,.5,.75,1],['0','25','50','75','100']);ax.grid(axis='y',color=LINE,lw=.4);ax.set_axisbelow(True);ax.spines[['left','bottom']].set_visible(False);ax.set_title(t(l,'Encontradas por série (%)','Found per series (%)'),loc='left',fontsize=7.5,color=INK,pad=6);tag(f,.685,.995,'c');ax.plot([],[])
    f.text(.745,.02,'●',color=RED,fontsize=8,va='center');f.text(.763,.02,t(l,'encontrada','found'),va='center',color=TXT,fontsize=7);f.text(.845,.02,'○',color=GRY,fontsize=8,va='center');f.text(.863,.02,t(l,'não encontrada','missed'),va='center',color=TXT,fontsize=7)
    save(f,'figura_3_dificuldade',l)
def fig4(l):
    d=pd.read_csv(V+'/length_final.csv');f=plt.figure(figsize=(160*mm,66*mm));y0,h=.165,.73;ax=f.add_axes([.085,y0,.36,h]);a=N['len']
    ax.plot([30,1500],[30,1500],color=GRY,lw=.6,ls=(0,(1,2.5)));xx=np.geomspace(35,1300,50);ax.plot(xx,a['d0']+a['d1']*xx,color=RED,lw=1.1);ax.plot(d.length_px,d.hyb,'o',ms=3.6,mfc=RED,mec='white',mew=.45,zorder=3);ax.set_xscale('log');ax.set_yscale('log')
    for g in(ax.set_xticks,ax.set_yticks):g([50,100,200,500,1000],['50','100','200','500','1000'])
    ax.minorticks_off();ax.set_xlim(30,1500);ax.set_ylim(30,1500);ax.set_xlabel(t(l,'Comprimento de referência (px)','Reference length (px)'));ax.set_ylabel(t(l,'Comprimento medido (px)','Measured length (px)'));ax.text(38,1050,t(l,'Deming: inclinação ','Deming: slope ')+num(f"{a['d1']:.3f}",l)+f"\n({num('%.3f'%a['d1ci'][0],l)} {t(l,'a','to')} {num('%.3f'%a['d1ci'][1],l)})",fontsize=7,color=INK,va='top');tag(f,0,.995,'a')
    ax=f.add_axes([.565,y0,.43,h]);lo,mi,hi=a['loa'][0],a['bias'],a['loa'][1];ax.axhspan(lo,hi,color=COR,alpha=.14,lw=0);ax.axhline(0,color=GRY,lw=.6,ls=(0,(1,2.5)));ax.axhline(mi,color=RED,lw=1)
    e=100*(d.hyb/d.length_px-1);o=100*(d.otsu/d.length_px-1)
    for x,v,w in zip(d.length_px,o,e):
        if abs(v-w)>2.5:ax.plot([x,x],[np.clip(v,-24,36),w],color=GRY,lw=.8,zorder=2);ax.plot(x,np.clip(v,-24,36),'o',ms=3.8,mfc='white',mec=GREEN,mew=1.1,zorder=3)
    ax.plot(d.length_px,e,'o',ms=3.8,mfc=RED,mec='white',mew=.45,zorder=4);ax.set_xscale('log');ax.set_xlim(30,1500);ax.set_ylim(-26,50);ax.set_xticks([50,100,200,500,1000],['50','100','200','500','1000']);ax.minorticks_off();ax.set_yticks([-20,-10,0,10,20,30],['−20','−10','0','10','20','30']);ax.set_xlabel(t(l,'Comprimento de referência (px)','Reference length (px)'));ax.set_ylabel(t(l,'Diferença (%)','Difference (%)'))
    [ax.text(1450,v,num(f'{v:+.1f}%',l).replace('-','−'),ha='right',va=q,fontsize=6.6,color=MUT) for v,q in((lo,'top'),(hi,'bottom'))]
    ax.plot(34,46.5,'o',ms=4,color=RED);ax.text(39,46.5,t(l,'contorno combinado','combined outline'),va='center',fontsize=7);ax.plot(34,41.5,'o',ms=3.8,mfc='white',mec=GREEN,mew=1.1);ax.text(39,41.5,t(l,'só limiar de cor, quando difere','colour threshold alone, where it differs'),va='center',fontsize=7);tag(f,.49,.995,'b');save(f,'figura_4_comprimento',l)
def fig5(l,n=26):
    Z=pd.read_csv(D+'/strips.csv');z=Z[Z.q=='ok'].sort_values('mm').reset_index(drop=True);i=np.unique(np.round(np.linspace(0,len(z)-1,n)).astype(int));z=z.iloc[i];f=plt.figure(figsize=(160*mm,64*mm));ax=f.add_axes([.075,.03,.925,.95]);gap=.55;X=z.wide.sum()+gap*(len(z)-1);W_=160*.925;H_=64*.95;Hm=36.5;K=Hm/H_;Wm=W_*K
    if X>Wm-1:gap=(Wm-1-z.wide.sum())/(len(z)-1)
    else:gap=(Wm-1-z.wide.sum())/(len(z)-1)
    for v in(0,10,20,30):ax.axhline(v,color=LINE,lw=.5,zorder=0)
    x=.5
    for r in z.itertuples():s=cv2.imread(f'{D}/strips/{r.id}.png',-1)[...,[2,1,0,3]];ax.imshow(s,extent=[x,x+r.wide,r.mm,0],zorder=2,interpolation='lanczos');x+=r.wide+gap
    ax.set_xlim(0,Wm);ax.set_ylim(Hm,-.6);ax.set_aspect('auto');ax.set_yticks([0,10,20,30],['0','10','20','30 mm']);ax.set_xticks([]);ax.spines[:].set_visible(False);save(f,'figura_5_corpos',l)
LIT={'Capinera (2023)':([1.7,3.5,6.4,10.0,17.2,34.2],GREEN,'-'),'Marri et al. (2023)':([4.63,6.60,9.76,15.86,25.13,27.81],AMB,'-'),'Neupane et al. (2023)':([3.33,6.92,13.11,16.82,28.68,34.56],WIN,'-'),'Bhandari et al. (2025)':([1.48,3.46,7.75,11.58,18.45,33.23],COR,'-'),'Chaturvedi et al. (2026), milho|Chaturvedi et al. (2026), maize':([1.76,4.26,9.62,14.61,24.79,35.91],INK,'-'),'Chaturvedi et al. (2026), banana':([1.56,3.63,7.32,10.02,14.22,22.13,27.4,32.26],INK,(0,(2,1.4)))}
def fig6(l):
    f=plt.figure(figsize=(160*mm,70*mm));ax=f.add_axes([.075,.155,.44,.75]);ax.axhline(10,color=RED,lw=.9,zorder=1)
    for k,(v,c,ls) in LIT.items():ax.plot(range(1,len(v)+1),v,color=c,lw=1.1,ls=ls,marker='o',ms=3.4,mfc='white',mec=c,mew=1,zorder=3)
    ax.set_xticks(range(1,9));ax.set_ylim(0,49);ax.set_yticks([0,10,20,30]);ax.set_xlabel(t(l,'Ínstar','Instar'));ax.set_ylabel(t(l,'Comprimento médio (mm)','Mean length (mm)'));ax.grid(axis='y',color=LINE,lw=.4);ax.set_axisbelow(True);ax.spines['left'].set_bounds(0,37)
    for i,(k,(v,c,ls)) in enumerate(LIT.items()):
        y=48-(i%3)*3.4;x0=.75+(i//3)*3.75;ax.plot([x0,x0+.42],[y,y],color=c,lw=1.3,ls=ls);ax.text(x0+.54,y,k.split('|')[0 if l=='pt' else -1],fontsize=6.4,va='center',color=TXT)
    tag(f,0,.995,'a');ax=f.add_axes([.765,.155,.23,.75]);E_=[(t(l,'4º em relação ao 2º ínstar\nbenzoato de emamectina','4th relative to 2nd instar\nemamectin benzoate'),[.23/.166],COR),(t(l,'corpo 37 a 55% mais pesado\nlambda-cialotrina','body 37 to 55% heavier\nlambda-cyhalothrin'),[1.64,1.97],COR),(t(l,'falsa-medideira em relação\nà lagarta-da-soja, espinetoram','soybean looper relative to\nvelvetbean caterpillar, spinetoram'),[2.6],GREEN),(t(l,'idem, flubendiamida','same, flubendiamide'),[10.0],GREEN),(t(l,'idem, metomil','same, methomyl'),[45.9],GREEN)]
    for i,(n,v,c) in enumerate(E_):
        y=-i
        if len(v)>1:ax.plot(v,[y,y],color=c,lw=1.6,solid_capstyle='round')
        ax.plot(v,[y]*len(v),'o',ms=5,color=c);ax.text(max(v)*1.17,y,num(' a '.join(f'{q:.1f}' for q in v) if l=='pt' else ' to '.join(f'{q:.1f}' for q in v),l),va='center',fontsize=7,color=INK,fontweight='semibold');ax.text(.86,y,n,ha='right',va='center',fontsize=6.7,color=TXT,linespacing=1.15)
    ax.set_xscale('log');ax.axvline(1,color=GRY,lw=.6,ls=(0,(1,2.5)));ax.set_xlim(.93,130);ax.set_ylim(-4.6,.6);ax.set_yticks([]);ax.set_xticks([1,3,10,30,100],['1','3','10','30','100']);ax.minorticks_off();ax.spines['left'].set_visible(False);ax.set_xlabel(t(l,'Razão entre CL$_{50}$','LC$_{50}$ ratio'));tag(f,.53,.995,'b');save(f,'figura_6_literatura',l)
if __name__=='__main__':
    w=sys.argv[3:] or ['1','2','3','4','5','6']
    for l in('pt','en'):
        for k in w:globals()['fig'+k](l)
