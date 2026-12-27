import json,struct,sys
j=json.load(open(sys.argv[1]+'.json'));j.update(json.load(open(sys.argv[2])));h=json.dumps(j,separators=(',',':')).encode();h+=b' '*((-4-len(h))%4)
open(sys.argv[3],'wb').write(struct.pack('<I',len(h))+h+open(sys.argv[1]+'.bin','rb').read());print(len(h))
