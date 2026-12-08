/* ============================================================
   Apex Boss Menu: Command Center UI
   ─────────────────────────────────────────────────────────────
   • Vertical rail navigation
   • Tactical map ON the Overview (centerpiece)
   • Same #1F5EFF accent as apex_banking, different look
   • All DOM access guarded with safe selectors (no null .classList)
   ============================================================ */

// ── Safe selectors (return null silently instead of crashing) ──
const $  = (sel, root = document) => root && root.querySelector ? root.querySelector(sel) : null;
const $$ = (sel, root = document) => Array.from((root || document).querySelectorAll(sel));
function on(el, ev, fn) { if (el) el.addEventListener(ev, fn); }

// ── In-world 3D marker: cached nodes + last-written values ──
// The marker message arrives on every frame the player is standing in a
// boss zone. Re-querying the DOM and rewriting untouched properties that
// often is the difference between a marker that is free and one that
// shows up in resmon, so the nodes are resolved once (lazily: the frame
// may not have parsed yet when this file runs) and every write is
// guarded by a change check.
const _w3d = { box: null, icon: null, label: null, key: null,
               x: null, y: null, scale: null,
               iconClass: null, labelText: null, keyText: null,
               visible: false };
function w3d() {
    if (!_w3d.box) {
        _w3d.box   = $('#world-3d-icon');
        _w3d.icon  = $('#w3d-icon');
        _w3d.label = $('#w3d-label');
        _w3d.key   = $('.w3d-key');
    }
    return _w3d;
}

const RESOURCE_NAME = (typeof GetParentResourceName === 'function')
    ? GetParentResourceName()
    : 'apex_bossmenu';

function post(name, payload) {
    return fetch(`https://${RESOURCE_NAME}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload || {}),
    }).then(r => r.json().catch(() => ({}))).catch(() => ({}));
}
function call(name, payload) {
    return post('call', { name, payload });
}

const state = {
    open      : false,
    you       : null,
    job       : null,
    config    : null,
    theme     : null,
    activeTab : 'overview',
    employees : [],
    players   : [],
    notes     : [],
    logs      : [],
    payroll   : null,
    treasury  : 0,
    treasuryHistory: [],
    map       : null,
    mapBuilt  : false,
    playerMarkers: [],
    timers    : [],
    overviewMapMode: 'job',
    logsCategory: '',
    hours       : null,   // owner report for the selected week
    hoursWeek   : null,   // selected week key
    hoursAdmin  : null,   // admin roll-up for the selected week
    hoursAdminJob: '',     // drilled-into job (admin), '' = all businesses
    hoursAdminQuery: '',
};

function escapeHTML(s) {
    return String(s == null ? '' : s).replace(/[&<>"']/g, c => ({
        '&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'
    })[c]);
}
function fmtMoney(n) {
    n = Number(n) || 0;
    const sym = state.config?.currency?.symbol ?? '$';
    const sign = n < 0 ? '-' : '';
    const a = Math.abs(Math.floor(n)).toLocaleString('en-US');
    return state.config?.currency?.position === 'after'
        ? `${sign}${a} ${sym}` : `${sign}${sym}${a}`;
}
// `fallback` is the English text written in the markup: a key that is missing
// from a translation shows readable English instead of the raw key name.
function t(key, fallback) {
    const tbl = state.config?.t || {};
    return tbl[key] || fallback || key;
}
// Swap every English string written in the markup for the active locale.
// The markup text stays as the fallback, so a missing translation key still
// renders readable English instead of the raw key name.
function applyI18n(root = document) {
    if (!root || !root.querySelectorAll) return;
    root.querySelectorAll('[data-i18n]').forEach(el => { el.textContent = t(el.dataset.i18n, el.textContent); });
    root.querySelectorAll('[data-i18n-placeholder]').forEach(el => { el.placeholder = t(el.dataset.i18nPlaceholder, el.placeholder); });
    root.querySelectorAll('[data-i18n-title]').forEach(el => { el.title = t(el.dataset.i18nTitle, el.title); });
}
// Module switches resolved by the server (Config.features + each section's
// own `enabled`). Anything the server did not mention counts as on.
function featureOn(name) {
    return state.config?.features?.[name] !== false;
}
// Elements tagged data-feature="a b" stay visible while ANY listed module is on.
function applyFeatures() {
    $$('[data-feature]').forEach(el => {
        const names = String(el.dataset.feature || '').split(/\s+/).filter(Boolean);
        el.hidden = names.length > 0 && !names.some(featureOn);
    });
}
// `%s` placeholders, filled left to right (mirrors the Lua string.format keys)
function tf(key, fallback, ...args) {
    let s = t(key, fallback);
    args.forEach(a => { s = s.replace('%s', String(a)); });
    return s;
}
/* Server callbacks answer with a short machine code ('too_big',
   'not_boss', 'insufficient_treasury'). Those codes are for the code:
   the player reads a sentence. Every error toast goes through here, so a
   raw snake_case token can never end up on screen: known codes resolve
   from the locale (err_*), an unknown one is at least humanised. */
const ERR_FALLBACK = {
    add_failed            : 'Could not pay you. The money went back to the treasury.',
    bad_account           : 'That account cannot be used here.',
    bad_color             : 'That is not a valid colour.',
    bad_coords            : 'Those coordinates are not valid.',
    bad_grade             : 'That rank is not valid.',
    bad_id                : 'That ID is missing or invalid.',
    bad_job               : 'That job is not valid.',
    bad_target            : 'Select a valid player first.',
    busy                  : 'Still working on your last request.',
    cooldown              : 'Too fast. Wait a few seconds before sending another bonus.',
    crash                 : 'Something broke on the server. Try again in a moment.',
    daily_limit           : 'That goes over your daily withdrawal limit.',
    disabled              : 'This feature is disabled on this server.',
    edge                  : 'This employee is already at the highest or lowest rank.',
    empty                 : 'Write something first. The message is empty.',
    failed                : 'The action could not be completed. Try again.',
    fire_failed           : 'Could not fire this employee. Your framework refused the job change.',
    insufficient_bank     : 'You do not have that much money in the bank.',
    insufficient_cash     : 'You do not have that much cash on you.',
    insufficient_funds    : 'You do not have that much money in that account.',
    insufficient_treasury : 'The treasury does not have enough money.',
    manual_state_funded   : 'Wages are paid by the state here, so payroll cannot be run by hand.',
    no_coords             : "That player's position is not available right now.",
    no_job                : 'You do not have a job assigned.',
    not_admin             : 'Admins only.',
    not_allowed           : 'That job is not available to you.',
    not_authorized        : 'You are not authorized to do that.',
    not_boss              : 'You are not a boss of this business.',
    not_found             : 'That entry no longer exists.',
    not_in_history        : 'That job is not in your history.',
    offline               : 'That player is offline.',
    rate_limited          : 'Slow down a little and try again.',
    reason_required       : 'Write a reason first.',
    remove_failed         : 'Could not take the money from you. Nothing was deposited.',
    self_bonus            : 'You cannot send a bonus to yourself.',
    target_offline        : 'The employee has to be online to receive a bonus. Nothing was charged.',
    too_big               : 'That amount is above the allowed maximum.',
    too_small             : 'That amount is below the allowed minimum.',
    unknown_callback      : 'Unknown action. The boss menu may be out of date.',
    unknown_job           : 'That job does not exist.',
    wrong_job             : 'That entry belongs to another business.',
};
function errText(code, fallbackKey) {
    const c = String(code == null ? '' : code).trim();
    if (!c) return t(fallbackKey || 'err_failed', ERR_FALLBACK.failed);
    // Anything with whitespace is already a sentence (a framework/Lua
    // error bubbled up), not a code: leave it exactly as it is.
    if (/\s/.test(c)) return c;
    const human = c.replace(/[_-]+/g, ' ').replace(/^./, ch => ch.toUpperCase());
    return t(`err_${c}`, ERR_FALLBACK[c] || human);
}

function initials(name) {
    return String(name || '?').trim().split(/\s+/).map(p => p[0]).filter(Boolean).slice(0, 2).join('').toUpperCase() || '?';
}
function fmtDur(secs) {
    if (secs <= 0) return 'now';
    const m = Math.floor(secs / 60), s = secs % 60;
    if (m <= 0) return `${s}s`;
    if (m < 60) return `${m}m`;
    const h = Math.floor(m / 60); const rm = m % 60;
    return `${h}h ${rm}m`;
}

const KIND_LABEL = { info: 'Info', success: 'Success', warning: 'Warning', error: 'Error' };
const KIND_ICON  = { info: 'circle-info', success: 'circle-check', warning: 'triangle-exclamation', error: 'circle-xmark' };
/* Apex ticket card: [tile] EYEBROW / message, with a duration bar that
   runs the card's own lifetime. The kicker is context, the message is
   the point: when no caller title is given the kind labels the card
   and the message keeps the readable line to itself. */
function localToast(msg, kind = 'info', title = '', duration = 4500) {
    const c = $('#notify-container'); if (!c) return;
    const ms = Number(duration) || 4500;
    const card = document.createElement('div');
    card.className = `notify-card ${kind}`;
    const icon   = KIND_ICON[kind] || KIND_ICON.info;
    const kicker = title || t(`notify_${kind}`, KIND_LABEL[kind] || KIND_LABEL.info);
    card.innerHTML = `
        <div class="notify-tile"><i class="fa-solid fa-${icon}"></i></div>
        <div class="notify-body">
            <div class="notify-kicker">${escapeHTML(kicker)}</div>
            <div class="notify-title">${escapeHTML(msg)}</div>
        </div>
        <div class="notify-track"><div class="notify-fill" style="animation-duration:${ms}ms"></div></div>`;
    c.appendChild(card);
    setTimeout(() => {
        card.classList.add('leaving');          // exit animates opacity+transform only
        setTimeout(() => card.remove(), 240);
    }, ms);
}
function toast(msg, kind = 'info', title = '', duration = 4500) {
    if (!msg) return;
    post('notify', { msg, kind, title, duration }).then(r => {
        if (!r?.handled) localToast(msg, kind, title, duration);
    });
}

/* ============================================================
   OPEN / CLOSE
   ============================================================ */
/* Server-wide theme default for one property.
   Precedence (lowest → highest of the SHARED defaults):
     Config.theme  (state.config.theme) : the baseline EVERY player sees
     DB override   (state.theme)        : an optional admin-set global
   A player's OWN Settings choices (localStorage) are layered on top of
   this by every caller, so personal tweaks stay personal while
   Config.theme remains the default appearance for everyone. */
function serverThemeDefault(key, fallback) {
    const dbv = state.theme && state.theme[key];
    if (dbv && dbv !== '') return dbv;
    const cfgv = state.config && state.config.theme && state.config.theme[key];
    if (cfgv && cfgv !== '') return cfgv;
    return fallback;
}

/* ADMIN MODE: a server-wide accent set by an admin. It deliberately OVERRIDES
   each player's personal colour (that is the whole point), but never erases it:
   switch admin mode off and everyone falls back to their own choice again.
   The 3D world marker and the live map read the same brand ramp, so they follow
   along automatically. */
function adminBrand() {
    const a = state.adminTheme;
    return (a && a.enabled && a.brand) ? a.brand : null;
}
function effectiveBrand() {
    return adminBrand()
        || localStorage.getItem('boss-theme-color')
        || serverThemeDefault('brand', '#1F5EFF');
}

function openShell(data) {
    state.you    = data.you    || {};
    state.job    = data.job    || { name: '', label: 'Unemployed', grades: [] };
    state.config = data.config || {};
    state.theme  = data.theme  || {};
    state.open   = true;

    // Admin mode wins over everything; otherwise the player's own choice;
    // otherwise the server-wide default driven by Config.theme.
    applyTheme(effectiveBrand());
    applyBackgroundRamp(localStorage.getItem('boss-theme-bg') || serverThemeDefault('bg', '#131314'));
    applySize(localStorage.getItem('boss-theme-size') || 'm');
    applyRailCollapsed(localStorage.getItem('boss-rail-collapsed') === '1');
    applyOpacity(localStorage.getItem('boss-theme-opacity') || 100);

    // Locale first: everything below writes over the translated markup.
    applyI18n();

    setText('#bid-name', state.you.name);
    setText('#bid-grade', `${state.you.gradeLabel || (t('emp_grade', 'Grade') + ' ' + (state.you.grade || 0))}`);
    setText('#boss-job-label', state.job.label);
    setText('#set-name', state.you.name);
    setText('#set-job', state.job.label);
    setText('#set-grade', `${t('emp_grade', 'Grade')} ${state.you.grade || 0}`);
    setText('#set-id', state.you.id);
    renderIdentity();

    // Reveal the Hours tab only when the operating-hours feature is on.
    const hoursOn = state.config?.features?.hours !== false && state.config?.hours?.enabled !== false;
    const hoursBtn = $('#rail-btn-hours');
    if (hoursBtn) hoursBtn.hidden = !hoursOn;
    const hoursAdmin = $('#hrs-admin');
    if (hoursAdmin) hoursAdmin.hidden = !state.you?.isAdmin;
    applyFeatures();
    resetTreasuryAccounts();

    const overlay = $('#boss-overlay'); if (overlay) overlay.hidden = false;
    setTab('overview', true);
    primeColorPresets();
    paintAdminMode();
    startClock();
    refreshAll();
    startAutoRefresh();
}
function closeShell() {
    state.open = false;
    const overlay = $('#boss-overlay'); if (overlay) overlay.hidden = true;
    if (state.map) {
        try { state.map.remove(); } catch (_) {}
        state.map = null; state.mapBuilt = false;
    }
    state.timers.forEach(clearInterval); state.timers = [];
}
function setText(sel, value) {
    const el = $(sel);
    if (el) el.textContent = (value == null || value === '') ? '' : String(value);
}

/* ============================================================
   TABS: vertical rail
   ============================================================ */
// `ek` / `tk` are the locale keys; the English strings stay as the fallback.
const TAB_LABELS = {
    overview : { icon: 'gauge-high',         ek: 'ov_eyebrow',  eyebrow: 'Boss · Live', tk: 'ov_title',      title: 'Command Center' },
    employees: { icon: 'users',              ek: 'emp_eyebrow', eyebrow: 'Workforce',   tk: 'nav_employees', title: 'Employees' },
    ranks    : { icon: 'layer-group',        ek: 'rk_eyebrow',  eyebrow: 'Workforce',   tk: 'rk_title',      title: 'Ranks & wages' },
    payroll  : { icon: 'money-check-dollar', ek: 'pr_eyebrow',  eyebrow: 'Finance',     tk: 'nav_payroll',   title: 'Payroll' },
    treasury : { icon: 'vault',              ek: 'tr_eyebrow',  eyebrow: 'Finance',     tk: 'nav_treasury',  title: 'Treasury' },
    players  : { icon: 'map-location-dot',   ek: 'pl_eyebrow',  eyebrow: 'Live',        tk: 'pl_title',      title: 'Players online' },
    hours    : { icon: 'business-time',      ek: 'hrs_eyebrow', eyebrow: 'Compliance',  tk: 'hrs_title',     title: 'Operating hours' },
    stash    : { icon: 'boxes-stacked',      ek: 'st_eyebrow',  eyebrow: 'Operations',  tk: 'st_title',      title: 'Private stash' },
    comms    : { icon: 'comments',           ek: 'nav_comms',   eyebrow: 'Comms',       tk: 'comms_title',   title: 'Broadcast & notes' },
    logs     : { icon: 'clock-rotate-left',  ek: 'lg_eyebrow',  eyebrow: 'Audit',       tk: 'lg_title',      title: 'Audit log' },
    settings : { icon: 'sliders',            ek: 'set_profile', eyebrow: 'Profile',     tk: 'nav_settings',  title: 'Settings' },
};

const TAB_FEATURE = { stash: 'stash' };
function setTab(name, force) {
    if (!force && state.activeTab === name) return;
    if (!TAB_LABELS[name]) name = 'overview';
    // A tab whose module is switched off is never opened, whichever button,
    // quick action or shortcut asked for it.
    const railBtn = $(`.rail-btn[data-tab="${name}"]`);
    if ((railBtn && railBtn.hidden) || (TAB_FEATURE[name] && !featureOn(TAB_FEATURE[name]))) name = 'overview';
    state.activeTab = name;

    $$('.rail-btn').forEach(b => b.classList && b.classList.toggle('active', b.dataset.tab === name));
    $$('.pane').forEach(p => p.hidden = p.dataset.pane !== name);

    const meta = TAB_LABELS[name];
    const icEl  = $('#boss-tab-icon');
    if (icEl) icEl.className = 'fa-solid fa-' + meta.icon;
    setText('#boss-tab-eyebrow', t(meta.ek, meta.eyebrow));
    setText('#boss-tab-title',   t(meta.tk, meta.title));

    // Lazy refresh & map mount
    if (name === 'overview')  { ensureMap(); renderMapMarkers(); }
    if (name === 'employees') renderEmployees();
    if (name === 'ranks')     renderRanks();
    if (name === 'payroll')   refreshPayroll();
    if (name === 'treasury')  refreshTreasury();
    if (name === 'players')   { if (!state.employees.length) refreshEmployees(); refreshPlayers(); startPlayersPoll(); }
    if (name === 'hours')     refreshHours();
    if (name === 'comms')     { refreshNotes(); refreshLogs(); }
    if (name === 'logs')      refreshLogs();
}

document.addEventListener('click', e => {
    const rail = e.target.closest('.rail-btn');
    if (rail && rail.dataset.tab) { setTab(rail.dataset.tab); return; }
    const jump = e.target.closest('[data-jump-tab]');
    if (jump) { setTab(jump.dataset.jumpTab); return; }
});

on($('#boss-close'),   'click', () => post('close'));
on($('#boss-refresh'), 'click', refreshAll);

/* ============================================================
   CLOCK
   ============================================================ */
function startClock() {
    const el = $('#cc-clock'); if (!el) return;
    function tick() {
        const d = new Date();
        const pad = n => n < 10 ? '0' + n : n;
        el.textContent = `${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`;
    }
    tick();
    state.timers.push(setInterval(tick, 1000));
}

/* ============================================================
   REFRESH ORCHESTRATION
   ============================================================ */
function refreshAll() {
    refreshEmployees();
    refreshTreasury();
    refreshPayroll();
    refreshLogs();
    refreshPlayers();
    refreshNotes();
}
function startAutoRefresh() {
    state.timers.push(setInterval(() => {
        refreshPlayers();
    }, 2500));
    state.timers.push(setInterval(() => {
        refreshTreasury();
        refreshEmployees();
        refreshPayroll();
        if (state.activeTab === 'hours') refreshHours();
    }, 12000));
    state.timers.push(setInterval(() => {
        if (state.activeTab !== 'comms') return;
        refreshNotes();
        refreshLogs();
    }, 5000));
}

/* ============================================================
   EMPLOYEES
   ============================================================ */
function refreshEmployees() {
    call('employees:list').then(r => {
        if (!r?.ok) return;
        state.employees = r.data || [];
        const total  = state.employees.length;
        const online = state.employees.filter(e => e.online).length;
        setText('#ov-headcount', total);
        setText('#ov-online',    online);
        setText('#bid-online',   online);
        setText('#bid-headcount',total);
        const railBadge = $('#rail-employees');
        if (railBadge) railBadge.textContent = total;
        if (state.activeTab === 'employees') renderEmployees();
        renderOnlineFeed();
        // If a player profile is open and that player is an employee but its
        // quick-action buttons aren't shown yet (employees arrived after the
        // profile rendered), rebuild it so the buttons appear without a click.
        if (state.activeTab === 'players' && _selectedPlayerId != null) {
            const p = state.players.find(x => String(x.id) === String(_selectedPlayerId));
            const isEmp = p && state.employees.some(e => (e.name || '') === p.name);
            const hasBtns = !!document.querySelector('#player-profile [onclick*="_popPromote"]');
            if (isEmp && !hasBtns) selectPlayer(_selectedPlayerId);
        }
    });
}

function renderOnlineFeed() {
    const root = $('#online-feed-list'); if (!root) return;
    const online = state.employees.filter(e => e.online);
    setText('#online-feed-count', online.length);
    if (online.length === 0) {
        root.innerHTML = `<div class="tx-empty" style="margin:6px;border:none;padding:12px">${escapeHTML(t('em_on_duty', 'No one on duty'))}</div>`;
        return;
    }
    root.innerHTML = online.map(e => `
        <div class="feed-row" data-id="${escapeHTML(e.identifier)}" ${e.src ? `data-src="${e.src}"` : ''}>
            <div class="feed-avatar with-pulse">${_empAvatarInner(e)}</div>
            <div class="feed-info">
                <div class="feed-name">${escapeHTML(e.name)}</div>
                <div class="feed-meta">G${e.grade} · ${fmtMoney(e.wage)}/cycle</div>
            </div>
            <button class="feed-locate" data-feed-locate title="${escapeAttr(t('emp_locate', 'Locate'))}">
                <i class="fa-solid fa-location-arrow"></i>
            </button>
        </div>
    `).join('');
    hydrateMugs(online.map(e => e.src).filter(v => v != null));
}

// Inner HTML for an employee avatar: professional initials on the brand
// gradient as the base, with the player's REAL in-game GTA headshot
// swapped in once their ped is streamed (online only). No external
// avatar service / no stock photos: the img carries no src until the
// native headshot resolves, so the initials show until then.
function _empAvatarInner(e){
    const ini = initials(e.name);
    if (e.online && e.src != null){
        return `${ini}<img data-mug="${escapeAttr(e.src)}" alt="" loading="lazy">`;
    }
    return ini;
}

function renderEmployees() {
    const root  = $('#emp-list'); if (!root) return;
    const filt  = ($('#emp-filter')?.value || 'all');
    const query = ($('#emp-search')?.value || '').toLowerCase().trim();
    const rows  = state.employees.filter(e => {
        if (filt === 'online'  && !e.online) return false;
        if (filt === 'offline' &&  e.online) return false;
        return !query || (e.name || '').toLowerCase().includes(query);
    });
    setText('#emp-stats', tf('emp_stats', '%s of %s employees', rows.length, state.employees.length));
    if (rows.length === 0) {
        root.innerHTML = `<div class="emp-empty">${escapeHTML(t('emp_no_employees', 'No employees match.'))}</div>`;
        return;
    }
    root.innerHTML = rows.map(e => `
        <div class="emp-card" data-id="${escapeHTML(e.identifier)}">
            <div class="emp-avatar ${e.online ? 'online' : ''}">${_empAvatarInner(e)}</div>
            <div class="emp-main">
                <div class="emp-name-row">
                    <span class="emp-name">${escapeHTML(e.name || t('unknown', 'Unknown'))}</span>
                    <span class="emp-tag ${e.online ? 'online' : ''}">${escapeHTML(e.online ? t('emp_online', 'Online') : t('emp_offline', 'Offline'))}</span>
                </div>
                <div class="emp-meta">
                    <span>G<strong>${e.grade}</strong></span>
                    <span>${escapeHTML(t('emp_paid', 'Paid'))} <strong>${fmtMoney(e.total_paid || 0)}</strong></span>
                </div>
            </div>
            <span class="emp-wage">${fmtMoney(e.wage)}</span>
            <div class="emp-actions">
                <button class="btn btn-ghost btn-sm" data-act="promote"><i class="fa-solid fa-arrow-up"></i> ${escapeHTML(t('emp_promote', 'Promote'))}</button>
                <button class="btn btn-ghost btn-sm" data-act="demote"><i class="fa-solid fa-arrow-down"></i> ${escapeHTML(t('emp_demote', 'Demote'))}</button>
                ${featureOn('bonuses') ? `<button class="btn btn-ghost btn-sm" data-act="bonus"><i class="fa-solid fa-gift"></i> ${escapeHTML(t('emp_bonus', 'Bonus'))}</button>` : ''}
                <button class="btn btn-ghost btn-sm" data-act="locate" ${e.online ? '' : 'disabled'} title="${escapeAttr(t('emp_locate', 'Locate'))}"><i class="fa-solid fa-location-arrow"></i></button>
                <button class="btn btn-ghost btn-sm" data-act="fire" title="${escapeAttr(t('emp_fire', 'Fire'))}"><i class="fa-solid fa-user-xmark"></i></button>
            </div>
        </div>
    `).join('');
    hydrateMugs(rows.filter(e => e.online && e.src != null).map(e => e.src));
}

document.addEventListener('click', e => {
    const feedLoc = e.target.closest('[data-feed-locate]');
    if (feedLoc) {
        const row = feedLoc.closest('.feed-row');
        if (!row) return;
        const src = Number(row.dataset.src);
        if (src) call('players:locate', { target: src }).then(r => {
            if (r?.ok) toast(t('pl_waypoint_set', 'Waypoint set'), 'success');
        });
        return;
    }
    const card = e.target.closest('.emp-card');
    if (!card) return;
    const act = e.target.closest('[data-act]');
    if (!act) return;
    const id = card.dataset.id;
    const emp = state.employees.find(x => x.identifier === id);
    const action = act.dataset.act;
    const after = (r) => {
        if (!r?.ok) return toast(errText(r?.error), 'error');
        toast(t('saved', 'Saved'), 'success');
        refreshEmployees();
    };
    if (action === 'promote') call('employees:promote', { identifier: id }).then(after);
    if (action === 'demote')  call('employees:demote',  { identifier: id }).then(after);
    if (action === 'fire')    confirmDlg(tf('emp_fire_confirm', 'Fire %s?', emp?.name || ''), () => call('employees:fire', { identifier: id }).then(after));
    if (action === 'bonus')   bonusPrompt(emp);
    if (action === 'locate' && emp?.src) call('players:locate', { target: emp.src }).then(r => {
        if (r?.ok) toast(t('pl_waypoint_set', 'Waypoint set'), 'success');
    });
});

on($('#emp-filter'),    'change', renderEmployees);
on($('#emp-search'),    'input',  renderEmployees);
on($('#emp-hire-btn'),  'click',  () => hirePrompt());

function hirePrompt() {
    call('employees:findOnline', { query: '' }).then(r => {
        if (!r?.ok) return toast(errText(r?.error), 'error');
        const targets = (r.data || []).filter(p => state.you ? Number(p.id) !== Number(state.you.id) : true);
        if (!targets.length) return toast(t('emp_no_online', 'No online players nearby'), 'warning');
        inputDlg({
            title: t('emp_hire_title', 'Hire employee'),
            fields: [
                {
                    type: 'select',
                    label: t('emp_player', 'Player'),
                    key: 'id',
                    options: targets.map(p => ({
                        value: p.id,
                        label: `${p.name || t('unknown', 'Unknown')} · ID ${p.id} · ${p.distanceLabel || ''} · ${p.job || ''}`
                    })),
                },
                { type: 'number', label: t('emp_start_grade', 'Starting grade'), key: 'grade', value: 0 },
            ],
            onSubmit(v) {
                const tgt = Number(v.id); if (!tgt) return toast(t('emp_invalid_id', 'Invalid ID'), 'error');
                call('employees:hire', { target: tgt, grade: Number(v.grade) || 0 }).then(r => {
                    if (!r?.ok) return toast(errText(r?.error), 'error');
                    toast(t('saved', 'Saved'), 'success');
                    refreshEmployees();
                    refreshPlayers();
                });
            }
        });
    });
}
function bonusPrompt(emp) {
    if (!emp) return;
    inputDlg({
        title: `${t('bn_send_to', 'Send bonus to')} ${emp.name}`,
        fields: [
            { type: 'number', label: t('bn_amount', 'Bonus amount'), key: 'amount', value: 0 },
            { type: 'text',   label: state.config?.bonuses?.requireReason
                                    ? t('bn_reason', 'Reason')
                                    : `${t('bn_reason', 'Reason')} ${t('ph_optional', '(optional)')}`, key: 'reason' },
        ],
        onSubmit(v) {
            const bc  = state.config?.bonuses || {};
            const amt = Math.floor(Number(v.amount) || 0);
            const reason = String(v.reason || '').trim();
            if (amt <= 0) return toast(t('tr_invalid_amount', 'Invalid amount'), 'error');
            if (amt < Math.max(1, Number(bc.minAmount) || 1)) return toast(errText('too_small'), 'error');
            if (bc.maxAmount && amt > Number(bc.maxAmount)) return toast(errText('too_big'), 'error');
            if (bc.requireReason && !reason) return toast(errText('reason_required'), 'error');
            call('bonuses:send', { identifier: emp.identifier, amount: amt, reason }).then(r => {
                if (!r?.ok) return toast(errText(r?.error), 'error');
                if (r.data?.pending) toast(tf('bn_queued', 'Bonus queued: %s receives it on their next login.', emp.name), 'success');
                else toast(tf('bn_sent', 'Sent %s bonus to %s.', fmtMoney(amt), emp.name), 'success');
                refreshTreasury();
                refreshLogs();
            });
        }
    });
}

/* ============================================================
   RANKS
   ============================================================ */
function renderRanks() {
    call('ranks:get').then(r => {
        const root = $('#ranks-list'); if (!root) return;
        const grades = (r?.data || []).slice().sort((a, b) => a.grade - b.grade);
        if (!grades.length) { root.innerHTML = `<div class="emp-empty">${escapeHTML(t('rk_none', 'No ranks defined.'))}</div>`; return; }
        root.innerHTML = grades.map(g => `
            <div class="rank-card" data-grade="${g.grade}">
                <div class="rank-pill">G${g.grade}</div>
                <div class="rank-name">
                    <span class="rank-field-label">${escapeHTML(t('rk_label', 'Rank'))}</span>
                    <input class="rank-label-input" value="${escapeHTML(g.label || '')}" placeholder="${escapeAttr(t('ph_rank', 'Rank label'))}">
                    <span class="rank-name-tag ${g.isBoss ? 'boss' : ''}">
                        ${g.isBoss ? `<i class="fa-solid fa-crown"></i> ${escapeHTML(t('rk_boss_tier', 'Boss-tier'))}` : escapeHTML(t('rk_standard', 'Standard'))}
                    </span>
                </div>
                <div class="rank-field">
                    <span class="rank-field-label">${escapeHTML(t('rk_wage', 'Wage'))}</span>
                    <input type="number" class="rank-field-input rank-wage" value="${Number(g.wage) || 0}">
                </div>
                <div class="rank-field">
                    <span class="rank-field-label">${escapeHTML(t('rk_interval', 'Pay every (min)'))}</span>
                    <input type="number" class="rank-field-input rank-interval" value="${Number(g.payInterval) || 60}">
                </div>
                <button class="btn btn-primary btn-sm rank-save"><i class="fa-solid fa-check"></i> ${escapeHTML(t('btn_save', 'Save'))}</button>
            </div>
        `).join('');
    });
}
document.addEventListener('click', e => {
    const btn = e.target.closest('.rank-save'); if (!btn) return;
    const row = btn.closest('.rank-card'); if (!row) return;
    const payload = {
        grade:        Number(row.dataset.grade),
        label:        row.querySelector('.rank-label-input')?.value || '',
        wage:         Number(row.querySelector('.rank-wage')?.value) || 0,
        payInterval:  Number(row.querySelector('.rank-interval')?.value) || 60,
    };
    call('ranks:save', payload).then(r => {
        if (!r?.ok) return toast(errText(r?.error), 'error');
        toast(t('saved', 'Saved'), 'success');
        refreshPayroll();
    });
});

/* ============================================================
   PAYROLL
   ============================================================ */
function refreshPayroll() {
    call('payroll:state').then(r => {
        if (!r?.ok) return;
        const s = r.data || {};
        state.payroll = s;
        setText('#payroll-total',    fmtMoney(s.totalDue || 0));
        setText('#ov-payroll-due',   fmtMoney(s.totalDue || 0));
        setText('#payroll-count',    (s.lines || []).reduce((acc, l) => acc + (l.count || 0), 0));
        setText('#payroll-treasury', fmtMoney(s.treasury || 0));
        if (s.nextIn) {
            const secs = Math.max(0, s.nextIn - Math.floor(Date.now() / 1000));
            setText('#payroll-next',     fmtDur(secs));
            setText('#ov-next-payroll',  fmtDur(secs));
        } else {
            setText('#payroll-next', t('pr_not_scheduled', 'Not scheduled'));
            setText('#ov-next-payroll', t('pr_not_scheduled', 'Not scheduled'));
        }
        renderPayrollRules(s.rules);
        const runBtn = $('#payroll-run');
        if (runBtn) runBtn.hidden = s.manual ? !s.manual.allowed : false;
        // Server clock vs this PC's clock: the cooldown is measured on the server.
        state.payrollClockSkew = s.now ? (s.now - Math.floor(Date.now() / 1000)) : 0;
        const grid = $('#payroll-grid');
        if (grid) {
            const html = (s.lines || []).map(l => `
                <div class="payroll-line">
                    <div class="rank-pill">G${l.grade}</div>
                    <div class="pl-info">
                        <strong>${escapeHTML(l.label || (t('emp_grade', 'Grade') + ' ' + l.grade))}</strong>
                        <small>${escapeHTML(tf('pr_pays_every', 'Pays every %sm', l.payInterval))}</small>
                    </div>
                    <span class="pl-online ${l.count ? '' : 'zero'}"><i class="fa-solid fa-circle"></i> ${l.count} ${escapeHTML(t('pl_online', 'online'))}</span>
                    <span class="emp-wage">${fmtMoney(l.due)}</span>
                </div>
            `).join('');
            // Same markup, same DOM: the 12 s refresh must not rebuild the grid.
            if (grid.dataset.html !== html) { grid.innerHTML = html; grid.dataset.html = html; }
        }
    });
}

/* Account label from the active locale ('bank' → 'Bank' / 'Banco' / …).
   A custom account without a translation is humanised. */
function accountLabel(acc) {
    const key = String(acc || 'cash');
    const human = key.replace(/[_-]+/g, ' ').replace(/^./, ch => ch.toUpperCase());
    return t(`acc_${key}`, { cash: 'Cash', bank: 'Bank' }[key] || human);
}

/* The rules this company's payroll runs under, as chips on the banner. */
function renderPayrollRules(rules) {
    const root = $('#payroll-rules'); if (!root) return;
    if (!rules) { root.hidden = true; return; }
    const chip = (icon, text) => `<span class="pb-rule"><i class="fa-solid fa-${icon}"></i>${escapeHTML(text)}</span>`;
    const parts = [
        chip(rules.account === 'cash' ? 'money-bill-wave' : 'building-columns', tf('pr_rule_paid_to', 'Paid to %s', accountLabel(rules.account))),
        rules.funded === 'state'
            ? chip('landmark', t('pr_rule_state', 'Paid by the state'))
            : chip('vault', t('pr_rule_treasury', 'Paid from the treasury')),
    ];
    if (rules.tax > 0)        parts.push(chip('percent', tf('pr_rule_tax', 'Income tax %s', `${rules.tax}%`)));
    if (rules.dutyOnly)       parts.push(chip('user-check', t('pr_rule_duty', 'On-duty employees only')));
    if (rules.minMinutes > 0) parts.push(chip('hourglass-half', tf('pr_rule_min', 'After %s min on the job', rules.minMinutes)));
    if (rules.auto === false) parts.push(chip('hand', t('pr_rule_manual', 'Manual paydays only')));
    const html = parts.join('');
    if (root.dataset.html !== html) { root.innerHTML = html; root.dataset.html = html; }
    root.hidden = false;
}

on($('#payroll-run'), 'click', () => {
    call('payroll:runNow').then(r => {
        if (!r?.ok) {
            if (r?.error === 'payroll_cooldown') {
                // Another boss may have run it: read the server's answer
                // fresh before saying how long is left.
                return call('payroll:state').then(st => {
                    if (st?.ok && st.data) state.payroll = st.data;
                    const readyAt = state.payroll?.manual?.readyAt || 0;
                    const nowSrv  = Math.floor(Date.now() / 1000) + (state.payrollClockSkew || 0);
                    const left    = Math.max(60, readyAt - nowSrv);
                    toast(tf('err_payroll_cooldown', 'Payroll was already run by hand. Try again in %s.', fmtDur(left)), 'error');
                });
            }
            return toast(errText(r?.error), 'error');
        }
        toast(tf('pr_paid_n_ok', 'Payroll complete. %s paid.', r.data?.paid || 0), 'success');
        refreshPayroll();
        refreshTreasury();
    });
});

/* ============================================================
   TREASURY
   ============================================================ */
function compactMoney(n) {
    n = Math.floor(Number(n) || 0);
    const sym = state.config?.currency?.symbol ?? '$';
    const sign = n < 0 ? '-' : '';
    const abs = Math.abs(n);
    if (abs >= 1000) {
        const k = abs / 1000;
        return `${sign}${sym}${k % 1 === 0 ? k : k.toFixed(1)}k`;
    }
    return `${sign}${sym}${abs}`;
}

function treasuryDayKey(d) {
    if (!(d instanceof Date) || Number.isNaN(d.getTime())) return '';
    const y = d.getFullYear();
    const m = String(d.getMonth() + 1).padStart(2, '0');
    const day = String(d.getDate()).padStart(2, '0');
    return `${y}-${m}-${day}`;
}
function treasuryDateFrom(value) {
    if (value == null || value === '') return null;
    const n = Number(value);
    if (Number.isFinite(n) && n > 0) return new Date(n > 100000000000 ? n : n * 1000);
    if (typeof value === 'string') {
        const direct = new Date(value);
        if (!Number.isNaN(direct.getTime())) return direct;
        const sqlish = new Date(value.replace(' ', 'T'));
        if (!Number.isNaN(sqlish.getTime())) return sqlish;
    }
    return null;
}
function treasuryAmount(value) {
    if (typeof value === 'number') return Math.abs(value);
    const clean = String(value ?? '').replace(/[^\d.-]/g, '');
    return Math.abs(Number(clean) || 0);
}

function buildTreasuryDays(history) {
    const days = [];
    const now = new Date();
    for (let i = 6; i >= 0; i--) {
        const d = new Date(now.getFullYear(), now.getMonth(), now.getDate() - i);
        days.push({
            key: treasuryDayKey(d),
            label: d.toLocaleDateString(undefined, { weekday: 'short' }),
            in: 0,
            out: 0,
        });
    }
    const byKey = Object.fromEntries(days.map(d => [d.key, d]));
    (history || []).forEach(r => {
        const d = treasuryDateFrom(r.created_at);
        const key = treasuryDayKey(d);
        if (!byKey[key]) return;
        const amount = treasuryAmount(r.amount);
        const action = String(r.action || '').toLowerCase();
        if (action === 'deposit') byKey[key].in += amount;
        if (action === 'withdraw') byKey[key].out += amount;
    });
    return days;
}

function renderTreasuryChart(days) {
    const svg = $('#treasury-chart'); if (!svg) return;
    const rect = svg.getBoundingClientRect();
    const W = Math.max(260, Math.round(rect.width || 700));
    const H = Math.max(130, Math.round(rect.height || 180));
    svg.setAttribute('viewBox', `0 0 ${W} ${H}`);
    svg.innerHTML = '';

    const css = getComputedStyle(document.documentElement);
    const brand = (css.getPropertyValue('--brand-500') || '#1F5EFF').trim();
    const grey = (css.getPropertyValue('--text-3') || '#8A8A90').trim();
    const text3 = (css.getPropertyValue('--text-3') || '#999').trim();
    const line1 = (css.getPropertyValue('--line-1') || '#222').trim();
    const P = { t: 12, r: 14, b: 25, l: 50 };
    const innerW = W - P.l - P.r;
    const innerH = H - P.t - P.b;
    const max = Math.max(1, ...days.flatMap(d => [d.in || 0, d.out || 0]));
    const niceMax = (() => {
        const pow = Math.pow(10, Math.floor(Math.log10(max)));
        const norm = max / pow;
        return (norm <= 1 ? 1 : norm <= 2 ? 2 : norm <= 5 ? 5 : 10) * pow;
    })();
    const yFor = v => P.t + innerH - (v / niceMax) * innerH;
    const xFor = i => P.l + i * (innerW / Math.max(1, days.length - 1));

    [niceMax, niceMax / 2, 0].forEach(v => {
        const y = yFor(v);
        const l = document.createElementNS('http://www.w3.org/2000/svg', 'line');
        l.setAttribute('x1', P.l); l.setAttribute('x2', W - P.r);
        l.setAttribute('y1', y); l.setAttribute('y2', y);
        l.setAttribute('stroke', line1);
        l.setAttribute('stroke-width', '1');
        svg.appendChild(l);
        const t = document.createElementNS('http://www.w3.org/2000/svg', 'text');
        t.setAttribute('x', P.l - 9); t.setAttribute('y', y + 4);
        t.setAttribute('text-anchor', 'end');
        t.setAttribute('fill', text3);
        t.setAttribute('font-size', '10');
        t.setAttribute('font-family', 'JetBrains Mono, ui-monospace, monospace');
        t.textContent = compactMoney(v);
        svg.appendChild(t);
    });

    days.forEach((d, i) => {
        const t = document.createElementNS('http://www.w3.org/2000/svg', 'text');
        t.setAttribute('x', xFor(i));
        t.setAttribute('y', H - 8);
        t.setAttribute('text-anchor', 'middle');
        t.setAttribute('fill', text3);
        t.setAttribute('font-size', '10');
        t.setAttribute('font-family', 'Inter, system-ui, sans-serif');
        t.textContent = d.label;
        svg.appendChild(t);
    });

    // gradient defs for the area fill under the deposits line
    const defs = document.createElementNS('http://www.w3.org/2000/svg', 'defs');
    const grad = document.createElementNS('http://www.w3.org/2000/svg', 'linearGradient');
    grad.setAttribute('id', 'treasury-area'); grad.setAttribute('x1', '0'); grad.setAttribute('y1', '0');
    grad.setAttribute('x2', '0'); grad.setAttribute('y2', '1');
    [['0%', brand, 0.28], ['100%', brand, 0]].forEach(([off, col, op]) => {
        const s = document.createElementNS('http://www.w3.org/2000/svg', 'stop');
        s.setAttribute('offset', off); s.setAttribute('stop-color', col); s.setAttribute('stop-opacity', op);
        grad.appendChild(s);
    });
    defs.appendChild(grad); svg.appendChild(defs);

    const draw = (key, color, area) => {
        const pts = days.map((d, i) => [xFor(i), yFor(d[key] || 0)]);
        let path = `M ${pts[0][0]},${pts[0][1]}`;
        for (let i = 0; i < pts.length - 1; i++) {
            const p0 = pts[i - 1] || pts[i], p1 = pts[i], p2 = pts[i + 1], p3 = pts[i + 2] || p2;
            const tn = 0.2;
            path += ` C ${p1[0] + (p2[0] - p0[0]) * tn},${p1[1] + (p2[1] - p0[1]) * tn} ${p2[0] - (p3[0] - p1[0]) * tn},${p2[1] - (p3[1] - p1[1]) * tn} ${p2[0]},${p2[1]}`;
        }
        if (area) {
            const baseY = yFor(0);
            const ar = document.createElementNS('http://www.w3.org/2000/svg', 'path');
            ar.setAttribute('d', `${path} L ${pts[pts.length - 1][0]},${baseY} L ${pts[0][0]},${baseY} Z`);
            ar.setAttribute('fill', 'url(#treasury-area)');
            svg.appendChild(ar);
        }
        const line = document.createElementNS('http://www.w3.org/2000/svg', 'path');
        line.setAttribute('d', path);
        line.setAttribute('fill', 'none');
        line.setAttribute('stroke', color);
        line.setAttribute('stroke-width', '3');
        line.setAttribute('stroke-linecap', 'round');
        line.setAttribute('stroke-linejoin', 'round');
        svg.appendChild(line);
        pts.forEach(([x, y]) => {
            const c = document.createElementNS('http://www.w3.org/2000/svg', 'circle');
            c.setAttribute('cx', x); c.setAttribute('cy', y);
            c.setAttribute('r', '3.5');
            c.setAttribute('fill', color);
            c.setAttribute('stroke', 'var(--surface-2)');
            c.setAttribute('stroke-width', '2');
            svg.appendChild(c);
        });
    };
    draw('out', grey, false);
    draw('in', brand, true);
}

function renderTreasuryHistory() {
    const root = $('#treasury-history'); if (!root) return;
    const rows = (state.treasuryHistory || []).slice(0, 10);
    setText('#treasury-history-count', `${rows.length} ${rows.length === 1 ? t('tr_transaction', 'transaction') : t('tr_transactions', 'transactions')}`);
    if (!rows.length) {
        root.innerHTML = `<div class="tx-empty">${escapeHTML(t('em_treasury', 'No treasury movement yet.'))}</div>`;
        return;
    }
    root.innerHTML = rows.map(r => {
        const isIn = r.action === 'deposit';
        const cls = isIn ? 'in' : 'out';
        const icon = isIn ? 'arrow-down' : 'arrow-up';
        const sign = isIn ? '+' : '-';
        return `
            <div class="tx-row">
                <div class="tx-ic ${cls}"><i class="fa-solid fa-${icon}"></i></div>
                <div class="tx-meta">
                    <div class="tx-label">${escapeHTML(r.label || (isIn ? t('tr_deposit', 'Deposit') : t('tr_withdraw', 'Withdraw')))}</div>
                    <div class="tx-sub">${escapeHTML(r.actor || t('system', 'System'))} · ${new Date((r.created_at || 0) * 1000).toLocaleString()}</div>
                </div>
                <div class="tx-amount ${isIn ? 'pos' : 'neg'}">${sign} ${fmtMoney(r.amount || 0)}</div>
            </div>
        `;
    }).join('');
}

/* Which of the boss's OWN accounts the Deposit and Withdraw cards use
   (Config.treasury.depositAccounts / withdrawAccounts). With one account the
   switch stays hidden; with two or more the boss picks. */
const treasuryAcct = { deposit: null, withdraw: null };
function resetTreasuryAccounts() {
    treasuryAcct.deposit = null;
    treasuryAcct.withdraw = null;
    ['#dep-acct', '#wd-acct'].forEach(sel => {
        const el = $(sel);
        if (el) { el.hidden = true; el.dataset.html = ''; }
    });
}
function renderAcctSwitch(sel, side, list, label) {
    const root = $(sel); if (!root) return;
    if (!list.includes(treasuryAcct[side])) treasuryAcct[side] = list[0] || 'cash';
    if (list.length < 2) { root.hidden = true; return; }
    const html = `<span class="acct-switch-label">${escapeHTML(label)}</span>` + list.map(a => `
        <button type="button" data-acct-side="${side}" data-acct="${escapeAttr(a)}" class="${a === treasuryAcct[side] ? 'active' : ''}">
            <i class="fa-solid fa-${a === 'cash' ? 'money-bill-wave' : 'building-columns'}"></i>${escapeHTML(accountLabel(a))}
        </button>`).join('');
    if (root.dataset.html !== html) { root.innerHTML = html; root.dataset.html = html; }
    root.hidden = false;
}
function paintTreasuryAccounts() {
    const snap = state.treasurySnap || {};
    const accs = snap.accounts || {};
    const dep  = Array.isArray(accs.deposit)  && accs.deposit.length  ? accs.deposit  : ['cash'];
    const wd   = Array.isArray(accs.withdraw) && accs.withdraw.length ? accs.withdraw : ['cash'];
    renderAcctSwitch('#dep-acct', 'deposit',  dep, t('tr_from', 'From'));
    renderAcctSwitch('#wd-acct',  'withdraw', wd,  t('tr_to', 'To'));
    const d = treasuryAcct.deposit, w = treasuryAcct.withdraw;
    setText('#dep-dir', tf('tr_dep_dir_acc', '%s → Treasury', accountLabel(d)));
    setText('#wd-dir',  tf('tr_wd_dir_acc',  'Treasury → %s', accountLabel(w)));
    // The KPI shows the balance a deposit would come out of. An empty Lua
    // table arrives as [] rather than {}, hence the array check.
    const wallet = (snap.wallet && typeof snap.wallet === 'object' && !Array.isArray(snap.wallet)) ? snap.wallet : {};
    setText('#treasury-wallet-label', d === 'cash' ? t('tr_cash', 'Cash on hand')
        : d === 'bank' ? t('tr_bank_balance', 'Bank balance')
        : tf('tr_acc_balance', '%s balance', accountLabel(d)));
    setText('#treasury-cash', fmtMoney(wallet[d] ?? snap.cash ?? 0));
    const limEl = $('#wd-limit');
    if (limEl) {
        const lim = snap.limit;
        if (lim && Number(lim.max) > 0) {
            limEl.textContent = tf('tr_limit_short', '%s left today', fmtMoney(lim.left));
            limEl.title = tf('tr_limit_left', 'Daily limit: %s left of %s', fmtMoney(lim.left), fmtMoney(lim.max));
            limEl.hidden = false;
        } else {
            limEl.hidden = true;
        }
    }
}
document.addEventListener('click', e => {
    const b = e.target.closest('[data-acct-side]'); if (!b) return;
    treasuryAcct[b.dataset.acctSide] = b.dataset.acct;
    paintTreasuryAccounts();
});

function applyTreasurySnapshot(data) {
    const bal = data?.balance || 0;
    state.treasury = bal;
    state.treasurySnap = data || {};
    state.treasuryHistory = Array.isArray(data?.history) ? data.history : [];
    setText('#ov-treasury',      fmtMoney(bal));
    setText('#treasury-balance', fmtMoney(bal));
    setText('#bid-treasury',     fmtMoney(bal));
    paintTreasuryAccounts();
    setText('#treasury-sync', data?.bank?.linked
        ? (data.bank.iban
            ? tf('tr_bank_linked_iban', 'Shared with Apex Banking · %s', String(data.bank.iban).replace(/(.{4})(?=.)/g, '$1 '))
            : t('tr_bank_linked', 'Shared with Apex Banking.'))
        : data?.sync
            ? t('tr_synced', 'Synced with society account.')
            : t('tr_local',  'Local treasury ledger.'));
    const days = buildTreasuryDays(state.treasuryHistory);
    setText('#treasury-in-7d',  fmtMoney(days.reduce((a, b) => a + b.in, 0)));
    setText('#treasury-out-7d', fmtMoney(days.reduce((a, b) => a + b.out, 0)));
    renderTreasuryChart(days);
    renderTreasuryHistory();
}

function refreshTreasury() {
    call('treasury:get').then(r => {
        if (!r?.ok) return;
        applyTreasurySnapshot(r.data || {});
    });
}
on($('#dep-go'), 'click', () => {
    const amt    = Math.floor(Number($('#dep-amount')?.value) || 0);
    const reason = $('#dep-reason')?.value || '';
    if (amt <= 0) return toast(t('tr_invalid_amount', 'Invalid amount'), 'error');
    call('treasury:deposit', { amount: amt, reason, account: treasuryAcct.deposit || undefined }).then(r => {
        if (!r?.ok) return toast(errText(r?.error), 'error');
        if ($('#dep-amount')) $('#dep-amount').value = '';
        if ($('#dep-reason')) $('#dep-reason').value = '';
        applyTreasurySnapshot(r.data || {});
        toast(tf('tr_deposited', 'Deposited %s.', fmtMoney(amt)), 'success');
        refreshLogs();
    });
});
on($('#wd-go'), 'click', () => {
    const amt    = Math.floor(Number($('#wd-amount')?.value) || 0);
    const reason = $('#wd-reason')?.value || '';
    if (amt <= 0) return toast(t('tr_invalid_amount', 'Invalid amount'), 'error');
    call('treasury:withdraw', { amount: amt, reason, account: treasuryAcct.withdraw || undefined }).then(r => {
        if (!r?.ok) return toast(errText(r?.error), 'error');
        if ($('#wd-amount')) $('#wd-amount').value = '';
        if ($('#wd-reason')) $('#wd-reason').value = '';
        applyTreasurySnapshot(r.data || {});
        toast(tf('tr_withdrew', 'Withdrew %s.', fmtMoney(amt)), 'success');
        refreshLogs();
    });
});
document.addEventListener('click', e => {
    const add = e.target.closest('[data-dep-add]');
    if (add) {
        const inp = $('#dep-amount');
        if (inp) inp.value = (Number(inp.value) || 0) + Number(add.dataset.depAdd);
    }
    const wa = e.target.closest('[data-wd-add]');
    if (wa) {
        const inp = $('#wd-amount');
        if (inp) inp.value = (Number(inp.value) || 0) + Number(wa.dataset.wdAdd);
    }
});

/* ============================================================
   PLAYERS  +  MAP
   ============================================================ */
const CENTER_X = 117.3, CENTER_Y = 172.8, SCALE_X = 0.02072, SCALE_Y = 0.0205;
const MAP_TILE = 'https://www.gtamap.xyz/mapStyles/styleAtlas/{z}/{x}/{y}.jpg';

function ensureMap() {
    if (state.mapBuilt) return state.map;
    const target = $('#boss-map');
    if (!target || typeof L === 'undefined') return null;
    const CRS = L.extend({}, L.CRS.Simple, {
        projection: L.Projection.LonLat,
        scale: z => Math.pow(2, z),
        zoom : s => Math.log(s) / Math.LN2,
        distance: (a, b) => {
            const dx = b.lng - a.lng, dy = b.lat - a.lat;
            return Math.sqrt(dx * dx + dy * dy);
        },
        transformation: new L.Transformation(SCALE_X, CENTER_X, -SCALE_Y, CENTER_Y),
        infinite: true,
    });
    const map = L.map('boss-map', {
        crs: CRS, minZoom: 2, maxZoom: 5, zoom: 3, center: [0, 0],
        zoomControl: true, preferCanvas: true,
        attributionControl: false,
        maxBounds: [[8000.0, -5500.0], [-8000.0, 5500.0]],
    });
    L.tileLayer(MAP_TILE, { minZoom: 2, maxZoom: 5, noWrap: true }).addTo(map);
    state.map = map;
    state.mapBuilt = true;
    // Live refreshes rebuild every marker, which would instantly close an
    // open player popup: pause the rebuilds while a popup is open.
    map.on('popupopen',  () => { state.mapPopupOpen = true; });
    map.on('popupclose', () => { state.mapPopupOpen = false; });
    // Resize after layout settles
    setTimeout(() => { try { map.invalidateSize(); } catch (_) {} }, 100);
    return map;
}

const JOB_COLORS = {
    police: '#4E9CE5', sheriff: '#4E9CE5', bcso: '#4E9CE5', state: '#4E9CE5',
    ambulance: '#E5564B', medic: '#E5564B', ems: '#E5564B', doctor: '#E5564B',
    mechanic: '#E5A93C', taxi: '#F0B429',
    cardealer: '#A66DF0', realestate: '#A66DF0', judge: '#A66DF0', lawyer: '#A66DF0',
    reporter: '#34C77B', unemployed: '#7C7C82',
};
function colourFor(p) {
    if (p.isStaff) return '#A66DF0';
    if (state.job && p.job === state.job.name) return '#1F5EFF';
    return JOB_COLORS[(p.job || '').toLowerCase()] || '#34C77B';
}

function mapSearchQuery() {
    return ($('#ov-map-search')?.value || '').toLowerCase().trim();
}

function playerMatchesMapQuery(p, query) {
    if (!query) return true;
    return [p.name, p.id, p.identifier, p.job, p.jobLabel, p.gradeLabel, p.vehicle, p.plate]
        .some(v => String(v || '').toLowerCase().includes(query));
}

function updateMapSearchUi(mode, count) {
    const input = $('#ov-map-search');
    if (input) input.placeholder = t('ph_map_search', 'Search players...');
    setText('#ov-map-results', count);
}

let _playersPoll = null;
function startPlayersPoll() {
    if (_playersPoll) return;
    _playersPoll = setInterval(() => {
        if (state.open && state.activeTab === 'players') refreshPlayers();
        else { clearInterval(_playersPoll); _playersPoll = null; }
    }, 10000);
}
function refreshPlayers() {
    call('players:list').then(r => {
        if (!r?.ok) return;
        state.players = r.data || [];
        setText('#players-count',     `${state.players.length} ${t('pl_online', 'online')}`);
        setText('#ov-server-pop',     state.players.length);
        const badge = $('#rail-players');
        if (badge) badge.textContent = state.players.length;
        renderPlayers();
        renderMapMarkers();
    });
}

function renderPlayers() {
    const root  = $('#players-list'); if (!root) return;
    const filt  = ($('#pl-filter')?.value || 'all');
    const job   = ($('#pl-filter-job')?.value || '').toLowerCase();
    const query = ($('#pl-search')?.value || '').toLowerCase().trim();
    let rows = state.players.slice();
    if (filt === 'staff')    rows = rows.filter(p => p.isStaff);
    if (filt === 'job' && job) rows = rows.filter(p => (p.job || '').toLowerCase() === job);
    if (query) rows = rows.filter(p => (p.name || '').toLowerCase().includes(query));
    if (rows.length === 0) {
        root.innerHTML = `<div class="emp-empty">${escapeHTML(t('pl_no_players', 'No players match.'))}</div>`;
        return;
    }
    root.innerHTML = rows.map(p => `
        <div class="player-card" data-id="${p.id}">
            ${_avatarHTML(p)}
            <div>
                <div class="player-name">${escapeHTML(p.name)} ${p.isStaff ? '<i class="fa-solid fa-shield-halved"></i>' : ''}</div>
                <div class="player-meta">${escapeHTML(p.jobLabel || p.job || t('pl_no_job', 'No job'))}</div>
            </div>
            <span class="player-id-pill">ID ${p.id}</span>
            <span class="player-id-pill">${p.ping ? p.ping + 'ms' : 'n/a'}</span>
        </div>
    `).join('');
    hydrateMugs(rows.map(p => p.id));

    // master-detail: keep the open profile intact across auto-refreshes.
    // Only (re)build it when the selection actually changes, otherwise we'd
    // tear down + re-fetch the activity feed every poll, making it flash.
    const stillThere = rows.find(p => String(p.id) === String(_selectedPlayerId));
    if (!stillThere) _selectedPlayerId = rows[0] ? rows[0].id : null;
    if (_selectedPlayerId != null) {
        $$('#players-list .player-card').forEach(c => c.classList.toggle('active', String(c.dataset.id) === String(_selectedPlayerId)));
        if (_profileRenderedId !== String(_selectedPlayerId)) selectPlayer(_selectedPlayerId);
    } else {
        renderPlayerProfile(null);
        _profileRenderedId = null;
    }
}

/* ── Player profile panel (apex_adminmenu-style master-detail) ── */
let _selectedPlayerId = null;
let _profileRenderedId = null;   // which player's profile DOM is currently built
function _initials(name){
    return (String(name || '?').trim().split(/\s+/).slice(0,2).map(w => w[0] || '').join('').toUpperCase()) || '?';
}
// Avatars: professional initials on the brand gradient as the base,
// with the player's REAL in-game GTA headshot (RegisterPedheadshot,
// ox_inventory-style) swapped in when their ped is streamed on the
// boss's client. No external avatar service / no stock photos: the img
// has no src until the native headshot resolves, so initials show first.
const _mug = {}; // serverId -> url(string) | false(checked,none) | undefined(unknown)
const _mugTries = {};                 // serverId -> attempts so far
const MUG_MAX_TRIES = 3;

function _avatarInner(p){
    const mug = (p && p.id != null) ? ` data-mug="${escapeAttr(p.id)}"` : '';
    // NOTE: no inline onerror="this.remove()": a failed decode used to delete
    // the <img> for good, so the headshot could never arrive. _applyMug()
    // retries instead.
    return `${_initials(p && p.name)}<img${mug} alt="" loading="lazy"><i class="player-av-dot"></i>`;
}
function _avatarHTML(p, cls){
    return `<span class="player-av ${cls || ''}">${_avatarInner(p)}</span>`;
}
const _mugOpaque = {};                // serverId -> true when the texture has a baked backdrop
const MUG_HOSTS = '.player-av, .pp-avatar, .feed-avatar, .emp-avatar, .hrs-emp-av, .cc-me-avatar';

function _applyMug(id){
    const url = _mug[id];
    if (typeof url !== 'string') return;
    $$(`img[data-mug="${id}"]`).forEach(img => {
        // the opaque headshot has a dark backdrop baked in: blend it away so
        // the brand colour shows behind the face instead of a black square
        img.classList.toggle('mug-opaque', !!_mugOpaque[id]);
        const host = img.closest(MUG_HOSTS);
        if (img.getAttribute('src') === url) return;
        // hide the initials once the photo is really there: with `screen`
        // blending the white letters would otherwise show THROUGH the face
        img.onload = () => { if (host) host.classList.add('has-mug'); };
        img.onerror = () => {                    // the txd was not ready yet
            img.removeAttribute('src');
            if (host) host.classList.remove('has-mug');
            _mug[id] = undefined;                // allow another attempt
            setTimeout(() => hydrateMug(id, true), 800);
        };
        img.src = url;
    });
}
// Ask the client for a native headshot; swap it in when ready.
function hydrateMug(id, force){
    if (id == null) return;
    if (typeof _mug[id] === 'string') { _applyMug(id); return; }
    if (_mug[id] === false && !force) return;     // already checked, ped not streamed
    _mugTries[id] = (_mugTries[id] || 0) + 1;
    if (_mugTries[id] > MUG_MAX_TRIES) return;
    post('mugshot', { id }).then(r => {
        if (r && r.ok && r.url) {
            _mug[id] = r.url;
            _mugOpaque[id] = !!r.opaque;
            _applyMug(id);
            return;
        }
        _mug[id] = false;
        // the ped may not be streamed yet (players list refreshes every 10s)
        if (_mugTries[id] < MUG_MAX_TRIES) setTimeout(() => hydrateMug(id, true), 1200);
    }).catch(() => { _mug[id] = false; });
}
function hydrateMugs(ids){ (ids || []).forEach(id => hydrateMug(id)); }

// Sidebar identity card (the boss themselves): name, grade + live headshot
function renderIdentity(){
    const you = state.you || {};
    setText('#cc-me-name', you.name || t('ov_boss', 'Boss'));
    setText('#cc-me-grade', you.gradeLabel || (state.job?.label) || (t('emp_grade', 'Grade') + ' ' + (you.grade || 0)));
    const av = $('#cc-me-avatar');
    if (av){
        av.innerHTML = _avatarInner(you);
        if (you.id != null) hydrateMug(you.id, true);
    }
}
function _fmtPlaytime(mins){
    if (mins == null) return `<span class="muted">${escapeHTML(t('pl_not_tracked', 'Not tracked'))}</span>`;
    mins = Math.max(0, Math.floor(Number(mins) || 0));
    const h = Math.floor(mins / 60), m = mins % 60;
    return h ? `${h}h ${m}m` : `${m}m`;
}
function _ago(ts){
    if (!ts) return '';
    const s = Math.max(0, Math.floor(Date.now() / 1000) - Number(ts));
    if (s < 60) return 'just now';
    if (s < 3600) return Math.floor(s / 60) + 'm ago';
    if (s < 86400) return Math.floor(s / 3600) + 'h ago';
    return Math.floor(s / 86400) + 'd ago';
}
// Icons keyed first by the specific action, then by the log category.
const _ACT_ICON = {
    // action-level (preferred)
    hire:'user-plus', fire:'user-xmark', promote:'arrow-up', demote:'arrow-down',
    bonus:'gift', send:'bullhorn', add:'note-sticky', delete:'trash-can',
    deposit:'arrow-down', withdraw:'arrow-up', zone_save:'map-pin', zone_delete:'trash-can',
    // category-level (fallback)
    employees:'users', treasury:'building-columns', payroll:'money-bill-wave',
    announce:'bullhorn', notes:'note-sticky', note:'note-sticky', admin:'screwdriver-wrench',
    stash:'box-archive', rank:'layer-group', misc:'circle-dot',
};
const _ACT_LABEL = {
    hire:'Hired', fire:'Fired', promote:'Promoted', demote:'Demoted', bonus:'Bonus paid',
    send:'Announcement', add:'Note added', delete:'Note removed',
    deposit:'Deposit', withdraw:'Withdrawal', zone_save:'Zone saved', zone_delete:'Zone removed',
};
function _prettify(s){ s = String(s == null ? 'Action' : s).replace(/_/g, ' ').trim(); return s ? s.charAt(0).toUpperCase() + s.slice(1) : 'Action'; }
function _actIcon(a){ return _ACT_ICON[a.action] || _ACT_ICON[a.category] || _ACT_ICON[a.icon] || 'circle-dot'; }
function _actLabel(a){
    const en = _ACT_LABEL[a.action];
    if (en) return t('lg_act_' + a.action, en);
    return _prettify(a.label || a.action || a.category);
}
const _profileCache = {};   // id -> last player:profile data (avoids re-flashing "Loading…")
function _renderPlayerExtra(id, d){
    if (String(_selectedPlayerId) !== String(id)) return;   // selection changed meanwhile
    const ptEl = document.getElementById('pp-playtime');
    const acEl = document.getElementById('pp-activity');
    if (ptEl) ptEl.innerHTML = _fmtPlaytime(d.playtime) + (d.playtime != null ? ` <span class="muted">· ${escapeHTML(t('pl_this_session', 'this session'))}</span>` : '');
    const acts = Array.isArray(d.actions) ? d.actions : [];
    if (acEl) acEl.innerHTML = acts.length ? acts.slice(0, 8).map(a => {
        const amt = a.amount != null ? `<span class="pp-act-amt">${fmtMoney(a.amount)}</span>` : '';
        return `<div class="pp-act">
            <span class="pp-act-ic"><i class="fa-solid fa-${escapeAttr(_actIcon(a))}"></i></span>
            <div class="pp-act-meta">
                <div class="pp-act-label">${escapeHTML(_actLabel(a))}</div>
                ${a.detail ? `<div class="pp-act-sub">${escapeHTML(a.detail)}</div>` : ''}
            </div>
            ${amt}
            <span class="pp-act-time">${escapeHTML(_ago(a.time))}</span>
        </div>`;
    }).join('') : `<div class="pp-act-empty">${escapeHTML(t('em_player_activity', 'No recorded activity for this player.'))}</div>`;
}
function loadPlayerExtra(id){
    // Show cached data instantly so re-selecting a player never flashes
    // the "Loading…" placeholder; then refresh quietly in the background.
    if (_profileCache[id]) _renderPlayerExtra(id, _profileCache[id]);
    const fail = () => {
        if (String(_selectedPlayerId) !== String(id) || _profileCache[id]) return;
        const ptEl = document.getElementById('pp-playtime');
        const acEl = document.getElementById('pp-activity');
        if (ptEl) ptEl.innerHTML = `<span class="muted">${escapeHTML(t('pl_not_tracked', 'Not tracked'))}</span>`;
        if (acEl) acEl.innerHTML = `<div class="pp-act-empty">${escapeHTML(t('em_activity', 'No activity recorded.'))}</div>`;
    };
    let settled = false;
    const timer = setTimeout(() => { if (!settled) fail(); }, 6000);
    call('player:profile', { id }).then(r => {
        settled = true; clearTimeout(timer);
        if (!r || !r.ok || !r.data) return fail();
        _profileCache[id] = r.data;
        _renderPlayerExtra(id, r.data);
    }).catch(() => { settled = true; clearTimeout(timer); fail(); });
}
function renderPlayerProfile(p){
    const root = $('#player-profile'); if (!root) return;
    if (!p){
        root.innerHTML = `<div class="pp-empty"><span class="pp-empty-ic"><i class="fa-solid fa-id-card"></i></span><span>${escapeHTML(t('pl_select_hint', 'Select a player to view their profile'))}</span></div>`;
        return;
    }
    const emp = state.employees.find(e => (e.name || '') === p.name);
    const noJob = t('pl_no_job', 'No job');
    const veh = p.vehicle ? escapeHTML(p.vehicle) : escapeHTML(t('pl_on_foot', 'On foot'));
    const grade = emp
        ? (escapeHTML(t('emp_grade', 'Grade')) + ' ' + emp.grade + (emp.gradeLabel ? ' · ' + escapeHTML(emp.gradeLabel) : ''))
        : escapeHTML(t('pl_not_employee', 'Not an employee'));
    const acts = [`<button class="btn btn-ghost btn-sm" onclick="window._loc(${p.id})"><i class="fa-solid fa-location-arrow"></i> ${escapeHTML(t('pl_waypoint', 'Waypoint'))}</button>`];
    if (emp){
        acts.push(`<button class="btn btn-ghost btn-sm" onclick="window._popPromote('${escapeAttr(emp.identifier)}')"><i class="fa-solid fa-arrow-up"></i> ${escapeHTML(t('emp_promote', 'Promote'))}</button>`);
        acts.push(`<button class="btn btn-ghost btn-sm" onclick="window._popDemote('${escapeAttr(emp.identifier)}')"><i class="fa-solid fa-arrow-down"></i> ${escapeHTML(t('emp_demote', 'Demote'))}</button>`);
        if (featureOn('bonuses')) acts.push(`<button class="btn btn-primary btn-sm" onclick="window._popBonus('${escapeAttr(emp.identifier)}')"><i class="fa-solid fa-gift"></i> ${escapeHTML(t('emp_bonus', 'Bonus'))}</button>`);
        acts.push(`<button class="btn btn-ghost btn-sm" onclick="window._popFire('${escapeAttr(emp.identifier)}')"><i class="fa-solid fa-user-xmark"></i> ${escapeHTML(t('emp_fire', 'Fire'))}</button>`);
    }
    root.innerHTML = `
        <div class="pp-card">
            <div class="pp-top">
                <div class="pp-avatar">${_initials(p.name)}<img data-mug="${escapeAttr(p.id)}" alt=""></div>
                <div>
                    <div class="pp-name">${escapeHTML(p.name)}${p.isStaff ? ` <i class="fa-solid fa-shield-halved pp-staff" title="${escapeAttr(t('pl_staff', 'Staff'))}"></i>` : ''}</div>
                    <div class="pp-sub"><span class="pp-online">${escapeHTML(t('emp_online', 'Online'))}</span> · ID ${p.id}</div>
                </div>
            </div>
            <div class="pp-tags">
                <span class="pp-tag">${escapeHTML(p.jobLabel || p.job || noJob)}</span>
                ${emp ? `<span class="pp-tag grade">G${emp.grade}</span>` : ''}
                <span class="pp-tag muted">${p.ping ? p.ping + 'ms' : 'n/a'}</span>
            </div>
            <div class="pp-stats">
                <div class="pp-stat"><span>${escapeHTML(t('pl_job', 'Job'))}</span><strong>${escapeHTML(p.jobLabel || p.job || noJob)}</strong></div>
                <div class="pp-stat"><span>${escapeHTML(t('emp_grade', 'Grade'))}</span><strong>${grade}</strong></div>
                <div class="pp-stat"><span>${escapeHTML(t('pl_vehicle', 'Vehicle'))}</span><strong>${veh}</strong></div>
                <div class="pp-stat"><span>${escapeHTML(t('pl_ping', 'Ping'))}</span><strong>${p.ping ? p.ping + ' ms' : 'n/a'}</strong></div>
                <div class="pp-stat"><span>${escapeHTML(t('pl_playtime', 'Playtime'))}</span><strong id="pp-playtime" class="muted">…</strong></div>
                <div class="pp-stat"><span>${escapeHTML(t('set_server_id', 'Server ID'))}</span><strong>${p.id}</strong></div>
            </div>
            <div class="pp-actions">${acts.join('')}</div>
            <div class="pp-section">
                <div class="pp-sec-h"><i class="fa-solid fa-list-ul"></i> ${escapeHTML(t('ov_recent_activity', 'Recent activity'))}</div>
                <div class="pp-activity" id="pp-activity"><div class="pp-act-empty">${escapeHTML(t('loading', 'Loading…'))}</div></div>
            </div>
        </div>`;
}
function selectPlayer(id){
    _selectedPlayerId = id;
    const p = state.players.find(x => String(x.id) === String(id));
    $$('#players-list .player-card').forEach(c => c.classList.toggle('active', String(c.dataset.id) === String(id)));
    renderPlayerProfile(p);
    if (p) { _profileRenderedId = String(id); loadPlayerExtra(id); hydrateMug(id, true); }
    else _profileRenderedId = null;
}
on($('#players-list'), 'click', e => {
    const card = e.target.closest('.player-card'); if (!card) return;
    selectPlayer(card.dataset.id);
});

function renderMapMarkers() {
    const map = ensureMap(); if (!map) return;
    if (state.mapPopupOpen) return;   // keep the open popup alive
    state.playerMarkers.forEach(m => map.removeLayer(m));
    state.playerMarkers = [];

    // Static markers for this job's boss-menu zones (dealer points etc.)
    (state.zones || []).forEach(z => {
        if (!z.coords) return;
        if (z.job && state.job && z.job !== state.job.name) return;
        const zm = L.marker([z.coords.y, z.coords.x], {
            icon: L.divIcon({
                className: 'boss-blip-icon',
                html: `<div class="boss-blip" style="--blip:#E5A93C"></div>`,
                iconSize: [16, 16],
            }),
        });
        zm.bindPopup(`
            <div class="player-popup">
                <div class="pp-head"><strong>${escapeHTML(z.label || t('cr_zone', 'Zone'))}</strong></div>
                <div class="pp-meta">${escapeHTML(z.job || '')}</div>
            </div>`, { maxWidth: 220 });
        zm.addTo(map);
        state.playerMarkers.push(zm);
    });

    const query = mapSearchQuery();

    // Helper: find the employee record so we can offer boss actions
    const empByName = (name) => state.employees.find(e => (e.name || '') === name);

    // Default: only employees of the boss's own company.
    const rows = state.players.filter(p => {
        if (!p.coords) return false;
        if (!state.job || p.job !== state.job.name) return false;
        return playerMatchesMapQuery(p, query);
    });
    updateMapSearchUi('players', rows.length);
    rows.forEach(p => {

        const isMine = state.you && p.id === state.you.id;
        const blipHtml = isMine
            ? `<div class="boss-blip boss-blip-self"></div>`
            : `<div class="boss-blip" style="--blip:#1F5EFF"></div>`;
        const marker = L.marker([p.coords.y, p.coords.x], {
            icon: L.divIcon({ className: 'boss-blip-icon', html: blipHtml, iconSize: [16, 16] }),
        });
        const emp = empByName(p.name);
        const vehLine = p.vehicle ? `<div class="pp-line"><i class="fa-solid fa-car"></i> ${escapeHTML(p.vehicle)}</div>` : '';
        let quickActions = `<div class="pp-actions"><button class="btn btn-ghost btn-sm" onclick="window._loc(${p.id})"><i class="fa-solid fa-location-arrow"></i> ${escapeHTML(t('pl_waypoint', 'Waypoint'))}</button>`;
        if (emp) {
            quickActions += `
                <button class="btn btn-ghost btn-sm" onclick="window._popPromote('${escapeAttr(emp.identifier)}')"><i class="fa-solid fa-arrow-up"></i> ${escapeHTML(t('emp_promote', 'Promote'))}</button>
                <button class="btn btn-ghost btn-sm" onclick="window._popDemote('${escapeAttr(emp.identifier)}')"><i class="fa-solid fa-arrow-down"></i> ${escapeHTML(t('emp_demote', 'Demote'))}</button>
                ${featureOn('bonuses') ? `<button class="btn btn-primary btn-sm" onclick="window._popBonus('${escapeAttr(emp.identifier)}')"><i class="fa-solid fa-gift"></i> ${escapeHTML(t('emp_bonus', 'Bonus'))}</button>` : ''}
                <button class="btn btn-ghost btn-sm" onclick="window._popFire('${escapeAttr(emp.identifier)}')"><i class="fa-solid fa-user-xmark"></i> ${escapeHTML(t('emp_fire', 'Fire'))}</button>
            `;
        }
        quickActions += `</div>`;
        marker.bindPopup(`
            <div class="player-popup">
                <div class="pp-head">
                    <strong>${escapeHTML(p.name)}</strong>
                    <span class="pp-id">ID ${p.id}</span>
                </div>
                <div class="pp-meta">${escapeHTML(p.jobLabel || p.job || t('pl_no_job', 'No job'))}${emp ? ' · G' + emp.grade : ''}</div>
                ${vehLine}
                ${quickActions}
            </div>
        `, { maxWidth: 280 });
        marker.addTo(map);
        state.playerMarkers.push(marker);
    });
}

function escapeAttr(s) { return String(s == null ? '' : s).replace(/'/g, '&#39;').replace(/"/g, '&quot;'); }

// Map popup quick-action handlers
window._popPromote = function (id) {
    call('employees:promote', { identifier: id }).then(r => {
        if (!r?.ok) return toast(errText(r?.error), 'error');
        toast(t('emp_promoted', 'Promoted'), 'success'); refreshEmployees();
    });
};
window._popDemote = function (id) {
    call('employees:demote', { identifier: id }).then(r => {
        if (!r?.ok) return toast(errText(r?.error), 'error');
        toast(t('emp_demoted', 'Demoted'), 'success'); refreshEmployees();
    });
};
window._popFire = function (id) {
    const emp = state.employees.find(e => e.identifier === id);
    confirmDlg(tf('emp_fire_confirm', 'Fire %s?', emp?.name || t('emp_this_employee', 'this employee')), () => {
        call('employees:fire', { identifier: id }).then(r => {
            if (!r?.ok) return toast(errText(r?.error), 'error');
            toast(t('emp_fired', 'Fired'), 'success'); refreshEmployees();
        });
    });
};
window._popBonus = function (id) {
    const emp = state.employees.find(e => e.identifier === id);
    if (emp) bonusPrompt(emp);
};

window._loc = function (pid) {
    call('players:locate', { target: pid }).then(r => {
        if (r?.ok) toast(t('pl_waypoint_set', 'Waypoint set'), 'success');
    });
};

on($('#ov-map-search'), 'input', renderMapMarkers);
on($('#ov-map-recenter'), 'click', () => {
    const map = ensureMap(); if (!map) return;
    const me = state.players.find(p => state.you && p.id === state.you.id);
    if (me?.coords) map.setView([me.coords.y, me.coords.x], 4, { animate: true });
    else map.setView([0, 0], 3);
});

on($('#pl-search'), 'input',  () => { renderPlayers(); renderMapMarkers(); });
on($('#pl-filter'), 'change', e => {
    const sel = $('#pl-filter-job');
    if (sel) sel.style.display = e.target.value === 'job' ? '' : 'none';
    if (e.target.value === 'job' && sel) {
        const jobs = Array.from(new Set(state.players.map(p => p.job).filter(Boolean))).sort();
        sel.innerHTML = `<option value="">${escapeHTML(t('cr_select_job', 'Select a job…'))}</option>` + jobs.map(j => `<option value="${escapeHTML(j)}">${escapeHTML(j)}</option>`).join('');
    }
    renderPlayers(); renderMapMarkers();
});
on($('#pl-filter-job'), 'change', () => { renderPlayers(); renderMapMarkers(); });

document.addEventListener('click', e => {
    const row = e.target.closest('.player-card'); if (!row) return;
    const id = Number(row.dataset.id);
    const p = state.players.find(x => x.id === id);
    if (!p || !p.coords) return;
    const map = ensureMap(); if (!map) return;
    map.setView([p.coords.y, p.coords.x], 5, { animate: true });
});

/* ============================================================
   STASH (private per boss)
   ============================================================ */
function openStash() { post('openStash', {}); }
on($('#stash-open'),          'click', openStash);
on($('#settings-open-stash'), 'click', openStash);
on($('#boss-open-stash'),     'click', openStash);

/* ============================================================
   NOTES
   ============================================================ */
function refreshNotes() {
    call('notes:list').then(r => {
        if (!r?.ok) return;
        state.notes = r.data || [];
        setText('#notes-count', state.notes.length);
        const root = $('#notes-list'); if (!root) return;
        if (state.notes.length === 0) {
            root.innerHTML = `<div class="emp-empty" style="margin:6px;font-size:11px;padding:14px">${escapeHTML(t('em_notes', 'No notes pinned yet.'))}</div>`;
            return;
        }
        root.innerHTML = state.notes.map(n => `
            <div class="note-row" data-id="${n.id}">
                <p>${escapeHTML(n.body)}</p>
                <div class="note-foot">
                    <div class="note-meta">${escapeHTML(n.author || t('unknown', 'Unknown'))} · ${new Date((n.created_at || 0) * 1000).toLocaleString()}</div>
                    <button class="icon-btn" data-note-del="${n.id}" title="${escapeAttr(t('nt_delete', 'Delete'))}"><i class="fa-solid fa-trash-can"></i></button>
                </div>
            </div>
        `).join('');
    });
}
on($('#note-post'), 'click', () => {
    const body = $('#note-body')?.value || '';
    if (!body.trim()) return toast(t('nt_empty', 'Note is empty.'), 'error');
    call('notes:add', { body }).then(r => {
        if (!r?.ok) return toast(errText(r?.error), 'error');
        if ($('#note-body')) $('#note-body').value = '';
        refreshNotes();
    });
});
document.addEventListener('click', e => {
    const b = e.target.closest('[data-note-del]'); if (!b) return;
    const id = Number(b.dataset.noteDel);
    confirmDlg(t('nt_delete_confirm', 'Delete this note?'), () => {
        call('notes:delete', { id }).then(refreshNotes);
    });
});

/* ============================================================
   ANNOUNCE: severity + templates + history
   ============================================================ */
const annState = { kind: 'info' };

// Severity pill picker
document.addEventListener('click', e => {
    const pill = e.target.closest('#ann-kind .ann-kind-pill');
    if (!pill) return;
    annState.kind = pill.dataset.kind || 'info';
    $$('#ann-kind .ann-kind-pill').forEach(b => b.classList.toggle('active', b === pill));
});

// Template buttons fill the textarea
document.addEventListener('click', e => {
    const tpl = e.target.closest('.ann-tpl');
    if (!tpl) return;
    const body = $('#ann-body');
    if (body) {
        body.value = tpl.textContent.trim();
        body.dispatchEvent(new Event('input'));
        body.focus();
    }
});

// Length counter
on($('#ann-body'), 'input', e => {
    const len = (e.target.value || '').length;
    setText('#ann-len', `${len} / 280`);
});

on($('#ann-send'), 'click', () => {
    const body  = $('#ann-body')?.value || '';
    const title = $('#ann-title')?.value || '';
    if (!body.trim()) return toast(t('an_empty', 'Message is empty.'), 'error');
    call('announce:send', { body, title, kind: annState.kind }).then(r => {
        if (!r?.ok) return toast(errText(r?.error), 'error');
        toast(t('an_sent', 'Broadcast sent.'), 'success');
        if ($('#ann-body'))  $('#ann-body').value  = '';
        if ($('#ann-title')) $('#ann-title').value = '';
        setText('#ann-len', '0 / 280');
        refreshLogs();
    });
});

function refreshAnnounceHistory() {
    // Pulled from the audit log (category=announce) which is
    // already loaded by refreshLogs().
    const root = $('#ann-history-list'); if (!root) return;
    const items = (state.logs || [])
        .filter(l => l.category === 'announce')
        .slice(0, 30);
    setText('#ann-history-count', items.length);
    if (items.length === 0) {
        root.innerHTML = `<div class="emp-empty" style="margin:6px;font-size:11px;padding:14px">${escapeHTML(t('em_broadcasts', 'No broadcasts yet.'))}</div>`;
        return;
    }
    root.innerHTML = items.map(l => {
        let body = '', kind = 'info', reach = '';
        if (l.details) {
            try {
                const d = typeof l.details === 'string' ? JSON.parse(l.details) : l.details;
                body  = d.body  || d.title || '';
                kind  = d.kind  || 'info';
                reach = d.reach != null ? tf('an_reached', '%s reached', d.reach) : '';
            } catch (_) { body = String(l.details); }
        }
        return `
            <div class="ann-history-row kind-${escapeHTML(kind)}">
                <div class="ahr-head">
                    <span class="ahr-when">${new Date((l.created_at || 0) * 1000).toLocaleString()}</span>
                    <span class="ahr-reach">${escapeHTML(reach)}</span>
                </div>
                <p>${escapeHTML(body)}</p>
            </div>
        `;
    }).join('');
}

/* ============================================================
   LOGS
   ============================================================ */
const LOG_ICONS = {
    employees: 'users', payroll: 'money-check-dollar', treasury: 'vault',
    bonus: 'gift', notes: 'note-sticky',
    stash: 'boxes-stacked', announce: 'bullhorn', admin: 'shield-halved',
};

function refreshLogs() {
    return call('logs:list', { category: state.logsCategory, limit: 200 }).then(r => {
        if (!r?.ok) return;
        state.logs = r.data || [];
        setText('#logs-count', tf('lg_entries', '%s entries', state.logs.length));
        renderLogs();
        renderTicker();
        // The Comms tab pulls broadcast history from the same dataset
        if (state.activeTab === 'comms') refreshAnnounceHistory();
    });
}
function renderLogs() {
    const root = $('#logs-list'); if (!root) return;
    if (state.logs.length === 0) { root.innerHTML = `<div class="emp-empty">${escapeHTML(t('lg_no_logs', 'No activity logged.'))}</div>`; return; }
    root.innerHTML = state.logs.map(l => {
        const icon = LOG_ICONS[l.category] || 'circle-info';
        return `
            <div class="log-row">
                <div class="log-ic"><i class="fa-solid fa-${icon}"></i></div>
                <div class="log-body">
                    <div class="log-title">${escapeHTML(l.action || t('lg_action', 'Action'))}${l.target ? ` <span class="muted">→ ${escapeHTML(String(l.target).slice(0, 24))}</span>` : ''}</div>
                    <div class="log-sub">${escapeHTML(l.actor || t('system', 'System'))} · ${new Date((l.created_at || 0) * 1000).toLocaleString()}</div>
                </div>
                <div class="log-amount">${l.amount ? fmtMoney(l.amount) : ''}</div>
            </div>
        `;
    }).join('');
}
function renderTicker() {
    // Activity ticker on the Overview was removed by user request:
    // we still compute the 24h bonus stat tile here because that
    // value is still surfaced on the Overview KPI strip.
    const since = Math.floor(Date.now() / 1000) - 86400;
    const bonuses = state.logs.filter(l => l.category === 'bonus' && l.created_at >= since);
    setText('#ov-bonus-24h',   fmtMoney(bonuses.reduce((a, b) => a + (b.amount || 0), 0)));
    setText('#ov-bonus-count', bonuses.length);
}
on($('#logs-filter'), 'click', e => {
    const b = e.target.closest('.hf-pill'); if (!b) return;
    $$('#logs-filter .hf-pill').forEach(x => x.classList.remove('active'));
    b.classList.add('active');
    state.logsCategory = b.dataset.kind || '';
    refreshLogs();
});

/* ============================================================
   SETTINGS: appearance
   ============================================================ */
// ── colour helpers (HSL ramp re-tinting, like apex_banking) ──
function _hexToRgb(hex){const h=(hex||'').replace('#','');const n=h.length===3?h.split('').map(c=>c+c).join(''):h;return{r:parseInt(n.slice(0,2),16)||0,g:parseInt(n.slice(2,4),16)||0,b:parseInt(n.slice(4,6),16)||0};}
function _rgbToHsl({r,g,b}){r/=255;g/=255;b/=255;const mx=Math.max(r,g,b),mn=Math.min(r,g,b);let h,s,l=(mx+mn)/2;if(mx===mn){h=s=0;}else{const d=mx-mn;s=l>.5?d/(2-mx-mn):d/(mx+mn);switch(mx){case r:h=(g-b)/d+(g<b?6:0);break;case g:h=(b-r)/d+2;break;case b:h=(r-g)/d+4;break;}h/=6;}return{h:h*360,s:s*100,l:l*100};}
function _hslToHex(h,s,l){h/=360;s/=100;l/=100;const f=(p,q,t)=>{if(t<0)t+=1;if(t>1)t-=1;if(t<1/6)return p+(q-p)*6*t;if(t<1/2)return q;if(t<2/3)return p+(q-p)*(2/3-t)*6;return p;};let r,g,b;if(s===0){r=g=b=l;}else{const q=l<.5?l*(1+s):l+s-l*s;const p=2*l-q;r=f(p,q,h+1/3);g=f(p,q,h);b=f(p,q,h-1/3);}const to=x=>Math.round(x*255).toString(16).padStart(2,'0');return'#'+to(r)+to(g)+to(b);}
function _hexToRgba(hex,a){const{r,g,b}=_hexToRgb(hex);return`rgba(${r},${g},${b},${a})`;}

// Re-tint the FULL brand ramp from a chosen hex, setting exactly the
// --brand-* + alpha tokens this CSS reads (a06/a10/a15/a25/a40).
function applyBrandRamp(hex){
    if(!hex)return;
    const root=document.documentElement.style;
    const{h,s}=_rgbToHsl(_hexToRgb(hex));
    root.setProperty('--brand-500',hex);
    root.setProperty('--brand-600',_hslToHex(h,s,47));
    root.setProperty('--brand-400',_hslToHex(h,s,65));
    root.setProperty('--brand-300',_hslToHex(h,s,75));
    [['a06',.06],['a10',.10],['a15',.15],['a25',.25],['a40',.40]]
        .forEach(([k,a])=>root.setProperty('--brand-'+k,_hexToRgba(hex,a)));
}

// Re-tint the surface/line ramp from a chosen background base hex, in the
// Apex Tattoos proportions: the window and the side column are the pane (the
// chosen colour, kept dark), cards sit a touch darker, raised tiles and lines
// are light tints of the pane. Readable for any pick.
function applyBackgroundRamp(hex){
    if(!hex)return;
    const root=document.documentElement.style;
    const{h,s,l}=_rgbToHsl(_hexToRgb(hex));
    const clamp=(v,lo,hi)=>Math.max(lo,Math.min(hi,v));
    const base=clamp(l,3.5,12), sat=Math.min(s,50);
    const pane=_hexToRgb(_hslToHex(h,sat,base));
    const ink={r:242,g:243,b:245}, black={r:0,g:0,b:0};
    const tint=(to,a)=>'#'+['r','g','b'].map(k=>Math.round(pane[k]+(to[k]-pane[k])*a).toString(16).padStart(2,'0')).join('');
    const set=(name,to,a)=>root.setProperty(name,tint(to,a));
    set('--surface-0',ink,0);set('--surface-1',ink,0);set('--surface-2',black,.18);
    set('--surface-3',ink,.045);set('--surface-4',ink,.09);set('--surface-5',ink,.14);
    set('--line-1',ink,.07);set('--line-2',ink,.12);set('--line-3',ink,.20);set('--line-4',ink,.30);
    // keep the bg-* aliases in sync (selectors read either)
    set('--bg',ink,0);set('--bg-sidebar',ink,0);set('--bg-card',black,.18);set('--bg-raised',ink,.045);
    set('--border',ink,.07);set('--border-hi',ink,.12);
}

const PRESET_COLORS = ['#1F5EFF','#4E9CE5','#34C77B','#E5A93C','#E5564B','#A66DF0','#F0B429','#0BA5A4'];
// First entry = the server default background (Config.theme.bg), so the
// first swatch is the one selected out of the box. The picked colour is the
// BASE tone: the page background is derived one step below it.
const PRESET_BGS    = ['#131314','#0A0A0B','#0F1218','#101616','#15110F','#141019','#0E1614','#181613'];

function primeColorPresets() {
    // accent
    const root = $('#theme-presets');
    if (root) {
        root.innerHTML = PRESET_COLORS.map(c => `<button class="color-preset" data-c="${c}" style="background:${c}"></button>`).join('');
        const active = localStorage.getItem('boss-theme-color') || serverThemeDefault('brand', '#1F5EFF');
        const inp = $('#theme-color-input'); if (inp) inp.value = active;
        setText('#theme-color-hex', active.toUpperCase());
        $$('#theme-presets .color-preset').forEach(b => b.classList.toggle('active', b.dataset.c.toLowerCase() === active.toLowerCase()));
    }
    // background
    const bgRoot = $('#bg-presets');
    if (bgRoot) {
        bgRoot.innerHTML = PRESET_BGS.map(c => `<button class="color-preset" data-bg="${c}" style="background:${c}"></button>`).join('');
        const activeBg = localStorage.getItem('boss-theme-bg') || serverThemeDefault('bg', '#131314');
        const bi = $('#theme-bg-input'); if (bi) bi.value = activeBg;
        setText('#theme-bg-hex', activeBg.toUpperCase());
        $$('#bg-presets .color-preset').forEach(b => b.classList.toggle('active', b.dataset.bg.toLowerCase() === activeBg.toLowerCase()));
    }
    // size
    const size = localStorage.getItem('boss-theme-size') || 'm';
    $$('#size-grid .size-btn').forEach(b => b.classList.toggle('active', b.dataset.size === size));
}

function applyTheme(hex) {
    if (!hex) return;
    applyBrandRamp(hex);
    setText('#theme-color-hex', hex.toUpperCase());
}
function applyBackground(hex) {
    if (!hex) return;
    applyBackgroundRamp(hex);
    setText('#theme-bg-hex', hex.toUpperCase());
}
function applySize(size) {
    const shell = $('.cc-shell'); if (!shell) return;
    shell.classList.remove('size-s','size-m','size-l','size-full');
    shell.classList.add('size-' + size);
}

/* ── Sidebar collapse (open by default, like the admin menu) ── */
function applyRailCollapsed(collapsed) {
    const shell = $('.cc-shell'); if (!shell) return;
    shell.classList.toggle('rail-collapsed', !!collapsed);
}
on($('#rail-collapse'), 'click', () => {
    const shell = $('.cc-shell'); if (!shell) return;
    const next = !shell.classList.contains('rail-collapsed');
    applyRailCollapsed(next);
    localStorage.setItem('boss-rail-collapsed', next ? '1' : '0');
});

/* ── UI opacity: applies to every boss panel (shell, creator, multijob, modals) ── */
function applyOpacity(pct) {
    pct = Math.max(55, Math.min(100, Math.round(Number(pct) || 100)));
    document.documentElement.style.setProperty('--ui-opacity', (pct / 100).toFixed(2));
    setText('#theme-opacity-val', pct + '%');
    const sl = $('#theme-opacity'); if (sl && Number(sl.value) !== pct) sl.value = pct;
}
on($('#theme-opacity'), 'input', e => {
    applyOpacity(e.target.value);
    localStorage.setItem('boss-theme-opacity', String(Math.round(Number(e.target.value) || 100)));
});

on($('#theme-color-input'), 'input', e => {
    applyTheme(e.target.value);
    localStorage.setItem('boss-theme-color', e.target.value);
    $$('#theme-presets .color-preset').forEach(b => b.classList.toggle('active', b.dataset.c.toLowerCase() === e.target.value.toLowerCase()));
});
on($('#theme-bg-input'), 'input', e => {
    applyBackground(e.target.value);
    localStorage.setItem('boss-theme-bg', e.target.value);
    $$('#bg-presets .color-preset').forEach(b => b.classList.toggle('active', b.dataset.bg.toLowerCase() === e.target.value.toLowerCase()));
});
document.addEventListener('click', e => {
    const c = e.target.closest('#theme-presets .color-preset');
    if (c) {
        applyTheme(c.dataset.c);
        localStorage.setItem('boss-theme-color', c.dataset.c);
        const inp = $('#theme-color-input'); if (inp) inp.value = c.dataset.c;
        $$('#theme-presets .color-preset').forEach(b => b.classList.toggle('active', b === c));
        return;
    }
    const bg = e.target.closest('#bg-presets .color-preset');
    if (bg) {
        applyBackground(bg.dataset.bg);
        localStorage.setItem('boss-theme-bg', bg.dataset.bg);
        const bi = $('#theme-bg-input'); if (bi) bi.value = bg.dataset.bg;
        $$('#bg-presets .color-preset').forEach(b => b.classList.toggle('active', b === bg));
        return;
    }
    const s = e.target.closest('#size-grid .size-btn');
    if (s) {
        applySize(s.dataset.size);
        localStorage.setItem('boss-theme-size', s.dataset.size);
        $$('#size-grid .size-btn').forEach(b => b.classList.toggle('active', b === s));
    }
});
on($('#theme-reset-personal'), 'click', () => {
    localStorage.removeItem('boss-theme-color');
    localStorage.removeItem('boss-theme-bg');
    localStorage.removeItem('boss-theme-size');
    localStorage.removeItem('boss-theme-opacity');
    // Reset to the SERVER default (Config.theme), not a hard-coded colour.
    applyTheme(effectiveBrand());
    applyBackground(serverThemeDefault('bg', '#131314'));
    applySize('m'); applyOpacity(100);
    primeColorPresets();
});

/* ── ADMIN MODE (server-wide appearance) ──────────────────────
   Shown only when the SERVER says this player is an admin, and every action
   behind it is re-checked server-side. ─────────────────────── */
function paintAdminMode() {
    const card = $('#admin-appearance');
    if (!card) return;
    if (!state.you || !state.you.isAdmin) { card.hidden = true; return; }
    card.hidden = false;

    const on_ = !!(state.adminTheme && state.adminTheme.enabled);
    card.classList.toggle('admin-mode-on', on_);

    const tgl = $('#admin-mode-toggle'); if (tgl) tgl.checked = on_;
    const st = $('#admin-mode-state');
    if (st) st.textContent = t(on_ ? 'set_admin_mode_on' : 'set_admin_mode_off', on_ ? 'On' : 'Off');

    const cur = (state.adminTheme && state.adminTheme.brand) || serverThemeDefault('brand', '#1F5EFF');
    const inp = $('#theme-admin-color-input'); if (inp) inp.value = cur;
    const hex = $('#theme-admin-color-hex'); if (hex) hex.textContent = cur.toUpperCase();

    // the personal accent cannot win while admin mode is on: say so instead of
    // letting the player pick a colour that quietly does nothing
    const personal = $('#theme-color-input');
    if (personal) personal.disabled = on_;
}

async function pushAdminTheme(enabled, brand) {
    const r = await call('theme:setServer', { enabled, brand });
    if (!r || !r.ok) {
        localToast(t('not_authorized', 'You are not authorized to do that.'), 'error');
        paintAdminMode();
        return false;
    }
    state.adminTheme = { enabled, brand };
    applyTheme(effectiveBrand());
    paintAdminMode();
    return true;
}

on($('#admin-mode-toggle'), 'change', (e) => {
    const enabled = e.target.checked;
    const brand = ($('#theme-admin-color-input') || {}).value || '#1F5EFF';
    pushAdminTheme(enabled, brand);
});

on($('#theme-admin-color-input'), 'input', (e) => {
    const hex = $('#theme-admin-color-hex');
    if (hex) hex.textContent = String(e.target.value).toUpperCase();
});

on($('#theme-admin-broadcast'), 'click', async () => {
    const brand = ($('#theme-admin-color-input') || {}).value || '#1F5EFF';
    // broadcasting a colour implies turning admin mode on, otherwise the button
    // would appear to do nothing
    if (await pushAdminTheme(true, brand)) {
        localToast(t('set_broadcast_ok', 'Appearance broadcast to every player.'), 'success');
    }
});

/* ============================================================
   THEME BOOT: apply the saved/default theme the MOMENT the NUI
   loads, BEFORE the menu is ever opened, so the in-world 3D
   marker is already tinted with the player's colour. Without
   this the marker stayed on the CSS default until the menu was
   opened once (or the resource restarted).
   ============================================================ */
function bootTheme(data) {
    const serverTheme = data && data.theme;
    // Cache the server-wide default (Config.theme) pushed from Lua so
    // serverThemeDefault() works even before a full bootstrap (which only
    // runs for a boss when they actually open the menu).
    if (serverTheme && typeof serverTheme === 'object') {
        state.config = state.config || {};
        state.config.theme = Object.assign({}, state.config.theme || {}, serverTheme);
    }
    // Same for the locale dictionary: the creator and the multi-job picker
    // open without the boss bootstrap, so without this they would be stuck on
    // the English fallback baked into the markup.
    if (data && data.t && typeof data.t === 'object') {
        state.config = state.config || {};
        state.config.t = data.t;
        applyI18n();
    }
    applyTheme(effectiveBrand());
    applyBackground(localStorage.getItem('boss-theme-bg') || serverThemeDefault('bg', '#131314'));
    applySize(localStorage.getItem('boss-theme-size') || 'm');
    applyOpacity(localStorage.getItem('boss-theme-opacity') || 100);
}

// Apply personal choices immediately on load (server default arrives a
// moment later via the 'themeBoot' message from the client script).
bootTheme();

/* ── Quick search (header): jump straight to a player or employee ── */
function _quickResults(q) {
    q = q.toLowerCase().trim();
    if (!q) return [];
    const out = [], seen = new Set();
    (state.players || []).forEach(p => {
        if ((p.name || '').toLowerCase().includes(q)) {
            out.push({ type: 'player', id: p.id, name: p.name, sub: (p.jobLabel || p.job || 'No job'), online: true });
            seen.add((p.name || '').toLowerCase());
        }
    });
    (state.employees || []).forEach(e => {
        const key = (e.name || '').toLowerCase();
        if (key.includes(q) && !seen.has(key)) {
            out.push({
                type: 'emp', id: e.identifier, name: e.name,
                sub: t('emp_grade', 'Grade') + ' ' + e.grade + ' · ' + (e.online ? t('emp_online', 'Online') : t('emp_offline', 'Offline')).toLowerCase(),
                online: !!e.online,
            });
        }
    });
    return out.slice(0, 8);
}
function renderQuickSearch() {
    const box = $('#boss-search-results'); if (!box) return;
    const q = $('#boss-search')?.value || '';
    if (!q.trim()) { box.hidden = true; box.innerHTML = ''; return; }
    const res = _quickResults(q);
    box.hidden = false;
    box.innerHTML = res.length ? res.map(r => `
        <button class="cc-search-item" data-type="${r.type}" data-id="${escapeAttr(r.id)}" data-name="${escapeAttr(r.name)}">
            <span class="cc-search-ic"><i class="fa-solid fa-${r.type === 'player' ? 'user' : 'id-badge'}"></i></span>
            <span class="cc-search-meta">
                <span class="cc-search-name">${escapeHTML(r.name)}</span>
                <span class="cc-search-sub">${escapeHTML(r.sub)}</span>
            </span>
            <span class="cc-search-tag ${r.online ? 'online' : ''}">${escapeHTML(r.online ? t('emp_online', 'Online') : t('emp_offline', 'Offline'))}</span>
        </button>`).join('') : `<div class="cc-search-empty">${escapeHTML(tf('em_search', 'No matches for "%s"', q.trim()))}</div>`;
}
on($('#boss-search'), 'input', renderQuickSearch);
on($('#boss-search'), 'focus', renderQuickSearch);
on($('#boss-search'), 'keydown', e => {
    if (e.key === 'Escape') { e.target.value = ''; const b = $('#boss-search-results'); if (b) b.hidden = true; }
});
on($('#boss-search-results'), 'click', e => {
    const it = e.target.closest('.cc-search-item'); if (!it) return;
    const { type, id, name } = it.dataset;
    const inp = $('#boss-search'); if (inp) inp.value = '';
    const box = $('#boss-search-results'); if (box) box.hidden = true;
    if (type === 'player') {
        setTab('players');
        renderPlayers();
        selectPlayer(id);
        const card = document.querySelector(`#players-list .player-card[data-id="${id}"]`);
        if (card) card.scrollIntoView({ block: 'nearest' });
    } else {
        setTab('employees');
        const s = $('#emp-search'); if (s) { s.value = name; renderEmployees(); }
    }
});
document.addEventListener('click', e => {
    if (!e.target.closest('.cc-search')) { const b = $('#boss-search-results'); if (b) b.hidden = true; }
});
on($('#settings-refresh'), 'click', () => { refreshAll(); toast(t('refreshed', 'Refreshed'), 'success'); });

/* ============================================================
   QUICK ACTIONS
   ============================================================ */
document.addEventListener('click', e => {
    const q = e.target.closest('[data-quick]'); if (!q) return;
    const act = q.dataset.quick;
    if (act === 'hire')     { setTab('employees'); setTimeout(() => $('#emp-hire-btn')?.click(), 80); }
    if (act === 'payroll')  { setTab('payroll'); }
    if (act === 'deposit')  { setTab('treasury'); }
    if (act === 'announce') { setTab('comms'); }
});

/* ============================================================
   CONFIRM + INPUT DIALOGS
   ============================================================ */
function confirmDlg(message, onYes) {
    setText('#alert-title', t('confirm', 'Confirm'));
    const c = $('#alert-content'); if (c) c.textContent = message;
    const overlay = $('#alert-overlay'); if (overlay) overlay.hidden = false;
    function close() {
        if (overlay) overlay.hidden = true;
        document.removeEventListener('click', clickHandler);
    }
    function clickHandler(e) {
        if (e.target.dataset?.action === 'alert-yes') { close(); onYes && onYes(); }
        if (e.target.dataset?.action === 'alert-no')  close();
    }
    document.addEventListener('click', clickHandler);
}
function inputDlg(opts) {
    setText('#input-title', opts.title || t('input', 'Input'));
    const fields = $('#input-fields');
    if (fields) fields.innerHTML = (opts.fields || []).map(f => {
        const key = escapeHTML(f.key);
        const value = String(f.value ?? '');
        const control = f.type === 'select'
            ? `<select class="apex-input" data-key="${key}">
                ${(f.options || []).map(o => `
                    <option value="${escapeHTML(o.value)}" ${String(o.value) === value ? 'selected' : ''}>${escapeHTML(o.label || o.value)}</option>
                `).join('')}
            </select>`
            : `<input class="apex-input" type="${f.type || 'text'}" data-key="${key}" value="${escapeHTML(value)}">`;
        return `
            <div class="form-row">
                <label>${escapeHTML(f.label || '')}</label>
                ${control}
            </div>
        `;
    }).join('');
    const overlay = $('#input-overlay'); if (overlay) overlay.hidden = false;
    function close() {
        if (overlay) overlay.hidden = true;
        document.removeEventListener('click', clickHandler);
    }
    function clickHandler(e) {
        if (e.target.dataset?.action === 'input-submit') {
            const v = {};
            $$('#input-fields [data-key]').forEach(i => v[i.dataset.key] = i.value);
            close(); opts.onSubmit && opts.onSubmit(v);
        }
        if (e.target.dataset?.action === 'input-cancel') close();
    }
    document.addEventListener('click', clickHandler);
}

/* ============================================================
   NUI MESSAGE ROUTER
   ============================================================ */
/* ============================================================
   OPERATING HOURS: weekly compliance tracker
   ============================================================ */
function hoursQuota() {
    return Number(state.config?.hours?.weeklyQuotaHours ?? 17) || 17;
}

function refreshHours() {
    if (!state.open) return;
    // the hours rows carry only identifiers: the roster is what maps them to a
    // server id, and without it no headshot can ever be requested
    if (!(state.employees || []).length) refreshEmployees();
    const wk = state.hoursWeek || null;
    const isAdmin = !!state.you?.isAdmin;
    const focus = isAdmin ? (state.hoursAdminJob || '') : '';

    const heroReq = (isAdmin && focus)
        ? call('hours:report', { job: focus, weekKey: wk })
        : call('hours:mine',   { weekKey: wk });

    heroReq.then(r => {
        if (!r?.ok) {
            // Feature turned off server-side → drop the tab.
            if (r?.error === 'disabled') { const b = $('#rail-btn-hours'); if (b) b.hidden = true; }
            return;
        }
        state.hours     = r.data || null;
        state.hoursWeek = state.hours?.weekKey || state.hoursWeek;
        renderHoursOwner();
    });

    if (isAdmin) {
        call('hours:report', { weekKey: wk }).then(r => {
            if (!r?.ok) return;
            state.hoursAdmin = r.data || null;
            renderHoursAdmin();
        });
    }
}

function renderHoursWeeks(weeks) {
    const sel = $('#hours-week'); if (!sel || !weeks || !weeks.length) return;
    const cur = state.hoursWeek || weeks[0].key;
    // Skip the rebuild when nothing changed so an open dropdown isn't
    // slammed shut by the background auto-refresh.
    if (sel.options.length === weeks.length && sel.value === cur) return;
    sel.innerHTML = weeks.map(w =>
        `<option value="${escapeHTML(w.key)}"${w.key === cur ? ' selected' : ''}>${escapeHTML(w.label)}${w.isCurrent ? ' · ' + escapeHTML(t('hrs_current', 'current')) : ''}</option>`
    ).join('');
    sel.value = cur;
}

function renderHoursOwner() {
    const d = state.hours; if (!d) return;
    renderHoursWeeks(d.weeks);

    const quotaH  = Number(d.quotaHours ?? hoursQuota());
    const activeH = (Number(d.businessSeconds) || 0) / 3600;
    const pct     = quotaH > 0 ? Math.min(100, (activeH / quotaH) * 100) : 0;
    const remaining = Math.max(0, quotaH - activeH);
    const emps    = d.employees || [];

    setText('#hrs-hero-job', d.jobLabel || d.job || t('hrs_business', 'Business'));
    const weekMeta = (d.weeks || []).find(w => w.key === d.weekKey);
    setText('#hrs-week-label', weekMeta ? weekMeta.label : (d.weekKey || t('hrs_this_week', 'this week')));
    setText('#hrs-hours',     activeH.toFixed(1));
    setText('#hrs-quota',     quotaH + 'h');
    setText('#hrs-remaining', remaining.toFixed(1) + 'h');
    setText('#hrs-emp-total', emps.length);

    const bar = $('#hrs-bar');
    if (bar) {
        bar.style.width = pct + '%';
        bar.classList.toggle('met', !!d.meetsQuota);
        bar.classList.toggle('below', !d.meetsQuota);
    }
    const status = $('#hrs-status');
    if (status) {
        status.textContent = d.meetsQuota ? t('hrs_met', 'Quota met') : t('hrs_below', 'Below quota');
        status.className = 'hrs-status-chip ' + (d.meetsQuota ? 'met' : 'below');
    }
    const live = $('#hrs-live');
    if (live) {
        const on = Number(d.onDutyNow) || 0;
        live.hidden = !(d.liveOpen && on > 0);
        setText('#hrs-onduty', on);
    }
    setText('#hours-sub', (state.you?.isAdmin && state.hoursAdminJob)
        ? tf('hrs_viewing', 'Viewing %s (admin)', d.jobLabel || d.job)
        : t('hrs_sub', 'Weekly activity for your business'));

    const list = $('#hrs-emp-list');
    setText('#hrs-emp-count', emps.length + ' ' + (emps.length === 1 ? t('hrs_employee', 'employee') : t('hrs_employees', 'employees')));
    if (list) {
        if (!emps.length) {
            list.innerHTML = `<div class="hrs-empty"><i class="fa-solid fa-clock"></i> ${escapeHTML(t('em_hours', 'No hours logged for this week yet.'))}</div>`;
        } else {
            const max = Math.max.apply(null, emps.map(e => Number(e.seconds) || 0).concat([1]));
            // The hours rows only carry the identifier. The server id lives in
            // the employee roster as `src` (NOT `id`, that was the bug), and
            // the players list is a second source when the roster is not loaded.
            const sidOf = (identifier) => {
                if (identifier == null) return null;
                const emp = (state.employees || []).find(x => x.identifier === identifier && x.online);
                if (emp && emp.src != null) return emp.src;
                const ply = (state.players || []).find(p => p.identifier === identifier);
                return ply ? ply.id : null;
            };
            const sids = [];
            list.innerHTML = emps.map(e => {
                const h = (Number(e.seconds) || 0) / 3600;
                const w = Math.max(3, ((Number(e.seconds) || 0) / max) * 100);
                const sid = sidOf(e.identifier);
                if (sid != null) sids.push(sid);
                const mug = sid != null
                    ? `<img data-mug="${escapeAttr(sid)}" alt="" loading="lazy">`
                    : '';
                return `
                <div class="hrs-emp-row">
                    <span class="hrs-emp-av player-av">${escapeHTML(initials(e.name))}${mug}</span>
                    <div class="hrs-emp-info">
                        <strong>${escapeHTML(e.name || t('unknown', 'Unknown'))}</strong>
                        <div class="hrs-emp-track"><span class="hrs-emp-track-fill" style="width:${w}%"></span></div>
                    </div>
                    <span class="hrs-emp-hours mono">${h.toFixed(1)}h</span>
                </div>`;
            }).join('');
            hydrateMugs(sids);
        }
    }

    const mineBtn = $('#hrs-admin-mine');
    if (mineBtn) mineBtn.hidden = !(state.you?.isAdmin && state.hoursAdminJob);
}

function renderHoursAdmin() {
    const root = $('#hrs-admin-list'); if (!root) return;
    const d = state.hoursAdmin;
    if (!d || !d.businesses) { root.innerHTML = ''; return; }
    const q = (state.hoursAdminQuery || '').toLowerCase();
    let items = d.businesses;
    if (q) items = items.filter(b =>
        (b.jobLabel || '').toLowerCase().includes(q) || (b.job || '').toLowerCase().includes(q));
    setText('#hrs-admin-sub', tf('hrs_admin_sub', '%s businesses · %s below %sh quota',
        d.businesses.length, d.belowQuota, d.quotaHours));

    if (!items.length) { root.innerHTML = `<div class="hrs-empty">${escapeHTML(t('em_businesses', 'No businesses match.'))}</div>`; return; }
    const quotaH = Number(d.quotaHours ?? hoursQuota());
    root.innerHTML = items.map(b => {
        const h   = (Number(b.businessSeconds) || 0) / 3600;
        const pct = quotaH > 0 ? Math.min(100, (h / quotaH) * 100) : 0;
        const focused = state.hoursAdminJob === b.job;
        return `
        <div class="hrs-admin-row ${b.meetsQuota ? 'met' : 'below'}${focused ? ' focused' : ''}" data-hours-job="${escapeHTML(b.job)}">
            <div class="hrs-admin-row-main">
                <div class="hrs-admin-row-top">
                    <strong>${escapeHTML(b.jobLabel || b.job)}</strong>
                    ${b.liveOpen ? `<span class="hrs-live sm"><i class="fa-solid fa-circle"></i> ${b.onDutyNow} ${escapeHTML(t('hrs_on_duty', 'on duty'))}</span>` : ''}
                    <span class="hrs-admin-badge2 ${b.meetsQuota ? 'met' : 'below'}">${escapeHTML(b.meetsQuota ? t('hrs_met_short', 'MET') : t('hrs_below_short', 'BELOW'))}</span>
                </div>
                <div class="hrs-admin-track"><span class="hrs-admin-track-fill ${b.meetsQuota ? 'met' : 'below'}" style="width:${pct}%"></span></div>
            </div>
            <div class="hrs-admin-row-num">
                <strong class="mono">${h.toFixed(1)}h</strong>
                <small>/ ${quotaH}h</small>
            </div>
        </div>`;
    }).join('');
}

on($('#hours-refresh'),   'click',  refreshHours);
on($('#hours-week'),      'change', e => { state.hoursWeek = e.target.value; refreshHours(); });
on($('#hrs-admin-search'),'input',  e => { state.hoursAdminQuery = e.target.value; renderHoursAdmin(); });
on($('#hrs-admin-mine'),  'click',  () => { state.hoursAdminJob = ''; refreshHours(); });
document.addEventListener('click', e => {
    const row = e.target.closest('[data-hours-job]');
    if (row && state.activeTab === 'hours') {
        const job = row.dataset.hoursJob;
        state.hoursAdminJob = (state.hoursAdminJob === job) ? '' : job;
        refreshHours();
    }
});

window.addEventListener('message', e => {
    const m = e.data || {};
    if (m.action === 'themeBoot') bootTheme(m.data);
    // an admin flipped the server-wide appearance: repaint at once, even with
    // the menu closed (the in-world 3D marker is this same page)
    if (m.action === 'adminTheme') {
        const d = m.data || {};
        state.adminTheme = { enabled: d.enabled === true, brand: d.brand };
        applyTheme(effectiveBrand());
        paintAdminMode();
    }
    if (m.action === 'open')  openShell(m.data || {});
    if (m.action === 'close') closeShell();
    if (m.action === 'notify') localToast(m.data?.msg || '', m.data?.kind || 'info', m.data?.title || '', m.data?.duration || 4500);
    if (m.action === 'treasuryRefresh') refreshTreasury();
    if (m.action === 'announce') {
        if (state.activeTab === 'comms') {
            setTimeout(refreshLogs, 350);
            setTimeout(refreshLogs, 1200);
        }
    }
    if (m.action === 'zones_sync') {
        state.zones = m.data || [];
        if (state.mapBuilt && state.open) renderMapMarkers();
    }
    if (m.action === 'worldPrompt') {
        const el = $('#world-prompt'); if (!el) return;
        if (m.data?.show) {
            setText('#world-prompt-label', m.data.label || '');
            el.hidden = false;
        } else el.hidden = true;
    }
    // ─── 3D Marker (apex_restaurant-style) ───
    // Hot path. This used to re-query four DOM nodes and rewrite every
    // one of them on each message, 60+ times a second. The nodes are now
    // resolved once and each property is written ONLY when its value
    // actually changed: same marker, same look, a fraction of the style
    // recalculation. (Lua already stopped sending unchanged positions.)
    if (m.action === 'show3DIcon') {
        const w = w3d();
        if (!w.box) { console.warn('[apex_bossmenu] #world-3d-icon missing'); return; }
        const x = (Number(m.x) || 0) * window.innerWidth;
        const y = (Number(m.y) || 0) * window.innerHeight;
        const scale = Number(m.scale) || 1;
        // ONE composited write. This used to set left/top in px, which makes
        // the browser lay the page out again on every frame the player moves;
        // a transform is handled by the compositor and never touches layout.
        if (x !== w.x || y !== w.y || scale !== w.scale) {
            w.x = x; w.y = y; w.scale = scale;
            w.box.style.transform =
                `translate3d(${x}px, ${y}px, 0) translate(-50%, -50%) scale(${scale})`;
        }
        const icon = 'fa-solid fa-' + (m.icon || 'crown');
        if (w.icon && icon !== w.iconClass) { w.iconClass = icon; w.icon.className = icon; }
        // The label is a <span> inside the bubble; the [E] chip sits next to it.
        const label = m.label || 'Open';
        if (w.label && label !== w.labelText) { w.labelText = label; w.label.textContent = label; }
        // Allow the key to be configured from Lua (defaults to "E").
        const key = m.key || 'E';
        if (w.key && key !== w.keyText) { w.keyText = key; w.key.textContent = key; }
        if (!w.visible) {
            w.visible = true;
            w.box.removeAttribute('hidden');
            w.box.style.display = '';
        }
    }
    if (m.action === 'hide3DIcon') {
        const w = w3d();
        if (w.box && w.visible) {
            w.visible = false;
            w.box.setAttribute('hidden', '');
            w.box.style.display = 'none';
        }
    }

    // ─── Multi-job picker ───
    if (m.action === 'multijob_open')  openMultijob(m.data || {});
    if (m.action === 'multijob_close') closeMultijob();

    // ─── Creator (zone editor) ───
    if (m.action === 'creator_open')  openCreator(m.data || {});
    if (m.action === 'creator_close') closeCreator();
    if (m.action === 'creator_jobs') {
        creator.jobs = (m.data && m.data.jobs) || [];
        populateJobsDropdown();
    }
    if (m.action === 'creator_laser_hud') {
        const hud = $('#cr-laser-hud');
        if (hud) hud.hidden = !(m.data && m.data.show);
    }
    if (m.action === 'creator_laser_pick') {
        // Restore the panel and stamp the coords on the form.
        const overlay = $('#creator-overlay'); if (overlay) overlay.hidden = false;
        const d = m.data || {};
        applyCoords(d);
        toast(d.surface === false
                ? t('cr_no_surface', 'No surface, using max range')
                : t('cr_coords_captured', 'Coords captured'),
              d.surface === false ? 'warning' : 'success');
    }
    if (m.action === 'creator_laser_cancel') {
        const overlay = $('#creator-overlay'); if (overlay) overlay.hidden = false;
    }
});

document.addEventListener('keydown', e => {
    if (state.open && e.key === 'Escape') post('close');
});

/* ============================================================
   MULTI-JOB PICKER: /jobs or hotkey
   ============================================================ */
const mj = { open: false, history: [], current: null, config: null };

function openMultijob(data) {
    mj.open    = true;
    mj.history = data.history || [];
    mj.current = data.current || null;
    mj.config  = data.config  || {};
    applyI18n($('#multijob-overlay'));
    renderMultijob();
    const el = $('#multijob-overlay'); if (el) el.hidden = false;
}
function closeMultijob() {
    mj.open = false;
    const el = $('#multijob-overlay'); if (el) el.hidden = true;
}

function renderMultijob() {
    // Header: current job
    setText('#mj-current-job',   mj.current?.label || mj.current?.job || t('mj_unemployed', 'Unemployed'));
    setText('#mj-current-grade', mj.current?.gradeLabel || (mj.current ? (t('emp_grade', 'Grade') + ' ' + (mj.current.grade ?? 0)) : ''));
    const cap = mj.config?.limit;
    setText('#mj-cap', cap ? tf('mj_cap', 'History capped at %s jobs', cap) : '');

    const root = $('#mj-list'); if (!root) return;
    if (!mj.history.length) {
        root.innerHTML = `<div class="mj-empty">${escapeHTML(t('mj_empty_long', "You haven't held any job yet. New jobs are added automatically as you switch."))}</div>`;
        return;
    }
    root.innerHTML = mj.history.map((j, i) => {
        const isCur = !!j.isCurrent;
        const keyHint = i < 9 ? `<span class="mj-row-key">[${i + 1}]</span>` : '';
        return `
            <div class="mj-row ${isCur ? 'is-current' : ''}" data-job="${escapeHTML(j.job)}">
                <div class="mj-row-icon"><i class="fa-solid fa-${_jobIcon(j.job, j.label)}"></i></div>
                <div class="mj-row-text">
                    <div class="mj-row-job">${escapeHTML(j.label || j.job)} ${keyHint}${isCur ? `<span class="mj-row-now"><i class="fa-solid fa-circle"></i> ${escapeHTML(t('mj_active', 'Active'))}</span>` : ''}</div>
                    <div class="mj-row-meta">
                        <strong>${escapeHTML(j.gradeLabel || (t('emp_grade', 'Grade') + ' ' + (j.grade ?? 0)))}</strong>
                        · ${escapeHTML(j.job)}
                    </div>
                </div>
                <div class="mj-row-actions">
                    ${isCur ? '' : `<button class="mj-row-forget" data-mj-forget="${escapeHTML(j.job)}" title="${escapeAttr(t('mj_forget', 'Forget this job'))}">
                        <i class="fa-regular fa-trash-can"></i>
                    </button>`}
                </div>
                ${isCur
                    ? `<button class="btn btn-ghost mj-row-switch" disabled><i class="fa-solid fa-check"></i> ${escapeHTML(t('mj_working', 'Working'))}</button>`
                    : `<button class="btn btn-primary mj-row-switch" data-mj-switch="${escapeHTML(j.job)}">${escapeHTML(t('mj_switch', 'Switch'))}</button>`}
            </div>
        `;
    }).join('');
}

// Map a job name/label to a fitting Font Awesome icon (briefcase fallback)
function _jobIcon(name, label) {
    const s = ((name || '') + ' ' + (label || '')).toLowerCase();
    const map = [
        [/police|cop|sheriff|leo|lspd|bcso/, 'shield-halved'],
        [/ambulance|ems|medic|doctor|hospital|ambu/, 'truck-medical'],
        [/mechanic|garage|tuner|bennys|repair/, 'screwdriver-wrench'],
        [/taxi|cab|uber/, 'taxi'],
        [/realestate|realtor|estate|housing/, 'house'],
        [/lawyer|judge|legal|attorney/, 'scale-balanced'],
        [/cardealer|dealer|vehicleshop/, 'car'],
        [/bank|finance|treasur/, 'building-columns'],
        [/food|burger|restaurant|chef|cook|bar|pizza/, 'utensils'],
        [/gov|mayor|city|admin/, 'landmark'],
        [/news|reporter|media/, 'newspaper'],
        [/trucker|delivery|logistics|cargo/, 'truck'],
        [/farm|agri|fish|hunt/, 'tractor'],
        [/gang|mafia|cartel|crim/, 'user-secret'],
    ];
    for (const [re, ic] of map) if (re.test(s)) return ic;
    return 'briefcase';
}

on($('#mj-close'),   'click', () => post('multijob_close'));
on($('#mj-refresh'), 'click', () => {
    post('multijob_refresh').then(r => {
        if (!r?.ok || !r.data) return;
        mj.history = r.data.history || [];
        mj.current = r.data.current || null;
        mj.config  = r.data.config  || mj.config;
        renderMultijob();
    });
});

document.addEventListener('click', e => {
    const sw = e.target.closest('[data-mj-switch]');
    if (sw) {
        const job = sw.dataset.mjSwitch;
        if (!job) return;
        if (mj.current && mj.current.job === job) return;
        post('multijob_switch', { job });
        return;
    }
    const fg = e.target.closest('[data-mj-forget]');
    if (fg) {
        const job = fg.dataset.mjForget;
        if (!job) return;
        confirmDlg(tf('mj_forget_confirm', 'Forget "%s" from your job history?', job), () => {
            post('multijob_forget', { job }).then(() => {
                post('multijob_refresh').then(r => {
                    if (!r?.ok || !r.data) return;
                    mj.history = r.data.history || [];
                    mj.current = r.data.current || null;
                    mj.config  = r.data.config  || mj.config;
                    renderMultijob();
                });
            });
        });
    }
});

// Number keys 1..9 quick-switch
document.addEventListener('keydown', e => {
    if (!mj.open) return;
    if (e.key === 'Escape') { post('multijob_close'); return; }
    const n = parseInt(e.key, 10);
    if (!isNaN(n) && n >= 1 && n <= 9 && mj.history[n - 1]) {
        const job = mj.history[n - 1].job;
        if (mj.current && mj.current.job === job) return;
        post('multijob_switch', { job });
    }
});

/* ============================================================
   CREATOR (zone editor): admin only
   ============================================================ */
const creator = {
    open: false,
    zones: [],
    jobs: [],
    editingId: null,
};

function openCreator(data) {
    creator.open = true;
    creator.zones = data.zones || [];
    creator.jobs  = data.jobs  || creator.jobs || [];
    creator.editingId = null;
    applyI18n($('#creator-overlay'));
    applyI18n($('#cr-laser-hud'));
    populateJobsDropdown();
    renderCreatorList();
    resetCreatorForm();
    const el = $('#creator-overlay'); if (el) el.hidden = false;
}
function closeCreator() {
    creator.open = false;
    const el = $('#creator-overlay'); if (el) el.hidden = true;
    const hud = $('#cr-laser-hud'); if (hud) hud.hidden = true;
    post('creator_close');
}

function populateJobsDropdown() {
    const sel = $('#cr-job'); if (!sel) return;
    const current = sel.value;
    const opts = [`<option value="">${escapeHTML(t('cr_select_job', 'Select a job…'))}</option>`]
        .concat((creator.jobs || []).map(j =>
            `<option value="${escapeHTML(j.name)}">${escapeHTML(j.label || j.name)} (${escapeHTML(j.name)})</option>`
        ));
    sel.innerHTML = opts.join('');
    if (current) sel.value = current;
}

function renderCreatorList() {
    const root = $('#cr-zone-list'); if (!root) return;
    setText('#cr-zone-count', creator.zones.length);
    if (!creator.zones.length) {
        root.innerHTML = `<div class="cr-zone-empty">
            <span class="cr-zone-empty-ic"><i class="fa-solid fa-map-pin"></i></span>
            <span>${escapeHTML(t('cr_no_zones_title', 'No zones yet'))}</span>
            <small>${escapeHTML(t('cr_no_zones_hint', 'Hit New zone to place your first one.'))}</small>
        </div>`;
        return;
    }
    root.innerHTML = creator.zones.map(z => `
        <div class="cr-zone-row ${creator.editingId === z.id ? 'active' : ''}" data-id="${escapeHTML(z.id)}">
            <span class="cr-zone-ic"><i class="fa-solid fa-${escapeAttr(z.icon || 'crown')}"></i></span>
            <div class="cr-zone-info">
                <div class="cr-zone-name">${escapeHTML(z.label || z.id)}</div>
                <div class="cr-zone-meta">${escapeHTML(z.job)} · ${(z.coords?.x || 0).toFixed(0)}, ${(z.coords?.y || 0).toFixed(0)}, ${(z.coords?.z || 0).toFixed(0)}</div>
            </div>
            <button class="icon-btn" data-cr-del="${escapeHTML(z.id)}" title="${escapeAttr(t('nt_delete', 'Delete'))}"><i class="fa-solid fa-trash-can"></i></button>
        </div>
    `).join('');
}

function resetCreatorForm(z) {
    creator.editingId = z?.id || null;
    setText('#cr-form-eyebrow', z ? t('cr_editing_zone', 'Editing zone') : t('cr_new_zone', 'New zone'));
    setText('#cr-form-title',   z ? `${z.label || z.id}` : t('cr_new_zone_title', 'New boss-menu zone'));
    const set = (id, v) => { const el = $(id); if (el) el.value = v; };
    set('#cr-id',     z?.id    || '');
    set('#cr-job',    z?.job   || '');
    set('#cr-label',  z?.label || t('title', 'Boss Menu'));
    applyCreatorIcon(z?.icon || 'crown');
    set('#cr-radius', z?.radius || 2.0);
    set('#cr-x', z?.coords?.x ?? 0);
    set('#cr-y', z?.coords?.y ?? 0);
    set('#cr-z', z?.coords?.z ?? 0);
    set('#cr-h', z?.coords?.w ?? 0);
    const blip = $('#cr-blip'); if (blip) blip.checked = z ? !!z.blip : true;
    const idEl = $('#cr-id'); if (idEl) idEl.disabled = !!z;   // can't rename an existing zone
    updateCreatorPreview();
}

// Live preview of the in-world marker, mirrors the form fields
function updateCreatorPreview() {
    const icon = ($('#cr-icon')?.value || 'crown').trim() || 'crown';
    const ic = $('#cr-prev-icon'); if (ic) ic.className = 'fa-solid fa-' + icon;
    const defLabel = t('title', 'Boss Menu');
    setText('#cr-prev-label', ($('#cr-label')?.value || defLabel).trim() || defLabel);
    const sel = $('#cr-job');
    const jobTxt = sel && sel.value ? (sel.options[sel.selectedIndex]?.text || sel.value) : t('cr_no_job_selected', 'No job selected');
    const jobEl = $('#cr-prev-job'); if (jobEl) jobEl.innerHTML = `<i class="fa-solid fa-briefcase"></i> ${escapeHTML(jobTxt)}`;
    const rad = (parseFloat($('#cr-radius')?.value) || 2).toFixed(1);
    const radEl = $('#cr-prev-radius'); if (radEl) radEl.innerHTML = `<i class="fa-solid fa-circle-dot"></i> ${rad}m`;
    const on = $('#cr-blip')?.checked;
    const blipEl = $('#cr-prev-blip');
    if (blipEl) blipEl.innerHTML = `<i class="fa-solid fa-location-dot"></i> ${escapeHTML(on ? t('cr_blip_on', 'Blip on') : t('cr_blip_off', 'Blip off'))}`;
}
['#cr-label', '#cr-radius'].forEach(id => on($(id), 'input', updateCreatorPreview));
['#cr-job', '#cr-blip'].forEach(id => on($(id), 'change', updateCreatorPreview));

/* ── Creator icon picker: dropdown of presets + custom name ── */
const CREATOR_ICONS = [
    'crown','shield-halved','briefcase','building','building-columns','landmark','star',
    'user-tie','users','user-secret','gavel','scale-balanced','car','truck-medical','screwdriver-wrench',
    'utensils','taxi','house','store','warehouse','gas-pump','hammer','wrench','fire',
    'helicopter','plane','ship','anchor','leaf','tree','fish','sack-dollar','vault','money-bill-wave',
    'key','id-card','headset','microphone','camera','dumbbell','syringe','pills','flask',
    'gun','handcuffs','traffic-light','road','box','clipboard','bell','flag','newspaper','tractor'
];
function applyCreatorIcon(name, fromCustom){
    name = (String(name == null ? 'crown' : name).trim().split(/\s+/).pop() || 'crown').replace(/^fa-/, '') || 'crown';
    const hidden = $('#cr-icon'); if (hidden) hidden.value = name;
    const glyph  = $('#cr-icon-glyph'); if (glyph) glyph.className = 'fa-solid fa-' + name;
    setText('#cr-icon-name', name);
    if (!fromCustom){
        const custom = $('#cr-icon-custom');
        if (custom) custom.value = CREATOR_ICONS.includes(name) ? '' : name;
    }
    $$('#cr-icon-grid .icon-opt').forEach(b => b.classList.toggle('active', b.dataset.icon === name));
    updateCreatorPreview();
}
function _toggleIconMenu(open){
    const picker = $('#cr-icon-picker'); const menu = $('#cr-icon-menu');
    if (!picker || !menu) return;
    const willOpen = (open != null) ? open : menu.hidden;
    menu.hidden = !willOpen;
    picker.classList.toggle('open', willOpen);
    if (willOpen){
        const cur = $('#cr-icon')?.value;
        $$('#cr-icon-grid .icon-opt').forEach(b => b.classList.toggle('active', b.dataset.icon === cur));
    }
}
(function initIconPicker(){
    const grid = $('#cr-icon-grid'); if (!grid) return;
    grid.innerHTML = CREATOR_ICONS.map(n =>
        `<button type="button" class="icon-opt" data-icon="${n}" title="${n}"><i class="fa-solid fa-${n}"></i></button>`
    ).join('');
    on($('#cr-icon-trigger'), 'click', e => { e.stopPropagation(); _toggleIconMenu(); });
    on(grid, 'click', e => { const b = e.target.closest('.icon-opt'); if (!b) return; applyCreatorIcon(b.dataset.icon); _toggleIconMenu(false); });
    on($('#cr-icon-custom'), 'input', e => applyCreatorIcon(e.target.value || 'crown', true));
    on($('#cr-icon-menu'), 'click', e => e.stopPropagation());
    document.addEventListener('click', () => _toggleIconMenu(false));
})();

on($('#cr-close'),    'click', closeCreator);
on($('#cr-reset'),    'click', () => resetCreatorForm());
on($('#cr-new-zone'), 'click', () => {
    creator.editingId = null;
    resetCreatorForm();
    renderCreatorList();
    const idEl = $('#cr-id'); if (idEl) { idEl.disabled = false; idEl.focus(); }
});

document.addEventListener('click', e => {
    const row = e.target.closest('.cr-zone-row[data-id]');
    if (row && !e.target.closest('[data-cr-del]')) {
        const z = creator.zones.find(x => x.id === row.dataset.id);
        if (z) resetCreatorForm(z);
        renderCreatorList();
        return;
    }
    const del = e.target.closest('[data-cr-del]');
    if (del) {
        const id = del.dataset.crDel;
        confirmDlg(t('cr_delete_confirm', 'Delete this zone?'), () => {
            post('creator_delete', { id }).then(() => refreshCreator());
        });
    }
});

on($('#cr-use-coords'), 'click', () => {
    post('creator_get_coords').then(r => {
        if (!r) return;
        applyCoords(r);
        toast(t('cr_coords_captured', 'Coords captured'), 'success');
    });
});

// LASER PICK: hides the creator, switches the player to aim mode
// in-world. The Lua side will fire creator_laser_pick once they
// confirm with [E].
on($('#cr-laser'), 'click', () => {
    const overlay = $('#creator-overlay'); if (overlay) overlay.hidden = true;
    post('creator_laser_start');
});

function applyCoords(r) {
    if (!r) return;
    if ($('#cr-x')) $('#cr-x').value = r.x ?? 0;
    if ($('#cr-y')) $('#cr-y').value = r.y ?? 0;
    if ($('#cr-z')) $('#cr-z').value = r.z ?? 0;
    if ($('#cr-h')) $('#cr-h').value = r.heading ?? 0;
}

on($('#cr-save'), 'click', () => {
    const payload = {
        id:      ($('#cr-id')?.value || '').trim(),
        job:     ($('#cr-job')?.value || '').trim(),
        label:   ($('#cr-label')?.value || 'Boss Menu').trim(),
        icon:    ($('#cr-icon')?.value || 'crown').trim(),
        radius:  Number($('#cr-radius')?.value) || 2.0,
        x:       Number($('#cr-x')?.value) || 0,
        y:       Number($('#cr-y')?.value) || 0,
        z:       Number($('#cr-z')?.value) || 0,
        heading: Number($('#cr-h')?.value) || 0,
        blip:    !!$('#cr-blip')?.checked,
    };
    if (!payload.id)  return toast(t('cr_id_required', 'ID is required'), 'error');
    if (!payload.job) return toast(t('cr_job_required', 'Pick a job from the dropdown'), 'error');
    post('creator_save', payload).then(r => {
        if (!r?.ok) return toast(errText(r?.error, 'cr_save_failed'), 'error');
        toast(tf('cr_zone_saved', 'Zone "%s" saved', payload.id), 'success');
        // After save: keep the panel open and reset so admins can
        // chain multiple zones quickly.
        refreshCreator().then(() => {
            creator.editingId = null;
            resetCreatorForm();
            renderCreatorList();
            const idEl = $('#cr-id'); if (idEl) idEl.focus();
        });
    });
});

function refreshCreator() {
    return post('creator_refresh').then(r => {
        if (!r?.ok) return;
        creator.zones = r.zones || [];
        renderCreatorList();
    });
}
