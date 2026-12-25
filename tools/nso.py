import struct,sys
class NSO:
    def __init__(s,path):
        d=open(path,'rb').read(); s.raw=d
        assert d[:4]==b'NSO0'
        s.flags=struct.unpack_from('<I',d,0xC)[0]
        s.seg=[]
        for i in range(3):
            fo,mo,sz=struct.unpack_from('<III',d,0x10+i*0x10)
            s.seg.append((fo,mo,sz))
        s.bss=struct.unpack_from('<I',d,0x3C)[0]
        size=max(mo+sz for fo,mo,sz in s.seg)
        img=bytearray(size)
        for fo,mo,sz in s.seg: img[mo:mo+sz]=d[fo:fo+sz]
        s.img=bytes(img)
        s.text,s.ro,s.data=[(mo,mo+sz) for fo,mo,sz in s.seg]
    def u64(s,a): return struct.unpack_from('<Q',s.img,a)[0]
    def u32(s,a): return struct.unpack_from('<I',s.img,a)[0]
if __name__=='__main__':
    n=NSO(sys.argv[1]); print('flags',hex(n.flags)); 
    for nm,(a,b) in zip(('text','ro','data'),(n.text,n.ro,n.data)): print(nm,hex(a),hex(b))
    print('bss',hex(n.bss))
