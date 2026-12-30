import numpy as np
from scipy.spatial.transform import Rotation as R
def load(p):
    L=open(p).read().split('\n'); J=[];st=[];i=0;ch=0
    while 'MOTION' not in L[i]:
        t=L[i].split()
        if t and t[0] in('ROOT','JOINT'): J.append(dict(n=t[1],p=st[-1] if st else -1,o=None,c=[],i=ch)); st.append(len(J)-1)
        elif t and t[0]=='End': J.append(dict(n=J[st[-1]]['n']+'_end',p=st[-1],o=None,c=[],i=ch)); st.append(len(J)-1)
        elif t and t[0]=='OFFSET': J[st[-1]]['o']=np.array([float(x) for x in t[1:4]])
        elif t and t[0]=='CHANNELS': J[st[-1]]['c']=t[2:]; J[st[-1]]['i']=ch; ch+=int(t[1])
        elif t and t[0]=='}': st.pop()
        i+=1
    n=int(L[i+1].split()[1]); dt=float(L[i+2].split()[2]); M=np.array([[float(x) for x in l.split()] for l in L[i+3:i+3+n]])
    P={};G={}
    for j in J:
        c=j['c']; k=j['i']; pos=np.tile(j['o'],(n,1)); 
        if len(c)==6: pos=M[:,k:k+3]; k+=3; c=c[3:]
        r=R.from_euler(''.join(x[0] for x in c),M[:,k:k+3],degrees=True) if c else R.identity(n)
        if j['p']<0: G[j['n']]=r;P[j['n']]=pos
        else:
            q=J[j['p']]['n']; G[j['n']]=G[q]*r; P[j['n']]=P[q]+G[q].apply(pos)
    return J,P,G,dt,n
