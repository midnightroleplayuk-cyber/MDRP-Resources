// rpxfishshop — Staff POS Terminal JS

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
    fish:    '#1a5276',
    sides:   '#ba7517',
    pies:    '#712b13',
    chicken: '#0f6e56',
    drinks:  '#534ab7',
    meals:   '#185fa5',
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
    cod:                { key:'cod',                name:'Cod',                    desc:'Fresh cod in crispy golden batter',      price:9,  cat:'fish',    imgKey:'fs_cod'                },
    haddock:            { key:'haddock',             name:'Haddock',                desc:'Fresh haddock in crispy golden batter',  price:9,  cat:'fish',    imgKey:'fs_haddock'            },
    plaice:             { key:'plaice',              name:'Plaice',                 desc:'Fresh plaice in crispy golden batter',   price:8,  cat:'fish',    imgKey:'fs_plaice'             },
    scampi:             { key:'scampi',              name:'Scampi',                 desc:'Breaded wholetail scampi',               price:8,  cat:'fish',    imgKey:'fs_scampi'             },
    fishcake:           { key:'fishcake',            name:'Fishcake',               desc:'Battered potato & fish cake',            price:3,  cat:'fish',    imgKey:'fs_fishcake'           },
    chips:              { key:'chips',               name:'Chips',                  desc:'Crispy golden chips',                    price:4,  cat:'sides',   imgKey:'fs_chips'              },
    largechips:         { key:'largechips',          name:'Large Chips',            desc:'An extra big portion of crispy chips',   price:5,  cat:'sides',   imgKey:'fs_largechips'         },
    chipbutty:          { key:'chipbutty',           name:'Chip Butty',             desc:'Buttered bread roll stuffed with chips', price:5,  cat:'sides',   imgKey:'fs_chipbutty'          },
    jumbosausage:       { key:'jumbosausage',        name:'Jumbo Sausage',          desc:'A large grilled pork sausage',           price:4,  cat:'sides',   imgKey:'fs_jumbosausage'       },
    batteredsausage:    { key:'batteredsausage',     name:'Battered Sausage',       desc:'Sausage fried in crispy golden batter',  price:4,  cat:'sides',   imgKey:'fs_batteredsausage'    },
    saveloy:            { key:'saveloy',             name:'Saveloy',                desc:'A classic bright red chip shop sausage', price:4,  cat:'sides',   imgKey:'fs_saveloy'            },
    steakpie:           { key:'steakpie',            name:'Steak Pie',              desc:'Steak in rich gravy, wrapped in pastry', price:6,  cat:'pies',    imgKey:'fs_steakpie'           },
    chickenmushroompie: { key:'chickenmushroompie',  name:'Chicken & Mushroom Pie', desc:'Chicken & mushroom in creamy pastry',    price:6,  cat:'pies',    imgKey:'fs_chickenmushroompie' },
    cheeseonionpie:     { key:'cheeseonionpie',      name:'Cheese & Onion Pie',     desc:'Cheese & onion baked in pastry',         price:6,  cat:'pies',    imgKey:'fs_cheeseonionpie'     },
    chickennuggets:     { key:'chickennuggets',      name:'Chicken Nuggets',        desc:'Crispy fried chicken nuggets (6pc)',     price:6,  cat:'chicken', imgKey:'fs_chickennuggets'     },
    chickenstrips:      { key:'chickenstrips',       name:'Chicken Strips',         desc:'Crispy fried chicken strips',            price:7,  cat:'chicken', imgKey:'fs_chickenstrips'      },
    cola:               { key:'cola',                name:'Cola',                   desc:'Ice cold cola',                          price:3,  cat:'drinks',  imgKey:'fs_cola'               },
    orangepop:          { key:'orangepop',           name:'Orange Pop',             desc:'Fizzy orange soda',                      price:3,  cat:'drinks',  imgKey:'fs_orangepop'          },
    lemonade:           { key:'lemonade',            name:'Lemonade',               desc:'Freshly poured lemonade',                price:3,  cat:'drinks',  imgKey:'fs_lemonade'           },
    water:              { key:'water',               name:'Water',                  desc:'Ice cold water',                         price:2,  cat:'drinks',  imgKey:'fs_water'              },
    orangejuice:        { key:'orangejuice',         name:'Orange Juice',           desc:'Fresh squeezed orange juice',            price:3,  cat:'drinks',  imgKey:'fs_orangejuice'        },
    applejuice:         { key:'applejuice',          name:'Apple Juice',            desc:'Fresh apple juice',                      price:3,  cat:'drinks',  imgKey:'fs_applejuice'         },
    tea:                { key:'tea',                 name:'Tea',                    desc:'Classic tea with milk',                  price:2,  cat:'drinks',  imgKey:'fs_tea'                },
    coffee:             { key:'coffee',              name:'Coffee',                 desc:'Black filter coffee',                    price:2,  cat:'drinks',  imgKey:'fs_coffee'             },
    whitecoffee:        { key:'whitecoffee',         name:'White Coffee',           desc:'Filter coffee with milk',                price:2,  cat:'drinks',  imgKey:'fs_whitecoffee'        },
    hotchocolate:       { key:'hotchocolate',        name:'Hot Chocolate',          desc:'Creamy hot chocolate',                   price:3,  cat:'drinks',  imgKey:'fs_hotchocolate'       },
    codmeal:                { key:'codmeal',                name:'Cod Meal',                    desc:'Cod, chips & your choice of extra',                      price:14, cat:'meals', imgKey:'fs_codmeal'        },
    haddockmeal:            { key:'haddockmeal',            name:'Haddock Meal',                desc:'Haddock, chips & your choice of extra',                  price:14, cat:'meals', imgKey:'fs_haddockmeal'    },
    plaicemeal:             { key:'plaicemeal',             name:'Plaice Meal',                 desc:'Plaice, chips & your choice of extra',                   price:13, cat:'meals', imgKey:'fs_plaicemeal'     },
    scampimeal:             { key:'scampimeal',             name:'Scampi Meal',                 desc:'Scampi, chips & your choice of extra',                   price:13, cat:'meals', imgKey:'fs_scampimeal'     },
    steakpiemeal:           { key:'steakpiemeal',           name:'Steak Pie Meal',              desc:'Steak pie, chips & your choice of extra',                price:11, cat:'meals', imgKey:'fs_steakpiemeal'   },
    chickenmushroompiemeal: { key:'chickenmushroompiemeal', name:'Chicken & Mushroom Pie Meal', desc:'Chicken & mushroom pie, chips & your choice of extra',   price:11, cat:'meals', imgKey:'fs_chickenmushroompiemeal' },
    cheeseonionpiemeal:     { key:'cheeseonionpiemeal',     name:'Cheese & Onion Pie Meal',     desc:'Cheese & onion pie, chips & your choice of extra',       price:10, cat:'meals', imgKey:'fs_cheeseonionpiemeal' },
    jumbosausagemeal:       { key:'jumbosausagemeal',       name:'Jumbo Sausage Meal',          desc:'Jumbo sausage, chips & your choice of extra',            price:9,  cat:'meals', imgKey:'fs_jumbosausagemeal' },
    batteredsausagemeal:    { key:'batteredsausagemeal',    name:'Battered Sausage Meal',       desc:'Battered sausage, chips & your choice of extra',         price:9,  cat:'meals', imgKey:'fs_batteredsausagemeal' },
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
        : 'rpxfishshop';
}

// ─── Manager: price editor ─────────────────────────────────────────────────

const CAT_ORDER = ['meals', 'fish', 'sides', 'pies', 'chicken', 'drinks'];
const CAT_LABELS = { meals:'Meals', fish:'Fish', sides:'Sides', pies:'Pies', chicken:'Chicken', drinks:'Drinks' };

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
