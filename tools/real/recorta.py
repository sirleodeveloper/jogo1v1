"""folhas de som -> um arquivo por trecho"""
import json,subprocess,os,sys
B=sys.argv[1]; m=json.load(open(sys.argv[2]))["banks"]; L=[]
for b,pre,ks in [("handling","ca_",["swingKnife","swingHeavy","swingRifle","stab","chop","butt","drawBlade"]),("impacts","ca_",["flesh","snap","wood","sheet"]),("movement","ca_",["cloth","leather","whoosh","slideHard","slideSoft","bodyfall","gearLight","gearHeavy"]),("voice.fA","fa_",None),("voice.mB","mb_",None),("voice.mD","md_",None)]:
    for k,v in m[b]["sounds"].items():
        if ks is None or k in ks:
            for i,t in enumerate(v): L.append(("ca_%s.mp3"%b,t[1],t[2],"%s%s_%d.wav"%(pre,k,i)))
for n,t in dict(swordhit=[(3.071,.62),(5.071-.81,.75)],fleshslice=[(5.071-0.81,.75)],bloodyblade=[(5.071,.6)],meatysplosh=[(5.731,.7)],hfleshslice=[(7.911,.85)],hbloodyblade=[(8.824,.68)],hmeatysplosh=[(9.565,.79)],flesh_cut=[(32.961,.18),(33.201,.18),(33.441,.18),(33.681,.18)],flesh_stab=[(33.921,.16),(34.141,.16)],flesh_tear=[(34.361,.34),(34.761,.34)],death_voice=[(30.601,.44),(31.101,.62)]).items():
    for i,(a,d) in enumerate(t): L.append(("rp_sprite.ogg",a,d,"rp_%s_%d.wav"%(n,i)))
for b,c in dict(m=[(.28,.84),(1.12,1.28),(2.52,1.33),(3.88,1.37),(5.3,1.4)],f=[(.62,1.45),(2.12,1.56),(3.72,1.58),(5.32,1.4)]).items():
    for i,(a,d) in enumerate(c): L.append(("ca_breath.%s.mp3"%b,a,d,"ar_%s_%d.wav"%(b,i)))
for f,a,d,o in L: subprocess.run(["ffmpeg","-v","error","-y","-ss",str(a),"-t",str(d),"-i",B+"/"+f,"-ac","1",B+"/"+o],check=True)
print(len(L))
