import sys,os,runpy;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
# escolha entre versões só com validação cruzada (próprio, culturas) e blocos de ajuste; blocos de teste não entram
src=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'final_stats.py')).read().split("CL=dict(own")[0].replace("NET={'v3':'soup_100','st':'stage1_100'}","NET={'v3n':'v3_100','soup':'soup_100','ft':'ft_50','st':'stage1_100'}").replace("SETS=dict(own=TO,web=TW,dev=TD,ufgd=TT)","SETS=dict(own=TO,web=TW,dev=TD)").replace("TAB['ufgd',m]['thr']=RES['thr'][m]","").replace("for s in('web','ufgd','dev'):","for s in():")
__file__=os.path.abspath(__file__);exec(src)
for m in NET:print(m,'limiar',RES['thr'][m],{s:(round(ap(TAB[s,m],nt(SETS[s])),3),round(f1(TAB[s,m],nt(SETS[s]),RES['thr'][m]),3)) for s in SETS})
