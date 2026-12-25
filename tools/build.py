#!/usr/bin/env python3
"""build.py [--mirror] : patches/hips8p.asm -> dist IPS32 for Atmosphere (exefs_patches).
Each "@ADDR END" block replaces [ADDR,END) in the loaded main image and is padded with nops.
--mirror : TEST ONLY, pads 5-8 copy pads 1-4 so eight players can be driven with four controllers."""
import sys,struct,re,os,hashlib,numpy as np
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0,R+'/tools')
from nso import NSO
import keystone
SHA='aa1fc88af31591da6dbdf9e064b39bfa362df84e2c99dfcc1b857db9cb7d01b5'
BID='cba08250c14d995f4287d1db864824f47cebc274'
assert hashlib.sha256(open(R+'/dump/exefs/main','rb').read()).hexdigest()==SHA,'wrong game version'
n=NSO(R+'/dump/main.nso.raw'); ks=keystone.Ks(keystone.KS_ARCH_ARM64,keystone.KS_MODE_LITTLE_ENDIAN)
mirror='--mirror' in sys.argv; split='--split' in sys.argv; emu='--emu' in sys.argv; NOP=bytes.fromhex('1f2003d5')
src=open(R+'/patches/hips8p.asm').read()
if mirror: src+=open(R+'/patches/test-mirror.asm').read()
if emu: src=src.replace('mov w8,#0x802','mov w8,#0x808')
def parse(src):
    r=[]
    for m in re.finditer(r'(?m)^@([0-9a-f]+) ([0-9a-f]+)[^\n]*\n((?:(?!^@).*\n?)*)',src):
        a,e=int(m[1],16),int(m[2],16); code=re.sub(r';.*','',m[3])
        b=bytes(ks.asm(code,a)[0]); assert len(b)<=e-a,f'{a:#x} too long: {len(b)//4} > {(e-a)//4}'
        r.append((a,e,b+NOP*((e-a-len(b))//4)))
    return r
blocks=list({b[0]:b for b in parse(src)}.values()); blocks.sort(); assert all(x[1]<=y[0] for x,y in zip(blocks,blocks[1:])),'overlap'
# --split: TEST ONLY overlay, may reuse dead space inside release blocks
if split: blocks+=parse(open(R+'/patches/test-split.asm').read())
W=np.frombuffer(n.img[:n.text[1]&~3],'<u4').astype(np.int64); pc=np.arange(len(W))*4
def sx(v,b): return np.where(v>=1<<(b-1),v-(1<<b),v)
def tg(mask,val,sh,bits):
    i=np.nonzero((W&mask)==val)[0]; return pc[i],pc[i]+4*sx((W[i]>>sh)&((1<<bits)-1),bits)
br=[tg(0x7c000000,0x14000000,0,26),tg(0xff000010,0x54000000,5,19),tg(0x7e000000,0x34000000,5,19),tg(0x7e000000,0x36000000,5,14)]
F=np.concatenate([x[0] for x in br]);T=np.concatenate([x[1] for x in br])
dead=lambda f:any(a<=f<e for a,e,_ in blocks)
for a,e,_ in blocks:
    for f,t in zip(F,T):
        if a<t<e and not dead(f): print(f'warn: {f:#x} branches into block {a:#x} at {t:#x}')
out=b'IPS32'; img=bytearray(n.img)
for a,e,b in blocks: out+=struct.pack('>IH',a+0x100,len(b))+b; img[a:e]=b
out+=b'EEOF'
d=R+'/build/'+('emu' if emu else 'mirror' if mirror else 'split' if split else 'release'); p=d+'/atmosphere/exefs_patches/hips-8-players/'
os.makedirs(p,exist_ok=True); f=p+BID.upper()+'0'*24+'.ips'; open(f,'wb').write(out); open(d+'/main.img','wb').write(img)
print(len(blocks),'blocks',len(out),'bytes',hashlib.sha256(out).hexdigest()[:16],f)
# full uncompressed NSO with fixed hashes, for emulator runs only
raw=bytearray(n.raw)
for i,(fo,mo,sz) in enumerate(n.seg):
    raw[fo:fo+sz]=img[mo:mo+sz]; raw[0xA0+i*32:0xC0+i*32]=hashlib.sha256(raw[fo:fo+sz]).digest()
open(d+'/main','wb').write(raw)
