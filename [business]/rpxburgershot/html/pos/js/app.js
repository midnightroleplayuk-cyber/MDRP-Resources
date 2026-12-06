// rpxburgershot — Staff POS Terminal JS

let menuData     = {};
let orderItems   = [];
let payMethod    = 'cash';
let customerSrc  = null;
let customerName = 'Walk-in Customer';
let currentCat   = 'all';
let searchQuery  = '';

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
    // Ask server to resolve the name
    nuiFetch('getPlayerName', { src: id }).then(res => {
        customerName = res.name || ('Player ' + id);
        if (nameEl) nameEl.textContent = customerName;
    }).catch(() => {
        customerName = 'Player ' + id;
        if (nameEl) nameEl.textContent = customerName;
    });
}

const FALLBACK = {
    heartstopper:      { key:'heartstopper',      name:'Heartstopper',          desc:'Double patty, double cheese',       price:25, cat:'burgers', imgKey:'bs_heartstopper'      },
    bleeder:           { key:'bleeder',            name:'Bleeder',               desc:'Classic patty & cheese',            price:24, cat:'burgers', imgKey:'bs_bleeder'           },
    torpedo:           { key:'torpedo',            name:'Torpedo',               desc:'Triple cheese & bacon',             price:27, cat:'burgers', imgKey:'bs_torpedo'           },
    fries:             { key:'fries',              name:'Fries',                 desc:'Crispy golden fries',               price:6,  cat:'sides',   imgKey:'bs_fries'             },
    nuggets:           { key:'nuggets',            name:'Nuggets (10pc)',        desc:'With BBQ sauce',                    price:12, cat:'sides',   imgKey:'bs_nuggets'           },
    onion_rings:       { key:'onion_rings',        name:'Onion Rings',           desc:'Beer-battered rings',               price:7,  cat:'sides',   imgKey:'bs_onion_rings'       },
    chicken_wrap:      { key:'chicken_wrap',       name:'Chicken Wrap',          desc:'Grilled chicken & lettuce',         price:20, cat:'wraps',   imgKey:'bs_chicken_wrap'      },
    cola_small:        { key:'cola_small',         name:'Cola Small',            desc:'BurgerShot Cola',                   price:3,  cat:'drinks',  imgKey:'bs_cola_small'        },
    cola_medium:       { key:'cola_medium',        name:'Cola Medium',           desc:'BurgerShot Cola',                   price:4,  cat:'drinks',  imgKey:'bs_cola_medium'       },
    cola_large:        { key:'cola_large',         name:'Cola Large',            desc:'BurgerShot Cola',                   price:5,  cat:'drinks',  imgKey:'bs_cola_large'        },
    latte:             { key:'latte',              name:'Latte',                 desc:'Smooth espresso with steamed milk', price:4,  cat:'drinks',  imgKey:'bs_latte'             },
    cappuccino:        { key:'cappuccino',         name:'Cappuccino',            desc:'Rich espresso with frothy milk',    price:4,  cat:'drinks',  imgKey:'bs_cappuccino'        },
    hot_chocolate:     { key:'hot_chocolate',      name:'Hot Chocolate',         desc:'Creamy hot chocolate',              price:3,  cat:'drinks',  imgKey:'bs_hot_chocolate'     },
    espresso:          { key:'espresso',           name:'Espresso',              desc:'Strong single shot',                price:3,  cat:'drinks',  imgKey:'bs_espresso'          },
    tea:               { key:'tea',                name:'Tea',                   desc:'Classic tea, milk & two sugars',    price:2,  cat:'drinks',  imgKey:'bs_tea'               },
    slushie_blue:      { key:'slushie_blue',       name:'Blue Raspberry Slushie',desc:'Ice cold blue raspberry',           price:5,  cat:'drinks',  imgKey:'bs_slushie_blue'      },
    slushie_red:       { key:'slushie_red',        name:'Strawberry Slushie',    desc:'Ice cold strawberry',               price:5,  cat:'drinks',  imgKey:'bs_slushie_red'       },
    slushie_green:     { key:'slushie_green',      name:'Lime Slushie',          desc:'Ice cold lime',                     price:5,  cat:'drinks',  imgKey:'bs_slushie_green'     },
    milkshake_choc:    { key:'milkshake_choc',     name:'Chocolate Milkshake',   desc:'Thick chocolate milkshake',         price:7,  cat:'drinks',  imgKey:'bs_milkshake_choc'    },
    milkshake_straw:   { key:'milkshake_straw',    name:'Strawberry Milkshake',  desc:'Thick strawberry milkshake',        price:7,  cat:'drinks',  imgKey:'bs_milkshake_straw'   },
    milkshake_van:     { key:'milkshake_van',      name:'Vanilla Milkshake',     desc:'Thick vanilla milkshake',           price:7,  cat:'drinks',  imgKey:'bs_milkshake_van'     },
    orange_juice:      { key:'orange_juice',       name:'Orange Juice',          desc:'Fresh squeezed OJ',                 price:4,  cat:'drinks',  imgKey:'bs_orange_juice'      },
    apple_juice:       { key:'apple_juice',        name:'Apple Juice',           desc:'Fresh apple juice',                 price:4,  cat:'drinks',  imgKey:'bs_apple_juice'       },
    lemonade:          { key:'lemonade',           name:'Lemonade',              desc:'Freshly squeezed lemonade',         price:4,  cat:'drinks',  imgKey:'bs_lemonade'          },
    water:             { key:'water',              name:'Water',                 desc:'Ice cold water',                    price:2,  cat:'drinks',  imgKey:'bs_water'             },
    heartstopper_meal: { key:'heartstopper_meal',  name:'Heartstopper Meal',     desc:'Burger + Fries + Cola (L)',         price:45, cat:'meals',   imgKey:'bs_heartstopper_meal' },
    bleeder_meal:      { key:'bleeder_meal',       name:'Bleeder Meal',          desc:'Burger + Fries + Cola (L)',         price:44, cat:'meals',   imgKey:'bs_bleeder_meal'      },
    torpedo_meal:      { key:'torpedo_meal',       name:'Torpedo Meal',          desc:'Burger + Fries + Cola (L)',         price:44, cat:'meals',   imgKey:'bs_torpedo_meal'      },
};

// ─── NUI Messages ─────────────────────────────────────────────────────────────

window.addEventListener('message', (e) => {
    const d = e.data;
    if (d.action === 'openPOS') {
        // Merge server menu with FALLBACK imgKey so images always show
        const serverMenu = d.menu || {};
        menuData = {};
        const base = Object.keys(serverMenu).length ? serverMenu : FALLBACK;
        Object.entries(base).forEach(([k, v]) => {
            menuData[k] = Object.assign({}, FALLBACK[k] || {}, v);
        });
        customerSrc  = d.customerSrc || null;
        customerName = d.customerName || 'Walk-in Customer';
        // Reset the manual ID input
        const idInput  = document.getElementById('cust-id-input');
        const nameEl   = document.getElementById('cust-id-name');
        const legacyEl = document.getElementById('customer-name');
        if (idInput) { idInput.value = customerSrc || ''; }
        if (nameEl)  { nameEl.textContent = customerSrc ? customerName : 'Walk-in'; }
        if (legacyEl){ legacyEl.textContent = customerName; }
        document.getElementById('pos').classList.remove('hidden');
        orderItems = [];
        payMethod  = 'cash';
        selectPayMethod('cash');
        renderMenu();
        renderOrder();
        startClock();
    } else if (d.action === 'closePOS') {
        document.getElementById('pos').classList.add('hidden');
        // Don't nuiPost here - either we already did it (X button) or the router did it (ESC)
    } else if (d.action === 'orderSuccess') {
        showToast('✓ Order placed — #' + (d.orderNum || ''));
        orderItems = [];
        renderOrder();
        // Close after short delay
        setTimeout(() => {
            document.getElementById('pos').classList.add('hidden');
        }, 1800);
    } else if (d.action === 'orderFailed') {
        showToast('❌ ' + (d.reason || 'Payment failed'));
        document.getElementById('btn-charge').disabled = false;
        document.getElementById('btn-charge').textContent = 'Place Order';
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
        grid.innerHTML = `<div style="grid-column:1/-1;text-align:center;padding:40px;color:#ccc;font-size:12px;font-weight:600;">No items found</div>`;
        return;
    }

    grid.innerHTML = filtered.map(item => {
        // Resolve image: prefer item.img (from server), then IMGS[imgKey], then emoji
        const imgSrc = item.img
            || (item.imgKey && typeof IMGS !== 'undefined' && IMGS[item.imgKey] ? IMGS[item.imgKey] : null);
        const imgTag = imgSrc
            ? `<img src="${imgSrc}" alt="${item.name}" style="width:100%;height:100%;object-fit:cover;"/>`
            : `<div class="mc-emoji">${item.emoji || '🍔'}</div>`;
        return `<div class="menu-card" onclick="addItem('${item.key}')">
            <div class="mc-img">${imgTag}</div>
            <div class="mc-body">
                <div class="mc-name">${item.name}</div>
                <div class="mc-desc">${item.desc || ''}</div>
                <div class="mc-footer">
                    <div class="mc-price">$${item.price.toFixed(2)}</div>
                    <button class="mc-add" aria-label="Add">+</button>
                </div>
            </div>
        </div>`;
    }).join('');
}

function setCat(cat, el) {
    currentCat = cat;
    document.querySelectorAll('.cat-tab').forEach(b => b.classList.remove('active'));
    el.classList.add('active');
    renderMenu();
}

function filterMenu(q) {
    searchQuery = q;
    renderMenu();
}

// ─── Order Management ─────────────────────────────────────────────────────────

function addItem(key) {
    const menu = Object.keys(menuData).length ? menuData : FALLBACK;
    const item = menu[key];
    if (!item) return;
    const ex = orderItems.find(i => i.key === key);
    if (ex) ex.qty++;
    else orderItems.push({ ...item, qty: 1 });
    renderOrder();
    showToast('✓ ' + item.name + ' added');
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
const fmt  = n  => '$' + n.toFixed(2);
const cnt  = () => orderItems.reduce((s, i) => s + i.qty, 0);

function renderOrder() {
    const list = document.getElementById('order-list');
    const n    = cnt();
    document.getElementById('order-count').textContent = n + ' item' + (n !== 1 ? 's' : '');

    if (!orderItems.length) {
        list.innerHTML = `<div class="order-empty">
            <svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="#ddd" stroke-width="1.5"><path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"/><line x1="3" y1="6" x2="21" y2="6"/><path d="M16 10a4 4 0 0 1-8 0"/></svg>
            <div class="oe-title">No items added</div>
            <div class="oe-sub">Tap items from the menu to add</div>
        </div>`;
    } else {
        list.innerHTML = orderItems.map(i => {
            const imgSrc = i.imgKey && typeof IMGS !== 'undefined' && IMGS[i.imgKey] ? IMGS[i.imgKey] : null;
            const imgTag = imgSrc
                ? `<img class="oi-img" src="${imgSrc}" alt="${i.name}"/>`
                : `<div class="oi-img oi-img-emoji">${i.emoji || '🍔'}</div>`;
            return `<div class="order-item">
                ${imgTag}
                <div class="oi-info">
                    <div class="oi-name">${i.name}</div>
                </div>
                <div class="oi-qty">
                    <button class="oi-qb" onclick="changeQty('${i.key}',-1)">−</button>
                    <div class="oi-qn">${i.qty}</div>
                    <button class="oi-qb" onclick="changeQty('${i.key}',1)">+</button>
                </div>
                <div class="oi-price">${fmt(i.price * i.qty)}</div>
                <button class="oi-rm" onclick="removeItem('${i.key}')">×</button>
            </div>`;
        }).join('');
    }

    document.getElementById('tot-sub').textContent   = fmt(sub());
    document.getElementById('tot-tax').textContent   = fmt(tax());
    document.getElementById('tot-total').textContent = fmt(tot());
    document.getElementById('btn-charge').disabled   = orderItems.length === 0;
    document.getElementById('btn-charge').textContent = orderItems.length
        ? 'Place Order — ' + fmt(tot())
        : 'Place Order';
}

// ─── Payment ──────────────────────────────────────────────────────────────────

function selectPayMethod(m) {
    payMethod = m;
    document.getElementById('pay-cash').classList.toggle('active', m === 'cash');
    document.getElementById('pay-bank').classList.toggle('active', m === 'bank');
}

function placeOrder() {
    if (!orderItems.length) return;
    const btn = document.getElementById('btn-charge');
    btn.disabled     = true;
    btn.textContent  = 'Processing...';

    nuiFetch('staffBill', {
        customerSrc: customerSrc,
        items: orderItems.map(i => ({ key: i.key, qty: i.qty })),
        payment: payMethod,
    }).then(res => {
        if (res.ok) {
            showToast('✓ Order placed — #' + (res.orderNum || ''));
            orderItems = []; renderOrder();
            setTimeout(() => { nuiPost('closePOS'); document.getElementById('pos').classList.add('hidden'); }, 2000);
        } else {
            placeBtn.disabled = false; placeBtn.textContent = 'Place Order';
            showToast('✗ ' + (res.reason || 'Failed'));
        }
    }).catch(() => {
        placeBtn.disabled = false; placeBtn.textContent = 'Place Order';
    });
}

function closePos() {
    // Hide immediately on JS side — don't wait for Lua round-trip
    document.getElementById('pos').classList.add('hidden');
    // Tell parent router to hide the frame and release NUI focus
    window.parent.postMessage({ action: 'closePOS', fromESC: false }, '*');
    // Also fire the Lua callback to release SetNuiFocus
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
        : 'rpxburgershot';
}
