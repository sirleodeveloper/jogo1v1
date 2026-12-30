import sys
from PIL import Image
o=sys.argv[1]; f=sys.argv[2:]; n=(len(f)+1)//2
im=Image.new('RGB',(1600,450*n))
for i,p in enumerate(f): im.paste(Image.open(p).convert('RGB').resize((800,450)),((i%2)*800,i//2*450))
im.save(o)
