"""Final detector: same forest as in the cross-validation, fitted to all series. Exports the trees as a flat table."""
import sys,importlib.util,numpy as np,pandas as pd,json
C=sys.argv[1];spec=importlib.util.spec_from_file_location('m',sys.path[0]+'/04_cnn_compare.py');m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
f,_=m.forest(m.FE,m.RandomForestClassifier);r=f(m.us,1);L=[];off=0;roots=[]
for t in r.estimators_[:250]:
    t=t.tree_;n=t.node_count;v=t.value[:,0,:];leaf=t.children_left<0;roots.append(off+1)
    L.append(pd.DataFrame(dict(feature=np.where(leaf,1,t.feature+1),cut=np.where(leaf,0,t.threshold),left=np.where(leaf,0,t.children_left+off+1),right=np.where(leaf,0,t.children_right+off+1),prob=v[:,1]/v.sum(1))));off+=n
pd.concat(L).to_csv(C+'/forest_nodes.csv',index=False);json.dump(dict(roots=roots,features=m.FE),open(C+'/forest.json','w'));cv=pd.read_csv(C+'/cv_forest_all.csv');th=cv.groupby('series').thr.first();print(off,th.median());open(C+'/forest_thr.txt','w').write(str(th.median()))
