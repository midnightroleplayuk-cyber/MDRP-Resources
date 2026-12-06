// rpxfishshop — Kiosk NUI App v2.2
// Images are pre-embedded in images.js as the IMGS object

let menuData   = {};
let currentCat = 'all';

// ─── Apply all images immediately when page loads ────────────────────────────
// This runs before any NUI message so the hero background is always set

function applyImages() {
    if (typeof IMGS === 'undefined') return;

    // Hero background
    const heroBg = document.getElementById('hero-bg');
    if (heroBg && IMGS.fs_hero_spread) {
        heroBg.src = IMGS.fs_hero_spread;
        heroBg.style.display = 'block';
    }

    // Promo banner
    const promoImg = document.getElementById('promo-img');
    if (promoImg && IMGS.fs_scampi) promoImg.src = IMGS.fs_scampi;

    // Sidebar category icons
    const sbMap = {
        'sb-meals':   IMGS.fs_codmeal || IMGS.fs_cod,
        'sb-fish':    IMGS.fs_cod,
        'sb-sides':   IMGS.fs_chips,
        'sb-pies':    IMGS.fs_steakpie,
        'sb-chicken': IMGS.fs_chickenstrips,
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

const CATS = ['meals', 'fish', 'sides', 'pies', 'chicken', 'drinks'];
const CAT_LABELS = {
    meals:   'Meals',
    fish:    'Fish',
    sides:   'Chips & Sides',
    pies:    'Pies',
    chicken: 'Chicken',
    drinks:  'Beverages',
};
const CAT_BADGES = { meals: 'Best Value', fish: 'Popular' };

// Static menu — always shown even before server responds
const STATIC_MENU = {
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
    if (promoImg && typeof IMGS !== 'undefined' && IMGS.fs_scampi) promoImg.src = IMGS.fs_scampi;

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
    return window.GetParentResourceName ? window.GetParentResourceName() : 'rpxfishshop';
}

// ESC key closes kiosk from within NUI
document.addEventListener('keydown', e => {
    if (e.key === 'Escape') {
        closeKiosk();
    }
});
