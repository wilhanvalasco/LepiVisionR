(function(){
const $=i=>document.getElementById(i),V=$('viewer'),C=$('cv'),X=C.getContext('2d'),tip=$('tip'),pt=document.body.dataset.lang==='pt';
let im=null,W=1,H=1,key='',items=[],z=1,ox=0,oy=0,sel=null,hov=null,mode=null,drag=null,rule=[],raw=false,P=new Map(),pinch=null,want=null;
const D=()=>window.devicePixelRatio||1,S=()=>V.getBoundingClientRect();
function fit(){const r=S();z=Math.min(r.width/W,r.height/H);ox=(r.width-W*z)/2;oy=(r.height-H*z)/2;draw()}
function zoom(f,cx,cy){const r=S();cx??=r.width/2;cy??=r.height/2;const n=Math.min(12,Math.max(Math.min(r.width/W,r.height/H)*.7,z*f));ox=cx-(cx-ox)*n/z;oy=cy-(cy-oy)*n/z;z=n;draw()}
const img=(x,y)=>[(x-ox)/z,(y-oy)/z];
function path(p,c){X.beginPath();p.forEach((q,i)=>X[i?'lineTo':'moveTo'](q[0]*z+ox,q[1]*z+oy));if(c)X.closePath()}
function draw(){const r=S(),d=D();if(C.width!==Math.round(r.width*d)||C.height!==Math.round(r.height*d)){C.width=Math.round(r.width*d);C.height=Math.round(r.height*d)}
 X.setTransform(d,0,0,d,0,0);X.clearRect(0,0,r.width,r.height);if(!im)return;X.imageSmoothingEnabled=z<3;X.drawImage(im,ox,oy,W*z,H*z);if(raw)return;
 const fl=$('l_fill').value/100;for(const s of items){const on=s.id===sel||s.id===hov,c=s.ok?'96,165,250':'245,158,11';
  if($('l_mask').checked){if(s.contour.length){path(s.contour,1);X.fillStyle=`rgba(${c},${on?Math.min(1,fl+.15):fl})`;X.fill();X.strokeStyle=on?'#fff':`rgb(${c})`;X.lineWidth=on?2.4:1.5;X.stroke()}
   else{X.strokeStyle=`rgb(${c})`;X.lineWidth=1.5;X.strokeRect(s.box[0]*z+ox,s.box[1]*z+oy,(s.box[2]-s.box[0])*z,(s.box[3]-s.box[1])*z)}
   const m=26,w=(s.box[2]-s.box[0])*z,h=(s.box[3]-s.box[1])*z;if(Math.max(w,h)<m||on){X.beginPath();X.arc((s.box[0]+s.box[2])/2*z+ox,(s.box[1]+s.box[3])/2*z+oy,Math.max(18,Math.hypot(w,h)/2+7),0,7);X.strokeStyle=on?'#fff':`rgba(${c},.9)`;X.lineWidth=1.3;X.stroke()}}
  if($('l_line').checked&&s.midline.length){path(s.midline);X.strokeStyle='#fff';X.lineWidth=1.5;X.stroke()}}
 if(rule.length){X.strokeStyle='#34D399';X.fillStyle='#34D399';X.lineWidth=2;path(rule);X.stroke();rule.forEach(q=>{X.beginPath();X.arc(q[0]*z+ox,q[1]*z+oy,4,0,7);X.fill()})}
 if(drag&&drag.box){X.setLineDash([5,4]);X.strokeStyle='#fff';X.lineWidth=1.5;const a=drag.box;X.strokeRect(a[0]*z+ox,a[1]*z+oy,(a[2]-a[0])*z,(a[3]-a[1])*z);X.setLineDash([])}}
function inside(p,x,y){let c=false;for(let i=0,j=p.length-1;i<p.length;j=i++)if((p[i][1]>y)!==(p[j][1]>y)&&x<(p[j][0]-p[i][0])*(y-p[i][1])/(p[j][1]-p[i][1])+p[i][0])c=!c;return c}
function hit(x,y){const t=8/z;return items.find(s=>s.contour.length&&inside(s.contour,x,y))||items.find(s=>x>s.box[0]-t&&x<s.box[2]+t&&y>s.box[1]-t&&y<s.box[3]+t)}
function show(e,s,x,y){const r=S();tip.textContent='';if(s){tip.className='';const b=document.createElement('b');b.textContent=s.id;const d=document.createElement('div');s.rows.forEach(q=>{const i=document.createElement('i'),v=document.createElement('span');i.textContent=q[0];v.textContent=q[1];d.append(i,v)});tip.append(b,d)}
 else if(x>=0&&y>=0&&x<=W&&y<=H&&im){tip.className='mini';tip.textContent=pt?'Sem detecção aqui':'No detection here'}else{tip.style.display='none';return}
 tip.style.display='block';const px=e.clientX-r.left,py=e.clientY-r.top,w=tip.offsetWidth,h=tip.offsetHeight;tip.style.left=Math.max(4,px+16+w>r.width?px-w-14:px+16)+'px';tip.style.top=Math.max(4,py+16+h>r.height?py-h-14:py+16)+'px'}
function rows(){document.querySelectorAll('tr[data-id]').forEach(t=>{const on=t.dataset.id===sel;t.classList.toggle('sel',on);if(on)t.scrollIntoView({block:'nearest'})})}
function select(id){sel=id;rows();draw()}
function setMode(m){mode=mode===m?null:m;['add','rule'].forEach(k=>$('t_'+k).classList.toggle('on',mode===k));C.style.cursor=mode?'crosshair':'grab';if(mode==='rule'){rule=[];draw()}}
C.addEventListener('pointerdown',e=>{C.setPointerCapture(e.pointerId);const r=S(),x=e.clientX-r.left,y=e.clientY-r.top;P.set(e.pointerId,[x,y]);if(P.size===2){const a=[...P.values()];pinch=Math.hypot(a[0][0]-a[1][0],a[0][1]-a[1][1]);drag=null;return}
 const q=img(x,y);drag={x,y,ox,oy,m:false,box:mode==='add'?[...q,...q]:null}});
C.addEventListener('pointermove',e=>{const r=S(),x=e.clientX-r.left,y=e.clientY-r.top,q=img(x,y);if(P.has(e.pointerId))P.set(e.pointerId,[x,y]);
 if(P.size===2&&pinch){const a=[...P.values()],d=Math.hypot(a[0][0]-a[1][0],a[0][1]-a[1][1]);zoom(d/pinch,(a[0][0]+a[1][0])/2,(a[0][1]+a[1][1])/2);pinch=d;return}
 if(drag){if(Math.hypot(x-drag.x,y-drag.y)>4)drag.m=true;if(drag.box){drag.box[2]=q[0];drag.box[3]=q[1]}else if(drag.m&&mode!=='rule'){ox=drag.ox+x-drag.x;oy=drag.oy+y-drag.y}tip.style.display='none';draw();return}
 const s=mode?null:hit(...q);if((s&&s.id)!==hov){hov=s?s.id:null;draw()}if(!mode)show(e,s,...q);else tip.style.display='none'});
function up(e){const d=drag;P.delete(e.pointerId);if(P.size<2)pinch=null;drag=null;if(!d||e.type==='pointercancel'){draw();return}const q=img(d.x,d.y);
 if(d.box){const b=d.box,o={x0:Math.max(1,Math.min(b[0],b[2])),y0:Math.max(1,Math.min(b[1],b[3])),x1:Math.min(W,Math.max(b[0],b[2])),y1:Math.min(H,Math.max(b[1],b[3])),n:Date.now()};if(d.m&&o.x1-o.x0>8&&o.y1-o.y0>8){Shiny.setInputValue('add_box',o);setMode('add')}}
 else if(mode==='rule'&&!d.m){if(rule.length===2)rule=[];rule.push(q);if(rule.length===2)Shiny.setInputValue('ruler',{x0:rule[0][0],y0:rule[0][1],x1:rule[1][0],y1:rule[1][1],n:Date.now()})}
 else if(!d.m){const s=hit(...q);select(s?s.id:null);if(e.pointerType==='touch')show(e,s,...q)}draw()}
C.addEventListener('pointerup',up);C.addEventListener('pointercancel',up);C.addEventListener('pointerleave',e=>{if(e.pointerType!=='touch'){tip.style.display='none';hov=null;draw()}});
C.addEventListener('wheel',e=>{e.preventDefault();const r=S();zoom(Math.exp(-e.deltaY*.0015),e.clientX-r.left,e.clientY-r.top)},{passive:false});
$('t_in').onclick=()=>zoom(1.4);$('t_out').onclick=()=>zoom(1/1.4);$('t_fit').onclick=fit;$('t_add').onclick=()=>setMode('add');$('t_rule').onclick=()=>setMode('rule');
const del=()=>{if(sel){Shiny.setInputValue('del_id',{id:sel,n:Date.now()});sel=null}};$('t_del').onclick=del;
const o=$('t_orig');['pointerdown','pointerup','pointerleave'].forEach(t=>o.addEventListener(t,()=>{raw=t==='pointerdown';o.classList.toggle('on',raw);draw()}));
V.addEventListener('keydown',e=>{const m={'+':()=>zoom(1.4),'=':()=>zoom(1.4),'-':()=>zoom(1/1.4),'0':fit,Delete:del,Backspace:del,Escape:()=>mode?setMode(mode):select(null),ArrowLeft:()=>{ox+=40;draw()},ArrowRight:()=>{ox-=40;draw()},ArrowUp:()=>{oy+=40;draw()},ArrowDown:()=>{oy-=40;draw()}}[e.key];if(m){e.preventDefault();m()}});
['l_mask','l_line','l_fill'].forEach(i=>$(i).addEventListener('input',draw));
function go(t){const s=t.dataset.id;if(t.dataset.img!==key){want=s;const b=$('img');b.value=t.dataset.img;b.dispatchEvent(new Event('change',{bubbles:true}));return}focus(s)}
function focus(id){const s=items.find(i=>i.id===id);if(!s)return;const r=S(),w=s.box[2]-s.box[0],h=s.box[3]-s.box[1];z=Math.min(12,.4*Math.min(r.width/w,r.height/h));ox=r.width/2-(s.box[0]+w/2)*z;oy=r.height/2-(s.box[1]+h/2)*z;select(id)}
document.addEventListener('click',e=>{const t=e.target.closest('tr[data-id]');if(t)go(t)});document.addEventListener('keydown',e=>{const t=e.target.closest&&e.target.closest('tr[data-id]');if(t&&e.key==='Enter')go(t)});
new MutationObserver(rows).observe(document.querySelector('.lower'),{childList:true,subtree:true});
new ResizeObserver(()=>im?fit():draw()).observe(V);
let done=false;setTimeout(init,0);
function init(){if(done||!window.Shiny||!Shiny.addCustomMessageHandler){if(!done)setTimeout(init,60);return}done=true;
 Shiny.addCustomMessageHandler('image',m=>{const n=new Image();n.onload=()=>{const same=m.key===key&&im;im=n;W=m.w;H=m.h;key=m.key;$('blank').style.display='none';if(!same){rule=[];fit()}if(want){focus(want);want=null}draw()};n.src=m.url});
 Shiny.addCustomMessageHandler('shapes',m=>{items=m.items||[];if(!items.some(s=>s.id===sel))sel=null;rows();draw()})}
})();
