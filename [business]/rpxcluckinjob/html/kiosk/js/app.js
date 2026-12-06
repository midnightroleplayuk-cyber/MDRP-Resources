// rpxcluckinjob — Kiosk NUI App v2.2
// Images are pre-embedded in images.js as the IMGS object

let menuData   = {};
let currentCat = 'all';

// ─── Apply all images immediately when page loads ────────────────────────────
// This runs before any NUI message so the hero background is always set

function applyImages() {
    if (typeof IMGS === 'undefined') return;

    // Hero background
    const heroBg = document.getElementById('hero-bg');
    if (heroBg && IMGS.cb_hero_spread) {
        heroBg.src = IMGS.cb_hero_spread;
        heroBg.style.display = 'block';
    }

    // Promo banner
    const promoImg = document.getElementById('promo-img');
    if (promoImg && IMGS.cb_bucket) promoImg.src = IMGS.cb_bucket;

    // Sidebar category icons — emoji fallback is used when no image is embedded
    const sbMap = {
        'sb-meals':   IMGS.cb_chickenburgermeal || IMGS.cb_chickenburger,
        'sb-mains':   IMGS.cb_chickenburger,
        'sb-sides':   IMGS.cb_fries,
        'sb-desserts':IMGS.cb_brownie,
        'sb-chicken': IMGS.cb_strips,
    };
    Object.entries(sbMap).forEach(([id, src]) => {
        const el = document.getElementById(id);
        if (el && src) el.src = src;
    });
}

// Run as soon as DOM is ready
document.addEventListener('DOMContentLoaded', applyImages);
// Also run immediately in case DOM is already ready
applyImages();

// ─── NUI Messages ─────────────────────────────────────────────────────────────

window.addEventListener('message', e => {
    const d = e.data;

    if (d.action === 'openKiosk') {
        menuData = d.menu || {};
        const overlay = document.getElementById('overlay');
        const panel   = document.getElementById('kiosk-panel');
        if (overlay) overlay.classList.remove('hidden');
        if (panel)   panel.classList.remove('hidden');
        buildMenu();
        applyImages();   // ensure images injected after open
        goHome();
        startClock();
    }

    if (d.action === 'closeKiosk') {
        const overlay = document.getElementById('overlay');
        const panel   = document.getElementById('kiosk-panel');
        if (overlay) overlay.classList.add('hidden');
        if (panel)   panel.classList.add('hidden');
        Cart.clear();
        // If ESC came from router, also tell Lua (in case router fetch didn't fire yet)
        if (!d.fromESC) nuiPost('closeKiosk');
    }

    if (d.action === 'orderPlaced') {
        const o = d.order || d;
        if (!o.orderNum && o.order_num) o.orderNum = o.order_num;
        if (typeof onOrderPlaced === 'function') onOrderPlaced(o);
        else showStatus(o);
    }
    if (d.action === 'paymentFailed') {
        if (typeof onPaymentFailed === 'function') onPaymentFailed(d.reason);
    }

    if (d.action === 'paymentFailed') {
        const btn = document.getElementById('confirm-btn');
        if (btn) { btn.disabled = false; btn.textContent = 'Confirm Payment'; }
    }

    if (d.action === 'orderStatusChanged') {
        if (d.data && window._currentOrderId && d.data.orderId === window._currentOrderId) {
            updateStatusSteps(d.data.newStatus);
        }
    }
});

// ─── Navigation ───────────────────────────────────────────────────────────────

function showView(id) {
    document.querySelectorAll('#kiosk-panel .view').forEach(v => v.classList.remove('active'));
    const v = document.getElementById(id);
    if (v) v.classList.add('active');
}

function goHome()    { showView('v-home'); }
function goMenu()    { showView('v-menu'); }
function goCart()    { Cart.renderList(); showView('v-cart'); }
function goPayment() {
    Cart.renderPaySummary();
    resetPayment();
    showView('v-payment');
}

function startOver() { Cart.clear(); goHome(); }

function closeKiosk() {
    nuiPost('closeKiosk');
}

function quickPay(m) {
    goPayment();
    setTimeout(() => pickMethod(m), 80);
}

// ─── Menu Build ───────────────────────────────────────────────────────────────

const CATS = ['combos', 'mains', 'chicken', 'sides', 'desserts', 'drinks', 'shakes'];
const CAT_LABELS = {
    combos:  'Combo Meals',
    mains:   'Burgers & Wraps',
    chicken: 'Fried Chicken',
    sides:   'Sides',
    desserts:'Desserts',
    drinks:  'Beverages',
    shakes:  'Milkshakes',
};
const CAT_BADGES = { combos: 'Best Value', mains: 'Popular' };

// Static menu — always shown even before server responds
// (no imgKey set: the UI falls back to the emoji below until real artwork is added to images.js)
const STATIC_MENU = {
    chickenburger:           { key:'chickenburger', imgKey:'cb_chickenburger',           name:'Chicken Burger',            desc:'Crispy fried chicken fillet, lettuce & tomato in a toasted bun', price:9,  cat:'mains',   emoji:'🍔' },
    spicychickenburger:      { key:'spicychickenburger', imgKey:'cb_spicychickenburger',       name:'Spicy Chicken Burger',       desc:'Crispy fried chicken fillet with spicy sauce & lettuce',         price:9,  cat:'mains',   emoji:'🍔' },
    doublechickenburger:     { key:'doublechickenburger', imgKey:'cb_doublechickenburger',      name:'Double Chicken Burger',      desc:'Two crispy fried fillets, cheese, lettuce & tomato',             price:12, cat:'mains',   emoji:'🍔' },
    chickenwrap:             { key:'chickenwrap', imgKey:'cb_chickenwrap',              name:'Chicken Wrap',               desc:'Crispy chicken fillet & lettuce wrapped in a soft tortilla',     price:8,  cat:'mains',   emoji:'🌯' },
    spicywrap:                { key:'spicywrap', imgKey:'cb_spicywrap',                name:'Spicy Wrap',                 desc:'Crispy chicken fillet with spicy sauce in a soft tortilla',      price:8,  cat:'mains',   emoji:'🌯' },
    nuggets:                  { key:'nuggets', imgKey:'cb_nuggets',                  name:'Chicken Nuggets',            desc:'Bite-sized crispy fried chicken nuggets (6pc)',                  price:6,  cat:'chicken', emoji:'🍗' },
    strips:                   { key:'strips', imgKey:'cb_strips',                   name:'Chicken Strips',             desc:'Crispy fried chicken strips',                                     price:7,  cat:'chicken', emoji:'🍗' },
    hotwings:                 { key:'hotwings', imgKey:'cb_hotwings',                 name:'Hot Wings',                  desc:'Spicy fried chicken wings',                                       price:7,  cat:'chicken', emoji:'🍗' },
    popcornchicken:           { key:'popcornchicken', imgKey:'cb_popcornchicken',           name:'Popcorn Chicken',            desc:'Bite-sized crispy popcorn chicken',                               price:6,  cat:'chicken', emoji:'🍗' },
    bucket:                   { key:'bucket', imgKey:'cb_bucket',                   name:'Chicken Bucket',             desc:'A bucket of nuggets, strips, wings & popcorn chicken',           price:18, cat:'chicken', emoji:'🪣' },
    fries:                     { key:'fries', imgKey:'cb_fries',                    name:'Regular Fries',              desc:'Crispy golden fries',                                             price:3,  cat:'sides',   emoji:'🍟' },
    largefries:                { key:'largefries', imgKey:'cb_largefries',               name:'Large Fries',                desc:'An extra big portion of crispy fries',                            price:4,  cat:'sides',   emoji:'🍟' },
    curlyfries:                 { key:'curlyfries', imgKey:'cb_curlyfries',               name:'Curly Fries',                 desc:'Seasoned crispy curly fries',                                     price:4,  cat:'sides',   emoji:'🍟' },
    loadedfries:                 { key:'loadedfries', imgKey:'cb_loadedfries',              name:'Loaded Fries',                desc:'Fries topped with melted cheese',                                 price:6,  cat:'sides',   emoji:'🧀' },
    onionrings:                   { key:'onionrings', imgKey:'cb_onionrings',               name:'Onion Rings',                  desc:'Crispy battered onion rings',                                     price:4,  cat:'sides',   emoji:'🧅' },
    mozzsticks:                    { key:'mozzsticks', imgKey:'cb_mozzsticks',               name:'Mozzarella Sticks',            desc:'Golden fried mozzarella sticks',                                  price:5,  cat:'sides',   emoji:'🧀' },
    coleslaw:                        { key:'coleslaw', imgKey:'cb_coleslaw',                 name:'Coleslaw',                      desc:'Fresh creamy coleslaw',                                           price:3,  cat:'sides',   emoji:'🥗' },
    corn:                              { key:'corn', imgKey:'cb_corn',                     name:'Corn on the Cob',               desc:'Buttered corn on the cob',                                        price:3,  cat:'sides',   emoji:'🌽' },
    chocsundae:                         { key:'chocsundae', imgKey:'cb_chocsundae',              name:'Chocolate Sundae',              desc:'Soft-serve ice cream with chocolate syrup',                       price:4,  cat:'desserts',emoji:'🍨' },
    vanillasundae:                       { key:'vanillasundae', imgKey:'cb_vanillasundae',           name:'Vanilla Sundae',                desc:'Soft-serve ice cream with vanilla syrup',                         price:4,  cat:'desserts',emoji:'🍨' },
    strawsundae:                          { key:'strawsundae', imgKey:'cb_strawsundae',             name:'Strawberry Sundae',             desc:'Soft-serve ice cream with strawberry syrup',                      price:4,  cat:'desserts',emoji:'🍨' },
    brownie:                               { key:'brownie', imgKey:'cb_brownie',                 name:'Chocolate Brownie',             desc:'Warm rich chocolate brownie',                                     price:4,  cat:'desserts',emoji:'🍫' },
    applepie:                               { key:'applepie', imgKey:'cb_applepie',                name:'Apple Pie',                     desc:'Warm apple pie in flaky pastry',                                  price:4,  cat:'desserts',emoji:'🥧' },
    cookie:                                   { key:'cookie', imgKey:'cb_cookie',                  name:'Chocolate Cookie',              desc:'Freshly baked chocolate chip cookie',                             price:3,  cat:'desserts',emoji:'🍪' },
    donut:                                     { key:'donut', imgKey:'cb_donut',                   name:'Donut',                         desc:'Glazed ring donut',                                               price:3,  cat:'desserts',emoji:'🍩' },
    cola:                                       { key:'cola', imgKey:'cb_cola',                    name:'Cola',                          desc:'Ice cold cola',                                                   price:3,  cat:'drinks',  emoji:'🥤' },
    dietcola:                                    { key:'dietcola', imgKey:'cb_dietcola',                name:'Diet Cola',                     desc:'Ice cold diet cola',                                              price:3,  cat:'drinks',  emoji:'🥤' },
    orangepop:                                    { key:'orangepop', imgKey:'cb_orangepop',               name:'Orange Pop',                    desc:'Fizzy orange soda',                                               price:3,  cat:'drinks',  emoji:'🥤' },
    lemonlime:                                     { key:'lemonlime', imgKey:'cb_lemonlime',               name:'Lemon Lime',                    desc:'Crisp fizzy lemon-lime soda',                                     price:3,  cat:'drinks',  emoji:'🥤' },
    cherrysoda:                                     { key:'cherrysoda', imgKey:'cb_cherrysoda',              name:'Cherry Soda',                   desc:'Sweet fizzy cherry soda',                                         price:3,  cat:'drinks',  emoji:'🥤' },
    rootbeer:                                        { key:'rootbeer', imgKey:'cb_rootbeer',                name:'Root Beer',                     desc:'Classic fizzy root beer',                                         price:3,  cat:'drinks',  emoji:'🥤' },
    lemonade:                                         { key:'lemonade', imgKey:'cb_lemonade',                name:'Lemonade',                      desc:'Freshly poured lemonade',                                         price:3,  cat:'drinks',  emoji:'🥤' },
    icedtea:                                           { key:'icedtea', imgKey:'cb_icedtea',                 name:'Iced Tea',                      desc:'Chilled sweet iced tea',                                          price:3,  cat:'drinks',  emoji:'🧊' },
    orangejuice:                                        { key:'orangejuice', imgKey:'cb_orangejuice',             name:'Orange Juice',                  desc:'Fresh squeezed orange juice',                                     price:3,  cat:'drinks',  emoji:'🧃' },
    applejuice:                                          { key:'applejuice', imgKey:'cb_applejuice',              name:'Apple Juice',                   desc:'Fresh apple juice',                                               price:3,  cat:'drinks',  emoji:'🧃' },
    water:                                                { key:'water', imgKey:'cb_water',                   name:'Bottled Water',                 desc:'Ice cold bottled water',                                          price:2,  cat:'drinks',  emoji:'💧' },
    chocshake:                                             { key:'chocshake', imgKey:'cb_chocshake',               name:'Chocolate Milkshake',           desc:'Thick creamy chocolate milkshake',                                price:5,  cat:'shakes',  emoji:'🥤' },
    vanillashake:                                           { key:'vanillashake', imgKey:'cb_vanillashake',            name:'Vanilla Milkshake',             desc:'Thick creamy vanilla milkshake',                                  price:5,  cat:'shakes',  emoji:'🥤' },
    strawshake:                                              { key:'strawshake', imgKey:'cb_strawshake',              name:'Strawberry Milkshake',          desc:'Thick creamy strawberry milkshake',                               price:5,  cat:'shakes',  emoji:'🥤' },
    coffee:                                                   { key:'coffee', imgKey:'cb_coffee',                  name:'Coffee',                        desc:'Freshly brewed coffee',                                           price:2,  cat:'drinks',  emoji:'☕' },
    tea:                                                       { key:'tea', imgKey:'cb_tea',                     name:'Tea',                           desc:'Classic tea with milk',                                           price:2,  cat:'drinks',  emoji:'☕' },
    hotchoc:                                                    { key:'hotchoc', imgKey:'cb_hotchoc',                 name:'Hot Chocolate',                 desc:'Creamy hot chocolate',                                            price:3,  cat:'drinks',  emoji:'☕' },
    chickenburgermeal:                                           { key:'chickenburgermeal', imgKey:'cb_chickenburgermeal',       name:'Chicken Burger Meal',           desc:'Chicken Burger, fries & your choice of drink',                   price:13, cat:'combos',  emoji:'🍽️' },
    spicychickenburgermeal:                                      { key:'spicychickenburgermeal', imgKey:'cb_spicychickenburgermeal',  name:'Spicy Chicken Burger Meal',      desc:'Spicy Chicken Burger, fries & your choice of drink',             price:13, cat:'combos',  emoji:'🍽️' },
    doublechickenburgermeal:                                     { key:'doublechickenburgermeal', imgKey:'cb_doublechickenburgermeal', name:'Double Chicken Burger Meal',     desc:'Double Chicken Burger, fries & your choice of drink',            price:16, cat:'combos',  emoji:'🍽️' },
    chickenwrapmeal:                                             { key:'chickenwrapmeal', imgKey:'cb_chickenwrapmeal',         name:'Chicken Wrap Meal',              desc:'Chicken Wrap, fries & your choice of drink',                     price:12, cat:'combos',  emoji:'🍽️' },
    spicywrapmeal:                                               { key:'spicywrapmeal', imgKey:'cb_spicywrapmeal',           name:'Spicy Wrap Meal',                desc:'Spicy Wrap, fries & your choice of drink',                       price:12, cat:'combos',  emoji:'🍽️' },
    bucketmeal:                                                  { key:'bucketmeal', imgKey:'cb_bucketmeal',              name:'Bucket Meal',                    desc:'Chicken Bucket, fries & your choice of drink',                   price:21, cat:'combos',  emoji:'🍽️' },
    hotwingsmeal:                                                { key:'hotwingsmeal', imgKey:'cb_hotwingsmeal',            name:'Hot Wings Meal',                 desc:'Hot Wings, fries & your choice of drink',                        price:11, cat:'combos',  emoji:'🍽️' },
    stripsmeal:                                                  { key:'stripsmeal', imgKey:'cb_stripsmeal',              name:'Chicken Strips Meal',            desc:'Chicken Strips, fries & your choice of drink',                   price:11, cat:'combos',  emoji:'🍽️' },
    nuggetsmeal:                                                 { key:'nuggetsmeal', imgKey:'cb_nuggetsmeal',             name:'Nuggets Meal',                   desc:'Chicken Nuggets, fries & your choice of drink',                  price:10, cat:'combos',  emoji:'🍽️' },
};

function getMenu() {
    const m = menuData;
    if (m && Object.keys(m).length > 0) {
        // Merge server prices/data with local image keys
        const merged = {};
        Object.entries(m).forEach(([k, v]) => {
            merged[k] = { ...STATIC_MENU[k], ...v, imgKey: STATIC_MENU[k] && STATIC_MENU[k].imgKey };
        });
        return merged;
    }
    return STATIC_MENU;
}

function buildMenu() {
    const menu = getMenu();
    const container = document.getElementById('menu-sections');
    if (!container) return;
    container.innerHTML = '';

    CATS.forEach(cat => {
        const items = Object.values(menu).filter(i => i.cat === cat);
        if (!items.length) return;
        const sec = document.createElement('div');
        sec.className = 'menu-section';
        sec.id = 'sec-' + cat;
        const badge = CAT_BADGES[cat] ? `<span class="sec-badge">${CAT_BADGES[cat]}</span>` : '';
        sec.innerHTML = `
            <div class="sec-hdr">
                <span class="sec-title">${CAT_LABELS[cat] || cat}</span>
                ${badge}
            </div>
            <div class="prod-grid" id="grid-${cat}">
                ${items.map(item => cardHTML(item)).join('')}
            </div>`;
        container.appendChild(sec);
    });
}

function cardHTML(item) {
    // Use embedded base64 image if available, else emoji fallback
    let imgContent;
    if (item.imgKey && typeof IMGS !== 'undefined' && IMGS[item.imgKey]) {
        imgContent = `<img src="${IMGS[item.imgKey]}" alt="${item.name}" style="width:100%;height:100%;object-fit:cover;border-radius:0;"/>`;
    } else {
        imgContent = `<div style="font-size:42px;display:flex;align-items:center;justify-content:center;height:100%;">${item.emoji || '🍔'}</div>`;
    }

    return `<div class="prod-card" onclick="Cart.add('${item.key}')">
        <div class="prod-img">${imgContent}</div>
        <div class="prod-body">
            <div class="prod-name">${item.name}</div>
            <div class="prod-cal">${item.desc || ''}</div>
            <div class="prod-price">£${Number(item.price).toFixed(2)}</div>
        </div>
        <button class="prod-add" onclick="event.stopPropagation();Cart.add('${item.key}')">+</button>
    </div>`;
}

// Called by cart.js on every change
function onCartUpdate(count, subtotal) {
    const show = count > 0;
    const badge  = document.getElementById('cart-badge');
    const cnt    = document.getElementById('cart-count');
    const price  = document.getElementById('cart-price');
    const bar    = document.getElementById('cart-bar');
    const strip  = document.getElementById('pay-strip');
    if (badge)  badge.textContent  = count;
    if (cnt)    cnt.textContent    = count + ' Item' + (count !== 1 ? 's' : '') + ' in Cart';
    if (price)  price.textContent  = '£' + subtotal.toFixed(2);
    if (bar)    bar.classList.toggle('hidden', !show);
    if (strip)  strip.classList.toggle('hidden', !show);
}

// ─── Sidebar Category ─────────────────────────────────────────────────────────

function sbCat(cat, el) {
    currentCat = cat;
    document.querySelectorAll('.sb-item').forEach(b => b.classList.remove('active'));
    if (el) el.classList.add('active');
    const titleEl = document.getElementById('cat-title');
    if (titleEl) titleEl.textContent = CAT_LABELS[cat] || cat;
    CATS.forEach(s => {
        const sec = document.getElementById('sec-' + s);
        if (sec) sec.style.display = (cat === 'all' || cat === s) ? '' : 'none';
    });
    const target = document.getElementById('sec-' + cat);
    const scroll = document.getElementById('scroll-area');
    if (target && scroll) scroll.scrollTop = target.offsetTop - 10;
}

// ─── Order Status ─────────────────────────────────────────────────────────────

let etaTimer = null;
let etaSecs  = 0;

function showStatus(order) {
    Cart.clear();
    const t   = new Date().toLocaleTimeString('en-US', { hour:'numeric', minute:'2-digit' });
    const num = '#' + (order.orderNum || order.order_num || '?');

    const setEl = (id, val) => { const e = document.getElementById(id); if(e) e.textContent = val; };
    setEl('st-order-num',   num);
    setEl('st-placed-time', t);
    setEl('status-clk',     t);
    setEl('st-total',       '£' + Number(order.total || 0).toFixed(2));

    // Set promo image
    const promoImg = document.getElementById('promo-img-status');
    if (promoImg && typeof IMGS !== 'undefined' && IMGS.cb_bucket) promoImg.src = IMGS.cb_bucket;

    // Order items with food images
    const items = order.items || [];
    const el = document.getElementById('st-order-items');
    if (el) {
        el.innerHTML = items.map(it => {
            const imgKey = typeof STATIC_MENU !== 'undefined' && STATIC_MENU[it.key]
                ? STATIC_MENU[it.key].imgKey : null;
            const imgSrc = (imgKey && typeof IMGS !== 'undefined' && IMGS[imgKey]) ? IMGS[imgKey] : null;
            const imgTag = imgSrc
                ? `<img class="sti-img" src="${imgSrc}" alt=""/>`
                : `<div class="sti-emoji">${(typeof STATIC_MENU !== 'undefined' && STATIC_MENU[it.key] && STATIC_MENU[it.key].emoji) || '🍔'}</div>`;
            return `<div class="sti-row">
                ${imgTag}
                <div class="sti-info">
                    <div class="sti-name">${it.name}</div>
                    <div class="sti-sub">${(typeof STATIC_MENU !== 'undefined' && STATIC_MENU[it.key] && STATIC_MENU[it.key].desc) || ''}</div>
                </div>
                <div class="sti-right">
                    <div class="sti-qty">×${it.qty}</div>
                    <div class="sti-price">£${(Number(it.price)*it.qty).toFixed(2)}</div>
                </div>
            </div>`;
        }).join('') || '<div style="padding:10px;font-size:9px;color:#bbb;">Preparing your order…</div>';
    }

    // ETA countdown
    clearInterval(etaTimer);
    etaSecs = 180;
    const etaEl = document.getElementById('st-eta');
    const fmt = s => String(Math.floor(s/60)).padStart(2,'0') + ':' + String(s%60).padStart(2,'0');
    if (etaEl) etaEl.textContent = fmt(etaSecs);
    etaTimer = setInterval(() => {
        etaSecs = Math.max(0, etaSecs - 1);
        if (etaEl) etaEl.textContent = etaSecs > 0 ? fmt(etaSecs) : 'Ready!';
        if (etaSecs === 0) clearInterval(etaTimer);
    }, 1000);

    window._currentOrderId = order.id || order.orderId;
    updateStatusSteps('preparing');
    showView('v-status');
}

function updateStatusSteps(status) {
    const ids = ['ss-placed','ss-preparing','ss-ready','ss-collected'];
    ids.forEach(id => {
        const e = document.getElementById(id);
        if (e) e.className = 'step';
    });

    const placed    = document.getElementById('ss-placed');
    const preparing = document.getElementById('ss-preparing');
    const ready     = document.getElementById('ss-ready');
    const collected = document.getElementById('ss-collected');
    const badge     = document.getElementById('st-badge');

    if (!placed) return;
    placed.className = 'step done';

    if (status === 'pending' || status === 'preparing') {
        if (preparing) preparing.className = 'step cur';
        if (badge) badge.textContent = status === 'pending' ? 'WAITING' : 'PREPARING';
    } else if (status === 'ready') {
        if (preparing) preparing.className = 'step done';
        if (ready)     ready.className     = 'step done';
        if (badge) badge.textContent = 'READY!';
        clearInterval(etaTimer);
        const etaEl = document.getElementById('st-eta');
        if (etaEl) etaEl.textContent = 'NOW!';
        // Show ready pulse
        const rp = document.getElementById('ready-pulse');
        if (rp) rp.classList.remove('hidden');
        // Hide the notification card
        const nc = document.querySelector('.notif-card');
        if (nc) nc.style.display = 'none';
    } else if (status === 'collected') {
        if (preparing)  preparing.className  = 'step done';
        if (ready)      ready.className      = 'step done';
        if (collected)  collected.className  = 'step done';
    }
}

// ─── Clock ────────────────────────────────────────────────────────────────────

function startClock() {
    const tick = () => {
        const t = new Date().toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' });
        ['home-clk', 'status-clk'].forEach(id => {
            const e = document.getElementById(id);
            if (e) e.textContent = t;
        });
    };
    tick();
    setInterval(tick, 30000);
}

// ─── Util ─────────────────────────────────────────────────────────────────────

function rpx() {
    return window.GetParentResourceName ? window.GetParentResourceName() : 'rpxcluckinjob';
}

// ESC key closes kiosk from within NUI
document.addEventListener('keydown', e => {
    if (e.key === 'Escape') {
        closeKiosk();
    }
});
