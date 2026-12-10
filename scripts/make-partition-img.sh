#!/usr/bin/env bash
# Convert <part>.new.dat.br from the official MIUI recovery zip into a raw ext4 image.
# Usage: make-partition-img.sh <miui.zip> <partition> <out.img>
set -e
zip=$1; part=$2; out=$3; tmp=$(mktemp -d)
unzip -oq "$zip" "$part.new.dat.br" "$part.transfer.list" -d "$tmp"
python3 -I - "$tmp" "$part" "$out" <<'PY'
import brotli, sys
d, part, out_path = sys.argv[1:4]
data = brotli.decompress(open(d + '/' + part + '.new.dat.br', 'rb').read())
L = open(d + '/' + part + '.transfer.list').read().split('\n'); total = int(L[1]); B = 4096
out = open(out_path, 'wb'); pos = 0
for l in L[4:]:
    p = l.split(' ')
    if p[0] == 'new':
        a = list(map(int, p[1].split(',')))[1:]
        for b, e in zip(a[0::2], a[1::2]):
            out.seek(b * B); out.write(data[pos * B:(pos + e - b) * B]); pos += e - b
out.truncate(total * B)
PY
rm -rf "$tmp"; ls -la "$out"
