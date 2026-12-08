// rpxpubjob — Staff POS Terminal JS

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
    snacks:  '#0f6e56',
    sides:   '#ba7517',
    desserts:'#7a3b8f',
    drinks:  '#534ab7',
    ales:    '#c23a7a',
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
        : 'rpxpubjob';
}

// ─── Manager: price editor ─────────────────────────────────────────────────

const CAT_ORDER  = ['combos', 'mains', 'chicken', 'sides', 'desserts', 'drinks', 'shakes'];
const CAT_LABELS = { combos:'Meal Deals', mains:'Pub Classics', snacks:'Bar Snacks', sides:'Sides', desserts:'Puddings', drinks:'Drinks', ales:'Ales & Ciders' };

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
