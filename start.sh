#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
STATIC_DIR="$PROJECT_DIR/dist"

run_timed() {
  local label="$1"
  shift
  printf '\n[%s] %s\n' "$(date -Is)" "$label"
  /usr/bin/time -p "$@"
}

run_timed 'Ensure the in-project static output directory exists' mkdir -p "$STATIC_DIR"
if [[ -f "$PROJECT_DIR/package.json" ]]; then
  if [[ -f "$PROJECT_DIR/package-lock.json" ]]; then
    run_timed 'Install locked project dependencies' npm ci --no-audit --no-fund
  else
    run_timed 'Install project dependencies' npm install --no-audit --no-fund
  fi
  node -e "const p=require('./package.json');if(!p.scripts?.build){console.error('package.json must define a build script');process.exit(1)}" 
  run_timed 'Build the static project' npm run build
  STATIC_DIR="${STATIC_DIR_OVERRIDE:-$STATIC_DIR}"
elif [[ -f "$STATIC_DIR/index.html" ]]; then
  printf 'Using existing static build at %s\n' "$STATIC_DIR"
elif [[ -f "$PROJECT_DIR/index.html" ]]; then
  run_timed 'Copy the static site into the in-project build directory' cp -a "$PROJECT_DIR/index.html" "$STATIC_DIR/index.html"
else
  printf 'No app source or build output found; generating the bundled fallback city-driving game.\n'
  /usr/bin/time -p tee "$STATIC_DIR/index.html" >/dev/null <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no"><meta name="theme-color" content="#101a27">
<title>METRO//DRIVE — Open City</title>
<style>
:root{color-scheme:dark;font-family:Inter,ui-sans-serif,system-ui,-apple-system,"Segoe UI",sans-serif}*{box-sizing:border-box}html,body{height:100%;margin:0;overflow:hidden;background:#101a27;color:#edf4f5}body{touch-action:none}canvas{position:fixed;inset:0;width:100%;height:100%;display:block}.topbar{position:fixed;z-index:2;inset:0 0 auto;display:flex;align-items:flex-start;justify-content:space-between;padding:20px 24px;pointer-events:none}.brand{font-size:12px;letter-spacing:.24em;font-weight:900;color:#f8faf8}.brand b{color:#f9b34c}.sub{font-size:10px;letter-spacing:.16em;color:#9badb4;margin-top:5px}.stats{display:flex;gap:8px}.pill,.panel{background:#121f2bdb;border:1px solid #ffffff20;backdrop-filter:blur(12px);box-shadow:0 10px 32px #0003}.pill{border-radius:8px;padding:10px 14px;min-width:76px}.pill small,.panel small{display:block;color:#9badb4;letter-spacing:.16em;font-size:9px}.pill strong{font-size:15px;display:block;margin-top:4px}.panel{position:fixed;z-index:2;border-radius:12px;padding:16px}.mission{left:24px;top:104px;width:210px}.mission h1{font-size:14px;letter-spacing:.08em;margin:8px 0}.mission p{font-size:11px;line-height:1.55;color:#b5c3c4;margin:0}.mission .highlight{color:#f9b34c}.mapbox{right:24px;top:104px;width:164px;height:164px;padding:8px}.mapbox canvas{position:static;width:100%;height:100%;border-radius:7px}.bottom{position:fixed;z-index:2;bottom:20px;left:50%;transform:translateX(-50%);display:flex;align-items:center;gap:16px;pointer-events:none}.speed{min-width:124px;text-align:center;padding:11px 18px;border-radius:12px;background:#121f2bdb;border:1px solid #ffffff20}.speed strong{font-size:30px;line-height:1;font-variant-numeric:tabular-nums}.speed small{display:block;color:#9badb4;letter-spacing:.18em;font-size:9px;margin-top:5px}.hint{color:#dce7e7;font-size:10px;letter-spacing:.1em;background:#121f2bdb;padding:12px 14px;border:1px solid #ffffff20;border-radius:10px}.touch{display:none;position:fixed;z-index:3;inset:auto 0 24px;justify-content:space-between;padding:0 18px;pointer-events:none}.pad{display:grid;grid-template-columns:52px 52px 52px;grid-template-rows:52px 52px;gap:6px;pointer-events:auto}.pad button{border:1px solid #ffffff35;background:#10202dcc;color:white;border-radius:13px;font-size:20px;touch-action:none}.pad button:active{background:#d38a39}.pad .up{grid-column:2}.pad .left{grid-column:1;grid-row:2}.pad .down{grid-column:2;grid-row:2}.pad .right{grid-column:3;grid-row:2}.pedal{width:62px;height:108px;align-self:end;border:1px solid #ffffff35;background:#10202dcc;color:white;border-radius:14px;font-size:10px;letter-spacing:.12em;pointer-events:auto;touch-action:none}.pedal:active{background:#d38a39}.toast{position:fixed;z-index:4;top:46%;left:50%;transform:translate(-50%,-50%);background:#121f2bf2;border:1px solid #ffffff2a;border-radius:14px;padding:18px 24px;text-align:center;transition:opacity .5s;pointer-events:none}.toast b{color:#f9b34c;letter-spacing:.16em}.toast span{display:block;margin-top:6px;color:#c3d0d0;font-size:11px}
@media(max-width:700px){.topbar{padding:13px}.brand{font-size:10px}.sub{font-size:8px}.stats{gap:5px}.pill{padding:8px 9px;min-width:56px}.pill small{font-size:7px}.pill strong{font-size:12px}.mission{left:12px;top:84px;width:168px;padding:11px}.mission h1{font-size:11px;margin:6px 0}.mission p{font-size:9px}.mapbox{right:12px;top:84px;width:110px;height:110px;padding:6px}.bottom{bottom:15px}.hint{display:none}.speed{padding:8px 15px}.speed strong{font-size:26px}.touch{display:flex}.toast{top:43%;width:max-content;max-width:85%}}
</style></head>
<body><canvas id="world" aria-label="Top-down city driving game"></canvas>
<div class="topbar"><div><div class="brand">METRO<b>//</b>DRIVE</div><div class="sub">OPEN CITY • FREE ROAM</div></div><div class="stats"><div class="pill"><small>CHECKPOINTS</small><strong id="score">0 / 8</strong></div><div class="pill"><small>ZONE</small><strong id="zone">CENTRAL</strong></div></div></div>
<section class="panel mission"><small>LIVE ROUTE 01</small><h1>THE LONG WAY HOME</h1><p>Explore a city that never ends. Find the glowing <span class="highlight">amber checkpoints</span> and keep moving. <br><br><span class="highlight">WASD / ARROWS</span> to drive<br><span class="highlight">SPACE</span> to drift brake</p></section>
<div class="panel mapbox"><canvas id="map" width="148" height="148" aria-label="City minimap"></canvas></div>
<div class="bottom"><div class="hint">WASD / ARROWS &nbsp; DRIVE <b>·</b> &nbsp; SPACE &nbsp; HANDBRAKE</div><div class="speed"><strong id="speed">000</strong><small>KM/H</small></div></div>
<div class="touch"><div class="pad"><button class="up" data-key="up">▲</button><button class="left" data-key="left">◀</button><button class="down" data-key="down">▼</button><button class="right" data-key="right">▶</button></div><button class="pedal" data-key="brake">HANDBRAKE</button></div>
<div class="toast" id="toast"><b>WELCOME TO THE GRID</b><span>Take the wheel — the city is yours.</span></div>
<script>
(()=>{'use strict';const canvas=document.querySelector('#world'),ctx=canvas.getContext('2d'),map=document.querySelector('#map').getContext('2d');let W=0,H=0,dpr=1;function resize(){dpr=Math.min(devicePixelRatio||1,2);W=innerWidth;H=innerHeight;canvas.width=W*dpr;canvas.height=H*dpr;ctx.setTransform(dpr,0,0,dpr,0,0)}addEventListener('resize',resize);resize();
const cell=250,road=68,car={x:0,y:0,a:-Math.PI/2,v:0};let score=0,frame=0,toastTimer=setTimeout(()=>document.querySelector('#toast').style.opacity='0',4200);const keys=new Set(),touch=new Set();addEventListener('keydown',e=>{const k=e.key.toLowerCase();if(['arrowup','arrowdown','arrowleft','arrowright',' '].includes(k))e.preventDefault();keys.add(k)});addEventListener('keyup',e=>keys.delete(e.key.toLowerCase()));document.querySelectorAll('[data-key]').forEach(b=>{const k=b.dataset.key;b.addEventListener('pointerdown',e=>{e.preventDefault();b.setPointerCapture(e.pointerId);touch.add(k)});for(const ev of ['pointerup','pointercancel','lostpointercapture'])b.addEventListener(ev,()=>touch.delete(k))});function pressed(...names){return names.some(n=>keys.has(n)||touch.has(n))}const hash=(x,y)=>{let n=Math.sin(x*127.1+y*311.7)*43758.5453;return n-Math.floor(n)};function checkpoint(){let gx=Math.floor(car.x/cell),gy=Math.floor(car.y/cell);let candidates=[];for(let y=gy-2;y<=gy+2;y++)for(let x=gx-2;x<=gx+2;x++)if(hash(x+73,y+19)>.76)candidates.push({x:x*cell+cell*(.22+hash(x,y)*.56),y:y*cell+cell*(.22+hash(y,x)*.56)});return candidates.sort((a,b)=>Math.hypot(a.x-car.x,a.y-car.y)-Math.hypot(b.x-car.x,b.y-car.y))[score%candidates.length]||{x:car.x+300,y:car.y-320}}let target=checkpoint();function rounded(x,y,w,h,r,color){ctx.fillStyle=color;ctx.beginPath();ctx.roundRect(x,y,w,h,r);ctx.fill()}
function draw(){const ox=W/2-car.x,oy=H/2-car.y;ctx.fillStyle='#182a32';ctx.fillRect(0,0,W,H);const x0=Math.floor((car.x-W/2)/cell)-1,x1=Math.floor((car.x+W/2)/cell)+1,y0=Math.floor((car.y-H/2)/cell)-1,y1=Math.floor((car.y+H/2)/cell)+1;
// city blocks and asphalt avenues
for(let gy=y0;gy<=y1;gy++)for(let gx=x0;gx<=x1;gx++){const bx=gx*cell+road/2+8+ox,by=gy*cell+road/2+8+oy,bw=cell-road-16,bh=cell-road-16,h=hash(gx,gy),hue=190+Math.floor(h*30);ctx.fillStyle='#26363b';ctx.fillRect(bx-8,by-8,bw+16,bh+16);ctx.fillStyle=h>.5?'#344247':'#303e44';ctx.fillRect(bx,by,bw,bh);const inset=12+hash(gx+4,gy)*20;ctx.fillStyle=`hsl(${hue} 15% ${23+Math.floor(h*8)}%)`;ctx.beginPath();ctx.roundRect(bx+inset,by+inset,bw-inset*2,bh-inset*2,4);ctx.fill();ctx.fillStyle='#edb45a30';for(let wx=bx+inset+9;wx<bx+bw-inset-4;wx+=15)for(let wy=by+inset+8;wy<by+bh-inset-4;wy+=17)ctx.fillRect(wx,wy,5,7);ctx.fillStyle='#52635b';ctx.fillRect(bx+4,by+4,5,5);ctx.fillRect(bx+bw-9,by+bh-9,5,5)}
ctx.strokeStyle='#c9b99a';ctx.lineWidth=1;for(let gx=x0;gx<=x1+1;gx++){let px=gx*cell+ox;ctx.fillStyle='#263139';ctx.fillRect(px-road/2,0,road,H);ctx.fillStyle='#364047';ctx.fillRect(px-road/2+4,0,road-8,H);ctx.strokeStyle='#8c826d';ctx.setLineDash([12,14]);ctx.beginPath();ctx.moveTo(px,0);ctx.lineTo(px,H);ctx.stroke();ctx.setLineDash([])}for(let gy=y0;gy<=y1+1;gy++){let py=gy*cell+oy;ctx.fillStyle='#263139';ctx.fillRect(0,py-road/2,W,road);ctx.fillStyle='#364047';ctx.fillRect(0,py-road/2+4,W,road-8);ctx.strokeStyle='#8c826d';ctx.setLineDash([12,14]);ctx.beginPath();ctx.moveTo(0,py);ctx.lineTo(W,py);ctx.stroke();ctx.setLineDash([])}
// crosswalk stripes
for(let gx=x0;gx<=x1+1;gx++)for(let gy=y0;gy<=y1+1;gy++){const px=gx*cell+ox,py=gy*cell+oy;ctx.fillStyle='#d5d3c855';for(let i=-3;i<=3;i++){ctx.fillRect(px+i*7,py-road/2+7,4,10);ctx.fillRect(px+i*7,py+road/2-17,4,10);ctx.fillRect(px-road/2+7,py+i*7,10,4);ctx.fillRect(px+road/2-17,py+i*7,10,4)}}
// checkpoint beacon
const tx=target.x+ox,ty=target.y+oy,pulse=16+Math.sin(frame*.09)*5;ctx.fillStyle='#f9b34c22';ctx.beginPath();ctx.arc(tx,ty,pulse*2.6,0,Math.PI*2);ctx.fill();ctx.strokeStyle='#f9b34c';ctx.lineWidth=2;ctx.beginPath();ctx.arc(tx,ty,pulse,0,Math.PI*2);ctx.stroke();ctx.fillStyle='#ffe0a2';ctx.beginPath();ctx.arc(tx,ty,4,0,Math.PI*2);ctx.fill();if(Math.hypot(target.x-car.x,target.y-car.y)<30){score++;document.querySelector('#score').textContent=`${score%8} / 8`;document.querySelector('#toast').style.opacity='1';document.querySelector('#toast').innerHTML='<b>CHECKPOINT FOUND</b><span>New route added to your map.</span>';clearTimeout(toastTimer);toastTimer=setTimeout(()=>document.querySelector('#toast').style.opacity='0',1700);target=checkpoint()}
// player car
ctx.save();ctx.translate(W/2,H/2);ctx.rotate(car.a);ctx.fillStyle='#0006';ctx.beginPath();ctx.ellipse(1,4,22,12,0,0,Math.PI*2);ctx.fill();rounded(-17,-10,34,20,6,'#e7a54a');rounded(-7,-8,14,16,4,'#abd0cb');rounded(-13,-12,8,4,1,'#e5eaac');rounded(-13,8,8,4,1,'#e5eaac');ctx.fillStyle='#ed614f';ctx.fillRect(13,-7,3,5);ctx.fillRect(13,2,3,5);ctx.restore();
// minimap
const m=map.canvas.width;map.clearRect(0,0,m,m);map.fillStyle='#18262e';map.fillRect(0,0,m,m);map.strokeStyle='#516069';map.lineWidth=5;for(let i=-4;i<=4;i++){map.beginPath();map.moveTo(m/2+i*29,0);map.lineTo(m/2+i*29,m);map.stroke();map.beginPath();map.moveTo(0,m/2+i*29);map.lineTo(m,m/2+i*29);map.stroke()}map.fillStyle='#f9b34c';map.beginPath();map.arc(m/2+(target.x-car.x)*.11,m/2+(target.y-car.y)*.11,4,0,7);map.fill();map.fillStyle='#e7a54a';map.save();map.translate(m/2,m/2);map.rotate(car.a);map.beginPath();map.moveTo(0,-6);map.lineTo(4,5);map.lineTo(-4,5);map.fill();map.restore();document.querySelector('#speed').textContent=String(Math.round(Math.abs(car.v)*24)).padStart(3,'0');let zone=['CENTRAL','OLD TOWN','RIVERSIDE','MIDTOWN','EAST MARKET'][Math.abs(Math.floor(car.x/900)+Math.floor(car.y/900))%5];document.querySelector('#zone').textContent=zone;frame++}
let last=performance.now();function loop(now){let dt=Math.min((now-last)/16.67,2);last=now;let fwd=pressed('w','arrowup','up'),back=pressed('s','arrowdown','down'),left=pressed('a','arrowleft','left'),right=pressed('d','arrowright','right'),hand=pressed(' ','brake');if(fwd)car.v=Math.min(car.v+.11*dt,hand?1.4:3.6);else if(back)car.v=Math.max(car.v-.13*dt,-1.7);else car.v*=Math.pow(.985,dt);let steer=(right?1:0)-(left?1:0);car.a+=steer*.047*dt*Math.min(1,Math.abs(car.v)*.7+0.25)*(car.v<0?-1:1);if(hand)car.v*=Math.pow(.96,dt);car.x+=Math.cos(car.a)*car.v*dt*2.1;car.y+=Math.sin(car.a)*car.v*dt*2.1;draw();requestAnimationFrame(loop)}requestAnimationFrame(loop)})();
</script></body></html>
HTML
fi

if [[ ! -f "$STATIC_DIR/index.html" ]]; then
  echo "Static build is missing $STATIC_DIR/index.html" >&2
  exit 1
fi

run_timed 'Write deployment metadata' node - "$PROJECT_DIR" "$STATIC_DIR" "${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const [project, directory, metadataDir] = process.argv.slice(2);
const root = path.resolve(project);
const output = path.resolve(directory);
if (output !== root && !output.startsWith(root + path.sep)) throw new Error('Static directory must stay inside the project.');
fs.mkdirSync(metadataDir, { recursive: true });
fs.writeFileSync(path.join(metadataDir, 'deployment-output.json'), JSON.stringify({ project: root, directory: output }));
NODE

printf 'Serving %s on 0.0.0.0:%s\n' "$STATIC_DIR" "$PORT"
/usr/bin/time -p node - "$STATIC_DIR" "$PORT" <<'NODE'
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(process.argv[2]);
const port = Number(process.argv[3]);
if (!Number.isInteger(port) || port < 1 || port > 65535) throw new Error('PORT must be a valid TCP port.');
const mime = { '.html':'text/html; charset=utf-8', '.js':'text/javascript; charset=utf-8', '.css':'text/css; charset=utf-8', '.json':'application/json', '.svg':'image/svg+xml', '.png':'image/png', '.jpg':'image/jpeg', '.webp':'image/webp', '.ico':'image/x-icon' };
const server = http.createServer((req, res) => {
  let pathname;
  try { pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname); } catch { res.writeHead(400).end('Bad request'); return; }
  const file = path.resolve(root, '.' + pathname);
  if (file !== root && !file.startsWith(root + path.sep)) { res.writeHead(403).end('Forbidden'); return; }
  let target = file;
  try { if (fs.statSync(target).isDirectory()) target = path.join(target, 'index.html'); }
  catch { res.writeHead(404).end('Not found'); return; }
  fs.readFile(target, (error, content) => {
    if (error) { res.writeHead(error.code === 'ENOENT' ? 404 : 500).end(error.code === 'ENOENT' ? 'Not found' : 'Read error'); return; }
    res.writeHead(200, { 'Content-Type': mime[path.extname(target)] || 'application/octet-stream', 'Cache-Control': 'no-cache', 'X-Content-Type-Options': 'nosniff' });
    res.end(content);
  });
});
server.listen(port, '0.0.0.0');
for (const signal of ['SIGINT', 'SIGTERM']) process.on(signal, () => server.close(() => process.exit(0)));
NODE
