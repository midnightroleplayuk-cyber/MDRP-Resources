// rpxcluckinjob — Cart State v2.2

const Cart = (() => {
    let items = [];
    const TAX = 0.08;
    const sub  = () => items.reduce((s, c) => s + c.price * c.qty, 0);
    const tax  = () => parseFloat((sub() * TAX).toFixed(2));
    const tot  = () => parseFloat((sub() + tax()).toFixed(2));
    const fmt  = n => '£' + Number(n).toFixed(2);
    const cnt  = () => items.reduce((s, c) => s + c.qty, 0);

    function getMenuItem(key) {
        // Try live menu first, then static
        if (typeof getMenu === 'function') {
            const m = getMenu();
            if (m && m[key]) return m[key];
        }
        if (typeof STATIC_MENU !== 'undefined' && STATIC_MENU[key]) return STATIC_MENU[key];
        return null;
    }

    function getImg(item) {
        if (!item) return null;
        if (typeof IMGS !== 'undefined' && item.imgKey && IMGS[item.imgKey]) {
            return IMGS[item.imgKey];
        }
        return null;
    }

    function add(key) {
        const menuItem = getMenuItem(key);
        if (!menuItem) return;
        const ex = items.find(c => c.key === key);
        if (ex) {
            ex.qty++;
        } else {
            items.push({
                key:    key,
                name:   menuItem.name,
                price:  menuItem.price,
                desc:   menuItem.desc || '',
                imgKey: menuItem.imgKey || null,
                emoji:  menuItem.emoji || '🍔',
                qty:    1,
            });
        }
        _update();
        _toast('✓  ' + menuItem.name + ' added');
    }

    function remove(key) {
        items = items.filter(c => c.key !== key);
        _update();
        renderList();
    }

    function changeQty(key, delta) {
        const c = items.find(x => x.key === key);
        if (!c) return;
        c.qty += delta;
        if (c.qty <= 0) { remove(key); return; }
        _update();
        renderList();
    }

    function clear() {
        items = [];
        _update();
    }

    function getItems() { return [...items]; }

    function _update() {
        if (typeof onCartUpdate === 'function') onCartUpdate(cnt(), sub());
    }

    function renderList() {
        const list   = document.getElementById('cart-list');
        const cntEl  = document.getElementById('cart-item-count');
        const n      = cnt();
        if (cntEl) cntEl.textContent = n + ' item' + (n !== 1 ? 's' : '');
        if (!list) return;

        if (!items.length) {
            list.innerHTML = `<div style="text-align:center;padding:50px 16px;color:#bbb;">
                <div style="font-size:44px;margin-bottom:10px;">🛒</div>
                <div style="font-size:13px;font-weight:700;color:#bbb;">Cart is empty</div>
                <div style="font-size:10px;margin-top:6px;color:#ccc;">Tap items from the menu to add</div>
            </div>`;
        } else {
            list.innerHTML = items.map(c => {
                const img = getImg(c);
                const imgTag = img
                    ? `<img class="ci-img" src="${img}" alt="${c.name}"/>`
                    : `<div class="ci-img" style="display:flex;align-items:center;justify-content:center;font-size:22px;">${c.emoji}</div>`;
                return `<div class="cart-item">
                    ${imgTag}
                    <div class="ci-in">
                        <div class="ci-name">${c.name}</div>
                        <div class="ci-desc">${c.desc}</div>
                    </div>
                    <div class="qty-ctrl">
                        <button class="qty-btn" onclick="Cart.changeQty('${c.key}',-1)">−</button>
                        <div class="qty-num">${c.qty}</div>
                        <button class="qty-btn" onclick="Cart.changeQty('${c.key}',1)">+</button>
                    </div>
                    <div class="ci-price">${fmt(c.price * c.qty)}</div>
                    <button class="remove-btn" onclick="Cart.remove('${c.key}')">×</button>
                </div>`;
            }).join('');
        }

        const ss = document.getElementById('sum-sub');   if (ss) ss.textContent = fmt(sub());
        const st = document.getElementById('sum-tax');   if (st) st.textContent = fmt(tax());
        const so = document.getElementById('sum-total'); if (so) so.textContent = fmt(tot());
    }

    function renderPaySummary() {
        const ps = document.getElementById('pay-sub');   if (ps) ps.textContent = fmt(sub());
        const pt = document.getElementById('pay-tax');   if (pt) pt.textContent = fmt(tax());
        const po = document.getElementById('pay-total'); if (po) po.textContent = fmt(tot());
        const pi = document.getElementById('pay-items');
        if (pi) {
            pi.innerHTML = items.map(c =>
                `<div class="pay-item-row">
                    <span class="pay-item-name">${c.name} ×${c.qty}</span>
                    <span class="pay-item-price">${fmt(c.price * c.qty)}</span>
                </div>`
            ).join('') || '<div style="font-size:9px;color:#bbb;padding:4px 0;">No items</div>';
        }
    }

    let _toastTimer = null;
    function _toast(msg) {
        let t = document.getElementById('kiosk-toast');
        if (!t) {
            t = document.createElement('div');
            t.id = 'kiosk-toast';
            t.style.cssText = [
                'position:fixed;bottom:18px;left:50%;',
                'transform:translateX(-50%) translateY(10px);',
                'background:#111;border:1.5px solid #d69411;border-radius:8px;',
                'padding:9px 18px;font-size:11px;font-weight:700;color:#fff;',
                'z-index:9999;opacity:0;transition:all 0.22s;white-space:nowrap;',
                'pointer-events:none;font-family:"Inter",sans-serif;',
            ].join('');
            document.body.appendChild(t);
        }
        t.textContent = msg;
        t.style.opacity = '1';
        t.style.transform = 'translateX(-50%) translateY(0)';
        clearTimeout(_toastTimer);
        _toastTimer = setTimeout(() => {
            t.style.opacity = '0';
            t.style.transform = 'translateX(-50%) translateY(10px)';
        }, 2000);
    }

    return { add, remove, changeQty, clear, getItems, sub, tax, tot, fmt, cnt, renderList, renderPaySummary };
})();
