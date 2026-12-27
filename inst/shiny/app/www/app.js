(function(){
const $=i=>document.getElementById(i),V=$('viewer'),C=$('cv'),X=C.getContext('2d'),tip=$('tip'),pt=document.body.dataset.lang==='pt',RED='#E11D2E';
let im=null,W=1,H=1,key='',items=[],z=1,ox=0,oy=0,sel=null,hov=null,mode=null,drag=null,rule=[],view='cmp',P=new Map(),pinch=null,proc=null,cut=.5,bar=false;
const D=()=>window.devicePixelRatio||1,S=()=>V.getBoundingClientRect();
function fit(){const r=S();if(!r.width)return;z=Math.min(r.width/W,r.height/H);ox=(r.width-W*z)/2;oy=(r.height-H*z)/2;draw()}
function zoom(f,cx,cy){const r=S();cx??=r.width/2;cy??=r.height/2;const n=Math.min(12,Math.max(Math.min(r.width/W,r.height/H)*.7,z*f));ox=cx-(cx-ox)*n/z;oy=cy-(cy-oy)*n/z;z=n;draw()}
const img=(x,y)=>[(x-ox)/z,(y-oy)/z];
function path(p,c){X.beginPath();p.forEach((q,i)=>X[i?'lineTo':'moveTo'](q[0]*z+ox,q[1]*z+oy));if(c)X.closePath()}
// processed picture: surroundings in dark grey, bodies kept in colour
function build(){if(!im){proc=null;return}const c=document.createElement('canvas');c.width=im.naturalWidth;c.height=im.naturalHeight;const g=c.getContext('2d'),k=c.width/W;g.drawImage(im,0,0);g.globalCompositeOperation='saturation';g.fillStyle='rgba(128,128,128,.92)';g.fillRect(0,0,c.width,c.height);g.globalCompositeOperation='source-over';g.fillStyle='rgba(11,21,18,.38)';g.fillRect(0,0,c.width,c.height);
 for(const s of items)if(s.contour.length){g.save();g.beginPath();s.contour.forEach((q,i)=>g[i?'lineTo':'moveTo'](q[0]*k,q[1]*k));g.closePath();g.clip();g.drawImage(im,0,0);g.restore()}proc=c}
function marks(){for(const s of items){const on=s.id===sel||s.id===hov,co=s.ok?RED:'#FFB020',cx=(s.box[0]+s.box[2])/2*z+ox,cy=(s.box[1]+s.box[3])/2*z+oy,w=(s.box[2]-s.box[0])*z,h=(s.box[3]-s.box[1])*z;X.lineJoin='round';
  if(s.contour.length){path(s.contour,1);X.fillStyle=s.ok?`rgba(225,29,46,${on?.42:.24})`:'rgba(255,176,32,.28)';X.fill();X.strokeStyle='rgba(255,255,255,.9)';X.lineWidth=on?5.5:4;X.stroke();X.strokeStyle=co;X.lineWidth=on?3.2:2.2;X.stroke()}else{X.strokeStyle=co;X.lineWidth=2;X.strokeRect(s.box[0]*z+ox,s.box[1]*z+oy,w,h)}
  if(s.midline.length){path(s.midline);X.strokeStyle='#fff';X.lineWidth=1.4;X.stroke();for(const q of[s.midline[0],s.midline[s.midline.length-1]]){X.beginPath();X.arc(q[0]*z+ox,q[1]*z+oy,2.6,0,7);X.fillStyle='#fff';X.fill()}}
  const R=Math.max(20,Math.hypot(w,h)/2+9);if(Math.max(w,h)<30){X.beginPath();X.arc(cx,cy,R,0,7);X.strokeStyle=co;X.lineWidth=2;X.stroke()}
  X.font='600 12px Inter,system-ui,sans-serif';const tw=X.measureText(s.label).width+16,ty=cy-(Math.max(w,h)<30?R:h/2)-15;X.fillStyle=on?co:'#0B1512';X.beginPath();X.roundRect?X.roundRect(cx-tw/2,ty-11,tw,22,11):X.rect(cx-tw/2,ty-11,tw,22);X.fill();X.fillStyle='#fff';X.textAlign='center';X.textBaseline='middle';X.fillText(s.label,cx,ty+.5)}}
const edge=()=>{const r=S(),a=Math.max(0,ox),b=Math.min(r.width,ox+W*z);return a+(b-a)*cut};
function draw(){const r=S(),d=D();if(!r.width)return;const cw=Math.round(r.width*d),ch=Math.round(r.height*d);if(C.width!==cw||C.height!==ch){C.width=cw;C.height=ch}
 X.setTransform(d,0,0,d,0,0);X.clearRect(0,0,r.width,r.height);V.classList.toggle('cmp',!!im&&view==='cmp'&&items.length>0);if(!im)return;X.imageSmoothingEnabled=z<3;X.drawImage(im,ox,oy,W*z,H*z);
 const split=view==='cmp'&&items.length;if(view==='proc'||split){X.save();const e=split?edge():0;X.beginPath();X.rect(e,0,r.width,r.height);X.clip();if(items.length&&proc)X.drawImage(proc,ox,oy,W*z,H*z);marks();X.restore();
  if(split){const y=r.height/2;X.fillStyle='rgba(0,0,0,.25)';X.fillRect(e-2,0,4,r.height);X.fillStyle='#fff';X.fillRect(e-1,0,2,r.height);X.beginPath();X.arc(e,y,19,0,7);X.shadowColor='rgba(0,0,0,.4)';X.shadowBlur=12;X.fill();X.shadowBlur=0;X.strokeStyle=RED;X.lineWidth=2;X.lineCap='round';X.beginPath();X.moveTo(e-5,y-5);X.lineTo(e-10,y);X.lineTo(e-5,y+5);X.moveTo(e+5,y-5);X.lineTo(e+10,y);X.lineTo(e+5,y+5);X.stroke();X.lineCap='butt'}}
 if(rule.length){X.strokeStyle='#fff';X.lineWidth=5;path(rule);X.stroke();X.strokeStyle=RED;X.fillStyle=RED;X.lineWidth=2.4;X.stroke();rule.forEach(q=>{X.beginPath();X.arc(q[0]*z+ox,q[1]*z+oy,5,0,7);X.fill()})}
 if(drag&&drag.box){X.setLineDash([6,4]);X.strokeStyle='#fff';X.lineWidth=2;const a=drag.box;X.strokeRect(a[0]*z+ox,a[1]*z+oy,(a[2]-a[0])*z,(a[3]-a[1])*z);X.setLineDash([])}}
function inside(p,x,y){let c=false;for(let i=0,j=p.length-1;i<p.length;j=i++)if((p[i][1]>y)!==(p[j][1]>y)&&x<(p[j][0]-p[i][0])*(y-p[i][1])/(p[j][1]-p[i][1])+p[i][0])c=!c;return c}
function hit(x,y){const t=8/z;return items.find(s=>s.contour.length&&inside(s.contour,x,y))||items.find(s=>x>s.box[0]-t&&x<s.box[2]+t&&y>s.box[1]-t&&y<s.box[3]+t)}
function show(e,s,x,y){const r=S();tip.textContent='';if(s){tip.className='';const b=document.createElement('b'),m=document.createElement('small'),d=document.createElement('div');b.textContent=s.label;m.textContent=s.id;s.rows.forEach(q=>{const i=document.createElement('i'),v=document.createElement('span');i.textContent=q[0];v.textContent=q[1];d.append(i,v)});tip.append(b,m,d)}
 else if(items.length&&x>=0&&y>=0&&x<=W&&y<=H){tip.className='mini';tip.textContent=pt?'Sem detecção aqui':'No detection here'}else{tip.style.display='none';return}
 tip.style.display='block';const px=e.clientX-r.left,py=e.clientY-r.top,w=tip.offsetWidth,h=tip.offsetHeight;tip.style.left=Math.max(4,px+18+w>r.width?px-w-16:px+18)+'px';tip.style.top=Math.max(4,Math.min(r.height-h-4,py+16))+'px'}
function rows(){document.querySelectorAll('tr[data-id]').forEach(t=>t.classList.toggle('sel',t.dataset.id===sel))}
function select(id){sel=id;rows();draw()}
function setMode(m){mode=mode===m?null:m;['add','rule'].forEach(k=>$('t_'+k).classList.toggle('on',mode===k));C.style.cursor=mode?'crosshair':'grab';if(mode==='rule'){rule=[];draw()}}
function setView(v){view=v;document.querySelectorAll('[data-view]').forEach(b=>b.classList.toggle('on',b.dataset.view===v));draw()}
const nearBar=x=>view==='cmp'&&items.length&&!mode&&Math.abs(x-edge())<16;
function moveBar(x){const r=S(),a=Math.max(0,ox),b=Math.min(r.width,ox+W*z);cut=Math.min(1,Math.max(0,(x-a)/(b-a)));draw()}
C.addEventListener('pointerdown',e=>{if(!im)return;C.setPointerCapture(e.pointerId);const r=S(),x=e.clientX-r.left,y=e.clientY-r.top;P.set(e.pointerId,[x,y]);if(P.size===2){const a=[...P.values()];pinch=Math.hypot(a[0][0]-a[1][0],a[0][1]-a[1][1]);drag=null;bar=false;return}
 if(nearBar(x)){bar=true;tip.style.display='none';return}const q=img(x,y);drag={x,y,ox,oy,m:false,box:mode==='add'?[...q,...q]:null}});
C.addEventListener('pointermove',e=>{const r=S(),x=e.clientX-r.left,y=e.clientY-r.top,q=img(x,y);if(P.has(e.pointerId))P.set(e.pointerId,[x,y]);if(bar){moveBar(x);return}
 if(P.size===2&&pinch){const a=[...P.values()],d=Math.hypot(a[0][0]-a[1][0],a[0][1]-a[1][1]);zoom(d/pinch,(a[0][0]+a[1][0])/2,(a[0][1]+a[1][1])/2);pinch=d;return}
 if(drag){if(Math.hypot(x-drag.x,y-drag.y)>4)drag.m=true;if(drag.box){drag.box[2]=q[0];drag.box[3]=q[1]}else if(drag.m&&mode!=='rule'){ox=drag.ox+x-drag.x;oy=drag.oy+y-drag.y}tip.style.display='none';draw();return}
 if(nearBar(x)){C.style.cursor='ew-resize';tip.style.display='none';return}if(!mode)C.style.cursor='grab';if(!im)return;
 const s=mode||view==='orig'?null:hit(...q);if((s&&s.id)!==hov){hov=s?s.id:null;draw()}if(!mode&&view!=='orig')show(e,s,...q);else tip.style.display='none'});
function up(e){const d=drag;P.delete(e.pointerId);if(P.size<2)pinch=null;drag=null;if(bar){bar=false;return}if(!d||e.type==='pointercancel'){draw();return}const q=img(d.x,d.y);
 if(d.box){const b=d.box,o={x0:Math.max(1,Math.min(b[0],b[2])),y0:Math.max(1,Math.min(b[1],b[3])),x1:Math.min(W,Math.max(b[0],b[2])),y1:Math.min(H,Math.max(b[1],b[3])),n:Date.now()};if(d.m&&o.x1-o.x0>8&&o.y1-o.y0>8){Shiny.setInputValue('add_box',o);setMode('add')}}
 else if(mode==='rule'&&!d.m){if(rule.length===2)rule=[];rule.push(q);if(rule.length===2){Shiny.setInputValue('ruler',{x0:rule[0][0],y0:rule[0][1],x1:rule[1][0],y1:rule[1][1],n:Date.now()});setMode('rule_done');mode=null;$('ref_mm').focus()}}
 else if(!d.m){const s=hit(...q);select(s?s.id:null);if(e.pointerType==='touch')show(e,s,...q)}draw()}
C.addEventListener('pointerup',up);C.addEventListener('pointercancel',up);C.addEventListener('pointerleave',e=>{if(e.pointerType!=='touch'){tip.style.display='none';if(hov){hov=null;draw()}}});
C.addEventListener('wheel',e=>{if(!im)return;e.preventDefault();const r=S();zoom(Math.exp(-e.deltaY*.0015),e.clientX-r.left,e.clientY-r.top)},{passive:false});
$('t_in').onclick=()=>zoom(1.4);$('t_out').onclick=()=>zoom(1/1.4);$('t_fit').onclick=fit;$('t_add').onclick=()=>setMode('add');$('t_rule').onclick=$('rule2').onclick=()=>setMode('rule');$('t_full').onclick=()=>document.fullscreenElement?document.exitFullscreen():V.parentNode.requestFullscreen&&V.parentNode.requestFullscreen();
const del=()=>{if(sel){Shiny.setInputValue('del_id',{id:sel,n:Date.now()});sel=null}};$('t_del').onclick=del;document.querySelectorAll('[data-view]').forEach(b=>b.onclick=()=>setView(b.dataset.view));
V.addEventListener('keydown',e=>{const c=d=>()=>{cut=Math.min(1,Math.max(0,cut+d));draw()},m={'+':()=>zoom(1.4),'=':()=>zoom(1.4),'-':()=>zoom(1/1.4),'0':fit,Delete:del,Backspace:del,Escape:()=>mode?setMode(mode):select(null),ArrowLeft:c(-.03),ArrowRight:c(.03)}[e.key];if(m){e.preventDefault();m()}});
function focus(id){const s=items.find(i=>i.id===id);if(!s)return;const r=S(),w=s.box[2]-s.box[0],h=s.box[3]-s.box[1];z=Math.min(12,.4*Math.min(r.width/w,r.height/h));ox=r.width/2-(s.box[0]+w/2)*z;oy=r.height/2-(s.box[1]+h/2)*z;if(view==='orig')setView('proc');if(view==='cmp')cut=Math.max(0,Math.min(1,((r.width/2-w*z/2-40)-Math.max(0,ox))/Math.max(1,Math.min(r.width,ox+W*z)-Math.max(0,ox))));select(id);V.scrollIntoView({block:'center',behavior:'smooth'})}
function tab(k){document.querySelectorAll('.pane').forEach(p=>p.hidden=p.id!=='p_'+k);document.querySelectorAll('.tab').forEach(b=>{const on=b.dataset.tab===k;b.classList.toggle('on',on);b.setAttribute('aria-selected',on)});window.jQuery&&jQuery('#p_'+k).trigger('shown');window.scrollTo(0,0);if(k==='analyse')requestAnimationFrame(fit)}
document.querySelectorAll('.tab').forEach(b=>b.onclick=()=>tab(b.dataset.tab));
document.addEventListener('click',e=>{const t=e.target.closest('tr[data-id]');if(t)focus(t.dataset.id);const c=e.target.closest('[data-open]');if(c){Shiny.setInputValue('open',{k:c.dataset.open,n:Date.now()});tab('analyse')}});
document.addEventListener('keydown',e=>{const t=e.target.closest&&e.target.closest('tr[data-id]');if(t&&e.key==='Enter')focus(t.dataset.id)});
const what=()=>Shiny.setInputValue('what',[...document.querySelectorAll('#what input:checked')].map(i=>i.value));$('what').addEventListener('change',what);
const ticks=()=>Shiny.setInputValue('ticked',[...document.querySelectorAll('[data-tick]:checked')].map(i=>i.dataset.tick));document.addEventListener('change',e=>{if(e.target.matches('[data-tick]'))ticks()});
const fd=$('asfolder'),bf=$('bfiles');fd.onchange=()=>{bf.webkitdirectory=fd.checked;bf.accept=fd.checked?'':'image/*,.heic,.tif,.tiff'};
new ResizeObserver(()=>im?fit():draw()).observe(V);let done=false;
function init(){if(done)return;if(!window.Shiny||!Shiny.addCustomMessageHandler||!Shiny.setInputValue){setTimeout(init,60);return}done=true;what();
 Shiny.addCustomMessageHandler('untick',m=>{document.querySelectorAll('[data-tick]').forEach(i=>i.checked=false);ticks()});
 Shiny.addCustomMessageHandler('image',m=>{const n=new Image();n.onload=()=>{const same=m.key===key&&im;im=n;W=m.w;H=m.h;key=m.key;$('blank').style.display='none';if(!same){rule=[];cut=.5;fit()}build();draw()};n.src=m.url});
 Shiny.addCustomMessageHandler('shapes',m=>{items=m.items||[];if(!items.some(s=>s.id===sel))sel=null;build();rows();draw()})}
setTimeout(init,0);
})();
