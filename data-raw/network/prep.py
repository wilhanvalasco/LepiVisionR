import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from net import *
import pandas as pd
C=os.path.dirname(W)
def own():
    T=pd.read_csv(C+'/truth.csv');K=pd.read_csv(C+'/contours.csv');R={}
    for f in sorted(glob.glob(C+'/full/*.jpg')):
        k=int(os.path.basename(f)[:-4]);im=cv2.imread(f);g=.5;im=cv2.resize(im,None,fx=g,fy=g,interpolation=cv2.INTER_AREA);ms=[];bs=[]
        for _,t in T[T.k==k].iterrows():
            m=np.zeros(im.shape[:2],np.uint8);c=K[K.id==t.annotation_id]
            if len(c)>5:cv2.fillPoly(m,[np.round(c[['x','y']].values*g).astype(np.int32)],1);ms.append(m)
            bs.append([t.x0*g,t.y0*g,t.x1*g,t.y1*g])
        ser=T[T.k==k].series.iloc[0] if (T.k==k).any() else None
        R[k]=(im,ms,bs,ser)
    return R
