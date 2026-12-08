const resourceName = window.GetParentResourceName ? GetParentResourceName() : 'rpxmultibar';

let tillDrinks = {};
let tillCategories = [];
let tillBarId = null;
let activeCategory = null;
let bill = {}; // { drinkId: { label, price, qty } }

const categoryIcons = {
    'Cocktails': 'ti-glass-cocktail',
    'Beer': 'ti-beer',
    'Spirits': 'ti-bottle',
    'Shots': 'ti-flask',
    'Wine': 'ti-glass-full',
    'Soft Drinks': 'ti-cup'
};

function slug(text) {
    return text.toLowerCase().replace(/\s+/g, '-');
}

function renderTiles() {
    const grid = document.getElementById('category-tiles');
    let html = '';

    for (const cat of tillCategories) {
        const count = Object.values(tillDrinks).filter(d => d.category === cat).length;
        html += `
            <div class="tile tile-${slug(cat)} ${cat === activeCategory ? 'selected' : ''}" data-cat="${cat}">
                <i class="ti ${categoryIcons[cat] || 'ti-tag'}" aria-hidden="true"></i>
                <span class="tile-name">${cat}</span>
                <span class="tile-count">${count} items</span>
            </div>`;
    }

    html += `<div class="tile tile-discounts" data-action="discounts"><i class="ti ti-percentage" aria-hidden="true"></i><span class="tile-name">Discounts</span></div>`;
    html += `<div class="tile tile-scan" data-action="scan"><span class="tile-name">Scan</span></div>`;

    grid.innerHTML = html;

    grid.querySelectorAll('.tile[data-cat]').forEach(el => {
        el.addEventListener('click', () => {
            activeCategory = el.dataset.cat;
            renderTiles();
            renderDrinkGrid();
        });
    });
}

function renderDrinkGrid() {
    const grid = document.getElementById('drink-grid');
    if (!activeCategory) { grid.innerHTML = ''; return; }

    const items = Object.entries(tillDrinks).filter(([, d]) => d.category === activeCategory);

    grid.innerHTML = items.map(([id, d]) => `
        <div class="drink-card" data-id="${id}">
            <div class="drink-icon">
                <img src="images/drinks/${id}.png" onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                <i class="ti ti-glass-cocktail" style="display:none;" aria-hidden="true"></i>
            </div>
            <div class="drink-name">${d.label}</div>
            <div class="drink-price">£${d.price}</div>
        </div>`).join('');

    grid.querySelectorAll('.drink-card').forEach(el => {
        el.addEventListener('click', () => addToBill(el.dataset.id));
    });
}

function addToBill(id) {
    const drink = tillDrinks[id];
    if (!drink) return;

    if (bill[id]) {
        bill[id].qty++;
    } else {
        bill[id] = { label: drink.label, price: drink.price, qty: 1 };
    }
    renderBill();
}

function changeQty(id, delta) {
    if (!bill[id]) return;
    bill[id].qty += delta;
    if (bill[id].qty <= 0) delete bill[id];
    renderBill();
}

function renderBill() {
    const linesEl = document.getElementById('bill-lines');
    const entries = Object.entries(bill);

    if (entries.length === 0) {
        linesEl.innerHTML = '<div class="bill-empty" id="bill-empty">No items yet — tap a drink to add it</div>';
        document.getElementById('bill-total').textContent = '£0';
        document.getElementById('pay-btn').disabled = true;
        return;
    }

    linesEl.innerHTML = entries.map(([id, line]) => `
        <div class="bill-line" data-id="${id}">
            <span>${line.qty}x ${line.label}</span>
            <div class="qty-controls">
                <button data-action="dec">-</button>
                <span>£${line.price * line.qty}</span>
                <button data-action="inc">+</button>
            </div>
        </div>`).join('');

    linesEl.querySelectorAll('button').forEach(btn => {
        btn.addEventListener('click', () => {
            const id = btn.closest('.bill-line').dataset.id;
            changeQty(id, btn.dataset.action === 'inc' ? 1 : -1);
        });
    });

    const total = entries.reduce((sum, [, l]) => sum + l.price * l.qty, 0);
    document.getElementById('bill-total').textContent = `£${total}`;
    document.getElementById('pay-btn').disabled = false;
}

function closeCashier() {
    document.getElementById('cashier').classList.remove('visible');
    fetch(`https://${resourceName}/closeCashier`, { method: 'POST' }).catch(() => {});
}

document.getElementById('cashier-close').addEventListener('click', closeCashier);

document.getElementById('pay-btn').addEventListener('click', () => {
    const order = Object.entries(bill).map(([id, line]) => ({ id, qty: line.qty }));
    if (order.length === 0) return;

    fetch(`https://${resourceName}/requestPay`, {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ barId: tillBarId, order })
    }).catch(() => {});
});

window.addEventListener('keydown', e => {
    if (e.key === 'Escape' && document.getElementById('cashier').classList.contains('visible')) {
        closeCashier();
    }
});

window.addEventListener('message', event => {
    const data = event.data;

    if (data.action === 'openCashier') {
        tillBarId = data.barId;
        tillDrinks = data.drinks;
        tillCategories = data.categories;
        activeCategory = tillCategories[0] || null;
        bill = {};

        document.getElementById('till-bar-name').textContent = data.barLabel;
        document.getElementById('bill-bar-name').textContent = data.barLabel;
        document.getElementById('prices-btn').style.display = data.isBoss ? 'flex' : 'none';
        renderTiles();
        renderDrinkGrid();
        renderBill();

        document.getElementById('cashier').classList.add('visible');
    }

    if (data.action === 'paySuccess') {
        bill = {};
        renderBill();
    }
});

// ==========================================================
// PRICE EDITOR (boss only — client Lua only shows the button for
// bosses, and the server re-checks the grade regardless)
// ==========================================================
function renderPriceRows() {
    const rows = document.getElementById('price-rows');
    const entries = Object.entries(tillDrinks).sort((a, b) => a[1].label.localeCompare(b[1].label));

    rows.innerHTML = entries.map(([id, d]) => `
        <div class="price-row" data-id="${id}">
            <span class="name">${d.label}</span>
            <div class="edit-controls">
                <input type="number" min="0" value="${d.price}">
                <button class="save-btn">Save</button>
            </div>
        </div>`).join('');

    rows.querySelectorAll('.price-row').forEach(row => {
        const id = row.dataset.id;
        const input = row.querySelector('input');
        const btn = row.querySelector('.save-btn');

        btn.addEventListener('click', () => {
            const newPrice = parseInt(input.value, 10);
            if (isNaN(newPrice) || newPrice < 0) return;

            fetch(`https://${resourceName}/setDrinkPrice`, {
                method: 'POST', headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ barId: tillBarId, drinkId: id, price: newPrice })
            }).catch(() => {});
        });
    });
}

document.getElementById('prices-btn').addEventListener('click', () => {
    renderPriceRows();
    document.getElementById('price-editor').classList.add('visible');
});

document.getElementById('prices-close').addEventListener('click', () => {
    document.getElementById('price-editor').classList.remove('visible');
});

// Client Lua echoes the confirmed price back here once the server accepts it
window.addEventListener('message', event => {
    const data = event.data;
    if (data.action === 'priceSaved') {
        if (tillDrinks[data.drinkId]) tillDrinks[data.drinkId].price = data.price;

        const row = document.querySelector(`.price-row[data-id="${data.drinkId}"] .save-btn`);
        if (row) {
            row.textContent = 'Saved';
            row.classList.add('saved');
            setTimeout(() => { row.textContent = 'Save'; row.classList.remove('saved'); }, 1200);
        }

        renderDrinkGrid();
    }
});
