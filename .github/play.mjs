import { chromium } from 'playwright-core';
const b = await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox','--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});
const c = await b.newContext({viewport:{width:390,height:844},deviceScaleFactor:2,hasTouch:true,isMobile:true});
const p = await c.newPage(); const W=390,H=844,s=W/720,oy=(H-720*s)/2;
p.on('console',m=>console.log('web',m.text().slice(0,200))); p.on('pageerror',e=>console.log('ERR',e.message));
await p.goto('http://localhost:8123/'); await p.waitForTimeout(45000); await p.screenshot({path:'/tmp/shots/phone-menu.png'});
const tap=async(x,y)=>{await p.touchscreen.tap(x*s,oy+y*s);await p.waitForTimeout(2500)};
await tap(360,472); await tap(184,172); await p.waitForTimeout(2000); await p.screenshot({path:'/tmp/shots/phone-hard.png'});
await b.close();
