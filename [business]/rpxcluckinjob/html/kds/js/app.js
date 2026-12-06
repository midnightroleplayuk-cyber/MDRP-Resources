// rpxcluckinjob — KDS NUI App

let orders = [];
let currentTab = 'all';
let currentSort = 'time';

// ─── NUI Message Handler ──────────────────────────────────────────────────────

window.addEventListener('message', (e) => {
    const data = e.data;
    switch (data.action) {
        case 'openKDS':
            orders = (data.orders || []).map(normaliseOrder);
            document.getElementById('kds').classList.remove('hidden');
            render();
            startClock();
            startTimerTick();
            break;
        case 'closeKDS':
            document.getElementById('kds').classList.add('hidden');
            break;
        case 'newOrder':
            orders.push(normaliseOrder(data.order));
            render();
            break;
        case 'orderStatusChanged':
            handleStatusChange(data.data);
            break;
    }
});

function normaliseOrder(o) {
    return {
        id:        o.id,
        orderNum:  o.order_num || o.orderNum,
        status:    o.status,
        source:    o.source || 'kiosk',
        items:     (o.items || []).map(it => ({ ...it, done: false })),
        createdAt: o.created_at ? new Date(o.created_at).getTime() : (o.createdAt || Date.now()),
        checkedItems: {},
    };
}

function handleStatusChange(data) {
    if (data.newStatus === 'collected' || data.newStatus === 'cancelled') {
        orders = orders.filter(o => o.id !== data.orderId);
    } else {
        const o = orders.find(x => x.id === data.orderId);
        if (o) o.status = data.newStatus;
    }
    render();
}

// ─── Render ───────────────────────────────────────────────────────────────────

function render() {
    let list = orders.filter(o => currentTab === 'all' || o.status === currentTab);
    list = [...list].sort((a, b) => a.createdAt - b.createdAt);

    const board = document.getElementById('board');

    if (!list.length) {
        board.innerHTML = `<div class="empty-state">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                <path d="M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2"/>
                <rect x="9" y="3" width="6" height="4" rx="1"/>
            </svg>
            <div class="empty-t">No orders</div>
            <div class="empty-s">All clear!</div>
        </div>`;
        updateStats();
        updateCount(0);
        return;
    }

    board.innerHTML = list.map(o => cardHTML(o)).join('');
    updateStats();
    updateCount(list.length);
}

function cardHTML(o) {
    const age     = Date.now() - o.createdAt;
    const done    = Object.keys(o.checkedItems).length;
    const pct     = o.items.length ? Math.round(done / o.items.length * 100) : 0;
    const allDone = done === o.items.length;
    const bc      = o.status === 'pending' ? 'bdg-pending' : o.status === 'preparing' ? 'bdg-preparing' : 'bdg-ready';
    const bt      = o.status === 'pending' ? 'Pending' : o.status === 'preparing' ? 'Preparing' : 'Ready';

    const items = o.items.map((it, i) => {
        const chk = !!o.checkedItems[i];
        const dis = o.status === 'pending' ? 'style="opacity:0.25;pointer-events:none;"' : '';
        return `<div class="oi">
            <div class="oi-l">
                <div class="oi-qty">${it.qty || it.q || 1}</div>
                <span class="oi-name${chk ? ' done' : ''}">${it.name || it.n}</span>
            </div>
            <div class="oi-chk${chk ? ' done' : ''}" onclick="tick(${o.id},${i})" ${dis}></div>
        </div>`;
    }).join('');

    let btns = '';
    if (o.status === 'pending') {
        btns = `<button class="ocb ocb-start" onclick="adv(${o.id})">▶ Start</button>
                <button class="ocb ocb-del" onclick="del(${o.id})" title="Cancel">✕</button>`;
    } else if (o.status === 'preparing') {
        btns = `<button class="ocb ocb-ready" onclick="adv(${o.id})" ${allDone ? '' : 'style="opacity:0.45;"'}>✓ Ready</button>`;
    } else {
        btns = `<button class="ocb ocb-collect" onclick="adv(${o.id})">✓ Collected</button>`;
    }

    return `<div class="oc s-${o.status}" id="oc-${o.id}">
        <div class="oc-h">
            <div><div class="oc-nl">Order</div><div class="oc-num">#${o.orderNum}</div></div>
            <div class="oc-ri">
                <div class="oc-bdg ${bc}">${bt}</div>
                <div class="oc-timer ${timerClass(age)}" id="t-${o.id}">${elapsed(age)}</div>
                <div class="oc-src"><div class="src-d src-${o.source}"></div>${o.source === 'kiosk' ? 'Kiosk' : 'Staff'}</div>
            </div>
        </div>
        ${o.status === 'preparing' ? `<div class="prog"><div class="prog-f" style="width:${pct}%"></div></div>` : ''}
        <div class="oc-div"></div>
        <div class="oc-items">${items}</div>
        <div class="oc-foot">${btns}</div>
    </div>`;
}

// ─── Actions ─────────────────────────────────────────────────────────────────

function tick(id, idx) {
    const o = orders.find(x => x.id === id);
    if (!o || o.status === 'pending') return;
    if (o.checkedItems[idx]) delete o.checkedItems[idx];
    else o.checkedItems[idx] = 1;
    render();
}

function adv(id) {
    fetch(`https://${getResName()}/advanceOrder`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ orderId: id }),
    });
    const o = orders.find(x => x.id === id);
    if (!o) return;
    if (o.status === 'pending')       o.status = 'preparing';
    else if (o.status === 'preparing') o.status = 'ready';
    else orders = orders.filter(x => x.id !== id);
    render();
}

function del(id) {
    fetch(`https://${getResName()}/cancelOrder`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ orderId: id }),
    });
    orders = orders.filter(x => x.id !== id);
    render();
}

function closeKDS() {
    fetch(`https://${getResName()}/closeKDS`, { method: 'POST', body: '{}' });
}

// ─── Tabs / Sort ─────────────────────────────────────────────────────────────

function setTab(t, el) {
    currentTab = t;
    document.querySelectorAll('.ttab').forEach(b => b.classList.remove('active'));
    el.classList.add('active');
    render();
}

function setSort(s, el) {
    currentSort = s;
    document.querySelectorAll('.sort-btn').forEach(b => b.classList.remove('active'));
    el.classList.add('active');
    render();
}

// ─── Stats ───────────────────────────────────────────────────────────────────

function updateStats() {
    const p  = orders.filter(o => o.status === 'pending').length;
    const pr = orders.filter(o => o.status === 'preparing').length;
    const r  = orders.filter(o => o.status === 'ready').length;
    document.getElementById('sp-pend').textContent = p + ' Pending';
    document.getElementById('sp-prep').textContent = pr + ' Preparing';
    document.getElementById('sp-rdy').textContent  = r + ' Ready';
}

function updateCount(n) {
    document.getElementById('tb-count').textContent = n + ' order' + (n !== 1 ? 's' : '');
}

// ─── Timer Helpers ────────────────────────────────────────────────────────────

function elapsed(ms) {
    const s = Math.floor(ms / 1000);
    if (s < 60) return s + 's';
    const m = Math.floor(s / 60);
    if (m < 60) return m + 'm ' + (s % 60) + 's';
    return Math.floor(m / 60) + 'h ' + (m % 60) + 'm';
}

function timerClass(ms) {
    const m = ms / 60000;
    return m > 8 ? 't-urg' : m > 4 ? 't-warn' : 't-ok';
}

function startTimerTick() {
    setInterval(() => {
        orders.forEach(o => {
            const el = document.getElementById('t-' + o.id);
            if (el) {
                const age = Date.now() - o.createdAt;
                el.textContent = elapsed(age);
                el.className = 'oc-timer ' + timerClass(age);
            }
        });
    }, 1000);
}

// ─── Clock ───────────────────────────────────────────────────────────────────

function startClock() {
    function tick() {
        const t = new Date().toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' });
        const el = document.getElementById('kds-clk');
        if (el) el.textContent = t;
    }
    tick();
    setInterval(tick, 30000);
}

function getResName() {
    return (typeof window.GetParentResourceName === 'function') ? window.GetParentResourceName() : 'rpxcluckinjob';
}
