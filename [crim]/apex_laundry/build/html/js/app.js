/* ============================================================
   Apex Laundry — NUI app
   ============================================================ */
(() => {
'use strict';

const RES = (typeof GetParentResourceName === 'function')
    ? GetParentResourceName() : 'apex_laundry';

const $  = (s, r = document) => r.querySelector(s);
const on = (el, ev, cb, opts) => el && el.addEventListener(ev, cb, opts);

const post = (name, data = {}) =>
    fetch(`https://${RES}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data),
    }).then(r => r.json().catch(() => ({}))).catch(() => ({}));

// Fire-and-forget click SFX (no-op server-side unless Config.features.sounds).
const Sound = (alias) => { if (Runtime.features && Runtime.features.sounds) post('play_sound', { alias }); };

// ─── Runtime (filled by the Lua "bootstrap" message) ────
const Runtime = {
    theme: {},
    currency: { symbol: '$', position: 'before' },
    economy: { baseValue: 1000, washTime: 5, cleanerCost: 1, taxPercent: 5, maxCleaners: 500, upgradePayment: 'cash' },
    upgrades: {},
    items: {},
    features: {},
    locale: {},
    colorPresets: [],
    prefs: {},
    player: { dirty: 0, cleaners: 0, upgradeBalance: 0 },
    machine: null,
};

// Per-player UI defaults. brand/bg = null → fall back to Config.theme.
const DEFAULT_PREFS = { brand: null, bg: null, position: 'left', opacity: 1, scale: 1 };
const BG_PRESETS = ['#1A1A1B', '#0A0A0B', '#16161A', '#1C1620', '#141A18', '#1A1416'];

// ─── i18n ───────────────────────────────────────────────
const t = (key, ...args) => {
    let s = (Runtime.locale && Runtime.locale[key]);
    if (s == null) s = key;
    if (args.length) {
        let i = 0;
        s = String(s).replace(/%s/g, () => (i < args.length ? String(args[i++]) : '%s'));
    }
    return s;
};

const esc = (s) => String(s ?? '').replace(/[&<>"']/g, c => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
})[c]);

// ─── Formatters ─────────────────────────────────────────
const fmtMoney = (n) => {
    n = Math.floor(Number(n) || 0);
    const neg = n < 0; n = Math.abs(n);
    const s = n.toLocaleString('en-US');
    const cur = Runtime.currency || { symbol: '$', position: 'before' };
    return (neg ? '-' : '') + (cur.position === 'after' ? `${s} ${cur.symbol}` : `${cur.symbol}${s}`);
};
const fmtInt = (n) => (Math.floor(Number(n) || 0)).toLocaleString('en-US');
// "5h 12m" / "12m" — used for the daily allowance reset countdown.
const fmtSpan = (sec) => {
    sec = Math.max(0, Math.floor(Number(sec) || 0));
    const h = Math.floor(sec / 3600), m = Math.floor((sec % 3600) / 60);
    return h > 0 ? `${h}h ${String(m).padStart(2, '0')}m` : `${Math.max(1, m)}m`;
};
const fmtTime = (sec) => {
    sec = Math.max(0, Math.floor(Number(sec) || 0));
    const h = Math.floor(sec / 3600), m = Math.floor((sec % 3600) / 60), s = sec % 60;
    const pad = (x) => String(x).padStart(2, '0');
    return h > 0 ? `${h}:${pad(m)}:${pad(s)}` : `${pad(m)}:${pad(s)}`;
};
// Cost is money for cash/bank modes, a unit count for item modes.
const fmtCost = (price) => {
    const mode = Runtime.economy.upgradePayment || 'cash';
    if (mode === 'clean_item' || mode === 'dirty_item') return `${fmtInt(price)}×`;
    return fmtMoney(price);
};

// ═══════════════════════════════════════════════════════
// THEME — recompute the full brand ramp from one hex
// ═══════════════════════════════════════════════════════
function _hexToRgb(hex) {
    const h = (hex || '').replace('#', '');
    const n = h.length === 3 ? h.split('').map(c => c + c).join('') : h;
    return { r: parseInt(n.slice(0,2),16)||0, g: parseInt(n.slice(2,4),16)||0, b: parseInt(n.slice(4,6),16)||0 };
}
function _rgbToHsl({ r, g, b }) {
    r/=255; g/=255; b/=255;
    const mx = Math.max(r,g,b), mn = Math.min(r,g,b);
    let h = 0, s = 0; const l = (mx+mn)/2;
    if (mx !== mn) {
        const d = mx - mn;
        s = l > .5 ? d/(2-mx-mn) : d/(mx+mn);
        if (mx === r) h = (g-b)/d + (g < b ? 6 : 0);
        else if (mx === g) h = (b-r)/d + 2;
        else h = (r-g)/d + 4;
        h *= 60;
    }
    return { h, s: s*100, l: l*100 };
}
function _hslToHex(h, s, l) {
    s/=100; l/=100;
    const k = (n) => (n + h/30) % 12;
    const a = s * Math.min(l, 1-l);
    const f = (n) => l - a * Math.max(-1, Math.min(k(n)-3, Math.min(9-k(n), 1)));
    const to = (x) => Math.round(255*x).toString(16).padStart(2,'0');
    return `#${to(f(0))}${to(f(8))}${to(f(4))}`;
}
function applyBrandRamp(hex) {
    const root = document.documentElement.style;
    const { h, s } = _rgbToHsl(_hexToRgb(hex));
    const sat = Math.min(s, 92);
    const ramp = { 50:96, 100:91, 200:82, 300:72, 400:64, 500:56, 600:48, 700:40, 800:32, 900:24 };
    for (const [k, l] of Object.entries(ramp)) root.setProperty(`--brand-${k}`, _hslToHex(h, sat, l));
    const a = (v) => `hsla(${h.toFixed(0)}, ${sat.toFixed(0)}%, 56%, ${v})`;
    root.setProperty('--brand-a05', a(.05)); root.setProperty('--brand-a08', a(.08));
    root.setProperty('--brand-a12', a(.12)); root.setProperty('--brand-a18', a(.18));
    root.setProperty('--brand-a25', a(.25)); root.setProperty('--brand-a40', a(.40));
}
function applyTheme(theme) {
    if (!theme) return;
    // Recompute the full brand ramp from the chosen hex. --accent and
    // --accent-a* are defined in CSS as var(--brand-*), so they follow
    // the brand automatically (flat, bossmenu-style — no separate accent).
    if (theme.brand) applyBrandRamp(theme.brand);
}

// ── Per-player layout (position / size / opacity), live via CSS vars ──
function applyLayout(p) {
    const panel = $('#panel'); if (!panel) return;
    const pos = p.position || 'left';
    if (pos === 'center') {
        panel.style.setProperty('--ui-left', '50%');
        panel.style.setProperty('--ui-right', 'auto');
        panel.style.setProperty('--ui-tx', '-50%');
        panel.style.transformOrigin = 'center center';
    } else if (pos === 'right') {
        panel.style.setProperty('--ui-left', 'auto');
        panel.style.setProperty('--ui-right', '3.4vw');
        panel.style.setProperty('--ui-tx', '0px');
        panel.style.transformOrigin = 'right center';
    } else {
        panel.style.setProperty('--ui-left', '3.4vw');
        panel.style.setProperty('--ui-right', 'auto');
        panel.style.setProperty('--ui-tx', '0px');
        panel.style.transformOrigin = 'left center';
    }
    panel.style.setProperty('--ui-scale', String(p.scale || 1));
    panel.style.setProperty('--ui-opacity', String(p.opacity != null ? p.opacity : 1));
}

// Apply a full prefs object (brand + background + layout). Missing
// brand/bg fall back to the server default (Config.theme).
function applyPrefs(p) {
    p = Object.assign({}, DEFAULT_PREFS, p || {});
    Runtime.prefs = p;
    applyTheme({ brand: p.brand || (Runtime.theme && Runtime.theme.brand) || '#ff5be4' });
    const bg = p.bg || (Runtime.theme && Runtime.theme.bgCard) || '#1A1A1B';
    document.documentElement.style.setProperty('--bg-card', bg);
    applyLayout(p);
}

function applyLocale(loc) {
    if (!loc) return;
    Runtime.locale = loc;
    if (loc.__lang) { try { document.documentElement.lang = loc.__lang; } catch (_) {} }
    document.querySelectorAll('[data-i18n]').forEach(el => {
        const v = loc[el.dataset.i18n]; if (v != null) el.textContent = v;
    });
    document.querySelectorAll('[data-i18n-aria]').forEach(el => {
        const v = loc[el.dataset.i18nAria]; if (v != null) el.setAttribute('aria-label', v);
    });
    document.querySelectorAll('[data-i18n-ph]').forEach(el => {
        const v = loc[el.dataset.i18nPh]; if (v != null) el.setAttribute('placeholder', v);
    });
    const f = $('#wm-first'), s = $('#wm-second');
    if (loc.wm_first && f)  f.textContent = loc.wm_first;
    if (loc.wm_second && s) s.textContent = loc.wm_second;
}

// ═══════════════════════════════════════════════════════
// NOTIFICATIONS (built-in fallback toast)
// ═══════════════════════════════════════════════════════
const ICONS = { success: 'fa-circle-check', error: 'fa-circle-xmark', warning: 'fa-triangle-exclamation', info: 'fa-circle-info' };
function Notify(p) {
    const wrap = $('#notify-container'); if (!wrap) return;
    const kind = p.type || 'info';
    const el = document.createElement('div');
    el.className = `toast is-${kind}`;
    el.innerHTML = `
        <div class="toast-ic"><i class="fa-solid ${ICONS[kind] || ICONS.info}"></i></div>
        <div class="toast-body">
            <div class="toast-title">${esc(p.title || 'Laundromat')}</div>
            <div class="toast-msg">${esc(p.message || '')}</div>
        </div>`;
    wrap.appendChild(el);
    setTimeout(() => {
        el.style.transition = 'opacity .25s, transform .25s';
        el.style.opacity = '0'; el.style.transform = 'translateX(12px)';
        setTimeout(() => el.remove(), 260);
    }, Math.max(1500, p.duration || 4500));
}

// ═══════════════════════════════════════════════════════
// IN-WORLD ICON
// ═══════════════════════════════════════════════════════
const WorldIcon = (() => {
    const el = $('#world-3d-icon');
    return {
        show(msg) {
            if (!el) return;
            const x = (Number(msg.x) || 0) * window.innerWidth;
            const y = (Number(msg.y) || 0) * window.innerHeight;
            const scale = Number(msg.scale) || 1;
            el.style.left = x + 'px';
            el.style.top  = y + 'px';
            el.style.transform = `translate(-50%, -50%) scale(${scale})`;
            const ic = $('#w3d-icon'); if (ic) ic.className = 'fa-solid fa-' + (msg.icon || 'soap');
            const lbl = $('#w3d-label'); if (lbl && msg.label) lbl.textContent = msg.label;
            const keyEl = document.querySelector('.w3d-key'); if (keyEl) keyEl.textContent = msg.key || 'E';
            el.hidden = false;
        },
        hide() { if (el) el.hidden = true; },
    };
})();

// ═══════════════════════════════════════════════════════
// PANEL
// ═══════════════════════════════════════════════════════
const RING_R = 76;
const RING_C = 2 * Math.PI * RING_R;

const Panel = (() => {
    const el = $('#panel');
    let timer = null;
    let remaining = 0, total = 0, ready = false;

    function stopTimer() { if (timer) { clearInterval(timer); timer = null; } }

    function setStatus() {
        const pill = $('#status-pill'), txt = $('#status-text');
        if (!pill || !txt) return;
        const m = Runtime.machine;
        pill.classList.remove('is-idle', 'is-washing', 'is-ready');
        if (m && m.progress) {
            if (ready || m.progress.ready) { pill.classList.add('is-ready'); txt.textContent = t('ui_status_ready'); }
            else { pill.classList.add('is-washing'); txt.textContent = t('ui_status_washing'); }
        } else {
            pill.classList.add('is-idle'); txt.textContent = t('ui_status_idle');
        }
    }

    // ── Cleaners card (static markup, dynamic numbers) ──
    function renderCleaners() {
        const m = Runtime.machine, eco = Runtime.economy;
        const max = eco.maxCleaners || 500;
        const cnt = (m && m.cleaners) || 0;
        $('#cleaners-count').textContent = fmtInt(cnt);
        $('#cleaners-max').textContent = '/ ' + fmtInt(max);
        const fill = $('#cleaners-fill');
        const pct = Math.max(0, Math.min(100, (cnt / max) * 100));
        fill.style.width = pct + '%';
        fill.classList.toggle('is-empty', cnt <= 0);
        fill.classList.toggle('is-low', cnt > 0 && pct < 20);
        $('#player-cleaners').textContent = fmtInt(Runtime.player.cleaners);
        const dep = $('#btn-deposit');
        if (dep) dep.classList.toggle('is-disabled', (Runtime.player.cleaners || 0) <= 0);
    }

    // ── Wash card ──
    function renderWash() {
        const card = $('#wash-card');
        const m = Runtime.machine;
        if (!card || !m) return;

        if (m.progress) {
            stopTimer();
            total = m.progress.total || 1;
            remaining = Math.max(0, m.progress.remaining || 0);
            ready = m.progress.ready || remaining <= 0;
            const showCancel = Runtime.features.cancel !== false;
            card.innerHTML = `
                <div class="card-head">
                    <div class="card-ic"><i class="fa-solid fa-soap"></i></div>
                    <div class="card-head-tx">
                        <div class="card-title">${esc(t('ui_active'))}</div>
                        <div class="card-sub">${esc(t('ui_wash_sub'))}</div>
                    </div>
                </div>
                <div class="wash-active">
                    <div class="ring-wrap">
                        <svg class="ring" viewBox="0 0 168 168">
                            <defs><linearGradient id="washGrad" x1="0" y1="0" x2="1" y2="1">
                                <stop offset="0" stop-color="var(--brand-500)"></stop>
                                <stop offset="1" stop-color="var(--accent)"></stop>
                            </linearGradient></defs>
                            <circle class="ring-track" cx="84" cy="84" r="${RING_R}"></circle>
                            <circle class="ring-arc" id="ring-arc" cx="84" cy="84" r="${RING_R}"
                                stroke-dasharray="${RING_C}" stroke-dashoffset="${RING_C}"></circle>
                        </svg>
                        <div class="ring-center">
                            <div class="ring-time" id="ring-time">00:00</div>
                            <div class="ring-label">${esc(t('ui_remaining'))}</div>
                            <div class="ring-pct" id="ring-pct">0%</div>
                        </div>
                    </div>
                    <div class="wash-flow">
                        <div class="flow-side">
                            <div class="flow-k">${esc(t('ui_dirty'))}</div>
                            <div class="flow-v dirty">${esc(fmtMoney(m.progress.amount))}</div>
                        </div>
                        <div class="flow-arrow"><i class="fa-solid fa-arrow-right-long"></i></div>
                        <div class="flow-side">
                            <div class="flow-k">${esc(t('ui_payout'))}</div>
                            <div class="flow-v clean">${esc(fmtMoney(m.progress.result))}</div>
                        </div>
                    </div>
                    <div class="wash-actions">
                        ${showCancel ? `<button class="btn btn-danger" id="wash-cancel"><i class="fa-solid fa-xmark"></i>${esc(t('ui_cancel'))}</button>` : ''}
                        <button class="btn btn-success btn-block" id="wash-collect"><i class="fa-solid fa-hand-holding-dollar"></i>${esc(t('ui_collect'))}</button>
                    </div>
                </div>`;
            on($('#wash-cancel'), 'click', confirmCancel);
            on($('#wash-collect'), 'click', () => act('collect', {}, $('#wash-collect')));
            tickRender();
            timer = setInterval(() => {
                if (remaining > 0) { remaining -= 1; tickRender(); }
                if (remaining <= 0 && !ready) { ready = true; tickRender(); setStatus(); }
            }, 1000);
        } else {
            stopTimer(); ready = false;
            // Preserve any amount the player is mid-typing across a
            // re-render (e.g. a machineChanged push from another actor).
            const prevInput = $('#wash-input');
            const prevVal = prevInput ? prevInput.value : '';
            const hadFocus = document.activeElement === prevInput;
            const sym = Runtime.currency.symbol || '$';
            card.innerHTML = `
                <div class="card-head">
                    <div class="card-ic ic-green"><i class="fa-solid fa-money-bill-transfer"></i></div>
                    <div class="card-head-tx">
                        <div class="card-title">${esc(t('ui_wash'))}</div>
                        <div class="card-sub">${esc(t('ui_wash_sub'))}</div>
                    </div>
                </div>
                <div class="wash-amount">
                    <span class="cur">${esc(sym)}</span>
                    <input id="wash-input" type="number" min="1" inputmode="numeric" placeholder="${esc(t('ui_amount_ph'))}">
                    <button class="chip" id="wash-max" type="button">${esc(t('ui_max'))}</button>
                </div>
                ${dailyMarkup()}
                <div class="stat-grid">
                    <div class="stat"><div class="stat-k"><i class="fa-solid fa-box-open"></i>${esc(t('ui_on_hand'))}</div><div class="stat-v" id="st-dirty">${esc(fmtMoney(Runtime.player.dirty))}</div></div>
                    <div class="stat"><div class="stat-k"><i class="fa-solid fa-bottle-droplet"></i>${esc(t('ui_needs'))}</div><div class="stat-v" id="st-need">0</div></div>
                    <div class="stat"><div class="stat-k"><i class="fa-solid fa-gauge-high"></i>${esc(t('ui_capacity'))}</div><div class="stat-v" id="st-cap">${esc(fmtMoney(m.limit))}</div></div>
                    <div class="stat"><div class="stat-k"><i class="fa-solid fa-hand-holding-dollar"></i>${esc(t('ui_you_get'))}</div><div class="stat-v is-good" id="st-get">${esc(sym)}0</div></div>
                </div>
                <button class="btn btn-primary btn-block btn-lg is-disabled" id="wash-start"><i class="fa-solid fa-soap"></i>${esc(t('ui_start'))}</button>`;
            const input = $('#wash-input');
            if (prevVal) input.value = prevVal;
            on(input, 'input', updateWashCalc);
            on(input, 'keydown', (e) => { if (e.key === 'Enter') startWash(); });
            on($('#wash-max'), 'click', () => {
                let cap = m.limit || 0;
                const dl = dailyLeft();
                if (dl !== null) cap = Math.min(cap, dl);
                input.value = String(Math.min(cap, Math.floor(Runtime.player.dirty || 0)) || cap);
                updateWashCalc(); input.focus();
            });
            on($('#wash-start'), 'click', startWash);
            updateWashCalc();
            if (hadFocus) input.focus();
        }
    }

    function tickRender() {
        const arc = $('#ring-arc'), time = $('#ring-time'), pct = $('#ring-pct');
        if (!arc) return;
        const done = total > 0 ? (total - remaining) / total : 1;
        const clamped = Math.max(0, Math.min(1, done));
        arc.style.strokeDashoffset = String(RING_C * (1 - clamped));
        if (time) time.textContent = ready ? t('ui_complete') : fmtTime(remaining);
        if (pct) pct.textContent = Math.round(clamped * 100) + '%';
        const collect = $('#wash-collect');
        if (collect) collect.classList.toggle('is-disabled', !ready);
    }

    function updateWashCalc() {
        const m = Runtime.machine, eco = Runtime.economy;
        const input = $('#wash-input'); if (!input) return;
        const amount = Math.floor(Number(input.value) || 0);
        const base = eco.baseValue || 1000;
        const need = amount > 0 ? Math.ceil(amount / base) * (eco.cleanerCost || 1) : 0;
        const tax = Math.floor(amount * ((eco.taxPercent || 0) / 100));
        const get = Math.max(0, amount - tax);

        const needEl = $('#st-need'), getEl = $('#st-get');
        if (needEl) {
            needEl.textContent = fmtInt(need);
            needEl.classList.toggle('is-bad', need > ((m && m.cleaners) || 0));
            needEl.classList.remove('is-good');
        }
        if (getEl) getEl.textContent = fmtMoney(get);

        const overCap = amount > (m.limit || 0);
        const noDirty = amount > (Runtime.player.dirty || 0);
        const noClean = need > ((m && m.cleaners) || 0);
        // Daily allowance (Config.dailyLimit): never start past what is left.
        const dl = dailyLeft();
        const overDaily = dl !== null && amount > dl;
        const daily = $('#daily');
        if (daily) {
            daily.classList.toggle('is-over', overDaily && amount > 0);
            const over = overDaily && amount > 0;
            const warn = $('#daily-over'), used = $('#daily-used');
            if (warn) warn.hidden = !over;
            if (used) used.hidden = over;
        }
        const valid = amount > 0 && !overCap && !noDirty && !noClean && !overDaily;
        const start = $('#wash-start');
        if (start) start.classList.toggle('is-disabled', !valid);
    }

    // Daily allowance left for this player's pool, or null = no limit.
    function dailyLeft() {
        const d = Runtime.player && Runtime.player.daily;
        if (!d || !d.enabled || d.unlimited) return null;
        if (d.blocked) return 0;
        return Math.max(0, Math.floor(d.remaining || 0));
    }

    function dailyMarkup() {
        const d = Runtime.player && Runtime.player.daily;
        if (!d || !d.enabled) return '';
        if (d.unlimited) {
            return `<div class="daily is-free" id="daily"><div class="daily-top">
                <span class="daily-k"><i class="fa-solid fa-calendar-day"></i>${esc(t('ui_daily'))}</span>
                <b class="daily-left">${esc(t('ui_daily_unlimited'))}</b></div></div>`;
        }
        if (d.blocked) {
            return `<div class="daily is-over" id="daily"><div class="daily-top">
                <span class="daily-k"><i class="fa-solid fa-calendar-day"></i>${esc(t('ui_daily'))}</span>
                <b class="daily-left">${esc(t('ui_daily_blocked'))}</b></div></div>`;
        }
        const limit = Math.max(0, d.limit || 0), used = Math.max(0, d.used || 0);
        const pct = limit > 0 ? Math.min(100, (used / limit) * 100) : 100;
        const left = Math.max(0, d.remaining || 0);
        const tone = left <= 0 ? 'is-empty' : (pct >= 80 ? 'is-low' : '');
        const who = d.kind === 'gang' && d.label ? ` · ${esc(d.label)}` : '';
        return `<div class="daily ${tone}" id="daily">
            <div class="daily-top">
                <span class="daily-k"><i class="fa-solid fa-calendar-day"></i>${esc(t('ui_daily'))}${who}</span>
                <b class="mono daily-left">${esc(t('ui_daily_left', fmtMoney(left)))}</b>
            </div>
            <div class="daily-bar"><span style="width:${pct.toFixed(1)}%"></span></div>
            <div class="daily-sub">
                <span class="mono" id="daily-used">${esc(t('ui_daily_used', fmtMoney(used), fmtMoney(limit)))}</span>
                <span id="daily-over" class="daily-warn" hidden>${esc(t('ui_daily_over'))}</span>
                <span>${esc(t('ui_daily_reset', fmtSpan(d.resetIn)))}</span>
            </div>
        </div>`;
    }

    function startWash() {
        const input = $('#wash-input'); if (!input) return;
        const amount = Math.floor(Number(input.value) || 0);
        if (amount <= 0) return;
        act('start_wash', { amount }, $('#wash-start'));
    }

    // ── Upgrades ──
    function renderUpgrades() {
        const wrap = $('#upg-wrap'), grid = $('#upg-grid');
        const ups = Runtime.upgrades || {}, feats = Runtime.features || {};
        const m = Runtime.machine;
        if (!grid || !m) return;
        const order = [
            { key: 'efficiency', feat: 'upgradeEffic' },
            { key: 'potency',    feat: 'upgradePotncy' },
        ];
        let html = '';
        let any = false;
        for (const { key, feat } of order) {
            const def = ups[key];
            if (!def || def.enabled === false) continue;
            if (feats[feat] === false || feats.upgrades === false) continue;
            any = true;
            const levels = def.levels || [];
            const max = levels.length;
            const cur = (m.upgrades && m.upgrades[key]) || 0;
            const maxed = cur >= max;
            const price = maxed ? 0 : (levels[cur] && levels[cur].price) || 0;
            const cant = !maxed && (Runtime.player.upgradeBalance || 0) < price;
            let segs = '';
            for (let i = 0; i < max; i++) segs += `<div class="seg ${i < cur ? 'on' : ''}"></div>`;
            html += `
                <div class="upg-card ${maxed ? 'maxed' : ''}">
                    <div class="upg-top">
                        <div class="upg-ic"><i class="${esc(def.icon || 'fa-solid fa-arrow-up')}"></i></div>
                        <div class="upg-meta">
                            <div class="upg-name">${esc(t('up_' + key))}
                                <span class="upg-info"><i class="fa-solid fa-circle-info"></i>
                                    <span class="tip">${esc(t('up_' + key + '_desc'))}</span>
                                </span>
                            </div>
                            <div class="upg-lvl">${esc(t('ui_level'))} <b>${cur}</b> / ${max}</div>
                        </div>
                    </div>
                    <div class="segs">${segs}</div>
                    <div class="upg-foot">
                        ${maxed
                            ? `<span class="maxed-tag"><i class="fa-solid fa-check"></i>${esc(t('ui_max_level'))}</span>`
                            : `<div class="upg-price ${cant ? 'cant' : ''}">${esc(t('ui_upgrade'))} · <b>${esc(fmtCost(price))}</b></div>
                               <button class="btn btn-primary ${cant ? 'is-disabled' : ''}" data-upg="${key}" data-price="${price}">${esc(t('ui_upgrade'))}</button>`}
                    </div>
                </div>`;
        }
        grid.innerHTML = html;
        if (wrap) wrap.hidden = !any;
        grid.querySelectorAll('[data-upg]').forEach(btn => {
            on(btn, 'click', () => confirmUpgrade(btn.dataset.upg, Number(btn.dataset.price)));
        });
    }

    // ── Footer meta ──
    function renderMeta() {
        const eco = Runtime.economy, m = Runtime.machine;
        $('#meta-tax').textContent = (eco.taxPercent || 0) + '%';
        $('#meta-speed').textContent = `${eco.washTime || 0}s / ${fmtMoney(eco.baseValue || 0)}`;
        $('#meta-cap').textContent = fmtMoney((m && m.limit) || 0);
    }

    function render() {
        const m = Runtime.machine; if (!m) return;
        const lbl = $('#machine-label'); if (lbl) lbl.textContent = m.label || t('ui_subtitle');
        setStatus();
        renderCleaners();
        renderWash();
        renderUpgrades();
        renderMeta();
    }

    return {
        open(p) {
            if (p.machine) Runtime.machine = p.machine;
            if (p.player)  Runtime.player = p.player;
            el.hidden = false;
            el.style.animation = 'none'; el.offsetHeight; el.style.animation = '';
            render();
        },
        update(p) {
            if (p.machine) Runtime.machine = p.machine;
            if (p.player)  Runtime.player = p.player;
            if (el.hidden) return;
            render();
        },
        close() {
            stopTimer();
            el.hidden = true;
            Modal.close();
        },
    };
})();

// ═══════════════════════════════════════════════════════
// MODAL
// ═══════════════════════════════════════════════════════
const Modal = (() => {
    const scrim = $('#modal');
    let onOk = null;
    const inp = () => $('#modal-input');
    function close() { if (scrim) scrim.hidden = true; onOk = null; if (inp()) inp().hidden = true; }
    // `input` = { value, placeholder } turns the modal into a prompt; the
    // typed value is passed to onConfirm.
    function open({ icon, iconClass, title, text, confirmText, confirmClass, onConfirm, input }) {
        const ic = $('#modal-ic');
        ic.className = 'modal-ic' + (iconClass ? ' ' + iconClass : '');
        ic.innerHTML = `<i class="fa-solid ${icon || 'fa-triangle-exclamation'}"></i>`;
        $('#modal-title').textContent = title || '';
        $('#modal-text').innerHTML = text || '';
        const cf = $('#modal-confirm');
        cf.textContent = confirmText || t('md_confirm');
        cf.className = 'btn ' + (confirmClass || 'btn-primary');
        const field = inp();
        if (field) {
            field.hidden = !input;
            if (input) { field.value = input.value || ''; field.placeholder = input.placeholder || ''; }
        }
        onOk = onConfirm;
        scrim.hidden = false;
        if (input && field) setTimeout(() => { field.focus(); field.select(); }, 30);
    }
    function confirm() {
        const f = onOk; const v = inp() && !inp().hidden ? inp().value : undefined;
        close(); if (f) f(v);
    }
    on($('#modal-confirm'), 'click', confirm);
    on($('#modal-cancel'), 'click', close);
    on($('#modal-input'), 'keydown', (e) => { if (e.key === 'Enter') confirm(); });
    on(scrim, 'click', (e) => { if (e.target === scrim) close(); });
    return { open, close, isOpen: () => scrim && !scrim.hidden };
})();

// ═══════════════════════════════════════════════════════
// SETTINGS (per-player — persisted via KVP through Lua)
// ═══════════════════════════════════════════════════════
const Settings = (() => {
    const scrim = $('#settings');
    const persist = () => post('save_prefs', Runtime.prefs);

    function renderSwatches() {
        const presets = (Runtime.colorPresets && Runtime.colorPresets.length)
            ? Runtime.colorPresets : ['#ff5be4'];
        const brandWrap = $('#set-brand');
        brandWrap.innerHTML = presets.map(c =>
            `<div class="swatch" data-brand="${esc(c)}" style="background:${esc(c)}"></div>`).join('');
        const bgWrap = $('#set-bg');
        bgWrap.innerHTML = BG_PRESETS.map(c =>
            `<div class="swatch" data-bg="${esc(c)}" style="background:${esc(c)}"></div>`).join('');
        brandWrap.querySelectorAll('[data-brand]').forEach(el => on(el, 'click', () => {
            Runtime.prefs.brand = el.dataset.brand; applyPrefs(Runtime.prefs); persist(); sync();
        }));
        bgWrap.querySelectorAll('[data-bg]').forEach(el => on(el, 'click', () => {
            Runtime.prefs.bg = el.dataset.bg; applyPrefs(Runtime.prefs); persist(); sync();
        }));
    }

    function sync() {
        const p = Runtime.prefs;
        const curBrand = String(p.brand || (Runtime.theme && Runtime.theme.brand) || '').toLowerCase();
        $('#set-brand').querySelectorAll('[data-brand]').forEach(el =>
            el.classList.toggle('active', (el.dataset.brand || '').toLowerCase() === curBrand));
        const curBg = String(p.bg || (Runtime.theme && Runtime.theme.bgCard) || '#1A1A1B').toLowerCase();
        $('#set-bg').querySelectorAll('[data-bg]').forEach(el =>
            el.classList.toggle('active', (el.dataset.bg || '').toLowerCase() === curBg));
        $('#set-pos').querySelectorAll('[data-pos]').forEach(el =>
            el.classList.toggle('active', el.dataset.pos === (p.position || 'left')));
        $('#set-size').querySelectorAll('[data-size]').forEach(el =>
            el.classList.toggle('active', Number(el.dataset.size) === Number(p.scale || 1)));
        const op = Math.round((p.opacity != null ? p.opacity : 1) * 100);
        const slider = $('#set-opacity'); if (slider) slider.value = String(op);
        const ov = $('#set-opacity-val'); if (ov) ov.textContent = op + '%';
    }

    on($('#set-pos'), 'click', (e) => {
        const b = e.target.closest('[data-pos]'); if (!b) return;
        Runtime.prefs.position = b.dataset.pos; applyLayout(Runtime.prefs); persist(); sync();
    });
    on($('#set-size'), 'click', (e) => {
        const b = e.target.closest('[data-size]'); if (!b) return;
        Runtime.prefs.scale = Number(b.dataset.size); applyLayout(Runtime.prefs); persist(); sync();
    });
    on($('#set-opacity'), 'input', (e) => {
        Runtime.prefs.opacity = Number(e.target.value) / 100;
        const ov = $('#set-opacity-val'); if (ov) ov.textContent = e.target.value + '%';
        applyLayout(Runtime.prefs);
    });
    on($('#set-opacity'), 'change', persist);
    on($('#settings-close'), 'click', () => close());
    on($('#settings-reset'), 'click', () => {
        Runtime.prefs = Object.assign({}, DEFAULT_PREFS);
        applyPrefs(Runtime.prefs); persist(); renderSwatches(); sync();
    });
    on(scrim, 'click', (e) => { if (e.target === scrim) close(); });

    function open() { renderSwatches(); sync(); scrim.hidden = false; }
    function close() { scrim.hidden = true; }
    return { open, close, isOpen: () => !scrim.hidden };
})();

on($('#btn-settings'), 'click', () => Settings.open());

// ═══════════════════════════════════════════════════════
// CUSTOM DROPDOWN (themed) — used by the creator menu
// ═══════════════════════════════════════════════════════
function closeAllDropdowns() {
    document.querySelectorAll('.dd.open').forEach(d => {
        d.classList.remove('open');
        const m = d.querySelector('.dd-menu'); if (m) m.hidden = true;
    });
}
document.addEventListener('click', closeAllDropdowns);

function buildDropdown(container, { items, value, placeholder, onPick }) {
    if (!container) return;
    const sel = (items || []).find(i => String(i.value) === String(value));
    container.classList.add('dd');
    container.innerHTML = `
        <button class="dd-btn" type="button">
            <span class="dd-val">${esc(sel ? sel.label : (placeholder || '—'))}</span>
            <i class="fa-solid fa-chevron-down"></i>
        </button>
        <div class="dd-menu" hidden>${
            (items && items.length)
                ? items.map(i => `<div class="dd-item" data-v="${esc(i.value)}">${esc(i.label)}</div>`).join('')
                : '<div class="dd-item muted">—</div>'
        }</div>`;
    const btn  = container.querySelector('.dd-btn');
    const menu = container.querySelector('.dd-menu');
    on(btn, 'click', (e) => {
        e.stopPropagation();
        const isOpen = container.classList.contains('open');
        closeAllDropdowns();
        if (!isOpen) { container.classList.add('open'); menu.hidden = false; }
    });
    menu.querySelectorAll('.dd-item[data-v]').forEach(el => on(el, 'click', (e) => {
        e.stopPropagation();
        container.classList.remove('open'); menu.hidden = true;
        onPick(el.dataset.v, el.textContent);
    }));
}

// ═══════════════════════════════════════════════════════
// ACCESS EDITOR — who can use a machine
//   Public toggle, then three tabs:
//     Jobs     job + minimum grade          → permission.jobGrades
//     Gangs    gang + minimum rank/leader   → permission.gangs
//     Players  specific online players / a typed identifier → permission.owners
//   Used by the creator menu and by the admin "Edit access" modal.
// ═══════════════════════════════════════════════════════
function AccessEditor(root) {
    let opts  = { jobs: [], gangs: [], players: [], gangProvider: 'framework', manualGrades: [] };
    let state = { public: false, jobGrades: {}, gangs: {}, owners: [] };
    let tab   = 'jobs';
    let onChange = null;

    const LEADER = 'leader';
    const gradeLabel = (g) => g.grade === LEADER ? t('cr_leader_only') : (g.label || `${t('cr_grade')} ${g.grade}`);
    const gradeItems = (grades) => grades.map(g => ({ value: g.grade, label: gradeLabel(g) }));

    function gangGrades(name) {
        const g = opts.gangs.find(x => x.name === name);
        if (g && g.grades && g.grades.length) {
            const items = g.grades.slice();
            if (!items.some(x => x.grade === LEADER)) items.push({ grade: LEADER, label: t('cr_leader_only') });
            return items;
        }
        const m = (opts.manualGrades && opts.manualGrades.length) ? opts.manualGrades.slice()
                : [{ grade: 0, label: t('cr_any_member') }, { grade: LEADER, label: t('cr_leader_only') }];
        if (!m.some(x => x.grade === LEADER)) m.push({ grade: LEADER, label: t('cr_leader_only') });
        return m;
    }
    function gangLabel(name) { const g = opts.gangs.find(x => x.name === name); return (g && g.label) || name; }
    function jobLabel(name)  { const j = opts.jobs.find(x => x.name === name);  return (j && j.label) || name; }
    function playerLabel(ident) {
        const p = opts.players.find(x => x.identifier === ident);
        return p ? `${p.name} <span class="ae-id">#${p.src}</span>` : `<span class="mono">${esc(ident)}</span>`;
    }

    const changed = () => { if (onChange) onChange(getPermission()); };

    function render() {
        const counts = {
            jobs: Object.keys(state.jobGrades).length,
            gangs: Object.keys(state.gangs).length,
            players: state.owners.length,
        };
        const badge = (n) => n ? `<span class="ae-badge">${n}</span>` : '';
        root.innerHTML = `
            <div class="ae-top">
                <label class="cm-toggle">
                    <input type="checkbox" class="ae-public" ${state.public ? 'checked' : ''}>
                    <span class="cm-switch"></span>
                    <span>${esc(t('cr_public'))}</span>
                </label>
                <span class="ae-provider">${esc(t('cr_gang_provider', opts.gangProvider || 'framework'))}</span>
            </div>
            <div class="ae-body" ${state.public ? 'hidden' : ''}>
                <div class="ae-tabs">
                    <button type="button" class="ae-tab ${tab === 'jobs' ? 'active' : ''}" data-tab="jobs"><i class="fa-solid fa-briefcase"></i>${esc(t('cr_tab_jobs'))}${badge(counts.jobs)}</button>
                    <button type="button" class="ae-tab ${tab === 'gangs' ? 'active' : ''}" data-tab="gangs"><i class="fa-solid fa-people-group"></i>${esc(t('cr_tab_gangs'))}${badge(counts.gangs)}</button>
                    <button type="button" class="ae-tab ${tab === 'players' ? 'active' : ''}" data-tab="players"><i class="fa-solid fa-user-lock"></i>${esc(t('cr_tab_players'))}${badge(counts.players)}</button>
                </div>
                <div class="ae-pane" data-pane="jobs" ${tab !== 'jobs' ? 'hidden' : ''}>
                    <div class="dd ae-dd"></div>
                    <div class="cm-joblist ae-rows"></div>
                    <div class="cm-hint">${esc(t('cr_jobs_hint'))}</div>
                </div>
                <div class="ae-pane" data-pane="gangs" ${tab !== 'gangs' ? 'hidden' : ''}>
                    <div class="dd ae-dd"></div>
                    <div class="ae-manual">
                        <input type="text" class="cm-input ae-manual-inp" maxlength="64" placeholder="${esc(t('cr_gang_manual_ph'))}">
                        <button type="button" class="btn btn-soft ae-manual-add">${esc(t('cr_add'))}</button>
                    </div>
                    <div class="cm-joblist ae-rows"></div>
                    <div class="cm-hint">${esc(t('cr_gangs_hint'))}</div>
                </div>
                <div class="ae-pane" data-pane="players" ${tab !== 'players' ? 'hidden' : ''}>
                    <div class="dd ae-dd"></div>
                    <div class="ae-manual">
                        <input type="text" class="cm-input ae-manual-inp" maxlength="64" placeholder="${esc(t('cr_owner_manual_ph'))}">
                        <button type="button" class="btn btn-soft ae-manual-add">${esc(t('cr_add'))}</button>
                    </div>
                    <div class="cm-joblist ae-rows"></div>
                    <div class="cm-hint">${esc(t('cr_players_hint'))}</div>
                </div>
                <div class="ae-summary">${summaryHTML(getPermission())}</div>
            </div>
            <div class="cm-hint ae-public-hint" ${state.public ? '' : 'hidden'}>${esc(t('cr_public_hint'))}</div>`;

        on(root.querySelector('.ae-public'), 'change', (e) => { state.public = e.target.checked; render(); changed(); });
        root.querySelectorAll('.ae-tab').forEach(b => on(b, 'click', () => { tab = b.dataset.tab; render(); }));

        // Jobs
        {
            const pane = root.querySelector('[data-pane="jobs"]');
            const avail = opts.jobs.filter(j => !(j.name in state.jobGrades)).map(j => ({ value: j.name, label: j.label || j.name }));
            buildDropdown(pane.querySelector('.ae-dd'), {
                items: avail, value: '', placeholder: t('cr_add_job'),
                onPick: (name) => { state.jobGrades[name] = 0; render(); changed(); },
            });
            const rows = pane.querySelector('.ae-rows');
            Object.keys(state.jobGrades).forEach(name => {
                const job = opts.jobs.find(j => j.name === name) || { grades: [] };
                const grades = (job.grades && job.grades.length) ? job.grades : [{ grade: 0, label: `${t('cr_grade')} 0` }];
                rows.appendChild(row(jobLabel(name), gradeItems(grades), state.jobGrades[name], t('cr_grade'),
                    (v) => { state.jobGrades[name] = Number(v) || 0; changed(); },
                    () => { delete state.jobGrades[name]; render(); changed(); }));
            });
        }
        // Gangs
        {
            const pane = root.querySelector('[data-pane="gangs"]');
            const avail = opts.gangs.filter(g => !(g.name in state.gangs)).map(g => ({ value: g.name, label: g.label || g.name }));
            buildDropdown(pane.querySelector('.ae-dd'), {
                items: avail, value: '', placeholder: avail.length ? t('cr_add_gang') : t('cr_no_gangs'),
                onPick: (name) => { state.gangs[name] = 0; render(); changed(); },
            });
            wireManual(pane, (v) => { if (!(v in state.gangs)) { state.gangs[v] = 0; render(); changed(); } });
            const rows = pane.querySelector('.ae-rows');
            Object.keys(state.gangs).forEach(name => {
                rows.appendChild(row(gangLabel(name), gradeItems(gangGrades(name)), state.gangs[name], t('cr_rank'),
                    (v) => { state.gangs[name] = v === LEADER ? LEADER : (Number(v) || 0); render(); changed(); },
                    () => { delete state.gangs[name]; render(); changed(); }));
            });
        }
        // Players
        {
            const pane = root.querySelector('[data-pane="players"]');
            const avail = opts.players.filter(p => !state.owners.includes(p.identifier))
                                      .map(p => ({ value: p.identifier, label: `${p.name}  #${p.src}` }));
            buildDropdown(pane.querySelector('.ae-dd'), {
                items: avail, value: '', placeholder: avail.length ? t('cr_add_player') : t('cr_no_players'),
                onPick: (ident) => { if (!state.owners.includes(ident)) state.owners.push(ident); render(); changed(); },
            });
            wireManual(pane, (v) => { if (!state.owners.includes(v)) { state.owners.push(v); render(); changed(); } });
            const rows = pane.querySelector('.ae-rows');
            state.owners.forEach(ident => {
                const r = document.createElement('div');
                r.className = 'cm-jobrow';
                r.innerHTML = `<span class="cm-jobname">${playerLabel(ident)}</span><span class="ae-ident mono">${esc(ident)}</span><button class="cm-jobrm" type="button"><i class="fa-solid fa-xmark"></i></button>`;
                on(r.querySelector('.cm-jobrm'), 'click', () => { state.owners = state.owners.filter(x => x !== ident); render(); changed(); });
                rows.appendChild(r);
            });
        }
    }

    function wireManual(pane, add) {
        const inp = pane.querySelector('.ae-manual-inp'), btn = pane.querySelector('.ae-manual-add');
        const go = () => { const v = (inp.value || '').trim(); if (!v) return; inp.value = ''; add(v); };
        on(btn, 'click', go);
        on(inp, 'keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); go(); } });
    }

    function row(label, items, value, placeholder, onPick, onRemove) {
        const r = document.createElement('div');
        r.className = 'cm-jobrow';
        r.innerHTML = `<span class="cm-jobname">${label}</span><div class="dd"></div><button class="cm-jobrm" type="button"><i class="fa-solid fa-xmark"></i></button>`;
        buildDropdown(r.querySelector('.dd'), { items, value, placeholder, onPick });
        on(r.querySelector('.cm-jobrm'), 'click', onRemove);
        return r;
    }

    function getPermission() {
        if (state.public) return { public: true };
        const p = {};
        if (Object.keys(state.jobGrades).length) p.jobGrades = Object.assign({}, state.jobGrades);
        if (Object.keys(state.gangs).length) p.gangs = Object.assign({}, state.gangs);
        if (state.owners.length) p.owners = state.owners.slice();
        if (!Object.keys(p).length) return { public: true };
        return p;
    }
    function setPermission(perm) {
        perm = perm || {};
        state = {
            public: !!perm.public,
            jobGrades: Object.assign({}, perm.jobGrades || {}),
            gangs: Object.assign({}, perm.gangs || {}),
            owners: Array.isArray(perm.owners) ? perm.owners.slice() : [],
        };
        // legacy jobs list (any grade) → grade 0
        (perm.jobs || []).forEach(j => { if (!(j in state.jobGrades)) state.jobGrades[j] = 0; });
        if (!state.public && !Object.keys(state.jobGrades).length && !Object.keys(state.gangs).length && !state.owners.length) state.public = !!perm.public;
        tab = Object.keys(state.gangs).length && !Object.keys(state.jobGrades).length ? 'gangs'
            : state.owners.length && !Object.keys(state.jobGrades).length && !Object.keys(state.gangs).length ? 'players' : 'jobs';
        render();
    }
    function setOptions(o) {
        opts = Object.assign({ jobs: [], gangs: [], players: [], gangProvider: 'framework', manualGrades: [] }, o || {});
        render();
    }
    function summaryHTML(perm) { return permissionChips(perm, opts); }
    return { setOptions, setPermission, getPermission, render, onChange: (f) => { onChange = f; } };
}

// Chips describing a rule (shared by the editor summary and the admin list).
function permissionChips(perm, opts) {
    if (!perm || perm.public) return `<span class="chip-rule is-public"><i class="fa-solid fa-earth-americas"></i>${esc(t('cr_public'))}</span>`;
    const o = opts || {};
    const jobL  = (n) => { const j = (o.jobs || []).find(x => x.name === n);  return (j && j.label) || n; };
    const gangL = (n) => { const g = (o.gangs || []).find(x => x.name === n); return (g && g.label) || n; };
    const plL   = (id) => { const p = (o.players || []).find(x => x.identifier === id); return p ? p.name : id; };
    const out = [];
    if (perm.ace) out.push(`<span class="chip-rule"><i class="fa-solid fa-shield-halved"></i>${esc(t('ad_chip_ace'))}: ${esc(perm.ace)}</span>`);
    (perm.groups || []).forEach(g => out.push(`<span class="chip-rule"><i class="fa-solid fa-user-shield"></i>${esc(t('ad_chip_group'))}: ${esc(g)}</span>`));
    (perm.jobs || []).forEach(j => out.push(`<span class="chip-rule"><i class="fa-solid fa-briefcase"></i>${esc(jobL(j))}</span>`));
    Object.entries(perm.jobGrades || {}).forEach(([j, g]) => out.push(`<span class="chip-rule"><i class="fa-solid fa-briefcase"></i>${esc(jobL(j))} <b>≥${esc(g)}</b></span>`));
    Object.entries(perm.gangs || {}).forEach(([g, r]) => out.push(`<span class="chip-rule is-gang"><i class="fa-solid fa-people-group"></i>${esc(gangL(g))} <b>${r === 'leader' ? esc(t('cr_leader_only')) : '≥' + esc(r)}</b></span>`));
    (perm.owners || []).forEach(id => out.push(`<span class="chip-rule is-owner"><i class="fa-solid fa-user-lock"></i>${esc(plL(id))}</span>`));
    return out.join('') || `<span class="chip-rule is-public">${esc(t('cr_public'))}</span>`;
}

// ═══════════════════════════════════════════════════════
// CREATOR — creation menu (name + model + access + invisible)
// ═══════════════════════════════════════════════════════
const CreatorMenu = (() => {
    const scrim = $('#creator-menu');
    let models = [];
    let state = { model: null, invisible: false };
    const access = AccessEditor($('#cm-access'));

    function renderModels() {
        const wrap = $('#cm-models');
        wrap.innerHTML = models.map(m =>
            `<div class="cm-model" data-model="${esc(m.model)}"><i class="fa-solid fa-cube"></i>${esc(m.label || m.model)}</div>`).join('');
        wrap.querySelectorAll('[data-model]').forEach(el => on(el, 'click', () => {
            state.model = el.dataset.model; syncModels(); syncPlace();
        }));
        syncModels();
    }
    function syncModels() {
        $('#cm-models').querySelectorAll('[data-model]').forEach(el =>
            el.classList.toggle('active', el.dataset.model === state.model));
    }
    function syncPlace() { $('#cm-place').classList.toggle('is-disabled', !state.model); }

    on($('#cm-invisible'), 'change', () => { state.invisible = $('#cm-invisible').checked; });
    on($('#cm-close'),  'click', () => { post('creator_menu_cancel'); close(); });
    on($('#cm-cancel'), 'click', () => { post('creator_menu_cancel'); close(); });
    on($('#cm-place'),  'click', () => {
        if (!state.model) return;
        post('creator_menu_place', {
            model: state.model, invisible: state.invisible,
            label: ($('#cm-label').value || '').trim(),
            permission: access.getPermission(),
        });
        close();
        AdminPanel.close(false);
    });

    // payload = { models, jobs, gangs, players, gangProvider, manualGrades }
    function open(payload) {
        payload = payload || {};
        models = payload.models || [];
        state  = { model: (models[0] && models[0].model) || null, invisible: false };
        $('#cm-invisible').checked = false;
        $('#cm-label').value = '';
        access.setOptions(payload);
        access.setPermission({ public: false });
        renderModels(); syncPlace();
        scrim.hidden = false;
        setTimeout(() => $('#cm-label').focus(), 30);
    }
    function close() { scrim.hidden = true; closeAllDropdowns(); }
    return { open, close, isOpen: () => !scrim.hidden, access };
})();

// ═══════════════════════════════════════════════════════
// ACCESS MODAL — admin "Edit access" on an existing machine
// ═══════════════════════════════════════════════════════
const AccessModal = (() => {
    const scrim = $('#access-modal');
    const editor = AccessEditor($('#am-access'));
    let machineId = null, onSave = null;
    function open(machine, options, save) {
        machineId = machine.id; onSave = save;
        $('#am-title').textContent = t('ad_access_title', machine.label || machine.id);
        editor.setOptions(options);
        editor.setPermission(machine.permission || { public: true });
        scrim.hidden = false;
    }
    function close() { scrim.hidden = true; closeAllDropdowns(); machineId = null; }
    on($('#am-close'),  'click', close);
    on($('#am-cancel'), 'click', close);
    on($('#am-save'),   'click', () => { const f = onSave, id = machineId, p = editor.getPermission(); close(); if (f) f(id, p); });
    return { open, close, isOpen: () => !scrim.hidden, editor };
})();

// ═══════════════════════════════════════════════════════
// ADMIN PANEL — /laundryadmin
// ═══════════════════════════════════════════════════════
const AdminPanel = (() => {
    const scrim = $('#admin');
    let machines = [], options = {}, models = [], filter = '';

    function washLine(st) {
        if (!st || !st.progress) return `<span class="ad-st is-idle">${esc(t('ad_wash_none'))}</span>`;
        const p = st.progress;
        if (p.ready || (p.remaining || 0) <= 0) return `<span class="ad-st is-ready">${esc(t('ad_wash_ready'))} · ${esc(fmtMoney(p.result))}</span>`;
        return `<span class="ad-st is-washing">${esc(t('ad_wash_running', fmtTime(p.remaining)))} · ${esc(fmtMoney(p.amount))}</span>`;
    }

    function matches(m) {
        if (!filter) return true;
        const hay = [m.label, m.id, JSON.stringify(m.permission || {})].join(' ').toLowerCase();
        return hay.includes(filter);
    }

    function render() {
        const list = $('#ad-list');
        const shown = machines.filter(matches);
        $('#ad-sub').textContent = t('ad_sub', machines.length);
        if (!machines.length) {
            list.innerHTML = `<div class="ad-empty"><i class="fa-solid fa-soap"></i><div>${esc(t('ad_empty'))}</div></div>`;
            return;
        }
        list.innerHTML = shown.map(m => {
            const placed = m.source === 'placed';
            const st = m.state || {};
            const up = st.upgrades || {};
            return `
            <div class="ad-row" data-id="${esc(m.id)}">
                <div class="ad-row-main">
                    <div class="ad-row-title">
                        <span class="ad-name">${esc(m.label || m.id)}</span>
                        <span class="ad-tag ${placed ? 'is-placed' : 'is-config'}">${esc(placed ? t('ad_placed') : t('ad_config'))}</span>
                        <span class="ad-id mono">${esc(m.id)}</span>
                        ${m.invisible ? `<span class="ad-tag is-invis"><i class="fa-solid fa-eye-slash"></i></span>` : ''}
                        ${m.dist != null ? `<span class="ad-dist mono"><i class="fa-solid fa-location-dot"></i>${esc(t('ad_dist', fmtInt(m.dist)))}</span>` : ''}
                    </div>
                    <div class="ad-rules">${permissionChips(m.permission, options)}</div>
                    <div class="ad-state">
                        <span><i class="fa-solid fa-bottle-droplet"></i>${esc(t('ad_cleaners'))} <b class="mono">${esc(fmtInt(st.cleaners || 0))}</b></span>
                        <span><i class="fa-solid fa-arrow-up-right-dots"></i>${esc(t('ad_upgrades'))} <b class="mono">${esc(fmtInt(up.efficiency || 0))}/${esc(fmtInt(up.potency || 0))}</b></span>
                        <span><i class="fa-solid fa-soap"></i>${esc(t('ad_wash'))} ${washLine(st)}</span>
                    </div>
                    ${placed ? '' : `<div class="cm-hint">${esc(t('ad_config_note'))}</div>`}
                </div>
                <div class="ad-row-actions">
                    <button class="btn btn-ghost ad-btn" data-act="teleport" title="${esc(t('ad_teleport'))}"><i class="fa-solid fa-location-arrow"></i><span>${esc(t('ad_teleport'))}</span></button>
                    <button class="btn btn-ghost ad-btn" data-act="access" ${placed ? '' : 'disabled'} title="${esc(t('ad_access'))}"><i class="fa-solid fa-key"></i><span>${esc(t('ad_access'))}</span></button>
                    <button class="btn btn-ghost ad-btn" data-act="rename" ${placed ? '' : 'disabled'} title="${esc(t('ad_rename'))}"><i class="fa-solid fa-pen"></i><span>${esc(t('ad_rename'))}</span></button>
                    <button class="btn btn-ghost ad-btn" data-act="reset" title="${esc(t('ad_reset'))}"><i class="fa-solid fa-rotate-left"></i><span>${esc(t('ad_reset'))}</span></button>
                    <button class="btn btn-danger ad-btn" data-act="remove" ${placed ? '' : 'disabled'} title="${esc(t('ad_remove'))}"><i class="fa-solid fa-trash"></i><span>${esc(t('ad_remove'))}</span></button>
                </div>
            </div>`;
        }).join('') || `<div class="ad-empty"><i class="fa-solid fa-magnifying-glass"></i><div>${esc(t('ad_no_match'))}</div></div>`;

        list.querySelectorAll('.ad-btn').forEach(b => on(b, 'click', () => {
            const id = b.closest('.ad-row').dataset.id;
            const m = machines.find(x => x.id === id); if (!m) return;
            action(b.dataset.act, m, b);
        }));
    }

    function apply(res) {
        if (!res || !res.ok) return;
        if (res.machines) machines = res.machines;
        if (res.options) options = res.options;
        render();
    }

    async function send(payload, btn) {
        if (btn) btn.classList.add('is-loading');
        const res = await post('admin_action', payload);
        if (btn) btn.classList.remove('is-loading');
        apply(res);
        return res;
    }

    function action(act, m, btn) {
        const name = esc(m.label || m.id);
        if (act === 'teleport') return send({ action: 'teleport', machineId: m.id, coords: m.coords }, btn);
        if (act === 'access') return AccessModal.open(m, options, (id, perm) => send({ action: 'setPermission', machineId: id, permission: perm }));
        if (act === 'rename') return Modal.open({
            icon: 'fa-pen', iconClass: 'brand', title: t('ad_rename_title'), text: t('ad_rename_text', `<b>${name}</b>`),
            input: { value: m.label || '', placeholder: t('cr_name_ph') }, confirmText: t('ad_save'),
            onConfirm: (v) => { v = (v || '').trim(); if (v) send({ action: 'rename', machineId: m.id, label: v }); },
        });
        if (act === 'reset') return Modal.open({
            icon: 'fa-rotate-left', iconClass: 'danger', title: t('ad_reset_title'), text: t('ad_reset_text', `<b>${name}</b>`),
            confirmText: t('ad_reset'), confirmClass: 'btn-danger',
            onConfirm: () => send({ action: 'reset', machineId: m.id }),
        });
        if (act === 'remove') return Modal.open({
            icon: 'fa-trash', iconClass: 'danger', title: t('ad_remove_title'), text: t('ad_remove_text', `<b>${name}</b>`),
            confirmText: t('ad_remove'), confirmClass: 'btn-danger',
            onConfirm: () => send({ action: 'remove', machineId: m.id }),
        });
    }

    on($('#ad-close'), 'click', () => close(true));
    on($('#ad-refresh'), 'click', async () => {
        const b = $('#ad-refresh'); b.classList.add('is-loading');
        apply(await post('admin_refresh')); b.classList.remove('is-loading');
    });
    on($('#ad-place'), 'click', async () => {
        const res = await post('admin_options');
        if (res && res.ok && res.options) options = res.options;
        CreatorMenu.open(Object.assign({ models }, options));
    });
    on($('#ad-search'), 'input', (e) => { filter = (e.target.value || '').trim().toLowerCase(); render(); });
    on(scrim, 'click', (e) => { if (e.target === scrim) close(true); });

    // payload = { machines, options, models }
    function open(payload) {
        payload = payload || {};
        machines = payload.machines || []; options = payload.options || {}; models = payload.models || [];
        filter = ''; $('#ad-search').value = '';
        render();
        scrim.hidden = false;
    }
    function close(tellLua) {
        if (scrim.hidden) return;
        scrim.hidden = true; closeAllDropdowns(); AccessModal.close();
        if (tellLua !== false) post('admin_close');
    }
    return { open, close, isOpen: () => !scrim.hidden };
})();

// Placement controls HUD
function setHudInvis(on) {
    const el = $('#cr-hud-invis'); if (!el) return;
    el.textContent = on ? 'ON' : 'OFF';
    el.classList.toggle('is-on', !!on);
    el.classList.toggle('is-off', !on);
}

// ═══════════════════════════════════════════════════════
// ACTIONS
// ═══════════════════════════════════════════════════════
async function act(name, payload, btn) {
    // Use a dedicated loading class so we never fight the state-driven
    // 'is-disabled' that renderCleaners()/render() own.
    if (btn) btn.classList.add('is-loading');
    Sound('SELECT');
    await post(name, payload);
    // Repaint arrives via the Lua-pushed "update" message; just
    // clear the loading state if the button still exists.
    if (btn) btn.classList.remove('is-loading');
}

function confirmCancel() {
    Modal.open({
        icon: 'fa-rotate-left', iconClass: 'danger',
        title: t('md_cancel_title'), text: esc(t('md_cancel_text')),
        confirmText: t('ui_cancel'), confirmClass: 'btn-danger',
        onConfirm: () => act('cancel_wash', {}),
    });
}

function confirmUpgrade(kind, price) {
    const def = Runtime.upgrades[kind];
    const max = (def && def.levels && def.levels.length) || 0;
    const cur = (Runtime.machine && Runtime.machine.upgrades && Runtime.machine.upgrades[kind]) || 0;
    if (cur >= max) return;
    if ((Runtime.player.upgradeBalance || 0) < price) { return; }
    const name = t('up_' + kind);
    Modal.open({
        icon: 'fa-arrow-up', iconClass: 'brand',
        title: t('md_upgrade_title'),
        text: t('md_upgrade_text', `<b>${esc(name)}</b>`, cur + 1, `<b>${esc(fmtCost(price))}</b>`),
        confirmText: t('md_confirm'),
        onConfirm: () => act('upgrade', { kind }),
    });
}

function doDeposit() {
    const input = $('#cleaner-input');
    const amount = Math.floor(Number(input && input.value) || 0);
    if (amount <= 0) return;
    act('deposit_cleaners', { amount }, $('#btn-deposit'));
}

function closePanel() { post('close'); Panel.close(); }

// ─── Static wiring (cleaners card + header) ─────────────
on($('#btn-close'), 'click', closePanel);
on($('#btn-deposit'), 'click', doDeposit);
document.querySelectorAll('.step').forEach(b => on(b, 'click', () => {
    const input = $('#cleaner-input'); if (!input) return;
    const v = Math.max(1, (Math.floor(Number(input.value) || 0)) + Number(b.dataset.step));
    input.value = String(v);
}));
on($('#cleaner-input'), 'keydown', (e) => { if (e.key === 'Enter') doDeposit(); });

// ═══════════════════════════════════════════════════════
// MESSAGE PIPE
// ═══════════════════════════════════════════════════════
window.addEventListener('message', (ev) => {
    const msg = ev.data; if (!msg || !msg.action) return;
    const p = msg.payload || {};
    switch (msg.action) {
        case 'bootstrap':
            Object.assign(Runtime, {
                theme: p.theme || {}, currency: p.currency || Runtime.currency,
                economy: p.economy || Runtime.economy, upgrades: p.upgrades || {},
                items: p.items || {}, features: p.features || {},
                colorPresets: p.colorPresets || Runtime.colorPresets,
            });
            applyTheme(p.theme);
            applyLocale(p.locale);
            applyPrefs(p.prefs || {});   // per-player overrides over the default theme
            break;
        case 'open':   Panel.open(p);   break;
        case 'update': Panel.update(p); break;
        case 'close':  Panel.close();   break;
        case 'notify': Notify(p);       break;
        case 'show3DIcon': WorldIcon.show(msg); break;
        case 'hide3DIcon': WorldIcon.hide();    break;

        // Creator
        case 'creator_menu_open':  CreatorMenu.open(p);  break;
        case 'creator_menu_close': CreatorMenu.close();  break;
        case 'creator_hud_open':   $('#creator-hud').hidden = false; setHudInvis(p.invisible); break;
        case 'creator_hud_update': setHudInvis(p.invisible); break;
        case 'creator_hud_close':  $('#creator-hud').hidden = true; break;

        // Admin panel
        case 'admin_open':  AdminPanel.open(p); break;
        case 'admin_close': AdminPanel.close(false); break;
    }
});

window.addEventListener('keydown', (e) => {
    if (e.key !== 'Escape') return;
    if (Modal.isOpen()) { Modal.close(); return; }
    if (AccessModal.isOpen()) { AccessModal.close(); return; }
    if (CreatorMenu.isOpen()) { post('creator_menu_cancel'); CreatorMenu.close(); return; }
    if (AdminPanel.isOpen()) { AdminPanel.close(true); return; }
    if (Settings.isOpen()) { Settings.close(); return; }
    if (!$('#panel').hidden) closePanel();
});

})();
