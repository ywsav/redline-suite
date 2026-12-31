import pathlib,hashlib,struct,sys,zipfile
p=pathlib.Path(__file__).resolve().parent
so=p/'libRedlinePengvin.so'
b=so.read_bytes()
def unpack(fmt,off):return struct.unpack_from('<'+fmt,b,off)
assert b[:6]==b'\x7fELF\x02\x01' and unpack('HH',16)==(3,62)
ph,sh=unpack('QQ',32)
ps,pn,ss,sn,si=unpack('HHHHH',54)
seg=[unpack('IIQQQQQQ',ph+i*ps) for i in range(pn)]
assert any(x[0]==0x6474e551 and not x[1]&1 for x in seg)
assert any(x[0]==0x6474e552 for x in seg)
assert all(x[0]!=1 or (x[1]&3)!=3 for x in seg)
sections=[unpack('IIQQQQIIQQ',sh+i*ss) for i in range(sn)]
def string(tab,off):return b[tab[4]+off:b.index(b'\0',tab[4]+off)].decode()
s={string(sections[si],x[0]):x for x in sections}
def rows(section,fmt):
    t=s[section]
    return [unpack(fmt,i) for i in range(t[4],t[4]+t[5],t[9])]
exports={string(s['.dynstr'],i) for i,inf,vis,idx,_,_ in rows('.dynsym','IBBHQQ') if idx and inf>>4 and vis==0}
needed={string(s['.dynstr'],i) for tag,i in rows('.dynamic','QQ') if tag==1}
print('exports',exports,'needs',needed)
assert exports=={'vise_plugin_init','vise_plugin_shutdown'}
assert needed<=set('libc.so.6 libpthread.so.0 libdl.so.2 libm.so.6 librt.so.1'.split())
assert not any(tag in (15,22,29) for tag,_ in rows('.dynamic','QQ'))
pcm=(p/'rb26_kcm.bin').read_bytes()
assert b.count(pcm)==1 and b'libpulse.so.0' in b and b'C:\\Users\\' not in b
out=pathlib.Path(sys.argv[1])
out.mkdir(parents=True,exist_ok=True)
z=out/'Redline-1.1.3-linux.1-TEST.zip'
with zipfile.ZipFile(z,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as f:
    for item in (so,p/'README.txt',p/'CHANGELOG.md'): f.write(item,item.name)
with zipfile.ZipFile(z) as f:
    assert not f.testzip() and set(f.namelist())=={so.name,'README.txt','CHANGELOG.md'} and f.read(so.name)==b
digest=hashlib.sha256(z.read_bytes()).hexdigest()
z.with_suffix('.zip.sha256').write_text(digest+'  '+z.name+'\n')
print(z,digest,z.stat().st_size)
