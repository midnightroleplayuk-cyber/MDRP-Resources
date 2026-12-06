// rpxcluckinjob — Staff POS Terminal JS

let menuData     = {};
let orderItems   = [];
let payMethod    = 'cash';
let customerSrc  = null;
let customerName = 'Walk-in Customer';
let currentCat   = 'all';
let searchQuery  = '';
let selectedQty  = 1;
let priceManagerData = {};

// Category accent colors — used for the price badge + name bar on each card,
// and the sidebar pills.
const CAT_COLORS = {
    combos:  '#5c3a06',
    mains:   '#a3341f',
    chicken: '#0f6e56',
    sides:   '#ba7517',
    desserts:'#7a3b8f',
    drinks:  '#534ab7',
    shakes:  '#c23a7a',
};
function catColor(cat) { return CAT_COLORS[cat] || '#555'; }

// Called when staff types a player server ID
function updateCustomerId(val) {
    const id  = parseInt(val);
    const nameEl = document.getElementById('cust-id-name');
    if (!val || isNaN(id) || id <= 0) {
        customerSrc  = null;
        customerName = 'Walk-in Customer';
        if (nameEl) nameEl.textContent = 'Walk-in';
        return;
    }
    customerSrc = id;
    nuiFetch('getPlayerName', { src: id }).then(res => {
        customerName = res.name || ('Player ' + id);
        if (nameEl) nameEl.textContent = customerName;
    }).catch(() => {
        customerName = 'Player ' + id;
        if (nameEl) nameEl.textContent = customerName;
    });
}

const FALLBACK = {
    chickenburger:           { key:'chickenburger', imgKey:'cb_chickenburger',           name:'Chicken Burger',            desc:'Crispy fried chicken fillet, lettuce & tomato in a toasted bun', price:9,  cat:'mains',   emoji:'🍔' },
    spicychickenburger:      { key:'spicychickenburger', imgKey:'cb_spicychickenburger',       name:'Spicy Chicken Burger',       desc:'Crispy fried chicken fillet with spicy sauce & lettuce',         price:9,  cat:'mains',   emoji:'🍔' },
    doublechickenburger:     { key:'doublechickenburger', imgKey:'cb_doublechickenburger',      name:'Double Chicken Burger',      desc:'Two crispy fried fillets, cheese, lettuce & tomato',             price:12, cat:'mains',   emoji:'🍔' },
    chickenwrap:             { key:'chickenwrap', imgKey:'cb_chickenwrap',              name:'Chicken Wrap',               desc:'Crispy chicken fillet & lettuce wrapped in a soft tortilla',     price:8,  cat:'mains',   emoji:'🌯' },
    spicywrap:               { key:'spicywrap', imgKey:'cb_spicywrap',                name:'Spicy Wrap',                 desc:'Crispy chicken fillet with spicy sauce in a soft tortilla',      price:8,  cat:'mains',   emoji:'🌯' },
    nuggets:                 { key:'nuggets', imgKey:'cb_nuggets',                  name:'Chicken Nuggets',            desc:'Bite-sized crispy fried chicken nuggets (6pc)',                  price:6,  cat:'chicken', emoji:'🍗' },
    strips:                  { key:'strips', imgKey:'cb_strips',                   name:'Chicken Strips',             desc:'Crispy fried chicken strips',                                     price:7,  cat:'chicken', emoji:'🍗' },
    hotwings:                { key:'hotwings', imgKey:'cb_hotwings',                 name:'Hot Wings',                  desc:'Spicy fried chicken wings',                                       price:7,  cat:'chicken', emoji:'🍗' },
    popcornchicken:          { key:'popcornchicken', imgKey:'cb_popcornchicken',           name:'Popcorn Chicken',            desc:'Bite-sized crispy popcorn chicken',                               price:6,  cat:'chicken', emoji:'🍗' },
    bucket:                  { key:'bucket', imgKey:'cb_bucket',                   name:'Chicken Bucket',             desc:'A bucket of nuggets, strips, wings & popcorn chicken',           price:18, cat:'chicken', emoji:'🪣' },
    fries:                   { key:'fries', imgKey:'cb_fries',                    name:'Regular Fries',              desc:'Crispy golden fries',                                             price:3,  cat:'sides',   emoji:'🍟' },
    largefries:              { key:'largefries', imgKey:'cb_largefries',               name:'Large Fries',                desc:'An extra big portion of crispy fries',                            price:4,  cat:'sides',   emoji:'🍟' },
    curlyfries:              { key:'curlyfries', imgKey:'cb_curlyfries',               name:'Curly Fries',                 desc:'Seasoned crispy curly fries',                                     price:4,  cat:'sides',   emoji:'🍟' },
    loadedfries:             { key:'loadedfries', imgKey:'cb_loadedfries',              name:'Loaded Fries',                desc:'Fries topped with melted cheese',                                 price:6,  cat:'sides',   emoji:'🧀' },
    onionrings:              { key:'onionrings', imgKey:'cb_onionrings',               name:'Onion Rings',                  desc:'Crispy battered onion rings',                                     price:4,  cat:'sides',   emoji:'🧅' },
    mozzsticks:              { key:'mozzsticks', imgKey:'cb_mozzsticks',               name:'Mozzarella Sticks',            desc:'Golden fried mozzarella sticks',                                  price:5,  cat:'sides',   emoji:'🧀' },
    coleslaw:                { key:'coleslaw', imgKey:'cb_coleslaw',                 name:'Coleslaw',                      desc:'Fresh creamy coleslaw',                                           price:3,  cat:'sides',   emoji:'🥗' },
    corn:                    { key:'corn', imgKey:'cb_corn',                     name:'Corn on the Cob',               desc:'Buttered corn on the cob',                                        price:3,  cat:'sides',   emoji:'🌽' },
    chocsundae:              { key:'chocsundae', imgKey:'cb_chocsundae',               name:'Chocolate Sundae',              desc:'Soft-serve ice cream with chocolate syrup',                       price:4,  cat:'desserts',emoji:'🍨' },
    vanillasundae:           { key:'vanillasundae', imgKey:'cb_vanillasundae',            name:'Vanilla Sundae',                desc:'Soft-serve ice cream with vanilla syrup',                         price:4,  cat:'desserts',emoji:'🍨' },
    strawsundae:             { key:'strawsundae', imgKey:'cb_strawsundae',              name:'Strawberry Sundae',             desc:'Soft-serve ice cream with strawberry syrup',                      price:4,  cat:'desserts',emoji:'🍨' },
    brownie:                 { key:'brownie', imgKey:'cb_brownie',                  name:'Chocolate Brownie',             desc:'Warm rich chocolate brownie',                                     price:4,  cat:'desserts',emoji:'🍫' },
    applepie:                { key:'applepie', imgKey:'cb_applepie',                 name:'Apple Pie',                     desc:'Warm apple pie in flaky pastry',                                  price:4,  cat:'desserts',emoji:'🥧' },
    cookie:                  { key:'cookie', imgKey:'cb_cookie',                   name:'Chocolate Cookie',              desc:'Freshly baked chocolate chip cookie',                             price:3,  cat:'desserts',emoji:'🍪' },
    donut:                   { key:'donut', imgKey:'cb_donut',                    name:'Donut',                         desc:'Glazed ring donut',                                               price:3,  cat:'desserts',emoji:'🍩' },
    cola:                    { key:'cola', imgKey:'cb_cola',                     name:'Cola',                          desc:'Ice cold cola',                                                   price:3,  cat:'drinks',  emoji:'🥤' },
    dietcola:                { key:'dietcola', imgKey:'cb_dietcola',                 name:'Diet Cola',                     desc:'Ice cold diet cola',                                              price:3,  cat:'drinks',  emoji:'🥤' },
    orangepop:               { key:'orangepop', imgKey:'cb_orangepop',                name:'Orange Pop',                    desc:'Fizzy orange soda',                                               price:3,  cat:'drinks',  emoji:'🥤' },
    lemonlime:               { key:'lemonlime', imgKey:'cb_lemonlime',                name:'Lemon Lime',                    desc:'Crisp fizzy lemon-lime soda',                                     price:3,  cat:'drinks',  emoji:'🥤' },
    cherrysoda:              { key:'cherrysoda', imgKey:'cb_cherrysoda',               name:'Cherry Soda',                   desc:'Sweet fizzy cherry soda',                                         price:3,  cat:'drinks',  emoji:'🥤' },
    rootbeer:                { key:'rootbeer', imgKey:'cb_rootbeer',                 name:'Root Beer',                     desc:'Classic fizzy root beer',                                         price:3,  cat:'drinks',  emoji:'🥤' },
    lemonade:                { key:'lemonade', imgKey:'cb_lemonade',                 name:'Lemonade',                      desc:'Freshly poured lemonade',                                         price:3,  cat:'drinks',  emoji:'🥤' },
    icedtea:                 { key:'icedtea', imgKey:'cb_icedtea',                  name:'Iced Tea',                      desc:'Chilled sweet iced tea',                                          price:3,  cat:'drinks',  emoji:'🧊' },
    orangejuice:             { key:'orangejuice', imgKey:'cb_orangejuice',              name:'Orange Juice',                  desc:'Fresh squeezed orange juice',                                     price:3,  cat:'drinks',  emoji:'🧃' },
    applejuice:              { key:'applejuice', imgKey:'cb_applejuice',               name:'Apple Juice',                   desc:'Fresh apple juice',                                               price:3,  cat:'drinks',  emoji:'🧃' },
    water:                   { key:'water', imgKey:'cb_water',                    name:'Bottled Water',                 desc:'Ice cold bottled water',                                          price:2,  cat:'drinks',  emoji:'💧' },
    chocshake:               { key:'chocshake', imgKey:'cb_chocshake',                name:'Chocolate Milkshake',           desc:'Thick creamy chocolate milkshake',                                price:5,  cat:'shakes',  emoji:'🥤' },
    vanillashake:            { key:'vanillashake', imgKey:'cb_vanillashake',             name:'Vanilla Milkshake',             desc:'Thick creamy vanilla milkshake',                                  price:5,  cat:'shakes',  emoji:'🥤' },
    strawshake:              { key:'strawshake', imgKey:'cb_strawshake',               name:'Strawberry Milkshake',          desc:'Thick creamy strawberry milkshake',                               price:5,  cat:'shakes',  emoji:'🥤' },
    coffee:                  { key:'coffee', imgKey:'cb_coffee',                   name:'Coffee',                        desc:'Freshly brewed coffee',                                           price:2,  cat:'drinks',  emoji:'☕' },
    tea:                     { key:'tea', imgKey:'cb_tea',                      name:'Tea',                           desc:'Classic tea with milk',                                           price:2,  cat:'drinks',  emoji:'☕' },
    hotchoc:                 { key:'hotchoc', imgKey:'cb_hotchoc',                  name:'Hot Chocolate',                 desc:'Creamy hot chocolate',                                            price:3,  cat:'drinks',  emoji:'☕' },
    chickenburgermeal:       { key:'chickenburgermeal', imgKey:'cb_chickenburgermeal',        name:'Chicken Burger Meal',           desc:'Chicken Burger, fries & your choice of drink',                    price:13, cat:'combos',  emoji:'🍽️' },
    spicychickenburgermeal:  { key:'spicychickenburgermeal', imgKey:'cb_spicychickenburgermeal',   name:'Spicy Chicken Burger Meal',      desc:'Spicy Chicken Burger, fries & your choice of drink',              price:13, cat:'combos',  emoji:'🍽️' },
    doublechickenburgermeal: { key:'doublechickenburgermeal', imgKey:'cb_doublechickenburgermeal',  name:'Double Chicken Burger Meal',     desc:'Double Chicken Burger, fries & your choice of drink',             price:16, cat:'combos',  emoji:'🍽️' },
    chickenwrapmeal:         { key:'chickenwrapmeal', imgKey:'cb_chickenwrapmeal',          name:'Chicken Wrap Meal',              desc:'Chicken Wrap, fries & your choice of drink',                      price:12, cat:'combos',  emoji:'🍽️' },
    spicywrapmeal:           { key:'spicywrapmeal', imgKey:'cb_spicywrapmeal',            name:'Spicy Wrap Meal',                desc:'Spicy Wrap, fries & your choice of drink',                        price:12, cat:'combos',  emoji:'🍽️' },
    bucketmeal:              { key:'bucketmeal', imgKey:'cb_bucketmeal',               name:'Bucket Meal',                    desc:'Chicken Bucket, fries & your choice of drink',                    price:21, cat:'combos',  emoji:'🍽️' },
    hotwingsmeal:            { key:'hotwingsmeal', imgKey:'cb_hotwingsmeal',             name:'Hot Wings Meal',                 desc:'Hot Wings, fries & your choice of drink',                         price:11, cat:'combos',  emoji:'🍽️' },
    stripsmeal:              { key:'stripsmeal', imgKey:'cb_stripsmeal',               name:'Chicken Strips Meal',            desc:'Chicken Strips, fries & your choice of drink',                    price:11, cat:'combos',  emoji:'🍽️' },
    nuggetsmeal:             { key:'nuggetsmeal', imgKey:'cb_nuggetsmeal',              name:'Nuggets Meal',                   desc:'Chicken Nuggets, fries & your choice of drink',                   price:10, cat:'combos',  emoji:'🍽️' },
};

// ─── NUI Messages ─────────────────────────────────────────────────────────────

window.addEventListener('message', (e) => {
    const d = e.data;
    if (d.action === 'openPOS') {
        const serverMenu = d.menu || {};
        menuData = {};
        const base = Object.keys(serverMenu).length ? serverMenu : FALLBACK;
        Object.entries(base).forEach(([k, v]) => {
            menuData[k] = Object.assign({}, FALLBACK[k] || {}, v);
        });
        customerSrc  = d.customerSrc || null;
        customerName = d.customerName || 'Walk-in Customer';
        const idInput  = document.getElementById('cust-id-input');
        const nameEl   = document.getElementById('cust-id-name');
        const legacyEl = document.getElementById('customer-name');
        if (idInput) { idInput.value = customerSrc || ''; }
        if (nameEl)  { nameEl.textContent = customerSrc ? customerName : 'Walk-in'; }
        if (legacyEl){ legacyEl.textContent = customerSrc ? customerName : 'Walk-in'; }
        document.getElementById('pos').classList.remove('hidden');
        const mgrBtn = document.getElementById('btn-manage-prices');
        if (mgrBtn) mgrBtn.classList.toggle('hidden', !d.isManager);
        orderItems = [];
        payMethod  = 'cash';
        selectedQty = 1;
        renderMenu();
        renderOrder();
        startClock();
    } else if (d.action === 'closePOS') {
        document.getElementById('pos').classList.add('hidden');
    } else if (d.action === 'orderSuccess') {
        showToast('Order placed — #' + (d.orderNum || ''));
        orderItems = [];
        renderOrder();
        setTimeout(() => {
            document.getElementById('pos').classList.add('hidden');
        }, 1800);
    } else if (d.action === 'orderFailed') {
        showToast(d.reason || 'Payment failed');
        renderOrder();
    } else if (d.action === 'priceManageList') {
        priceManagerData = d.list || {};
        renderPriceManager();
    } else if (d.action === 'priceUpdateResult') {
        if (d.ok) {
            showToast('Price updated');
            if (menuData[d.key]) menuData[d.key].price = d.price;
            if (FALLBACK[d.key]) FALLBACK[d.key].price = d.price;
            if (priceManagerData[d.key]) {
                priceManagerData[d.key].price = d.price;
                priceManagerData[d.key].overridden = true;
            }
            renderMenu();
            renderOrder();
            renderPriceManager();
        } else {
            showToast(d.reason || 'Failed to update price');
        }
    }
});

// ─── Menu Rendering ───────────────────────────────────────────────────────────

function renderMenu() {
    const menu   = Object.keys(menuData).length ? menuData : FALLBACK;
    const grid   = document.getElementById('menu-grid');
    const q      = searchQuery.toLowerCase();

    const filtered = Object.values(menu).filter(item => {
        const matchCat  = currentCat === 'all' || item.cat === currentCat;
        const matchSearch = !q || item.name.toLowerCase().includes(q) || (item.desc || '').toLowerCase().includes(q);
        return matchCat && matchSearch;
    });

    if (!filtered.length) {
        grid.innerHTML = `<div style="grid-column:1/-1;text-align:center;padding:30px;color:#aaa;font-size:11px;font-weight:600;">No items found</div>`;
        return;
    }

    grid.innerHTML = filtered.map(item => {
        const imgSrc = item.img
            || (item.imgKey && typeof IMGS !== 'undefined' && IMGS[item.imgKey] ? IMGS[item.imgKey] : null);
        const color = catColor(item.cat);
        const imgTag = imgSrc
            ? `<img src="${imgSrc}" alt="${item.name}"/>`
            : `<div class="mc-emoji">${item.emoji || '🍽️'}</div>`;
        return `<div class="menu-card" onclick="addItem('${item.key}')">
            <div class="mc-photo">
                ${imgTag}
                <div class="mc-badge" style="background:${color};">£${item.price.toFixed(2)}</div>
            </div>
            <div class="mc-name" style="background:${color};">${item.name}</div>
        </div>`;
    }).join('');
}

function setCat(cat, el) {
    currentCat = cat;
    document.querySelectorAll('.cat-pill').forEach(b => b.classList.remove('active'));
    el.classList.add('active');
    renderMenu();
}

function filterMenu(q) {
    searchQuery = q;
    renderMenu();
}

function setQty(n, el) {
    selectedQty = n;
    document.querySelectorAll('.qty-pill').forEach(b => b.classList.remove('active'));
    el.classList.add('active');
}

// ─── Order Management ─────────────────────────────────────────────────────────

function addItem(key) {
    const menu = Object.keys(menuData).length ? menuData : FALLBACK;
    const item = menu[key];
    if (!item) return;
    const qty = selectedQty || 1;
    const ex = orderItems.find(i => i.key === key);
    if (ex) ex.qty += qty;
    else orderItems.push({ ...item, qty });
    renderOrder();
    showToast(item.name + ' x' + qty + ' added');
    // Reset quick-qty back to 1 after use, like a real till
    if (selectedQty !== 1) {
        selectedQty = 1;
        document.querySelectorAll('.qty-pill').forEach(b => b.classList.toggle('active', b.dataset.qty === '1'));
    }
}

function changeQty(key, delta) {
    const i = orderItems.find(x => x.key === key);
    if (!i) return;
    i.qty += delta;
    if (i.qty <= 0) orderItems = orderItems.filter(x => x.key !== key);
    renderOrder();
}

function removeItem(key) {
    orderItems = orderItems.filter(x => x.key !== key);
    renderOrder();
}

function clearOrder() {
    orderItems = [];
    renderOrder();
}

const sub  = () => orderItems.reduce((s, i) => s + i.price * i.qty, 0);
const tax  = () => parseFloat((sub() * 0.08).toFixed(2));
const tot  = () => parseFloat((sub() + tax()).toFixed(2));
const fmt  = n  => '£' + n.toFixed(2);
const cnt  = () => orderItems.reduce((s, i) => s + i.qty, 0);

function renderOrder() {
    const list = document.getElementById('order-list');
    const n    = cnt();
    const orderNumEl = document.getElementById('tb-order-num');
    if (orderNumEl) orderNumEl.textContent = n + ' item' + (n !== 1 ? 's' : '');

    if (!orderItems.length) {
        list.innerHTML = `<div class="order-empty">
            <svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="#ccc" stroke-width="1.5"><path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"/><line x1="3" y1="6" x2="21" y2="6"/><path d="M16 10a4 4 0 0 1-8 0"/></svg>
            <div class="oe-title">No items added</div>
            <div class="oe-sub">Tap items from the menu to add</div>
        </div>`;
    } else {
        list.innerHTML = orderItems.map(i => {
            const imgSrc = i.imgKey && typeof IMGS !== 'undefined' && IMGS[i.imgKey] ? IMGS[i.imgKey] : null;
            const imgTag = imgSrc
                ? `<img class="oi-img" src="${imgSrc}" alt="${i.name}"/>`
                : `<div class="oi-img oi-img-emoji">${i.emoji || '🍽️'}</div>`;
            const color = catColor(i.cat);
            return `<div class="order-item">
                ${imgTag}
                <div class="oi-info">
                    <div class="oi-name" style="color:${color};">${i.name}</div>
                    <div class="oi-sub-row">
                        <span>${i.qty} x ${fmt(i.price)}</span>
                        <span>${fmt(i.price * i.qty)}</span>
                    </div>
                </div>
                <div class="oi-controls">
                    <button class="oi-qb" onclick="changeQty('${i.key}',-1)">−</button>
                    <button class="oi-qb" onclick="changeQty('${i.key}',1)">+</button>
                    <button class="oi-rm" onclick="removeItem('${i.key}')">×</button>
                </div>
            </div>`;
        }).join('');
    }

    document.getElementById('tot-sub').textContent   = fmt(sub());
    document.getElementById('tot-tax').textContent   = fmt(tax());
    document.getElementById('tot-total').textContent = fmt(tot());

    const cashBtn = document.getElementById('pay-cash');
    const cardBtn = document.getElementById('pay-bank');
    const disabled = orderItems.length === 0;
    cashBtn.disabled = disabled;
    cardBtn.disabled = disabled;

    const abPay = document.getElementById('ab-pay-total');
    if (abPay) abPay.lastChild.textContent = orderItems.length ? ('Pay ' + fmt(tot())) : 'Pay';
}

// ─── Payment ──────────────────────────────────────────────────────────────────

function chargeWith(method) {
    if (!orderItems.length) return;
    payMethod = method;
    placeOrder();
}

function placeOrder() {
    if (!orderItems.length) return;
    const cashBtn = document.getElementById('pay-cash');
    const cardBtn = document.getElementById('pay-bank');
    cashBtn.disabled = true;
    cardBtn.disabled = true;
    const chargingBtn = payMethod === 'cash' ? cashBtn : cardBtn;
    const originalHTML = chargingBtn.innerHTML;
    chargingBtn.innerHTML = 'Processing...';

    nuiFetch('staffBill', {
        customerSrc: customerSrc,
        items: orderItems.map(i => ({ key: i.key, qty: i.qty })),
        payment: payMethod,
    }).then(res => {
        if (res.ok) {
            showToast('Order placed — #' + (res.orderNum || ''));
            orderItems = []; renderOrder();
            setTimeout(() => { nuiPost('closePOS'); document.getElementById('pos').classList.add('hidden'); }, 2000);
        } else {
            chargingBtn.innerHTML = originalHTML;
            renderOrder();
            showToast(res.reason || 'Failed');
        }
    }).catch(() => {
        chargingBtn.innerHTML = originalHTML;
        renderOrder();
    });
}

function closePos() {
    document.getElementById('pos').classList.add('hidden');
    window.parent.postMessage({ action: 'closePOS', fromESC: false }, '*');
    nuiPost('closePOS');
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

function startClock() {
    function tick() {
        const t = new Date().toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' });
        const el = document.getElementById('pbb-time');
        if (el) el.textContent = t;
    }
    tick(); setInterval(tick, 30000);
}

let toastT = null;
function showToast(msg) {
    clearTimeout(toastT);
    let t = document.getElementById('pos-toast');
    if (!t) {
        t = document.createElement('div');
        t.id = 'pos-toast';
        t.className = 'pos-toast';
        document.body.appendChild(t);
    }
    t.textContent = msg;
    t.classList.add('on');
    toastT = setTimeout(() => t.classList.remove('on'), 2200);
}

function getResName() {
    return (typeof window.GetParentResourceName === 'function')
        ? window.GetParentResourceName()
        : 'rpxcluckinjob';
}

// ─── Manager: price editor ─────────────────────────────────────────────────

const CAT_ORDER  = ['combos', 'mains', 'chicken', 'sides', 'desserts', 'drinks', 'shakes'];
const CAT_LABELS = { combos:'Combos', mains:'Burgers & Wraps', chicken:'Chicken', sides:'Sides', desserts:'Desserts', drinks:'Drinks', shakes:'Shakes' };

function openPriceManager() {
    document.getElementById('price-mgr-overlay').classList.remove('hidden');
    document.getElementById('price-mgr-list').innerHTML =
        `<div style="text-align:center;padding:30px;color:#aaa;font-size:11px;">Loading...</div>`;
    nuiPost('getPriceManageList');
}

function closePriceManager() {
    document.getElementById('price-mgr-overlay').classList.add('hidden');
}

function renderPriceManager() {
    const list = document.getElementById('price-mgr-list');
    const items = Object.values(priceManagerData);
    if (!items.length) {
        list.innerHTML = `<div style="text-align:center;padding:30px;color:#aaa;font-size:11px;">Loading...</div>`;
        return;
    }

    let html = '';
    CAT_ORDER.forEach(cat => {
        const inCat = items.filter(i => i.cat === cat).sort((a,b) => a.name.localeCompare(b.name));
        if (!inCat.length) return;
        html += `<div class="price-mgr-cat">${CAT_LABELS[cat] || cat}</div>`;
        html += inCat.map(i => `
            <div class="price-mgr-row">
                <div class="pmr-name">${i.name}</div>
                <div class="pmr-default">default £${i.defaultPrice.toFixed(2)}</div>
                <div class="pmr-input-wrap">
                    <span class="pmr-currency">£</span>
                    <input class="pmr-input ${i.overridden ? 'overridden' : ''}" type="number" step="0.01" min="0" max="9999"
                        id="pmr-input-${i.key}" value="${i.price.toFixed(2)}"
                        onkeydown="if(event.key==='Enter') savePrice('${i.key}')"/>
                </div>
                <button class="pmr-save" onclick="savePrice('${i.key}')" aria-label="Save">
                    <svg width="11" height="11" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="3"><polyline points="20 6 9 17 4 12"/></svg>
                </button>
                <button class="pmr-reset" onclick="resetPrice('${i.key}')" ${i.overridden ? '' : 'disabled'} aria-label="Reset to default">
                    <svg width="11" height="11" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="1 4 1 10 7 10"/><path d="M3.51 15a9 9 0 1 0 2.13-9.36L1 10"/></svg>
                </button>
            </div>
        `).join('');
    });
    list.innerHTML = html;
}

function savePrice(key) {
    const input = document.getElementById('pmr-input-' + key);
    if (!input) return;
    const price = parseFloat(input.value);
    if (isNaN(price) || price < 0) { showToast('Enter a valid price'); return; }
    nuiPost('setItemPrice', { key, price });
}

function resetPrice(key) {
    nuiPost('resetItemPrice', { key });
}
