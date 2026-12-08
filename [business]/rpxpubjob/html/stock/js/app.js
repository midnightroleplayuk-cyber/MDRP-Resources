// rpxpubjob — Stock Room UI v2.3
let stockLevels   = {};
let kitchenLevels = {};
let xferQueue     = [];
let basket        = [];
let catalog       = {};
let bizBalance    = 0;
let activeTab     = 'transfer';

const LABELS = {
    rc_raw_steak:'Raw Steak', rc_raw_fish:'Raw Fish Fillets', rc_raw_sausage:'Frozen Sausages',
    rc_raw_chips:'Frozen Chips', rc_raw_curlyfries:'Frozen Curly Fries', rc_raw_scampi:'Frozen Scampi',
    rc_raw_fishgoujons:'Frozen Fish Goujons', rc_raw_wings:'Frozen Chicken Wings', rc_raw_onionrings:'Frozen Onion Rings',
    rc_raw_scotchegg:'Frozen Scotch Eggs', rc_raw_cornishpasty:'Frozen Cornish Pasties',
    rc_raw_crumble:'Frozen Apple Crumble', rc_raw_applepie:'Frozen Apple Pies', rc_raw_cheesecake:'Frozen Cheesecake',
    rc_raw_doughnut:'Frozen Jam Doughnuts', rc_raw_pastry:'Pastry', rc_raw_onions:'Onions', rc_raw_mash:'Mash Potato Mix',
    rc_raw_cheese:'Cheese Block', rc_raw_crustyloaf:'Crusty Loaf', rc_raw_gravy:'Gravy',
    rc_raw_mushypeasmix:'Mushy Pea Mix', rc_raw_porkscratchings:'Pork Scratchings Mix',
    rc_raw_spongepudding:'Sponge Pudding Mix', rc_raw_toffeesauce:'Toffee Sauce', rc_raw_custard:'Custard', rc_raw_jam:'Jam',
};
function lbl(k) { return LABELS[k] || k.replace('rc_raw_','').replace('rc_','').replace(/_/g,' ').replace(/\b\w/g,c=>c.toUpperCase()); }
function qtyClass(q) { return q <= 0 ? 'low' : q < 5 ? 'mid' : 'ok'; }
function esc(s) { return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
function rpx() { return window.GetParentResourceName ? window.GetParentResourceName() : 'rpxpubjob'; }

window.addEventListener('message', e => {
    const d = e.data;
    if (d.action === 'openStock') {
        stockLevels   = d.stock   || {};
        kitchenLevels = d.kitchen || {};
        catalog       = d.catalog || {};
        bizBalance    = d.bizBalance || 0;
        xferQueue     = [];
        basket        = [];
        document.getElementById('stock-ui').classList.remove('hidden');
        renderStock(); renderKitchen(); renderXfer(); renderCatalog(); renderBasket();
        updateBizBalance();
    }
    if (d.action === 'closeStock') { document.getElementById('stock-ui').classList.add('hidden'); if (!d.fromESC) nuiPost('closeStock'); }
    if (d.action === 'stockUpdated') {
        stockLevels   = d.stock   || {};
        kitchenLevels = d.kitchen || {};
        renderStock(); renderKitchen();
    }
});

// ── Tabs ──────────────────────────────────────────────────────────────────────
function setTab(tab, el) {
    activeTab = tab;
    document.querySelectorAll('.sh-tab').forEach(b => b.classList.remove('active'));
    el.classList.add('active');
    document.getElementById('tab-transfer').classList.toggle('hidden', tab !== 'transfer');
    document.getElementById('tab-order').classList.toggle('hidden', tab !== 'order');
}

// ── Transfer Tab ──────────────────────────────────────────────────────────────
function renderStock() {
    const list  = document.getElementById('stock-list');
    const items = Object.entries(stockLevels);
    if (!items.length) { list.innerHTML = '<div class="list-empty">Stock room is empty</div>'; return; }
    list.innerHTML = items.map(([item, qty]) => `
        <div class="stock-item" onclick="addToXfer('${item}')">
            <div class="si-info">
                <div class="si-name">${esc(lbl(item))}</div>
                <div class="si-key">${esc(item)}</div>
            </div>
            <div class="si-qty ${qtyClass(qty)}">${qty}</div>
            <button class="si-add" onclick="event.stopPropagation();addToXfer('${item}')">+</button>
        </div>`).join('');
}

function renderKitchen() {
    const list  = document.getElementById('kitchen-list');
    const items = Object.entries(kitchenLevels);
    if (!items.length) { list.innerHTML = '<div class="list-empty">Kitchen is empty</div>'; return; }
    list.innerHTML = items.map(([item, qty]) => `
        <div class="stock-item" style="cursor:default;">
            <div class="si-info">
                <div class="si-name">${esc(lbl(item))}</div>
                <div class="si-key">${esc(item)}</div>
            </div>
            <div class="si-qty ${qtyClass(qty)}">${qty}</div>
        </div>`).join('');
}

function addToXfer(item) {
    const ex = xferQueue.find(t => t.item === item);
    if (ex) ex.qty++;
    else xferQueue.push({ item, qty: 1 });
    renderXfer();
}

function changeXferQty(item, delta) {
    const ex = xferQueue.find(t => t.item === item);
    if (!ex) return;
    ex.qty = Math.max(0, ex.qty + delta);
    if (ex.qty === 0) xferQueue = xferQueue.filter(t => t.item !== item);
    renderXfer();
}

function renderXfer() {
    const list = document.getElementById('xfer-list');
    const btn  = document.getElementById('xfer-btn');
    if (!xferQueue.length) {
        list.innerHTML = `<div class="xfer-empty"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#555" stroke-width="1.5"><path d="M5 12h14M12 5l7 7-7 7"/></svg><div>Add items from Stock Room</div></div>`;
        btn.disabled = true; btn.textContent = 'Transfer to Kitchen';
        return;
    }
    list.innerHTML = xferQueue.map(t => `
        <div class="xfer-item">
            <div class="xi-name">${esc(lbl(t.item))}</div>
            <div class="xi-qty">
                <button class="xq" onclick="changeXferQty('${t.item}',-1)">−</button>
                <div class="xqn">${t.qty}</div>
                <button class="xq" onclick="changeXferQty('${t.item}',1)">+</button>
            </div>
            <button class="xi-rm" onclick="changeXferQty('${t.item}',-999)">×</button>
        </div>`).join('');
    const total = xferQueue.reduce((s,t)=>s+t.qty,0);
    btn.disabled = false;
    btn.textContent = `Transfer ${total} items →`;
}

function doTransfer() {
    if (!xferQueue.length) return;
    const btn = document.getElementById('xfer-btn');
    btn.disabled = true; btn.textContent = 'Transferring…';
    nuiFetch('transferStock', { items: xferQueue }).then(res => { if(res.ok){xferQueue=[];renderXfer();}else{btn.disabled=false;} }).catch(()=>{btn.disabled=false;});
}

// ── Supply Order Tab ──────────────────────────────────────────────────────────
function renderCatalog() {
    const list = document.getElementById('catalog-list');
    const entries = Object.entries(catalog);
    if (!entries.length) { list.innerHTML = '<div class="list-empty" style="grid-column:span 2">Catalog not available — manager access required</div>'; return; }
    list.innerHTML = entries.map(([item, info]) => `
        <div class="cat-card">
            <div class="cc-name">${esc(info.label || lbl(item))}</div>
            <div class="cc-price">$${info.price} / unit</div>
            <div class="cc-max">Max ${info.maxPerOrder} per order</div>
            <button class="cc-add" onclick="addToBasket('${item}',${info.price},${info.maxPerOrder},'${esc(info.label||lbl(item))}')">+ Add to Order</button>
        </div>`).join('');
}

function addToBasket(item, price, maxQty, label) {
    const ex = basket.find(b => b.item === item);
    if (ex) { ex.qty = Math.min(ex.qty + 1, maxQty); }
    else basket.push({ item, price, maxQty, label, qty: 1 });
    renderBasket();
}

function changeBasketQty(item, delta) {
    const ex = basket.find(b => b.item === item);
    if (!ex) return;
    ex.qty = Math.max(0, Math.min(ex.qty + delta, ex.maxQty));
    if (ex.qty === 0) basket = basket.filter(b => b.item !== item);
    renderBasket();
}

function renderBasket() {
    const list  = document.getElementById('basket-list');
    const btn   = document.getElementById('order-btn');
    const total = basket.reduce((s,b)=>s+b.price*b.qty, 0);
    document.getElementById('order-total').textContent = '$' + total;
    if (!basket.length) {
        list.innerHTML = `<div class="xfer-empty"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#555" stroke-width="1.5"><path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"/><line x1="3" y1="6" x2="21" y2="6"/><path d="M16 10a4 4 0 0 1-8 0"/></svg><div>Add items from the catalog</div></div>`;
        btn.disabled = true; btn.textContent = 'Place Supply Order';
        return;
    }
    list.innerHTML = basket.map(b => `
        <div class="basket-item">
            <div class="bi-name">${esc(b.label)}</div>
            <div class="xi-qty">
                <button class="xq" onclick="changeBasketQty('${b.item}',-1)">−</button>
                <div class="xqn">${b.qty}</div>
                <button class="xq" onclick="changeBasketQty('${b.item}',1)">+</button>
            </div>
            <div class="bi-price">$${b.price*b.qty}</div>
            <button class="xi-rm" onclick="changeBasketQty('${b.item}',-999)">×</button>
        </div>`).join('');
    btn.disabled = total > bizBalance;
    btn.textContent = total > bizBalance ? `Insufficient funds ($${total} needed)` : `Place Order — $${total}`;
}

function updateBizBalance() {
    document.getElementById('biz-balance').textContent = '$' + bizBalance;
}

function placeSupplyOrder() {
    if (!basket.length) return;
    const btn = document.getElementById('order-btn');
    btn.disabled = true; btn.textContent = 'Placing order…';
    nuiFetch('placeSupplyOrder', { items: basket.map(b=>({item:b.item,qty:b.qty})) }).then(res => {
        if (res.ok) { basket=[]; renderBasket(); nuiPost('refreshStock'); }
        else { btn.disabled=false; btn.textContent='Place Supply Order'; }
    }).catch(()=>{ btn.disabled=false; btn.textContent='Place Supply Order'; });
}

function closeStock() {
    nuiPost('closeStock');
    document.getElementById('stock-ui').classList.add('hidden');
}
