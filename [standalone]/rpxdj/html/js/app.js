// ═══════════════════════════════════════════════
//  RPX DJ v3 — Virtual DJ Controller
// ═══════════════════════════════════════════════

const $  = id => document.getElementById(id);
const el = (t,c,h) => { const e=document.createElement(t); if(c)e.className=c; if(h!=null)e.innerHTML=h; return e; };

// ── NUI bridge ──────────────────────────────────
function postNui(name, payload={}) {
  return fetch(`https://${GetParentResourceName()}/${name}`, {
    method:'POST', headers:{'Content-Type':'application/json; charset=UTF-8'},
    body:JSON.stringify(payload)
  }).then(r=>r.json().catch(()=>({}))).catch(()=>({}));
}

// ── State ────────────────────────────────────────
let isOpen=false, stationId=null;
let state = { playing:false, url:null, volume:0.6, queue:[], history:[] };
const titleCache = new Map();

// FX state
const fxActive = {};           // pad name -> bool
let crossfadeValue = 50;       // 0-100
let masterVolume   = 0.6;      // 0.0-1.0

// ── Playlists ────────────────────────────────────
function loadPL() { try { return JSON.parse(localStorage.getItem('rpxdj3_pl')||'[]'); } catch { return []; } }
function savePL(p) { try { localStorage.setItem('rpxdj3_pl',JSON.stringify(p)); } catch {} }
let playlists = loadPL();
let openPlId = null;
const PL_ICONS = ['🎵','🎸','🎹','🎷','🥁','🎺','🔥','⚡','🌊','💜','🎃','🎯'];
const uid = ()=>Date.now().toString(36)+Math.random().toString(36).slice(2);

// ── DOM refs ─────────────────────────────────────
const root         = $('root');
const stationLbl   = $('stationLabel');
const masterStatus = $('masterStatus');
const statusTxt    = $('statusText');
const chipMode     = $('chipMode');
const nowTitleEl   = $('nowTitle');
const nowUrlEl     = $('nowUrl');
const vinylTitle   = $('vinylTitle');
const vinylArtist  = $('vinylArtist');
const platter      = $('platter');
const bpmArc       = $('bpmArc');
const prIcon       = $('prIcon');
const volSlider    = $('volSlider');
const volValue     = $('volValue');
const linkInput    = $('linkInput');
const songTitle    = $('songTitle');
const badgeEl      = $('badge');
const btnPlayNow   = $('btnPlayNow');
const btnAddQueue  = $('btnAddQueue');
const btnClearQueue= $('btnClearQueue');
const queueList    = $('queueList');
const queueCount   = $('queueCount');
const historyList  = $('historyList');
const historyCount = $('historyCount');
const specCanvas   = $('specCanvas');
const specCtx      = specCanvas.getContext('2d');
const crossfader   = $('crossfader');
const cfFill       = $('cfFill');

// ── Clock ─────────────────────────────────────────
function updateClock(){
  const n=new Date(), pad=v=>String(v).padStart(2,'0');
  $('clockDisplay').textContent = pad(n.getHours())+':'+pad(n.getMinutes());
}
updateClock(); setInterval(updateClock,10000);

// ── Spectrum analyser ─────────────────────────────
const specBars=18;
const specH=new Float32Array(specBars).fill(0);
const specT=new Float32Array(specBars).fill(0);
setInterval(()=>{
  if(!state.playing) return;
  for(let i=0;i<specBars;i++){
    const d=Math.abs(i-specBars*.3)/specBars;
    specT[i]=Math.random()*(.85-d*.4)+.08;
  }
},110);
(function drawSpec(){
  const W=specCanvas.width, H=specCanvas.height;
  specCtx.clearRect(0,0,W,H);
  if(!state.playing) for(let i=0;i<specBars;i++) specH[i]*=.88;
  const bw=W/specBars;
  for(let i=0;i<specBars;i++){
    specH[i]+=(specT[i]-specH[i])*.22;
    const bh=Math.max(2,specH[i]*H), x=i*bw+1, y=H-bh;
    const g=specCtx.createLinearGradient(0,H,0,0);
    g.addColorStop(0,'rgba(0,255,209,.9)'); g.addColorStop(.6,'rgba(0,255,209,.6)'); g.addColorStop(1,'rgba(255,45,120,.8)');
    specCtx.fillStyle=g; specCtx.fillRect(x,y,bw-2,bh);
  }
  requestAnimationFrame(drawSpec);
})();

// ── Knob drag ────────────────────────────────────
document.querySelectorAll('.knob').forEach(k=>{
  let sy=0,sr=0,rot=0;
  k.addEventListener('mousedown',e=>{
    sy=e.clientY; sr=rot;
    const mm=ev=>{rot=Math.max(-135,Math.min(135,sr-(ev.clientY-sy)));k.style.transform=`rotate(${rot}deg)`;};
    document.addEventListener('mousemove',mm);
    document.addEventListener('mouseup',()=>document.removeEventListener('mousemove',mm),{once:true});
  });
});

// ════════════════════════════════════════════════
//  CROSSFADER — actual volume blend
//  Left (0)  = master at full volume, no fade
//  Center(50)= both at full
//  Right(100)= master fades to 0 (next track takes over)
// ════════════════════════════════════════════════
function applyCrossfade(val) {
  crossfadeValue = val;
  // val 0-100: at 50 = full master, at 100 = master silent
  // Linear fade: master vol * (1 - amount past centre)
  const past = Math.max(0, (val - 50) / 50); // 0.0 → 1.0 from centre to right
  const blended = masterVolume * (1 - past);
  if (stationId) postNui('rpxdj_crossfade', { volume: Math.round(blended * 100) / 100 });

  // Visual fill
  if (val <= 50) { cfFill.style.left=val+'%'; cfFill.style.right=(100-50)+'%'; }
  else           { cfFill.style.left='50%';   cfFill.style.right=(100-val)+'%'; }
}

crossfader.addEventListener('input', () => applyCrossfade(+crossfader.value));

// ════════════════════════════════════════════════
//  FX PADS — real audio effects via NUI callbacks
// ════════════════════════════════════════════════

// FX timers/intervals store
const fxTimers = {};

function clearFxTimer(name) {
  if (fxTimers[name]) { clearInterval(fxTimers[name]); clearTimeout(fxTimers[name]); fxTimers[name]=null; }
}

function activateFx(name, pad) {
  if (fxActive[name]) {
    // Toggle OFF
    fxActive[name] = false;
    pad.classList.remove('active');
    clearFxTimer(name);
    // Restore normal state
    postNui('rpxdj_fx', { fx: name, active: false });
  } else {
    // Toggle ON
    fxActive[name] = true;
    pad.classList.add('active');
    postNui('rpxdj_fx', { fx: name, active: true });

    // Auto-off for one-shot effects
    const oneShot = ['echo','stutter','flanger'];
    if (oneShot.includes(name)) {
      fxTimers[name] = setTimeout(() => {
        fxActive[name] = false;
        pad.classList.remove('active');
        postNui('rpxdj_fx', { fx: name, active: false });
      }, name==='stutter' ? 1200 : name==='echo' ? 2000 : 1500);
    }
  }
}

document.querySelectorAll('.fx-pad').forEach(pad => {
  pad.addEventListener('click', () => activateFx(pad.dataset.fx, pad));
});

// ── Panel tabs ────────────────────────────────────
document.querySelectorAll('.panel-tabs').forEach(tabs=>{
  tabs.querySelectorAll('.ptab').forEach(btn=>{
    btn.addEventListener('click',()=>{
      const container=btn.closest('.panel');
      tabs.querySelectorAll('.ptab').forEach(b=>b.classList.remove('active'));
      btn.classList.add('active');
      const tgt=btn.dataset.ptab;
      (container||document).querySelectorAll('.ppane').forEach(p=>{
        p.classList.toggle('active',p.id===`ppane-${tgt}`);
      });
    });
  });
});

// ── History drawer ────────────────────────────────
const histDrawer=$('histDrawer');
$('histToggle').addEventListener('click',()=>{
  histDrawer.classList.toggle('hidden');
  $('histToggle').textContent=histDrawer.classList.contains('hidden')?'▲ HISTORY':'▼ HISTORY';
});
$('histClose').addEventListener('click',()=>{ histDrawer.classList.add('hidden'); $('histToggle').textContent='▲ HISTORY'; });

// ── Show/Hide ─────────────────────────────────────
function showUI(){ isOpen=true; root.classList.remove('hidden'); setTimeout(()=>linkInput.focus(),60); }
function hideUI(){ isOpen=false; root.classList.add('hidden'); }

function setBadge(text,mode=''){ badgeEl.textContent=text; badgeEl.className='tp-badge'+(mode?' '+mode:''); }

function isYT(url){
  try{const u=new URL(url);return u.hostname.includes('youtube.com')||u.hostname.includes('youtu.be')||u.hostname.includes('music.youtube.com');}catch{return false;}
}
async function fetchTitle(url){
  if(!url)return'';
  if(titleCache.has(url))return titleCache.get(url);
  try{const r=await fetch(`https://www.youtube.com/oembed?format=json&url=${encodeURIComponent(url)}`);if(r.ok){const d=await r.json();if(d.title){titleCache.set(url,d.title);return d.title;}}}catch{}
  try{const r=await postNui('rpxdj_getTitle',{url});if(r&&r.title){titleCache.set(url,r.title);return r.title;}}catch{}
  return '';
}

function fmtPct(v){ return `${Math.round((v??0.5)*100)}%`; }
function trunc(s,n=45){ if(!s)return'—'; return s.length<=n?s:s.slice(0,n-1)+'…'; }

// ── Status ────────────────────────────────────────
function setTopStatus(){
  const p=!!state.playing;
  masterStatus.classList.toggle('live',p);
  statusTxt.textContent=p?'PLAYING':'STANDBY';
  chipMode.textContent=p?'LIVE':'IDLE';
  chipMode.classList.toggle('live',p);
  platter.classList.toggle('spinning',p);
  [$('vuA'),$('vuB')].forEach(v=>{if(v)v.classList.toggle('active',p);});
  const da=$('chDotA');if(da)da.classList.toggle('active',p);
  prIcon.innerHTML=p
    ?`<svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor"><rect x="6" y="4" width="4" height="16" rx="1.5"/><rect x="14" y="4" width="4" height="16" rx="1.5"/></svg>`
    :`<svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor"><polygon points="6,3 20,12 6,21"/></svg>`;
  if(p){bpmArc.style.strokeDashoffset=Math.random()*200+100;}
  else{bpmArc.style.strokeDashoffset='370';}
}

async function renderNow(){
  const url=state.url||'';
  nowUrlEl.textContent=url||'—';
  if(!url){nowTitleEl.textContent='—';vinylTitle.textContent='— NO TRACK —';vinylArtist.textContent='LOAD A TRACK';return;}
  const t=await fetchTitle(url);
  const d=t||'Unknown title';
  nowTitleEl.textContent=d;
  vinylTitle.textContent=trunc(d,18);
  vinylArtist.textContent='NOW PLAYING';
}

async function renderQueue(){
  const q=Array.isArray(state.queue)?state.queue:[];
  queueCount.textContent=q.length;
  queueList.innerHTML='';
  const db=$('chDotB');if(db)db.classList.toggle('active',q.length>0);
  if(q.length>0) fetchTitle(q[0]).then(t=>{if($('nextLabel'))$('nextLabel').textContent=trunc(t||'—',16);});
  else if($('nextLabel'))$('nextLabel').textContent='—';
  if(!q.length){queueList.innerHTML='<div style="font-family:var(--fm);font-size:9px;color:var(--muted);padding:5px">Queue empty</div>';return;}
  for(let i=0;i<q.length;i++){
    const url=q[i], t=await fetchTitle(url)||'Unknown';
    const item=el('div',`qp-item${i===0?' qp-item--next':''}`);
    item.innerHTML=`<span class="qp-item__num">${i===0?'►':i+1}</span><span class="qp-item__title">${trunc(t,36)}</span>`;
    queueList.appendChild(item);
  }
}

async function renderHistory(){
  const h=Array.isArray(state.history)?state.history:[];
  historyCount.textContent=h.length;
  historyList.innerHTML='';
  if(!h.length){historyList.innerHTML='<div style="font-family:var(--fm);font-size:9px;color:var(--muted);padding:5px">No history</div>';return;}
  for(const entry of h){
    const url=entry?.url||'', t=entry?.title||await fetchTitle(url)||'Unknown', when=entry?.at||'';
    const card=el('div','hist-card');
    card.innerHTML=`<div class="hist-card__title">${trunc(t,20)}</div><div class="hist-card__time">${when}</div>
      <div class="hist-card__btns">
        <button class="act-btn act-btn--sm act-btn--play" data-url="${url}">▶</button>
        <button class="act-btn act-btn--sm" data-q="1" data-url="${url}">+Q</button>
      </div>`;
    card.querySelector('[data-url]:not([data-q])').addEventListener('click',()=>{if(stationId)postNui('rpxdj_action',{stationId,action:'play',url});});
    card.querySelector('[data-q]').addEventListener('click',()=>{if(stationId)postNui('rpxdj_action',{stationId,action:'enqueue',urls:[url]});});
    historyList.appendChild(card);
  }
  renderLibrary(h);
}

async function renderLibrary(h){
  const libList=$('libList');if(!libList)return;
  libList.innerHTML='';
  if(!h||!h.length){libList.innerHTML='<div style="font-family:var(--fm);font-size:9px;color:var(--muted);padding:5px">History appears here</div>';return;}
  for(const entry of h){
    const url=entry?.url||'', t=entry?.title||await fetchTitle(url)||'Unknown';
    const item=el('div','lib-item');
    item.innerHTML=`<div class="lib-item__title">${trunc(t,26)}</div><div class="lib-item__meta">${trunc(url,32)}</div>
      <div class="lib-item__actions">
        <button class="act-btn act-btn--sm act-btn--play" style="font-size:7px">▶ PLAY</button>
        <button class="act-btn act-btn--sm" style="font-size:7px">+Q</button>
      </div>`;
    item.querySelectorAll('button')[0].addEventListener('click',()=>{if(stationId)postNui('rpxdj_action',{stationId,action:'play',url});});
    item.querySelectorAll('button')[1].addEventListener('click',()=>{if(stationId)postNui('rpxdj_action',{stationId,action:'enqueue',urls:[url]});});
    libList.appendChild(item);
  }
}

$('libSearch').addEventListener('input',function(){
  const q=this.value.toLowerCase();
  document.querySelectorAll('.lib-item').forEach(item=>{item.style.display=q&&!item.textContent.toLowerCase().includes(q)?'none':'';});
});

// ── Playlists ─────────────────────────────────────
function renderPlGrid(){
  const grid=$('plGrid'),empty=$('plEmpty');
  if(!playlists.length){grid.innerHTML='';empty.classList.remove('hidden');return;}
  empty.classList.add('hidden');grid.innerHTML='';
  playlists.forEach(pl=>{
    const card=el('div','pl-card');
    card.innerHTML=`<div class="pl-card__icon">${pl.icon||'🎵'}</div><div class="pl-card__name">${pl.name}</div><div class="pl-card__count">${pl.tracks.length} tracks</div>`;
    card.addEventListener('click',()=>openPlaylist(pl.id));
    grid.appendChild(card);
  });
}
function openPlaylist(id){
  openPlId=id;
  const pl=playlists.find(p=>p.id===id);if(!pl)return;
  $('pl-list-view').classList.add('hidden');$('pl-detail-view').classList.remove('hidden');
  $('plDetailName').textContent=pl.name;renderPlDetail(pl);
}
async function renderPlDetail(pl){
  $('plDetailCount').textContent=pl.tracks.length;
  const list=$('plDetailList');list.innerHTML='';
  if(!pl.tracks.length){list.innerHTML='<div style="font-family:var(--fm);font-size:9px;color:var(--muted);padding:7px">No tracks yet</div>';return;}
  for(let i=0;i<pl.tracks.length;i++){
    const url=pl.tracks[i], t=await fetchTitle(url)||'Unknown';
    const item=el('div','pl-track-item');
    item.innerHTML=`<span class="pl-track-item__num">${i+1}</span>
      <div class="pl-track-item__info"><div class="pl-track-item__title">${trunc(t,26)}</div><div class="pl-track-item__url">${trunc(url,28)}</div></div>
      <div class="pl-track-item__btns">
        <button class="act-btn act-btn--sm act-btn--play">▶</button>
        <button class="act-btn act-btn--sm">+Q</button>
        <button class="act-btn act-btn--sm act-btn--danger">✕</button>
      </div>`;
    const [bPlay,bQ,bDel]=item.querySelectorAll('button');
    bPlay.addEventListener('click',()=>{if(stationId)postNui('rpxdj_action',{stationId,action:'play',url});});
    bQ.addEventListener('click',()=>{if(stationId)postNui('rpxdj_action',{stationId,action:'enqueue',urls:[url]});});
    bDel.addEventListener('click',()=>{pl.tracks.splice(i,1);savePL(playlists);renderPlDetail(pl);renderPlChips();});
    list.appendChild(item);
  }
}
function renderPlChips(){
  const url=linkInput.value.trim(),area=$('playlistSaveArea'),chips=$('plChips');
  if(!playlists.length||!isYT(url)){area.style.display='none';return;}
  area.style.display='';chips.innerHTML='';
  playlists.forEach(pl=>{
    const chip=el('button','pl-chip',pl.icon+' '+pl.name);
    chip.addEventListener('click',()=>{
      if(!pl.tracks.includes(url)){pl.tracks.push(url);savePL(playlists);}
      chip.textContent='✓ Saved';chip.style.color='var(--green)';
      setTimeout(()=>{chip.textContent=pl.icon+' '+pl.name;chip.style.color='';},1500);
    });
    chips.appendChild(chip);
  });
}

$('btnNewPl').addEventListener('click',()=>{$('createPlForm').classList.remove('hidden');$('newPlName').focus();});
$('btnCancelPl').addEventListener('click',()=>$('createPlForm').classList.add('hidden'));
$('btnCreatePl').addEventListener('click',()=>{
  const name=$('newPlName').value.trim();if(!name)return;
  playlists.push({id:uid(),name,icon:PL_ICONS[Math.floor(Math.random()*PL_ICONS.length)],tracks:[]});
  savePL(playlists);renderPlGrid();$('createPlForm').classList.add('hidden');renderPlChips();
});
$('newPlName').addEventListener('keydown',e=>{if(e.key==='Enter')$('btnCreatePl').click();});
$('btnBackPl').addEventListener('click',()=>{$('pl-detail-view').classList.add('hidden');$('pl-list-view').classList.remove('hidden');openPlId=null;renderPlGrid();});
$('btnDeletePl').addEventListener('click',()=>{if(!openPlId)return;playlists=playlists.filter(p=>p.id!==openPlId);savePL(playlists);$('btnBackPl').click();renderPlChips();});
$('btnPlPlayAll').addEventListener('click',()=>{
  if(!stationId||!openPlId)return;
  const pl=playlists.find(p=>p.id===openPlId);if(!pl||!pl.tracks.length)return;
  postNui('rpxdj_action',{stationId,action:'play',url:pl.tracks[0]});
  if(pl.tracks.length>1)postNui('rpxdj_action',{stationId,action:'enqueue',urls:pl.tracks.slice(1)});
});
$('btnPlQueueAll').addEventListener('click',()=>{
  if(!stationId||!openPlId)return;
  const pl=playlists.find(p=>p.id===openPlId);if(!pl||!pl.tracks.length)return;
  postNui('rpxdj_action',{stationId,action:'enqueue',urls:pl.tracks});
});

// ── URL preview ───────────────────────────────────
linkInput.addEventListener('input',()=>{clearTimeout(linkInput._t);linkInput._t=setTimeout(previewUrl,280);});
linkInput.addEventListener('paste',()=>setTimeout(previewUrl,0));
async function previewUrl(){
  const url=linkInput.value.trim();
  btnPlayNow.disabled=true;btnAddQueue.disabled=true;$('playlistSaveArea').style.display='none';
  songTitle.textContent='Paste a URL to load track';
  if(!url){setBadge('WAITING');return;}
  if(!isYT(url)){setBadge('NOT YOUTUBE','bad');return;}
  setBadge('LOADING…','warn');
  const t=await fetchTitle(url);
  songTitle.textContent=t||'Unknown title';
  setBadge('READY','good');
  btnPlayNow.disabled=false;btnAddQueue.disabled=false;
  renderPlChips();
}

// ── Player actions ────────────────────────────────
$('btnPauseResume').addEventListener('click',()=>{if(!stationId)return;postNui('rpxdj_action',{stationId,action:state.playing?'pause':'resume'});});
$('btnStop').addEventListener('click',()=>{if(stationId)postNui('rpxdj_action',{stationId,action:'stop'});});
$('btnSkip').addEventListener('click',()=>{if(stationId)postNui('rpxdj_action',{stationId,action:'playnextnow'});});
btnPlayNow.addEventListener('click',async()=>{
  const url=linkInput.value.trim();if(!stationId||!isYT(url))return;
  await postNui('rpxdj_action',{stationId,action:'play',url});
  setTimeout(()=>{hideUI();postNui('rpxdj_close',{});},120);
});
btnAddQueue.addEventListener('click',async()=>{
  const url=linkInput.value.trim();if(!stationId||!isYT(url))return;
  await postNui('rpxdj_action',{stationId,action:'enqueue',urls:[url]});
  setTimeout(()=>{hideUI();postNui('rpxdj_close',{});},120);
});
btnClearQueue.addEventListener('click',()=>{if(stationId)postNui('rpxdj_action',{stationId,action:'queueclear'});});
$('btnHide').addEventListener('click',async()=>{hideUI();await postNui('rpxdj_close',{});});
$('btnClose').addEventListener('click',async()=>{hideUI();await postNui('rpxdj_close',{});});
$('btnPaste').addEventListener('click',async()=>{
  try{const t=await navigator.clipboard.readText();if(t){linkInput.value=t;previewUrl();}}catch{}
});

// Volume fader — updates masterVolume then re-applies crossfade blend
volSlider.addEventListener('input',()=>{
  const v=+volSlider.value/100;
  masterVolume=v;
  volValue.textContent=fmtPct(v);
  // re-apply crossfade with new base volume
  applyCrossfade(crossfadeValue);
});
let volDb=null;
volSlider.addEventListener('change',()=>{
  if(!stationId)return;
  clearTimeout(volDb);
  // Send base volume (crossfade will have already sent the blended value)
  volDb=setTimeout(()=>postNui('rpxdj_action',{stationId,action:'volume',volume:masterVolume}),80);
});

// Keyboard
document.addEventListener('keydown',e=>{
  if(!isOpen)return;
  if(e.key==='Escape'){hideUI();postNui('rpxdj_close',{});}
  if((e.ctrlKey||e.metaKey)&&e.key.toLowerCase()==='v'&&document.activeElement!==linkInput)linkInput.focus();
});

// ── NUI messages ──────────────────────────────────
window.addEventListener('message',async event=>{
  const data=event.data||{};

  if(data.action==='open'){
    stationId=data.stationId;
    stationLbl.textContent=data.stationLabel||'DJ Booth';
    state={...state,...(data.state||{})};
    masterVolume=state.volume??0.6;
    volSlider.value=Math.round(masterVolume*100);
    volValue.textContent=fmtPct(masterVolume);
    crossfader.value=50; applyCrossfade(50);
    linkInput.value='';songTitle.textContent='Paste a URL to load track';
    setBadge('WAITING');btnPlayNow.disabled=true;btnAddQueue.disabled=true;
    setTopStatus();await renderNow();await renderQueue();await renderHistory();
    renderPlGrid();showUI();
  }

  if(data.action==='update'){
    if(!stationId||data.stationId!==stationId)return;
    state={...state,...(data.state||{})};
    masterVolume=state.volume??masterVolume;
    volSlider.value=Math.round(masterVolume*100);
    volValue.textContent=fmtPct(masterVolume);
    setTopStatus();await renderNow();await renderQueue();await renderHistory();
  }

  if(data.action==='close')hideUI();
});
