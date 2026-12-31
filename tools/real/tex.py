"""texturas de mosaico: normal + rugosidade + variacao de cor num unico arquivo por material"""
import cv2, numpy as np, os
T='tex'; O='/home/user/jogo1v1/assets/real/tex'; os.makedirs(O,exist_ok=True)
rd=lambda n,k:cv2.imread([os.path.join(r,f) for r,_,fs in os.walk(T) for f in fs if n in os.path.join(r,f) and k in f][0])
def pack(name,src,size,dif=None):
    n=cv2.resize(rd(src,'nor_gl'),(size,size),interpolation=cv2.INTER_AREA); r=cv2.resize(rd(src,'arm'),(size,size),interpolation=cv2.INTER_AREA)
    d=cv2.resize(rd(dif or src,'iffuse'),(size,size),interpolation=cv2.INTER_AREA); g=cv2.cvtColor(d,cv2.COLOR_BGR2GRAY).astype(float); g=g/np.maximum(cv2.GaussianBlur(np.tile(g,(3,3)),(0,0),size/16)[size:2*size,size:2*size],1); g=np.clip(g*128,0,255)
    cv2.imwrite(f'{O}/{name}_n.png',n); cv2.imwrite(f'{O}/{name}_m.png',np.dstack([r[...,2],r[...,1],g]).astype(np.uint8)) # R=variacao G=rugosidade B=oclusao
    print(name,r[...,1].mean(),g.std())
for a in(('linen','rough_linen',512),('wool','poly_wool_herringbone',512),('hessian','hessian_230',512),('leather','brown_leather',512)): pack(*a)
# cordoes da armadura: uma lamina = V de 0 a 1; cordoes verticais com trama em espinha
N=512; y,x=np.mgrid[0:N,0:N]/N; k=8; u=(x*k)%1; h=np.sqrt(np.clip(1-(2*u-1)**2,0,1)); ch=.5+.5*np.sin((y*22+np.abs(u-.5)*2.4)*2*np.pi); lace=h*.7+ch*h*.3
lip=y>.80; scale=(x*k*1)%1; sc=np.sqrt(np.clip(1-(2*scale-1)**2,0,1))*.5+.35; H=np.where(lip,sc*np.clip((1-y)/.03,0,1)**.5,lace*np.clip((.80-y)/.02,0,1)+.0); H=np.where((y<.10),np.clip(H*.0+.45,0,1),H)
gap=np.where(~lip&(h<.25),.4,1.)
gx=(np.roll(H,-1,1)-np.roll(H,1,1))*N/2/k*.16; gy=(np.roll(H,-1,0)-np.roll(H,1,0))*N/2/k*.16; gy=np.clip(gy,-1.4,1.4)
n=np.dstack([-gx,gy,np.ones_like(H)]); n/=np.linalg.norm(n,axis=2,keepdims=True); n=((n*.5+.5)*255).astype(np.uint8)
cv2.imwrite(f'{O}/lace_n.png',n[...,::-1]); r=np.where(lip|(y<.10),.34,.86); mk=np.where(lip|(y<.10),0,1.)
cv2.imwrite(f'{O}/lace_m.png',np.dstack([gap*255,r*255,mk*(.55+.45*ch*h)*255]).astype(np.uint8))

# pele: foto do MakeHuman (CC0) so' no rosto e nas maos, com barba rala e poros
import pickle,glob
from scipy.ndimage import gaussian_filter as gf
R=2048
def skin(who,srcs,beard,tone):
    b=pickle.load(open(who+'.pkl','rb')); im=sum(k*cv2.imread(glob.glob('mhp/sys/skins/%s/*.png'%s)[0]).astype(np.float32) for s,k in srcs)
    q=b['quads']['body']; V=b['V']; VT=b['VT']; BI={x[0]:i for i,x in enumerate(b['BONES'])}; W=b['W']; m=np.zeros((R,R),np.float32); bd=np.zeros((R,R),np.float32)
    chin=b['chinY']; eye=b['topY']-.118; hd=W[:,BI['Head']]; z1=V[hd>.9][:,2].max()
    y=V[:,1]; ax=np.abs(V[:,0]); z=V[:,2]
    ss=lambda a,c,v:(lambda t:t*t*(3-2*t))(np.clip((v-a)/(c-a),0,1))
    up=ss(eye-.040,eye-.062,y+.45*np.maximum(0,.045-ax)*0-.35*np.maximum(0,ax-.035)); B=up*ss(chin-.035,chin-.012,y)*ss(.0,.03,z-(z1-.115)); lips=(ax<.024)&(np.abs(y-(chin+.043))<.010); B=np.where(lips,0,B)*(hd>.4)
    B=np.maximum(B,.0)
    use=[]
    for f in q:
        v=[i for i,_ in f]; t=np.array([VT[j] for _,j in f])*[R,-R]+[0,R]
        if W[v][:,[BI[k] for k in('Head','Neck','HandL','HandR','LoArmL','LoArmR','Chest','ClavL','ClavR')]].sum(1).mean()>.4: cv2.fillPoly(m,[np.round(t).astype(np.int32)],1.)
        c=B[v].mean()
        if c>0: cv2.fillPoly(bd,[np.round(t).astype(np.int32)],float(c))
    m=gf(m,6); base=im[600:900,600:900].mean((0,1)); im=im*m[...,None]+base*(1-m[...,None]); bd=gf(bd,9)
    rg=np.random.default_rng(3); n=gf(rg.random((R,R)),.75); n=(n-n.mean())/n.std(); dots=np.clip(n*.55-.15,0,1); g=cv2.cvtColor(np.clip(im,0,255).astype(np.uint8),cv2.COLOR_BGR2GRAY).astype(np.float32)
    k=np.clip(bd*beard*(.52+.38*dots),0,.8)[...,None]; im=im*(1-k)+np.array([34,34,40])*k
    big=gf(rg.random((R//16,R//16)),2.2); big=cv2.resize(((big-big.mean())/big.std()).astype(np.float32),(R,R),interpolation=cv2.INTER_CUBIC); im*=(1+big[...,None]*np.array([.030,.026,.012])); im*=np.array(tone)
    cv2.imwrite(f'{O}/skin_{who}.jpg',np.clip(im,0,255).astype(np.uint8),[1,93])
    h=(g-gf(g,9))*.9+gf(rg.random((R,R)),.9)*34+bd*dots*4; gx=(np.roll(h,-1,1)-np.roll(h,1,1))*.055; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*.055; nn=np.dstack([-gx,gy,np.ones_like(h)]); nn/=np.linalg.norm(nn,axis=2,keepdims=True)
    cv2.imwrite(f'{O}/skin_{who}_n.png',cv2.resize(((nn*.5+.5)*255).astype(np.uint8)[...,::-1],(1024,1024),interpolation=cv2.INTER_AREA))
skin('ronin',(('middleage_asian_male',.6),('old_asian_male',.15),('middleage_caucasian_male',.25)),.75,(.80,.84,.90))
skin('samurai',(('middleage_asian_male',.45),('old_asian_male',.55)),.5,(.82,.86,.92))
def tom(im,alvo): return tuple(np.array(alvo)) # so' para ler melhor
if os.path.exists('ronin_f.pkl'): # escolhas da personalizacao; o relevo e' um so' por sexo
    import shutil
    for n,corpo,srcs,barba,t in (('jovem','ronin',(('young_asian_male',.8),('middleage_asian_male',.2)),.12,(.70,.74,.80)),('claro','ronin',(('middleage_caucasian_male',.7),('old_caucasian_male',.3)),.6,(.72,.75,.81)),('escuro','ronin',(('middleage_african_male',.75),('young_african_male',.25)),.35,(.92,.92,.94)),
        ('f_jovem','ronin_f',(('young_asian_female',.75),('middleage_asian_female',.25)),0,(.68,.73,.80)),('f_madura','ronin_f',(('middleage_asian_female',.55),('old_asian_female',.45)),0,(.69,.74,.81)),('f_clara','ronin_f',(('young_caucasian_female',.6),('middleage_caucasian_female',.4)),0,(.72,.76,.82)),('f_escura','ronin_f',(('young_african_female',.6),('middleage_african_female',.4)),0,(.92,.92,.94))):
        shutil.copy(corpo+'.pkl',n+'.pkl'); skin(n,srcs,barba,t); os.remove(n+'.pkl')
        if n!='f_jovem': os.remove(f'{O}/skin_{n}_n.png')
def rgba(src,dst,size,gray=0.):
    a=cv2.imread(src,-1); a=cv2.resize(a,size,interpolation=cv2.INTER_AREA)
    if a.shape[2]==3: a=np.dstack([a,np.full(a.shape[:2],255,np.uint8)])
    f=a[...,:3].astype(float); g=f.mean(2,keepdims=True); f=f*(1-gray)+g*gray; al=a[...,3]>8; f=np.where(al[...,None],f,f[al].mean(0)); a[...,:3]=f; cv2.imwrite(f'{O}/{dst}.png',a)
rgba('mhp/hair/hair/rehmanpolanski_hair_bun_brown/Hair_bun_brown.png','hair',(1024,1024),1.); rgba('mhp/sys/eyebrows/eyebrow010/eyebrow010.png','brow_ronin',(256,256),1.); rgba('mhp/sys/eyebrows/eyebrow006/eyebrow006.png','brow_samurai',(256,256),1.); rgba('mhp/sys/eyelashes/eyelashes01/eyelashes01.png','lash',(256,256),1.)
e=cv2.imread('mhp/sys/eyes/materials/brown_eye.png',-1); print(e.shape); cv2.imwrite(f'{O}/eye.png',cv2.resize(e[...,:3],(512,512),interpolation=cv2.INTER_AREA))
def ground(n,src,size=1024):
    J=lambda f:cv2.imread(f'{T}/{src}/{f}.jpg'); z=lambda a:cv2.resize(a,(size,size),interpolation=cv2.INTER_AREA)
    cv2.imwrite(f'{O}/{n}.jpg',z(J('Diffuse')),[1,92]); cv2.imwrite(f'{O}/{n}_n.png',z(J('nor_gl'))); cv2.imwrite(f'{O}/{n}_m.jpg',np.dstack([z(J('Displacement'))[...,0],z(J('Rough'))[...,0],z(J('AO'))[...,0]]),[1,92])
ground('mud','brown_mud_dry'); ground('dry','withered_grass')
