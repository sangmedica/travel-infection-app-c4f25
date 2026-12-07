#!/bin/bash
# 渡航医学ナビ — アイコン一式を assets/icon.svg（A案：地球＋飛行機＋赤十字）から作る
# 出力: assets/ の favicon-64.png / apple-touch-icon.png / icon-192.png / icon-512.png / icon-maskable-512.png
#       と、デスクトップ.app用の assets/mac/icon.icns（824pxの角丸の外側を透明の余白にする macOS 標準形）
set -e
cd "$(dirname "$0")/.."
T=$(mktemp -d)
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
python3 - "$T" <<'PY'
import sys
t=sys.argv[1]; s=open('assets/icon.svg',encoding='utf-8').read()
body=s[s.index('>')+1:s.rindex('</svg>')]
sq=body.replace('rx="112"','rx="0"',1)                       # 角なし（iOS・maskable は端末側で丸める）
inner=sq[sq.index('/>')+2:]                                  # 背景以外
W=lambda b:'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">'+b+'</svg>'
open(t+'/any.svg','w').write(W(body))
open(t+'/square.svg','w').write(W(sq))
open(t+'/maskable.svg','w').write(W('<rect width="512" height="512" fill="#0a6cbd"/><g transform="translate(51.2 51.2) scale(.8)">'+inner+'</g>'))
open(t+'/mac.svg','w').write('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024"><g transform="translate(100 92) scale(1.609375)">'+body.replace('rx="112"','rx="94"',1)+'</g></svg>')
for n in ('any','square','maskable','mac'):
    open(t+'/'+n+'.html','w').write('<html><body style="margin:0"><img src="'+n+'.svg" width="1024" height="1024" style="display:block"></body></html>')
PY
for n in any square maskable mac; do
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --screenshot="$T/$n.png" --window-size=1024,1024 --default-background-color=00000000 "file://$T/$n.html" >/dev/null 2>&1
done
sips -z 64 64   "$T/any.png"      --out assets/favicon-64.png >/dev/null
sips -z 192 192 "$T/any.png"      --out assets/icon-192.png >/dev/null
sips -z 512 512 "$T/any.png"      --out assets/icon-512.png >/dev/null
sips -z 180 180 "$T/square.png"   --out assets/apple-touch-icon.png >/dev/null
sips -z 512 512 "$T/maskable.png" --out assets/icon-maskable-512.png >/dev/null
mkdir -p assets/mac "$T/icon.iconset"
for sz in 16 32 128 256 512; do
  sips -z $sz $sz "$T/mac.png" --out "$T/icon.iconset/icon_${sz}x${sz}.png" >/dev/null
  d=$((sz*2)); sips -z $d $d "$T/mac.png" --out "$T/icon.iconset/icon_${sz}x${sz}@2x.png" >/dev/null
done
iconutil -c icns "$T/icon.iconset" -o assets/mac/icon.icns
rm -rf "$T"; echo ok
