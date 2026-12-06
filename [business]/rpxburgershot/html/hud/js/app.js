// rpxburgershot — Order HUD JS
let etaTimer = null;
let etaSecs  = 0;

window.addEventListener('message', e => {
    const d = e.data;
    if (d.action === 'showHud') {
        document.getElementById('order-hud').classList.remove('hidden');
        updateHud(d);
        if (d.etaSecs) startEta(d.etaSecs);
    }
    if (d.action === 'updateHud')  { updateHud(d); }
    if (d.action === 'hideHud')    { hideHud(); }
    if (d.action === 'orderReady') { setReady(); }
});

function updateHud(d) {
    setEl('hud-num', '#' + (d.orderNum || '?'));
    const status = d.status || 'pending';
    const labels = { pending:'Waiting...', preparing:'Being Prepared', ready:'Ready to Collect!' };
    setEl('hud-status', labels[status] || status);
    // Update dot colour
    const dot = document.getElementById('hud-dot');
    if (dot) { dot.className = 'hud-dot ' + status; }
    const statusEl = document.getElementById('hud-status');
    if (statusEl) { statusEl.className = 'hud-status ' + status; }
    // Strip colour
    const strip = document.getElementById('hud-strip');
    if (strip) { strip.className = 'hud-strip ' + status; }
    // Steps
    updateSteps(status);
    // Ready banner
    const banner = document.getElementById('hud-ready-banner');
    if (banner) banner.classList.toggle('hidden', status !== 'ready');
}

function updateSteps(status) {
    const steps = { placed: document.getElementById('hs-placed'), preparing: document.getElementById('hs-preparing'), ready: document.getElementById('hs-ready') };
    steps.placed.className    = 'hud-step done';
    steps.preparing.className = status === 'preparing' ? 'hud-step cur' : (status === 'ready' ? 'hud-step done step-ready' : 'hud-step');
    steps.ready.className     = status === 'ready' ? 'hud-step done step-ready' : 'hud-step';
}

function setReady() {
    updateHud({ status: 'ready', orderNum: document.getElementById('hud-num').textContent.replace('#','') });
    clearInterval(etaTimer);
    setEl('hud-eta', 'Ready now!');
    const card = document.getElementById('hud-card');
    if (card) card.classList.add('ready');
}

function hideHud() {
    const hud = document.getElementById('order-hud');
    if (hud) hud.classList.add('hidden');
    clearInterval(etaTimer);
}

function dismissHud() {
    fetch(`https://${rpx()}/dismissHud`, { method:'POST', body:'{}' });
    hideHud();
}

function startEta(secs) {
    clearInterval(etaTimer);
    etaSecs = secs;
    const el = document.getElementById('hud-eta');
    etaTimer = setInterval(() => {
        etaSecs--;
        if (etaSecs <= 0) { clearInterval(etaTimer); if(el) el.textContent = 'Any moment...'; return; }
        const m = String(Math.floor(etaSecs/60)).padStart(2,'0');
        const s = String(etaSecs%60).padStart(2,'0');
        if (el) el.textContent = m + ':' + s;
    }, 1000);
}

function setEl(id, val) { const e = document.getElementById(id); if(e) e.textContent = val; }
function rpx() { return window.GetParentResourceName ? window.GetParentResourceName() : 'rpxburgershot'; }
