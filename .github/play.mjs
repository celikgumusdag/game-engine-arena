import { chromium } from 'playwright-core';
const b = await chromium.launch({channel:'chrome',args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});
async function open(port, W, H, touch, wait) {
  const c = await b.newContext({viewport:{width:W,height:H},deviceScaleFactor:touch?2:1,hasTouch:touch,isMobile:touch});
  const p = await c.newPage();
  p.on('console',m=>console.log(port,m.text().slice(0,300))); p.on('pageerror',e=>console.log(port,'ERR',e.message));
  await p.goto(`http://localhost:${port}/`); await p.waitForTimeout(wait);
  const r=await p.evaluate(()=>{const c=document.querySelector('canvas').getBoundingClientRect();return [c.x,c.y,c.width,c.height,innerWidth,innerHeight]});console.log('canvas',r.join(' '));
  const s=Math.min(r[2],r[3])/720, ox=r[0]+(r[2]-720*s)/2, oy=r[1]+(r[3]-720*s)/2;
  const cdp=await c.newCDPSession(p); const finger=async(x,y)=>{await cdp.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[{x,y}]});await p.waitForTimeout(120);await cdp.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]})};
  p.hit=async(x,y)=>{ touch?await finger(ox+x*s,oy+y*s):await p.mouse.click(ox+x*s,oy+y*s,{delay:60}); await p.waitForTimeout(900)};
  p.shot=(n)=>p.screenshot({path:`shots/${n}.png`});
  return p;
}
const p = await open(8202,1280,720,false,12000); await p.shot('menu');
await p.hit(360,288); for (const c of [0,1,4,2,8]) await p.hit(184+(c%3)*176,172+Math.floor(c/3)*176);
await p.waitForTimeout(700); await p.shot('win');
await p.hit(226,664); await p.hit(360,594); await p.waitForTimeout(3000); await p.shot('stress'); await p.close();
const q = await open(8202,390,844,true,12000); await q.shot('phone-menu'); await q.hit(360,472); await q.hit(184,172); await q.waitForTimeout(3000); await q.shot('phone-hard');
await b.close();
