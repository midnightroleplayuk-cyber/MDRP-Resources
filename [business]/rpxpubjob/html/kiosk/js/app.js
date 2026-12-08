// rpxpubjob — Kiosk NUI App v2.2
// Images are pre-embedded in images.js as the IMGS object

let menuData   = {};
let currentCat = 'all';

// ─── Apply all images immediately when page loads ────────────────────────────
// This runs before any NUI message so the hero background is always set

function applyImages() {
    if (typeof IMGS === 'undefined') return;

    // Hero background
    const heroBg = document.getElementById('hero-bg');
    if (heroBg && IMGS.rc_hero_spread) {
        heroBg.src = IMGS.rc_hero_spread;
        heroBg.style.display = 'block';
    }

    // Promo banner
    const promoImg = document.getElementById('promo-img');
    if (promoImg && IMGS.rc_sharingplatter) promoImg.src = IMGS.rc_sharingplatter;

    // Sidebar category icons — emoji fallback is used when no image is embedded
    const sbMap = {
        'sb-meals':   IMGS.rc_piemashmeal || IMGS.rc_piemash,
        'sb-mains':   IMGS.rc_piemash,
        'sb-sides':   IMGS.rc_chips,
        'sb-desserts':IMGS.rc_applecrumble,
        'sb-chicken': IMGS.rc_scampi,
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

const CATS = ['combos', 'mains', 'snacks', 'sides', 'desserts', 'drinks', 'ales'];
const CAT_LABELS = {
    combos:  'Meal Deals',
    mains:   'Pub Classics',
    snacks:  'Bar Snacks',
    sides:   'Sides',
    desserts:'Puddings',
    drinks:  'Drinks',
    ales:    'Ales & Ciders',
};
const CAT_BADGES = { combos: 'Best Value', mains: 'Popular' };

// Static menu — always shown even before server responds
// imgKey maps to real photography in js/images.js; emoji is the fallback
// if an image ever fails to load or a new item hasn't got a photo yet.
const STATIC_MENU = {
    piemash:               { key:'piemash', imgKey:'rc_piemash', name:'Pie & Mash',                     desc:'Steak & ale pie with creamy mash, garden peas & rich gravy',           price:11, cat:'mains',   emoji:'🥧' },
    fishchips:             { key:'fishchips', imgKey:'rc_fishchips', name:'Fish & Chips',                  desc:'Beer-battered fish fillet with chunky chips & mushy peas',            price:12, cat:'mains',   emoji:'🐟' },
    sundayroast:           { key:'sundayroast', imgKey:'rc_sundayroast', name:'Sunday Roast',                desc:'Roast beef, Yorkshire pudding, roast potatoes, veg & gravy',          price:14, cat:'mains',   emoji:'🍗' },
    ploughmans:            { key:'ploughmans', imgKey:'rc_ploughmans', name:"Ploughman's Lunch",            desc:'Cheddar, ham, crusty bread, pickle & pickled onion',                  price:9,  cat:'mains',   emoji:'🧀' },
    bangersmash:           { key:'bangersmash', imgKey:'rc_bangersmash', name:'Bangers & Mash',              desc:'Pork sausages, creamy mash & onion gravy',                            price:10, cat:'mains',   emoji:'🌭' },
    scampi:                { key:'scampi', imgKey:'rc_scampi', name:'Scampi (6pc)',                     desc:'Breaded scampi tails, golden fried',                                  price:7,  cat:'snacks',  emoji:'🍤' },
    fishgoujons:           { key:'fishgoujons', imgKey:'rc_fishgoujons', name:'Fish Goujons',                desc:'Crispy breaded fish goujons',                                         price:7,  cat:'snacks',  emoji:'🐟' },
    buffalowings:          { key:'buffalowings', imgKey:'rc_buffalowings', name:'Buffalo Wings',              desc:'Spicy fried chicken wings tossed in buffalo sauce',                   price:7,  cat:'snacks',  emoji:'🍗' },
    cornishpasty:          { key:'cornishpasty', imgKey:'rc_cornishpasty', name:'Cornish Pasty',              desc:'Flaky pastry filled with seasoned steak & veg',                       price:6,  cat:'snacks',  emoji:'🥟' },
    sharingplatter:        { key:'sharingplatter', imgKey:'rc_sharingplatter', name:"Fisherman's Sharing Platter", desc:'Scampi, fish goujons, buffalo wings & a Cornish pasty',            price:19, cat:'snacks',  emoji:'🍽️' },
    chips:                 { key:'chips', imgKey:'rc_chips', name:'Chips',                            desc:'Crispy golden chips',                                                 price:3,  cat:'sides',   emoji:'🍟' },
    largechips:            { key:'largechips', imgKey:'rc_largechips', name:'Large Chips',                 desc:'An extra big portion of crispy chips',                                price:4,  cat:'sides',   emoji:'🍟' },
    curlyfries:            { key:'curlyfries', imgKey:'rc_curlyfries', name:'Curly Fries',                 desc:'Seasoned crispy curly fries',                                         price:4,  cat:'sides',   emoji:'🍟' },
    cheesychips:           { key:'cheesychips', imgKey:'rc_cheesychips', name:'Cheesy Chips',               desc:'Chips topped with melted cheese',                                     price:6,  cat:'sides',   emoji:'🧀' },
    onionrings:            { key:'onionrings', imgKey:'rc_onionrings', name:'Onion Rings',                 desc:'Crispy battered onion rings',                                         price:4,  cat:'sides',   emoji:'🧅' },
    scotchegg:             { key:'scotchegg', imgKey:'rc_scotchegg', name:'Scotch Egg',                   desc:'Boiled egg wrapped in sausage meat, breaded & fried',                 price:5,  cat:'sides',   emoji:'🥚' },
    mushypeas:             { key:'mushypeas', imgKey:'rc_mushypeas', name:'Mushy Peas',                   desc:'Traditional mushy peas',                                              price:3,  cat:'sides',   emoji:'🟢' },
    porkscratchings:       { key:'porkscratchings', imgKey:'rc_porkscratchings', name:'Pork Scratchings',       desc:'Crunchy salted pork scratchings',                                     price:3,  cat:'sides',   emoji:'🐖' },
    stickytoffeepudding:   { key:'stickytoffeepudding', imgKey:'rc_stickytoffeepudding', name:'Sticky Toffee Pudding', desc:'Warm sponge pudding with toffee sauce',                            price:5,  cat:'desserts',emoji:'🍮' },
    spotteddick:           { key:'spotteddick', imgKey:'rc_spotteddick', name:'Spotted Dick',               desc:'Traditional suet pudding with custard',                               price:4,  cat:'desserts',emoji:'🍮' },
    jamrolypoly:           { key:'jamrolypoly', imgKey:'rc_jamrolypoly', name:'Jam Roly-Poly',              desc:'Steamed sponge pudding with jam, served with custard',                price:4,  cat:'desserts',emoji:'🍥' },
    applecrumble:          { key:'applecrumble', imgKey:'rc_applecrumble', name:'Apple Crumble',             desc:'Warm apple crumble with custard',                                     price:4,  cat:'desserts',emoji:'🍎' },
    applepie:              { key:'applepie', imgKey:'rc_applepie', name:'Apple Pie',                     desc:'Warm apple pie in flaky pastry',                                      price:4,  cat:'desserts',emoji:'🥧' },
    cheesecake:            { key:'cheesecake', imgKey:'rc_cheesecake', name:'Cheesecake',                  desc:'Rich baked cheesecake slice',                                         price:4,  cat:'desserts',emoji:'🍰' },
    jamdoughnut:           { key:'jamdoughnut', imgKey:'rc_jamdoughnut', name:'Jam Doughnut',               desc:'Sugared doughnut filled with jam',                                    price:3,  cat:'desserts',emoji:'🍩' },
    cola:                  { key:'cola', imgKey:'rc_cola', name:'Cola',                              desc:'Ice cold cola',                                                       price:3,  cat:'drinks',  emoji:'🥤' },
    dietcola:              { key:'dietcola', imgKey:'rc_dietcola', name:'Diet Cola',                     desc:'Ice cold diet cola',                                                  price:3,  cat:'drinks',  emoji:'🥤' },
    orangefizz:           { key:'orangefizz', imgKey:'rc_orangefizz', name:'Orange Fizz',               desc:'Fizzy orange soda',                                                   price:3,  cat:'drinks',  emoji:'🥤' },
    bitterlemon:           { key:'bitterlemon', imgKey:'rc_bitterlemon', name:'Bitter Lemon',               desc:'Crisp fizzy bitter lemon',                                            price:3,  cat:'drinks',  emoji:'🥤' },
    dandelionburdock:      { key:'dandelionburdock', imgKey:'rc_dandelionburdock', name:'Dandelion & Burdock',   desc:'Classic sweet fizzy dandelion & burdock',                             price:3,  cat:'drinks',  emoji:'🥤' },
    gingerbeer:            { key:'gingerbeer', imgKey:'rc_gingerbeer', name:'Ginger Beer',                 desc:'Classic fizzy ginger beer',                                           price:3,  cat:'drinks',  emoji:'🥤' },
    lemonade:              { key:'lemonade', imgKey:'rc_lemonade', name:'Lemonade',                      desc:'Freshly poured lemonade',                                             price:3,  cat:'drinks',  emoji:'🥤' },
    icedtea:               { key:'icedtea', imgKey:'rc_icedtea', name:'Iced Tea',                       desc:'Chilled sweet iced tea',                                              price:3,  cat:'drinks',  emoji:'🧊' },
    orangejuice:           { key:'orangejuice', imgKey:'rc_orangejuice', name:'Orange Juice',               desc:'Fresh squeezed orange juice',                                         price:3,  cat:'drinks',  emoji:'🧃' },
    applejuice:            { key:'applejuice', imgKey:'rc_applejuice', name:'Apple Juice',                 desc:'Fresh apple juice',                                                   price:3,  cat:'drinks',  emoji:'🧃' },
    water:                 { key:'water', imgKey:'rc_water', name:'Bottled Water',                    desc:'Ice cold bottled water',                                              price:2,  cat:'drinks',  emoji:'💧' },
    coffee:                { key:'coffee', imgKey:'rc_coffee', name:'Coffee',                         desc:'Freshly brewed coffee',                                               price:2,  cat:'drinks',  emoji:'☕' },
    tea:                   { key:'tea', imgKey:'rc_tea', name:'Tea',                                desc:'Classic tea with milk',                                               price:2,  cat:'drinks',  emoji:'☕' },
    hotchoc:               { key:'hotchoc', imgKey:'rc_hotchoc', name:'Hot Chocolate',                  desc:'Creamy hot chocolate',                                                price:3,  cat:'drinks',  emoji:'☕' },
    houseale:              { key:'houseale', imgKey:'rc_houseale', name:'House Ale',                     desc:"A pint of the pub's own house ale",                                   price:5,  cat:'ales',    emoji:'🍺' },
    lager:                 { key:'lager', imgKey:'rc_lager', name:'Lager',                            desc:'A pint of cold lager',                                                price:5,  cat:'ales',    emoji:'🍺' },
    cider:                 { key:'cider', imgKey:'rc_cider', name:'Cider',                            desc:'A pint of crisp cider',                                               price:5,  cat:'ales',    emoji:'🍏' },
    stout:                 { key:'stout', imgKey:'rc_stout', name:'Stout',                            desc:'A pint of rich, creamy stout',                                        price:5,  cat:'ales',    emoji:'🍺' },
    paleale:               { key:'paleale', imgKey:'rc_paleale', name:'Pale Ale',                       desc:'A pint of hoppy pale ale',                                            price:5,  cat:'ales',    emoji:'🍺' },
    ipa:                   { key:'ipa', imgKey:'rc_ipa', name:'IPA',                                desc:'A pint of citrusy India Pale Ale',                                    price:6,  cat:'ales',    emoji:'🍺' },
    redwine:               { key:'redwine', imgKey:'rc_redwine', name:'Red Wine',                       desc:'A glass of house red wine',                                           price:6,  cat:'ales',    emoji:'🍷' },
    whitewine:             { key:'whitewine', imgKey:'rc_whitewine', name:'White Wine',                   desc:'A glass of house white wine',                                         price:6,  cat:'ales',    emoji:'🥂' },
    prosecco:              { key:'prosecco', imgKey:'rc_prosecco', name:'Prosecco',                      desc:'A glass of chilled prosecco',                                         price:7,  cat:'ales',    emoji:'🥂' },
    whisky:                { key:'whisky', imgKey:'rc_whisky', name:'Whisky',                          desc:'A single measure of whisky',                                          price:6,  cat:'ales',    emoji:'🥃' },
    vodka:                 { key:'vodka', imgKey:'rc_vodka', name:'Vodka',                            desc:'A single measure of vodka',                                           price:6,  cat:'ales',    emoji:'🥃' },
    gintonic:              { key:'gintonic', imgKey:'rc_gintonic', name:'Gin & Tonic',                   desc:'Gin with tonic water and a slice of lime',                            price:7,  cat:'ales',    emoji:'🍸' },
    rumcola:               { key:'rumcola', imgKey:'rc_rumcola', name:'Rum & Cola',                     desc:'Dark rum with cola',                                                  price:7,  cat:'ales',    emoji:'🥃' },
    piemashmeal:           { key:'piemashmeal', imgKey:'rc_piemashmeal', name:'Pie & Mash Meal',            desc:'Pie & Mash, Dessert & your choice of drink',                            price:15, cat:'combos',  emoji:'🍽️' },
    fishchipsmeal:         { key:'fishchipsmeal', imgKey:'rc_fishchipsmeal', name:'Fish & Chips Meal',        desc:'Fish & Chips, Dessert & your choice of drink',                    price:16, cat:'combos',  emoji:'🍽️' },
    sundayroastmeal:       { key:'sundayroastmeal', imgKey:'rc_sundayroastmeal', name:'Sunday Roast Meal',      desc:'Sunday Roast, Dessert & your choice of drink',                          price:18, cat:'combos',  emoji:'🍽️' },
    ploughmansmeal:        { key:'ploughmansmeal', imgKey:'rc_ploughmansmeal', name:"Ploughman's Meal",        desc:"Ploughman's Lunch, chips & your choice of drink",                     price:13, cat:'combos',  emoji:'🍽️' },
    bangersmashmeal:       { key:'bangersmashmeal', imgKey:'rc_bangersmashmeal', name:'Bangers & Mash Meal',    desc:'Bangers & Mash, Dessert & your choice of drink',                        price:14, cat:'combos',  emoji:'🍽️' },
    sharingplattermeal:    { key:'sharingplattermeal', imgKey:'rc_sharingplattermeal', name:'Sharing Platter Meal',desc:"Fisherman's Sharing Platter, chips & your choice of drink",           price:23, cat:'combos',  emoji:'🍽️' },
    buffalowingsmeal:      { key:'buffalowingsmeal', imgKey:'rc_buffalowingsmeal', name:'Buffalo Wings Meal',    desc:'Buffalo Wings, chips & your choice of drink',                         price:11, cat:'combos',  emoji:'🍽️' },
    fishgoujonsmeal:       { key:'fishgoujonsmeal', imgKey:'rc_fishgoujonsmeal', name:'Fish Goujons Meal',      desc:'Fish Goujons, chips & your choice of drink',                          price:11, cat:'combos',  emoji:'🍽️' },
    scampimeal:            { key:'scampimeal', imgKey:'rc_scampimeal', name:'Scampi Meal',                desc:'Scampi, chips & your choice of drink',                                price:11, cat:'combos',  emoji:'🍽️' },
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
    if (promoImg && typeof IMGS !== 'undefined' && IMGS.rc_sharingplatter) promoImg.src = IMGS.rc_sharingplatter;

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
    return window.GetParentResourceName ? window.GetParentResourceName() : 'rpxpubjob';
}

// ESC key closes kiosk from within NUI
document.addEventListener('keydown', e => {
    if (e.key === 'Escape') {
        closeKiosk();
    }
});
