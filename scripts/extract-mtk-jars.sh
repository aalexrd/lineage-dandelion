#!/usr/bin/env bash
# Extract the 7 mediatek-*.jar IMS/telephony boot jars from the official MIUI recovery zip
# (Redmi 10A Global V12.5.16.0.RCZMIXM) into the vendor tree. They are proprietary and are
# not stored in this repo. Usage: extract-mtk-jars.sh <miui.zip> <vendor/xiaomi/dandelion>
set -e
zip=$1; dest=$2/proprietary/framework; tmp=$(mktemp -d); mkdir -p "$dest"
unzip -oq "$zip" system.new.dat.br system.transfer.list -d "$tmp"
python3 -I - "$tmp" <<'PY'
import brotli, sys, os
d=sys.argv[1]; data=brotli.decompress(open(d+'/system.new.dat.br','rb').read())
L=open(d+'/system.transfer.list').read().split('\n'); total=int(L[1]); B=4096
out=open(d+'/system.img','wb'); pos=0
for l in L[4:]:
    p=l.split(' ')
    if p[0]=='new':
        a=list(map(int,p[1].split(',')))[1:]
        for b,e in zip(a[0::2],a[1::2]):
            out.seek(b*B); out.write(data[pos*B:(pos+e-b)*B]); pos+=e-b
out.truncate(total*B)
PY
for j in common framework ims-base ims-common telecom-common telephony-base telephony-common; do
  debugfs -R "dump /system/framework/mediatek-$j.jar $dest/mediatek-$j.jar" "$tmp/system.img" 2>/dev/null
done
rm -rf "$tmp"; ls -la "$dest"/mediatek-*.jar
