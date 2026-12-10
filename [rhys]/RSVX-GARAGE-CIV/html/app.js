(() => {
    'use strict';

    const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'RSVX_Garage_Civ';
    const $ = (sel, root = document) => root.querySelector(sel);
    const app = $('#app');
    const modal = $('#modal');
    const toastEl = $('#toast');
    const previewBar = $('#previewbar');

    let S = null;   // everything the open view needs
    let T = {};     // text from config/locale.lua
    let UI = {};    // Config.UI

    // ------------------------------------------------------------- plumbing

    const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => (
        { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]
    ));

    async function post(name, body = {}) {
        if (window.__nuiMock) return window.__nuiMock(name, body);
        try {
            const res = await fetch(`https://${RES}/${name}`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json; charset=UTF-8' },
                body: JSON.stringify(body),
            });
            return await res.json();
        } catch (e) {
            return { ok: false };
        }
    }

    const server = (name, payload = {}) => post('server', { name, payload });
    const t = (key) => T[key] || key;

    let toastTimer;
    function toast(text, bad) {
        if (!text) return;
        toastEl.textContent = text;
        toastEl.className = bad ? 'bad' : '';
        toastEl.hidden = false;
        clearTimeout(toastTimer);
        toastTimer = setTimeout(() => { toastEl.hidden = true; }, 3800);
    }

    const say = (result) => toast(result && result.text, !(result && result.ok));

    const money = (n) => (UI.currency || '') + Math.round(Number(n) || 0).toLocaleString('en-GB');
    const pct = (v, max) => Math.max(0, Math.min(100, Math.round((Number(v) || 0) / max * 100)));

    function distance(metres) {
        const m = Number(metres) || 0;
        if (UI.distanceUnit === 'km') return `${(m / 1000).toLocaleString('en-GB', { maximumFractionDigits: 1 })} km`;
        return `${(m / 1609.344).toLocaleString('en-GB', { maximumFractionDigits: 1 })} mi`;
    }

    function when(unix) {
        if (!unix) return '-';
        const d = new Date(unix * 1000);
        const p = (n) => String(n).padStart(2, '0');
        return `${p(d.getDate())}/${p(d.getMonth() + 1)}/${d.getFullYear()} ${p(d.getHours())}:${p(d.getMinutes())}`;
    }

    function span(seconds) {
        const s = Math.max(0, Math.floor(seconds));
        if (s >= 86400) return `${Math.floor(s / 86400)}d ${Math.floor((s % 86400) / 3600)}h`;
        if (s >= 3600) return `${Math.floor(s / 3600)}h ${Math.floor((s % 3600) / 60)}m`;
        return `${Math.max(1, Math.ceil(s / 60))}m`;
    }

    const ICON = {
        x: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M2 2l12 12M14 2L2 14"/></svg>',
        search: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.6"><circle cx="7" cy="7" r="4.5"/><path d="M10.5 10.5L14 14"/></svg>',
        star: '<svg viewBox="0 0 16 16" fill="currentColor"><path d="M8 1l2.1 4.6 4.9.6-3.6 3.4.9 5L8 12.1 3.7 14.6l.9-5L1 6.2l4.9-.6z"/></svg>',
    };

    const SHAPE = {
        car: '<svg viewBox="0 0 120 44" fill="currentColor"><path d="M4 30l4-9 20-3 14-11h34l18 11 18 4 4 8v6h-9a10 10 0 00-20 0H41a10 10 0 00-20 0H4z"/><circle cx="31" cy="36" r="7"/><circle cx="97" cy="36" r="7"/></svg>',
        air: '<svg viewBox="0 0 120 44" fill="currentColor"><path d="M6 6h78v3H48v5h18l22 8 6 10-4 6H44L30 24H10l-4-8h20V9H6z"/><path d="M96 14l18-8v4l-14 8z"/></svg>',
        sea: '<svg viewBox="0 0 120 44" fill="currentColor"><path d="M4 22h72l10-12h12l-6 12h24l-14 16H16z"/></svg>',
    };

    function picture(v) {
        const kind = v.kind || (S.garage && S.garage.kind) || 'car';
        if (UI.imageUrl && v.spawnName && v.valid !== false) {
            const src = String(UI.imageUrl).replace('%s', encodeURIComponent(v.spawnName));
            return `<img src="${esc(src)}" data-kind="${esc(kind)}" alt="" draggable="false">`;
        }
        return SHAPE[kind] || SHAPE.car;
    }

    // A missing image falls back to the silhouette. Error events do not bubble, hence capture.
    document.addEventListener('error', (e) => {
        const el = e.target;
        if (el && el.tagName === 'IMG' && el.dataset.kind) el.outerHTML = SHAPE[el.dataset.kind] || SHAPE.car;
    }, true);

    function statusOf(v) {
        if (v.state === 'out' && v.lost) return 'lost';
        return v.state;
    }

    const statusLabel = (s) => ({ stored: t('stored'), out: t('out'), impounded: t('impounded'), lost: t('recoverable'), fleet: t('fleet') }[s] || s);

    function bars(v) {
        const f = pct(v.fuel, 100), e = pct(v.engine, 1000), b = pct(v.body, 1000);
        const row = (label, value, cls) => `<span>${esc(label)}</span><div class="track ${cls} ${value < 25 ? 'low' : ''}"><i style="width:${value}%"></i></div><b>${value}%</b>`;
        return `<div class="bars">${row(t('fuel'), f, 'fuel')}${row(t('engine'), e, '')}${row(t('body'), b, '')}</div>`;
    }

    // --------------------------------------------------------------- modals

    let modalClose = null;

    function openModal(html, wire, onClose) {
        modal.innerHTML = html;
        modal.hidden = false;
        modalClose = onClose || null;
        if (wire) wire(modal);
        const first = modal.querySelector('input:not([readonly]), select, textarea');
        if (first) first.focus();
    }

    function closeModal() {
        modal.hidden = true;
        modal.innerHTML = '';
        const fn = modalClose;
        modalClose = null;
        if (fn) fn();
    }

    modal.addEventListener('click', (e) => {
        if (e.target === modal || e.target.closest('[data-act="modal-close"]')) closeModal();
    });

    function dialog(title, sub, body, confirmLabel, wide) {
        return `<div class="dialog ${wide ? 'wide' : ''}">
            <header><h2>${esc(title)}</h2>${sub ? `<p>${esc(sub)}</p>` : ''}</header>
            <div class="dbody">${body}</div>
            <footer>
                <button class="btn" data-act="modal-close">${esc(confirmLabel ? t('cancel') : t('close'))}</button>
                ${confirmLabel ? `<button class="btn primary" data-act="modal-ok">${esc(confirmLabel)}</button>` : ''}
            </footer>
        </div>`;
    }

    // ========================================================== garage view

    function owned() { return S.vehicles || []; }

    function visible() {
        const f = S.filter;
        const q = f.q.trim().toLowerCase();

        if (f.tab === 'fleet') {
            return (S.fleet || []).filter((v) => !q || `${v.label} ${v.name} ${v.spawnName}`.toLowerCase().includes(q));
        }

        let list = owned().filter((v) => {
            if (f.status === 'fav' && !v.favourite) return false;
            if (f.status === 'here' && !v.here) return false;
            if (['stored', 'out', 'impounded'].includes(f.status) && v.state !== f.status) return false;
            if (f.cls && v.classLabel !== f.cls) return false;
            if (q && !`${v.name} ${v.modelName} ${v.plate}`.toLowerCase().includes(q)) return false;
            return true;
        });

        const order = { stored: 0, out: 1, impounded: 2 };
        const by = {
            name: (a, b) => a.name.localeCompare(b.name),
            plate: (a, b) => a.plate.localeCompare(b.plate),
            fuel: (a, b) => b.fuel - a.fuel,
            status: (a, b) => (order[a.state] - order[b.state]) || a.name.localeCompare(b.name),
        }[f.sort];
        list = list.slice().sort((a, b) => (Number(b.favourite) - Number(a.favourite)) || (Number(b.here) - Number(a.here)) || by(a, b));
        return list;
    }

    function current() {
        if (S.filter.tab === 'fleet') return (S.fleet || []).find((v) => v.index === S.selected) || null;
        return owned().find((v) => v.plate === S.selected) || null;
    }

    function header() {
        const g = S.garage;
        const storedHere = owned().filter((v) => v.here).length;
        const isPound = S.view === 'impound';
        return `<header class="top">
            <div class="brand"><img src="logo.png" alt="Midnight RP" draggable="false"><span>Midnight<b>RP</b><small>British City</small></span></div>
            <div class="title">
                <div class="kicker"><b>${esc(t('type_' + g.type))}</b> &nbsp;/&nbsp; ${esc(t('kind_' + g.kind))}</div>
                <h1>${esc(g.label)}</h1>
            </div>
            <div class="stats">
                <div class="stat"><div class="n">${isPound ? owned().length : storedHere}</div><div class="l">${esc(isPound ? t('vehicles') : t('here'))}</div></div>
            </div>
            <button class="x" data-act="close" title="${esc(t('close'))}">${ICON.x}</button>
        </header>`;
    }

    function side() {
        const all = owned();
        const f = S.filter;
        const count = (fn) => all.filter(fn).length;
        const nav = (key, label, n) => `<button class="nav ${f.tab === 'owned' && f.status === key ? 'on' : ''}" data-act="status" data-v="${key}"><span>${esc(label)}</span><span>${n}</span></button>`;

        const classes = {};
        all.forEach((v) => { classes[v.classLabel] = (classes[v.classLabel] || 0) + 1; });
        const classNav = Object.keys(classes).sort().map((c) => `<button class="nav ${f.tab === 'owned' && f.cls === c ? 'on' : ''}" data-act="cls" data-v="${esc(c)}"><span>${esc(c)}</span><span>${classes[c]}</span></button>`).join('');

        const hasFleet = (S.fleet || []).length > 0;
        const isPound = S.view === 'impound';

        return `<aside class="side" id="side">
            ${hasFleet ? `<h2>${esc(t('fleet'))}</h2><button class="nav ${f.tab === 'fleet' ? 'on' : ''}" data-act="tab" data-v="fleet"><span>${esc(t('fleet'))}</span><span>${S.fleet.length}</span></button>` : ''}
            ${S.garage.storage === 'none' ? '' : `<h2>${esc(t('status'))}</h2>
            ${nav('all', t('all'), all.length)}
            ${isPound ? '' : nav('here', t('here'), count((v) => v.here))}
            ${isPound ? '' : nav('stored', t('stored'), count((v) => v.state === 'stored'))}
            ${nav('out', isPound ? t('recoverable') : t('out'), count((v) => v.state === 'out'))}
            ${nav('impounded', t('impounded'), count((v) => v.state === 'impounded'))}
            ${isPound || !UI.allowFavourite ? '' : nav('fav', t('favourites'), count((v) => v.favourite))}
            ${classNav ? `<h2>${esc(t('class'))}</h2>${classNav}` : ''}`}
        </aside>`;
    }

    function card(v) {
        if (S.filter.tab === 'fleet') {
            return `<button class="card ${S.selected === v.index ? 'sel' : ''}" data-act="pick" data-v="${v.index}">
                <div class="shot">${picture(v)}<span class="tag fleet">${esc(t('fleet'))}</span></div>
                <div class="cbody">
                    <div class="cname">${esc(v.label)}</div>
                    <div class="csub"><span>${esc(v.classLabel)}</span></div>
                </div>
                <div class="cfoot"><span>${esc(v.name)}</span><span>${esc(t('min_grade').replace('%s', v.minGrade))}</span></div>
            </button>`;
        }
        const st = statusOf(v);
        const usable = v.canTake || S.view === 'impound';
        return `<button class="card ${S.selected === v.plate ? 'sel' : ''} ${usable ? '' : 'off'}" data-act="pick" data-v="${esc(v.plate)}">
            <div class="shot">${picture(v)}<span class="tag ${st}">${esc(statusLabel(st))}</span>${v.favourite ? `<span class="star">${ICON.star}</span>` : ''}</div>
            <div class="cbody">
                <div class="cname">${esc(v.name)}</div>
                <div class="csub"><span class="plate">${esc(v.plate)}</span><span>${esc(v.classLabel)}</span></div>
                ${bars(v)}
            </div>
            <div class="cfoot"><span>${esc(v.state === 'impounded' && v.impound ? v.impound.lotLabel : (v.garageLabel || '-'))}</span>${v.mine === false ? `<span>${esc(t('shared'))}</span>` : ''}</div>
        </button>`;
    }

    function grid() {
        const list = visible();
        if (!list.length) return `<div class="empty"><strong>${esc(t('none'))}</strong>${esc(owned().length || S.filter.tab === 'fleet' ? '' : t('none_hint'))}</div>`;
        return list.map(card).join('');
    }

    function impoundNotice(v) {
        const i = v.impound;
        if (!i) return '';
        const wait = i.releaseAt - i.now;
        const available = i.hold ? t('impound_held') : (wait > 0 ? span(wait) : t('impound_now'));
        return `<div class="notice">
            <h3>${esc(t('impounded'))} &middot; ${esc(i.lotLabel)}</h3>
            <p>${esc(i.reason || '-')}</p>
            <small>${esc(t('impound_by'))} ${esc(i.officer || '-')} &middot; ${esc(when(i.at))}</small>
            <small>${esc(t('impound_fee'))}: ${esc(money(i.fee))} &middot; ${esc(t('impound_until'))}: ${esc(available)}</small>
        </div>`;
    }

    function detail() {
        const v = current();
        if (!v) return `<section class="detail" id="detail"><div class="hint">${esc(t('select_hint'))}</div></section>`;
        const btn = (act, label, cls = '', disabled = false) => `<button class="btn ${cls}" data-act="${act}" ${disabled ? 'disabled' : ''}>${esc(label)}</button>`;

        if (S.filter.tab === 'fleet') {
            return `<section class="detail" id="detail">
                <div class="dshot">${picture(v)}<span class="tag fleet">${esc(t('fleet'))}</span></div>
                <div class="dscroll">
                    <div class="dname">${esc(v.label)}</div>
                    <div class="dmodel">${esc(v.name)}</div>
                    <div class="rows" style="margin-top:1rem">
                        <div class="row"><span>${esc(t('class'))}</span><b>${esc(v.classLabel)}</b></div>
                        <div class="row"><span>${esc(t('garage'))}</span><b>${esc(S.garage.label)}</b></div>
                    </div>
                </div>
                <div class="actions">
                    ${btn('fleet', t('take_out'), 'primary', v.valid === false)}
                    ${UI.allowPreview ? btn('preview', t('preview'), 'span', v.valid === false) : ''}
                </div>
            </section>`;
        }

        const st = statusOf(v);
        const clean = 100 - pct(v.dirt, 15);
        const isPound = S.view === 'impound';
        const acts = [];

        if (isPound) {
            if (v.impound) {
                const i = v.impound;
                const locked = i.hold || i.releaseAt > i.now;
                if (v.mine) acts.push(btn('release', `${t('release')} · ${money(i.fee)}`, 'primary', locked));
                if (S.perms.staff) {
                    acts.push(btn('staff-release', t('staff_release'), v.mine ? '' : 'primary'));
                    acts.push(btn('hold', i.hold ? t('hold_off') : t('hold_on'), v.mine ? '' : 'span'));
                }
            } else if (v.lost) {
                acts.push(btn('recover', `${t('recover')} · ${money(S.recoveryFee)}`, 'primary'));
            }
            acts.push(btn('history', t('details'), 'span'));
        } else {
            if (v.canTake) acts.push(btn('takeout', t('take_out'), 'primary', v.valid === false));
            if (v.canTake && UI.allowPreview) acts.push(btn('preview', t('preview'), '', v.valid === false));
            if (v.canTransfer) acts.push(btn('transfer', t('transfer')));
            if (v.mine && v.state === 'out' && v.inWorld && UI.allowTrack) acts.push(btn('track', t('track')));
            if (v.mine && UI.allowRename) acts.push(btn('rename', t('rename')));
            if (v.mine && UI.allowFavourite) acts.push(btn('fav', v.favourite ? t('unfavourite') : t('favourite')));
            if (v.mine) acts.push(btn('history', t('details')));
        }

        return `<section class="detail" id="detail">
            <div class="dshot">${picture(v)}<span class="tag ${st}">${esc(statusLabel(st))}</span></div>
            <div class="dscroll">
                <div class="dname">${esc(v.name)}</div>
                ${v.name !== v.modelName ? `<div class="dmodel">${esc(v.modelName)}</div>` : ''}
                <div class="dplate"><span class="plate lg">${esc(v.plate)}</span></div>
                <div class="rows">
                    <div class="row"><span>${esc(t('status'))}</span><b class="${st === 'out' ? 'amber' : (st === 'impounded' ? 'red' : '')}">${esc(statusLabel(st))}</b></div>
                    <div class="row"><span>${esc(t('garage'))}</span><b>${esc(v.state === 'impounded' && v.impound ? v.impound.lotLabel : (v.garageLabel || '-'))}</b></div>
                    <div class="row"><span>${esc(t('class'))}</span><b>${esc(v.classLabel)}</b></div>
                    <div class="row"><span>${esc(t('mileage'))}</span><b>${esc(distance(v.mileage))}</b></div>
                    <div class="row"><span>${esc(t('cleanliness'))}</span><b>${clean}%</b></div>
                </div>
                ${bars(v)}
                ${impoundNotice(v)}
                ${v.lost && !isPound ? `<div class="notice amber"><h3>${esc(t('recoverable'))}</h3><p>${esc(t('lost_hint'))}</p></div>` : ''}
                ${v.state === 'stored' && !v.here && !v.canTake && !isPound ? `<div class="notice amber"><h3>${esc(t('stored'))}</h3><p>${esc(t('elsewhere_hint').replace('%s', v.garageLabel || '-'))}</p></div>` : ''}
            </div>
            <div class="actions">${acts.join('')}</div>
        </section>`;
    }

    function renderGarage() {
        const hasFleet = (S.fleet || []).length > 0;
        app.innerHTML = `<div class="shell">
            ${header()}
            ${side()}
            <main class="main">
                <div class="bar">
                    <div class="field grow">${ICON.search}<input id="q" placeholder="${esc(t('search'))}" value="${esc(S.filter.q)}" spellcheck="false" maxlength="32"></div>
                    <div class="field"><label>Sort</label><select id="sort">
                        ${['name', 'plate', 'fuel', 'status'].map((k) => `<option value="${k}" ${S.filter.sort === k ? 'selected' : ''}>${esc(t('sort_' + k))}</option>`).join('')}
                    </select></div>
                    ${hasFleet && S.garage.storage !== 'none' ? `<div class="tabs">
                        <button class="${S.filter.tab === 'owned' ? 'on' : ''}" data-act="tab" data-v="owned">${esc(t('vehicles'))}</button>
                        <button class="${S.filter.tab === 'fleet' ? 'on' : ''}" data-act="tab" data-v="fleet">${esc(t('fleet'))}</button>
                    </div>` : ''}
                </div>
                <div class="grid" id="grid">${grid()}</div>
            </main>
            ${detail()}
        </div>`;
    }

    function patch(...parts) {
        if (parts.includes('side')) $('#side').outerHTML = side();
        if (parts.includes('grid')) $('#grid').innerHTML = grid();
        if (parts.includes('detail')) $('#detail').outerHTML = detail();
    }

    async function refresh() {
        const r = await post('refresh');
        if (!r.ok) return;
        S.garage = r.garage;
        S.vehicles = r.vehicles || [];
        S.fleet = r.fleet || [];
        S.perms = r.perms || {};
        renderGarage();
    }

    async function spawn(name, body) {
        const v = current();
        const r = await post(name, Object.assign({ valid: v && v.valid, hint: v && v.hint }, body));
        if (r.ok && r.netId) return;            // the game closes the interface
        say(r);
        if (r.ok) refresh();
    }

    // ------------------------------------------------------- garage dialogs

    async function transferDialog(v) {
        const r = await server('transfer:options', { plate: v.plate });
        if (!r.ok) return say(r);
        let chosen = null;
        const body = r.options.length
            ? r.options.map((o) => `<button class="opt" data-id="${esc(o.id)}"><span>${esc(o.label)}<small>${esc(t('type_' + o.type))}</small></span><b>${esc(money(o.fee))}</b></button>`).join('')
            : `<p style="color:var(--mute)">${esc(t('transfer_none'))}</p>`;
        openModal(dialog(t('transfer_title'), `${v.name} · ${v.plate}`, body, r.options.length ? t('confirm') : null), (m) => {
            const ok = m.querySelector('[data-act="modal-ok"]');
            if (ok) ok.disabled = true;
            m.querySelectorAll('.opt').forEach((el) => el.addEventListener('click', () => {
                m.querySelectorAll('.opt').forEach((o) => o.classList.remove('on'));
                el.classList.add('on');
                chosen = el.dataset.id;
                ok.disabled = false;
            }));
            if (ok) ok.addEventListener('click', async () => {
                ok.disabled = true;
                const res = await server('transfer:confirm', { plate: v.plate, to: chosen });
                say(res);
                if (res.ok) { closeModal(); refresh(); } else { ok.disabled = false; }
            });
        });
    }

    function renameDialog(v) {
        const body = `<label class="inp"><span>${esc(t('rename_title'))}</span><input id="nick" maxlength="28" value="${esc(v.nickname || '')}" spellcheck="false"><small>${esc(t('rename_hint'))}</small></label>`;
        openModal(dialog(t('rename_title'), `${v.modelName} · ${v.plate}`, body, t('save')), (m) => {
            const go = async () => {
                const res = await server('vehicle:rename', { plate: v.plate, name: $('#nick', m).value });
                say(res);
                if (res.ok) {
                    v.nickname = res.nickname || null;
                    v.name = v.nickname || v.modelName;
                    closeModal();
                    patch('grid', 'detail');
                }
            };
            m.querySelector('[data-act="modal-ok"]').addEventListener('click', go);
            $('#nick', m).addEventListener('keydown', (e) => { if (e.key === 'Enter') go(); });
        });
    }

    async function historyDialog(v) {
        const r = await server('vehicle:details', { plate: v.plate });
        if (!r.ok) return say(r);
        const imp = (r.impounds || []).map((i) => `<div class="row"><span>${esc(i.reason || '-')}<br><small style="color:var(--mute)">${esc(i.officer_name || '-')} · ${esc(money(i.fee))}</small></span><b>${esc(when(i.impounded_at))}<br>${i.released_at ? esc(when(i.released_at)) : esc(t('impounded'))}</b></div>`).join('');
        const tr = (r.transfers || []).map((x) => `<div class="row"><span>${esc(x.fromLabel || '-')} &rarr; ${esc(x.toLabel)}</span><b>${esc(money(x.fee))} · ${esc(when(x.created_at))}</b></div>`).join('');
        const none = `<p style="color:var(--dim)">${esc(t('history_none'))}</p>`;
        openModal(dialog(t('details'), `${v.name} · ${v.plate}`, `<div class="hist">
            <h3>${esc(t('history_impounds'))}</h3>${imp ? `<div class="rows">${imp}</div>` : none}
            <h3>${esc(t('history_transfers'))}</h3>${tr ? `<div class="rows">${tr}</div>` : none}
        </div>`, null, true));
    }

    async function startPreview(v) {
        const r = await post('preview', S.filter.tab === 'fleet' ? { index: v.index } : { plate: v.plate });
        if (!r.ok) return say(r);
        app.hidden = true;
        S.previewing = true;
        previewBar.innerHTML = `<div><small>${esc(t('preview_bar'))}</small><strong>${esc(v.label || v.name)}</strong></div>
            <button class="btn" data-act="preview-back">${esc(t('back'))}</button>
            <button class="btn primary" data-act="preview-take">${esc(t('take_out'))}</button>`;
        previewBar.hidden = false;
    }

    async function endPreview() {
        if (!S || !S.previewing) return;
        S.previewing = false;
        previewBar.hidden = true;
        await post('previewEnd');
        app.hidden = false;
    }

    previewBar.addEventListener('click', async (e) => {
        const act = e.target.closest('[data-act]');
        if (!act) return;
        if (act.dataset.act === 'preview-back') return endPreview();
        const v = current();
        S.previewing = false;
        previewBar.hidden = true;
        app.hidden = false;
        if (S.filter.tab === 'fleet') spawn('fleet', { index: v.index }); else spawn('takeout', { plate: v.plate });
    });

    async function garageClick(act, el) {
        const v = current();
        switch (act) {
            case 'status': S.filter.tab = 'owned'; S.filter.status = el.dataset.v; S.filter.cls = null; S.selected = null; return renderGarage();
            case 'cls': S.filter.tab = 'owned'; S.filter.cls = S.filter.cls === el.dataset.v ? null : el.dataset.v; return patch('side', 'grid');
            case 'tab': S.filter.tab = el.dataset.v; S.selected = null; return renderGarage();
            case 'pick': S.selected = S.filter.tab === 'fleet' ? Number(el.dataset.v) : el.dataset.v; return patch('grid', 'detail');
        }
        if (!v) return;
        switch (act) {
            case 'takeout': return spawn('takeout', { plate: v.plate });
            case 'fleet': return spawn('fleet', { index: v.index });
            case 'release': return spawn('release', { id: v.impound.id });
            case 'staff-release': return spawn('release', { id: v.impound.id, staff: true });
            case 'recover': return spawn('recover', { plate: v.plate });
            case 'preview': return startPreview(v);
            case 'transfer': return transferDialog(v);
            case 'rename': return renameDialog(v);
            case 'history': return historyDialog(v);
            case 'track': return say(await post('track', { plate: v.plate }));
            case 'fav': {
                const r = await server('vehicle:favourite', { plate: v.plate, value: !v.favourite });
                if (!r.ok) return say(r);
                v.favourite = r.favourite;
                return patch('side', 'grid', 'detail');
            }
            case 'hold': {
                const r = await server('impound:hold', { id: v.impound.id, hold: !v.impound.hold });
                say(r);
                if (r.ok) { v.impound.hold = r.hold; patch('detail'); }
                return;
            }
        }
    }

    // ========================================================= impound form

    function renderImpoundForm() {
        const d = S;
        app.innerHTML = `<div class="dialog wide" style="border:1px solid var(--line);border-top:0.1875rem solid var(--red)">
            <header><h2>${esc(t('impound_title'))}</h2><p>${esc(d.vehicle.name)} &middot; ${esc(d.vehicle.classLabel)} &nbsp; <span class="plate">${esc(d.vehicle.plate || '-')}</span></p></header>
            <div class="dbody"><div class="form two">
                <label class="inp full"><span>${esc(t('impound_reason'))}</span><textarea id="i-reason" maxlength="200" spellcheck="false"></textarea></label>
                <div class="chips full">${(d.reasons || []).map((r) => `<button data-act="reason" data-v="${esc(r)}">${esc(r)}</button>`).join('')}</div>
                <label class="inp"><span>${esc(t('impound_fee'))} (${esc(UI.currency || '')})</span><input id="i-fee" type="number" min="0" max="${d.maxFee}" value="${d.defaultFee}"></label>
                <label class="inp"><span>${esc(t('impound_hours'))}</span><input id="i-hours" type="number" min="0" max="${d.maxHours}" value="0"></label>
                <label class="inp"><span>${esc(t('impound_lot'))}</span><select id="i-lot">${d.lots.map((l) => `<option value="${esc(l.id)}">${esc(l.label)}</option>`).join('')}</select></label>
                <label class="check"><input id="i-hold" type="checkbox"><span>${esc(t('impound_hold'))}</span></label>
            </div></div>
            <footer><button class="btn" data-act="close">${esc(t('cancel'))}</button><button class="btn primary" data-act="impound-submit">${esc(t('impound_submit'))}</button></footer>
        </div>`;
        $('#i-reason').focus();
    }

    async function impoundClick(act, el) {
        if (act === 'reason') { $('#i-reason').value = el.dataset.v; return; }
        if (act !== 'impound-submit') return;
        el.disabled = true;
        const r = await post('impoundSubmit', {
            reason: $('#i-reason').value,
            fee: Number($('#i-fee').value),
            hours: Number($('#i-hours').value),
            lot: $('#i-lot').value,
            hold: $('#i-hold').checked,
        });
        if (!r.ok) { say(r); el.disabled = false; }
    }

    // ================================================================ admin

    const A = { tab: 'garages', q: '', sel: null, draft: null, isNew: false, access: [], vehicles: [], vq: '', impounds: [], now: 0, logs: [], logPage: 1, logAction: '', logSearch: '' };
    const LOG_ACTIONS = ['store', 'takeout', 'fleet_out', 'fleet_return', 'transfer', 'impound', 'impound_release', 'impound_hold', 'recover', 'garage_create', 'garage_edit', 'garage_delete', 'garage_access', 'admin_force_store', 'admin_set_owner', 'admin_release', 'cleanup', 'security'];

    const extrasToText = (ex) => Object.keys(ex || {}).sort((a, b) => a - b).map((k) => (ex[k] ? k : `-${k}`)).join(', ');

    function extrasFromText(text) {
        const out = {};
        String(text || '').split(/[\s,]+/).forEach((part) => {
            const m = part.match(/^(-?)(\d{1,2})$/);
            if (m) out[m[2]] = m[1] !== '-';
        });
        return Object.keys(out).length ? out : undefined;
    }

    function toDraft(g) {
        const groups = g.type === 'gang' ? g.gangs : g.jobs;
        return {
            id: g.id, label: g.label, type: g.type, kind: g.kind,
            radius: g.radius,
            coords: g.coords ? { ...g.coords } : null,
            spawns: (g.spawns || []).map((s) => ({ ...s })),
            blip: g.blip !== false,
            blipStyle: g.blip && typeof g.blip === 'object' ? g.blip : null,
            transferable: g.transferable === true ? 'yes' : (g.transferable === false ? 'no' : ''),
            groups: Object.keys(groups || {}).map((name) => ({ name, grade: groups[name] })),
            storage: g.storage || 'none',
            platePrefix: g.platePrefix || '',
            vehicles: (g.vehicles || []).map((v) => ({ model: v.model, label: v.label, minGrade: v.minGrade || 0, livery: v.livery ?? '', extras: extrasToText(v.extras), props: v.props })),
            property: g.property || '',
            keep: { categories: g.categories, blockedModels: g.blockedModels, allowedModels: g.allowedModels },
        };
    }

    function blankDraft() {
        return toDraft({ id: '', label: '', type: 'public', kind: 'car', radius: 14, spawns: [], vehicles: [] });
    }

    function fromDraft(d) {
        const g = {
            id: d.id.trim(), label: d.label.trim(), type: d.type, kind: d.kind,
            radius: Number(d.radius) || undefined,
            coords: d.coords, spawns: d.spawns,
            blip: d.blip ? (d.blipStyle || undefined) : false,
            categories: d.keep.categories, blockedModels: d.keep.blockedModels, allowedModels: d.keep.allowedModels,
        };
        if (d.transferable) g.transferable = d.transferable === 'yes';
        if (d.type === 'job' || d.type === 'gang') {
            const map = {};
            d.groups.forEach((x) => { if (x.name.trim()) map[x.name.trim()] = Number(x.grade) || 0; });
            g[d.type === 'job' ? 'jobs' : 'gangs'] = map;
            g.storage = d.storage;
            g.platePrefix = d.platePrefix;
            g.vehicles = d.vehicles.filter((v) => v.model.trim()).map((v) => {
                const out = { model: v.model.trim().toLowerCase(), label: v.label.trim() || v.model.trim(), minGrade: Number(v.minGrade) || 0 };
                if (v.livery !== '' && v.livery !== null && !Number.isNaN(Number(v.livery))) out.livery = Number(v.livery);
                const ex = extrasFromText(v.extras);
                if (ex) out.extras = ex;
                if (v.props) out.props = v.props;
                return out;
            });
        }
        if (d.type === 'personal') g.property = d.property;
        return g;
    }

    const fmtPoint = (p) => (p ? `${p.x.toFixed(2)}, ${p.y.toFixed(2)}, ${p.z.toFixed(2)}${p.w !== undefined && p.w !== null ? `  /  ${Number(p.w).toFixed(1)}°` : ''}` : 'Not set');

    function adminHeader() {
        const c = S.counts || {};
        return `<header class="top">
            <div class="brand"><img src="logo.png" alt="Midnight RP" draggable="false"><span>Midnight<b>RP</b><small>British City</small></span></div>
            <div class="title"><div class="kicker"><b>Administration</b></div><h1>Garage management</h1></div>
            <div class="stats">
                <div class="stat"><div class="n">${S.garages.length}</div><div class="l">Garages</div></div>
                <div class="stat"><div class="n">${c.stored || 0}</div><div class="l">Stored</div></div>
                <div class="stat"><div class="n">${c.out || 0}</div><div class="l">Out</div></div>
                <div class="stat"><div class="n">${c.impounded || 0}</div><div class="l">Impounded</div></div>
            </div>
            <button class="x" data-act="close">${ICON.x}</button>
        </header>`;
    }

    function adminSide() {
        const nav = (key, label) => `<button class="nav ${A.tab === key ? 'on' : ''}" data-act="a-tab" data-v="${key}"><span>${label}</span><span></span></button>`;
        return `<aside class="side">
            <h2>Manage</h2>
            ${nav('garages', 'Garages')}${nav('vehicles', 'Vehicles')}${nav('impounds', 'Impounds')}${nav('logs', 'Activity log')}
            <h2>Tools</h2>
            <button class="nav" data-act="a-sweep"><span>Sweep abandoned</span><span></span></button>
        </aside>`;
    }

    function garageList() {
        const q = A.q.trim().toLowerCase();
        return S.garages.filter((g) => !q || `${g.label} ${g.id} ${g.type}`.toLowerCase().includes(q))
            .map((g) => `<button class="item ${A.sel === g.id && !A.isNew ? 'on' : ''}" data-act="a-pick" data-v="${esc(g.id)}"><b>${esc(g.label)}</b><small>${esc(g.type)} / ${esc(g.kind)} / ${esc(g.id)}</small></button>`).join('')
            || '<div class="empty">No garages match.</div>';
    }

    const selOpts = (list, value) => list.map(([v, l]) => `<option value="${esc(v)}" ${String(value) === String(v) ? 'selected' : ''}>${esc(l)}</option>`).join('');

    function editor() {
        const d = A.draft;
        if (!d) return '<div class="editor"><div class="empty"><strong>Select a garage</strong>or create a new one. Changes made here are saved to the database and apply straight away.</div></div>';
        const grouped = d.type === 'job' || d.type === 'gang';
        const word = d.type === 'gang' ? 'Gang' : 'Job';

        return `<div class="editor" id="editor">
            <h3>Details</h3>
            <div class="form four">
                <label class="inp"><span>ID</span><input data-f="id" value="${esc(d.id)}" ${A.isNew ? '' : 'readonly'} maxlength="64" spellcheck="false"></label>
                <label class="inp"><span>Label</span><input data-f="label" value="${esc(d.label)}" maxlength="48"></label>
                <label class="inp"><span>Type</span><select data-f="type" data-re="1">${selOpts([['public', 'Public'], ['personal', 'Personal (property)'], ['job', 'Job'], ['gang', 'Gang'], ['impound', 'Impound']], d.type)}</select></label>
                <label class="inp"><span>Vehicles</span><select data-f="kind">${selOpts([['car', 'Road vehicles'], ['air', 'Aircraft'], ['sea', 'Boats']], d.kind)}</select></label>
                <label class="inp"><span>Store radius (m)</span><input data-f="radius" type="number" min="3" max="200" step="0.5" value="${esc(d.radius ?? '')}"></label>
                <label class="inp"><span>Transfers</span><select data-f="transferable">${selOpts([['', 'Use default'], ['yes', 'Allowed'], ['no', 'Blocked']], d.transferable)}</select></label>
                <label class="check"><input type="checkbox" data-f="blip" ${d.blip ? 'checked' : ''}><span>Show on map</span></label>
            </div>

            <h3>Access point <span><button class="btn sm" data-act="a-here">Use my position</button> <button class="btn sm" data-act="a-way" ${d.coords ? '' : 'disabled'}>Set waypoint</button></span></h3>
            <div class="line spawn"><span class="idx"></span><span class="mono">${esc(fmtPoint(d.coords))}</span><span></span></div>

            <h3>Parking bays <span><button class="btn sm" data-act="a-spawn">Add at my position</button></span></h3>
            ${d.spawns.map((s, i) => `<div class="line spawn"><span class="idx">${i + 1}</span><span class="mono">${esc(fmtPoint(s))}</span><button class="btn sm danger" data-act="a-spawn-del" data-v="${i}">Remove</button></div>`).join('') || '<div class="line"><span class="mono">None yet. Park where vehicles should appear, facing the right way, then add.</span></div>'}

            ${grouped ? `
            <h3>${word}s allowed <span><button class="btn sm" data-act="a-group">Add ${word.toLowerCase()}</button></span></h3>
            ${d.groups.map((x, i) => `<div class="line group"><input data-g="${i}" data-k="name" value="${esc(x.name)}" placeholder="${word.toLowerCase()} name" maxlength="40" spellcheck="false"><input data-g="${i}" data-k="grade" type="number" min="0" max="100" value="${esc(x.grade)}" title="Minimum grade"><button class="btn sm danger" data-act="a-group-del" data-v="${i}">Remove</button></div>`).join('')}
            <div class="form three" style="margin-top:0.7rem">
                <label class="inp"><span>Members' own vehicles</span><select data-f="storage">${selOpts([['none', 'Not allowed (fleet only)'], ['individual', 'Individual'], ['shared', 'Shared between members']], d.storage)}</select></label>
                <label class="inp"><span>Fleet plate prefix</span><input data-f="platePrefix" value="${esc(d.platePrefix)}" maxlength="4" spellcheck="false"></label>
            </div>
            <h3>Fleet vehicles <span><button class="btn sm" data-act="a-fleet">Add vehicle</button></span></h3>
            ${d.vehicles.length ? '<div class="line fleet head"><span>Spawn name</span><span>Label</span><span>Grade</span><span>Livery</span><span>Extras (3, -4)</span><span></span></div>' : ''}
            ${d.vehicles.map((v, i) => `<div class="line fleet">
                <input data-v="${i}" data-k="model" value="${esc(v.model)}" placeholder="police" maxlength="40" spellcheck="false">
                <input data-v="${i}" data-k="label" value="${esc(v.label)}" maxlength="40">
                <input data-v="${i}" data-k="minGrade" type="number" min="0" max="100" value="${esc(v.minGrade)}">
                <input data-v="${i}" data-k="livery" type="number" min="-1" max="200" value="${esc(v.livery)}">
                <input data-v="${i}" data-k="extras" value="${esc(v.extras)}" spellcheck="false">
                <button class="btn sm danger" data-act="a-fleet-del" data-v="${i}">Remove</button>
            </div>`).join('')}` : ''}

            ${d.type === 'personal' ? `
            <h3>Property</h3>
            <div class="form three"><label class="inp"><span>Property reference</span><input data-f="property" value="${esc(d.property)}" maxlength="64"></label></div>
            <h3>Who can use it</h3>
            ${A.isNew ? '<div class="line"><span class="mono">Save the garage first, then add people.</span></div>' : `
            ${A.access.map((a) => `<div class="line access"><span class="mono">${esc(a.name ? `${a.name} (${a.identifier})` : a.identifier)}</span><span class="mono">${esc(a.role)}</span><button class="btn sm danger" data-act="a-access-del" data-v="${esc(a.identifier)}">Remove</button></div>`).join('')}
            <div class="line access"><input id="acc-target" placeholder="Server ID or character identifier" maxlength="80" spellcheck="false"><select id="acc-role"><option value="resident">Resident</option><option value="owner">Owner</option></select><button class="btn sm" data-act="a-access-add">Add</button></div>`}` : ''}
        </div>`;
    }

    function vehiclesTable() {
        if (!A.vehicles.length) return `<div class="empty"><strong>Vehicle search</strong>Enter at least two characters of a plate or owner identifier.</div>`;
        return `<table><thead><tr><th>Plate</th><th>Vehicle</th><th>Owner</th><th>Status</th><th>Location</th><th></th></tr></thead><tbody>
            ${A.vehicles.map((v) => `<tr>
                <td><span class="plate">${esc(v.plate)}</span></td>
                <td>${esc(v.modelName)}<small>${esc(v.classLabel)}</small></td>
                <td>${esc(v.ownerName || v.owner)}<small>${v.ownerName ? esc(v.owner) : (v.ownerOnline ? 'online' : 'offline')}</small></td>
                <td><span class="pill ${esc(v.state)}">${esc(v.state)}</span>${v.state === 'out' ? `<small>${v.inWorld ? 'in the world' : 'no entity'}</small>` : ''}</td>
                <td>${esc(v.garageLabel || '-')}${v.impound ? `<small>${esc(v.impound.reason)}</small>` : ''}</td>
                <td class="acts">
                    <button class="btn sm" data-act="a-v-store" data-v="${esc(v.plate)}">Force store</button>
                    ${v.state === 'impounded' ? `<button class="btn sm" data-act="a-v-release" data-v="${esc(v.plate)}">Release</button>` : `<button class="btn sm danger" data-act="a-v-impound" data-v="${esc(v.plate)}">Impound</button>`}
                    <button class="btn sm" data-act="a-v-owner" data-v="${esc(v.plate)}">Owner</button>
                </td>
            </tr>`).join('')}
        </tbody></table>`;
    }

    function impoundsTable() {
        if (!A.impounds.length) return '<div class="empty"><strong>Nothing impounded</strong>Active impounds across every pound show here.</div>';
        return `<table><thead><tr><th>Plate</th><th>Pound</th><th>Reason</th><th>Officer</th><th>Fee</th><th>Since</th><th>Available</th><th></th></tr></thead><tbody>
            ${A.impounds.map((i) => `<tr>
                <td><span class="plate">${esc(i.plate)}</span></td>
                <td>${esc(i.lotLabel)}</td>
                <td class="wrap">${esc(i.reason)}</td>
                <td class="mute">${esc(i.officer_name || '-')}</td>
                <td>${esc(money(i.fee))}</td>
                <td class="mute">${esc(when(i.impounded_at))}</td>
                <td>${i.hold ? '<span class="pill impounded">hold</span>' : (i.release_at > A.now ? esc(span(i.release_at - A.now)) : 'now')}</td>
                <td class="acts"><button class="btn sm" data-act="a-v-release" data-v="${esc(i.plate)}">Release</button></td>
            </tr>`).join('')}
        </tbody></table>`;
    }

    function logsTable() {
        if (!A.logs.length) return '<div class="empty"><strong>No entries</strong>Nothing matches on this page.</div>';
        return `<table><thead><tr><th>Time</th><th>Action</th><th>Who</th><th>Plate</th><th>Garage</th><th>Details</th></tr></thead><tbody>
            ${A.logs.map((l) => `<tr>
                <td class="mute">${esc(when(l.at))}</td>
                <td><span class="pill">${esc(l.action)}</span></td>
                <td>${esc(l.actor_name || '-')}<small>${esc(l.actor || '')}</small></td>
                <td>${l.plate ? `<span class="plate">${esc(l.plate)}</span>` : ''}</td>
                <td class="mute">${esc(l.garage_id || '')}</td>
                <td class="wrap">${esc(l.details || '')}</td>
            </tr>`).join('')}
        </tbody></table>`;
    }

    function adminPane() {
        if (A.tab === 'garages') {
            return `<div class="pane">
                <div class="bar">
                    <div class="field grow">${ICON.search}<input id="a-q" placeholder="Filter garages" value="${esc(A.q)}" spellcheck="false"></div>
                    <button class="btn" data-act="a-new">New garage</button>
                </div>
                <div class="split"><div class="list" id="a-list">${garageList()}</div>
                    <div style="display:flex;flex-direction:column;min-height:0">${editor()}
                    ${A.draft ? `<div class="savebar"><div>${A.isNew ? '' : '<button class="btn danger" data-act="a-delete">Delete garage</button>'}</div><div><button class="btn primary" data-act="a-save">Save garage</button></div></div>` : ''}
                    </div>
                </div>
            </div>`;
        }
        if (A.tab === 'vehicles') {
            return `<div class="pane">
                <div class="bar"><div class="field grow">${ICON.search}<input id="a-vq" placeholder="Plate or owner identifier, then Enter" value="${esc(A.vq)}" spellcheck="false" maxlength="40"></div><button class="btn" data-act="a-vsearch">Search</button></div>
                <div class="tablewrap">${vehiclesTable()}</div>
            </div>`;
        }
        if (A.tab === 'impounds') {
            return `<div class="pane"><div class="tablewrap">${impoundsTable()}</div></div>`;
        }
        return `<div class="pane">
            <div class="bar">
                <div class="field"><label>Action</label><select id="a-laction"><option value="">All</option>${LOG_ACTIONS.map((a) => `<option ${A.logAction === a ? 'selected' : ''}>${a}</option>`).join('')}</select></div>
                <div class="field grow">${ICON.search}<input id="a-lsearch" placeholder="Plate, name, identifier or garage, then Enter" value="${esc(A.logSearch)}" spellcheck="false" maxlength="40"></div>
                <button class="btn" data-act="a-lprev" ${A.logPage <= 1 ? 'disabled' : ''}>Newer</button>
                <button class="btn" data-act="a-lnext" ${A.logs.length < 40 ? 'disabled' : ''}>Older</button>
            </div>
            <div class="tablewrap">${logsTable()}</div>
        </div>`;
    }

    function renderAdmin() {
        app.innerHTML = `<div class="shell wide">${adminHeader()}${adminSide()}${adminPane()}</div>`;
    }

    async function reloadOverview() {
        const r = await server('admin:overview');
        if (r.ok) { S.garages = r.garages; S.counts = r.counts; }
    }

    async function searchVehicles() {
        const r = await post('adminVehicles', { query: A.vq });
        if (!r.ok) say(r);
        A.vehicles = r.vehicles || [];
        renderAdmin();
    }

    async function loadImpounds() {
        const r = await server('admin:impounds');
        A.impounds = r.impounds || [];
        A.now = r.now || 0;
        renderAdmin();
    }

    async function loadLogs() {
        const r = await server('admin:logs', { page: A.logPage, action: A.logAction || undefined, search: A.logSearch });
        A.logs = r.logs || [];
        renderAdmin();
    }

    async function pickGarage(id) {
        const g = S.garages.find((x) => x.id === id);
        if (!g) return;
        A.sel = id;
        A.isNew = false;
        A.draft = toDraft(g);
        A.access = [];
        if (g.type === 'personal') {
            const r = await server('admin:access:list', { garage: id });
            A.access = r.access || [];
        }
        renderAdmin();
    }

    function vehicleActionDialog(kind, plate) {
        const v = A.vehicles.find((x) => x.plate === plate) || { plate, kind: 'car' };
        if (kind === 'store') {
            const opts = S.garages.filter((g) => g.type !== 'impound' && g.kind === v.kind).map((g) => [g.id, `${g.label} (${g.type})`]);
            openModal(dialog('Force store', plate, `<label class="inp"><span>Garage</span><select id="m-garage">${selOpts(opts, v.garage)}</select><small>If the vehicle is in the world it is removed first.</small></label>`, 'Store'), (m) => {
                m.querySelector('[data-act="modal-ok"]').addEventListener('click', async () => {
                    const r = await server('admin:vehicle:store', { plate, garage: $('#m-garage', m).value });
                    say(r);
                    if (r.ok) { closeModal(); afterVehicleAction(); }
                });
            });
        } else if (kind === 'impound') {
            const lots = S.garages.filter((g) => g.type === 'impound').map((g) => [g.id, g.label]);
            const i = S.impound || {};
            openModal(dialog('Impound', plate, `<div class="form two">
                <label class="inp full"><span>Reason</span><input id="m-reason" maxlength="200" value="Impounded by staff"></label>
                <label class="inp"><span>Release fee</span><input id="m-fee" type="number" min="0" max="${i.maxFee || 25000}" value="${i.defaultFee || 0}"></label>
                <label class="inp"><span>Hold for (hours)</span><input id="m-hours" type="number" min="0" max="${i.maxHours || 168}" value="0"></label>
                <label class="inp"><span>Pound</span><select id="m-lot">${selOpts(lots, '')}</select></label>
                <label class="check"><input id="m-hold" type="checkbox"><span>Staff release only</span></label>
            </div>`, 'Impound'), (m) => {
                m.querySelector('[data-act="modal-ok"]').addEventListener('click', async () => {
                    const r = await server('admin:vehicle:impound', {
                        plate, reason: $('#m-reason', m).value, fee: Number($('#m-fee', m).value),
                        hours: Number($('#m-hours', m).value), lot: $('#m-lot', m).value, hold: $('#m-hold', m).checked,
                    });
                    say(r);
                    if (r.ok) { closeModal(); afterVehicleAction(); }
                });
            });
        } else if (kind === 'owner') {
            openModal(dialog('Change owner', plate, `<label class="inp"><span>New owner</span><input id="m-target" maxlength="80" spellcheck="false" placeholder="Server ID or character identifier"><small>Current: ${esc(v.owner || '-')}</small></label>`, 'Transfer ownership'), (m) => {
                m.querySelector('[data-act="modal-ok"]').addEventListener('click', async () => {
                    const r = await server('admin:vehicle:owner', { plate, target: $('#m-target', m).value.trim() });
                    say(r);
                    if (r.ok) { closeModal(); afterVehicleAction(); }
                });
            });
        }
    }

    async function afterVehicleAction() {
        await reloadOverview();
        if (A.tab === 'impounds') return loadImpounds();
        if (A.vq.trim().length >= 2) return searchVehicles();
        renderAdmin();
    }

    async function adminClick(act, el) {
        const d = A.draft;
        const rerender = () => renderAdmin();
        switch (act) {
            case 'a-tab':
                A.tab = el.dataset.v;
                if (A.tab === 'impounds') return loadImpounds();
                if (A.tab === 'logs') { A.logPage = 1; return loadLogs(); }
                return rerender();
            case 'a-sweep': return say(await server('admin:cleanup'));
            case 'a-new': A.isNew = true; A.sel = null; A.access = []; A.draft = blankDraft(); return rerender();
            case 'a-pick': return pickGarage(el.dataset.v);
            case 'a-vsearch': return searchVehicles();
            case 'a-v-store': return vehicleActionDialog('store', el.dataset.v);
            case 'a-v-impound': return vehicleActionDialog('impound', el.dataset.v);
            case 'a-v-owner': return vehicleActionDialog('owner', el.dataset.v);
            case 'a-v-release': { say(await server('admin:vehicle:release', { plate: el.dataset.v })); return afterVehicleAction(); }
            case 'a-lprev': A.logPage = Math.max(1, A.logPage - 1); return loadLogs();
            case 'a-lnext': A.logPage += 1; return loadLogs();
        }
        if (!d) return;
        switch (act) {
            case 'a-here': { const p = await post('position'); if (p.ok) { d.coords = { x: p.x, y: p.y, z: p.z }; rerender(); } return; }
            case 'a-way': return post('goto', d.coords);
            case 'a-spawn': { const p = await post('position'); if (p.ok && d.spawns.length < 20) { d.spawns.push({ x: p.x, y: p.y, z: p.z, w: p.w }); rerender(); } return; }
            case 'a-spawn-del': d.spawns.splice(Number(el.dataset.v), 1); return rerender();
            case 'a-group': d.groups.push({ name: '', grade: 0 }); return rerender();
            case 'a-group-del': d.groups.splice(Number(el.dataset.v), 1); return rerender();
            case 'a-fleet': d.vehicles.push({ model: '', label: '', minGrade: 0, livery: '', extras: '' }); return rerender();
            case 'a-fleet-del': d.vehicles.splice(Number(el.dataset.v), 1); return rerender();
            case 'a-access-add': {
                const r = await server('admin:access:set', { garage: d.id, target: $('#acc-target').value.trim(), role: $('#acc-role').value });
                say(r);
                if (r.ok) { A.access = r.access; rerender(); }
                return;
            }
            case 'a-access-del': {
                const r = await server('admin:access:set', { garage: d.id, target: el.dataset.v });
                say(r);
                if (r.ok) { A.access = r.access; rerender(); }
                return;
            }
            case 'a-save': {
                el.disabled = true;
                const r = await server('admin:garage:save', { garage: fromDraft(d), create: A.isNew });
                say(r);
                if (r.ok) {
                    await reloadOverview();
                    return pickGarage(r.garage.id);
                }
                el.disabled = false;
                return;
            }
            case 'a-delete':
                return openModal(dialog('Delete garage', d.label, '<p style="color:var(--mute)">Vehicles parked here move to the default garage for their type. This cannot be undone from the interface.</p>', 'Delete'), (m) => {
                    m.querySelector('[data-act="modal-ok"]').addEventListener('click', async () => {
                        const r = await server('admin:garage:delete', { id: d.id });
                        say(r);
                        if (r.ok) { closeModal(); A.draft = null; A.sel = null; await reloadOverview(); renderAdmin(); }
                    });
                });
        }
    }

    // Keeps the draft in step with the form without redrawing it on every key press.
    function adminInput(el) {
        if (el.id === 'a-q') { A.q = el.value; $('#a-list').innerHTML = garageList(); return; }
        if (el.id === 'a-vq') { A.vq = el.value; return; }
        if (el.id === 'a-lsearch') { A.logSearch = el.value; return; }
        const d = A.draft;
        if (!d) return;
        if (el.dataset.f) {
            d[el.dataset.f] = el.type === 'checkbox' ? el.checked : el.value;
            if (el.dataset.f === 'blip' && !el.checked) d.blipStyle = null;
        } else if (el.dataset.g !== undefined) {
            d.groups[Number(el.dataset.g)][el.dataset.k] = el.value;
        } else if (el.dataset.v !== undefined && el.dataset.k) {
            d.vehicles[Number(el.dataset.v)][el.dataset.k] = el.value;
        }
    }

    async function adminChange(el) {
        if (el.id === 'a-laction') { A.logAction = el.value; A.logPage = 1; return loadLogs(); }
        adminInput(el);
        if (el.dataset.re) return renderAdmin();
        // Check a fleet spawn name exists as soon as it has been typed.
        if (el.dataset.k === 'model' && el.value.trim()) {
            const r = await post('describe', { model: el.value.trim() });
            el.classList.toggle('bad', !r.ok);
            const row = A.draft && A.draft.vehicles[Number(el.dataset.v)];
            if (r.ok && row && !row.label) {
                row.label = r.name;
                const labelInput = el.parentElement.querySelector('[data-k="label"]');
                if (labelInput) labelInput.value = r.name;
            }
        }
    }

    // =============================================================== wiring

    function closeAll() {
        modal.hidden = true;
        modal.innerHTML = '';
        modalClose = null;
        previewBar.hidden = true;
        toastEl.hidden = true;
        app.hidden = true;
        app.innerHTML = '';
        S = null;
    }

    function open(data) {
        T = data.locale || {};
        UI = data.ui || {};
        if (UI.accent) document.documentElement.style.setProperty('--accent', UI.accent);
        S = data;
        modal.hidden = true;
        previewBar.hidden = true;

        if (data.view === 'admin') {
            // A is kept between openings so you can close the menu, walk to the next spot and carry on.
            if (A.sel && !(S.garages || []).some((g) => g.id === A.sel)) Object.assign(A, { sel: null, draft: null });
            renderAdmin();
            if (A.tab === 'impounds') loadImpounds();
            else if (A.tab === 'logs') loadLogs();
        } else if (data.view === 'impoundForm') {
            renderImpoundForm();
        } else {
            S.vehicles = S.vehicles || [];
            S.fleet = S.fleet || [];
            S.perms = S.perms || {};
            const fleetOnly = S.garage.storage === 'none' || (!S.vehicles.length && S.fleet.length);
            S.filter = { tab: fleetOnly ? 'fleet' : 'owned', status: 'all', cls: null, q: '', sort: 'name' };
            S.selected = null;
            renderGarage();
        }
        app.hidden = false;
    }

    window.addEventListener('message', (e) => {
        const msg = e.data || {};
        if (msg.action === 'open') open(msg.data || {});
        else if (msg.action === 'close') closeAll();
        else if (msg.action === 'prompt') {
            const el = $('#prompt');
            if (msg.key) {
                $('kbd', el).textContent = msg.key;
                $('b', el).textContent = msg.title || '';
                $('small', el).textContent = msg.label || '';
            }
            el.classList.toggle('on', !!msg.key);
        }
    });

    app.addEventListener('click', (e) => {
        const el = e.target.closest('[data-act]');
        if (!el || !S || el.disabled) return;
        const act = el.dataset.act;
        if (act === 'close') return post('close');
        if (S.view === 'admin') return adminClick(act, el);
        if (S.view === 'impoundForm') return impoundClick(act, el);
        return garageClick(act, el);
    });

    app.addEventListener('input', (e) => {
        if (!S) return;
        const el = e.target;
        if (S.view === 'admin') return adminInput(el);
        if (el.id === 'q') { S.filter.q = el.value; patch('grid'); }
    });

    app.addEventListener('change', (e) => {
        if (!S) return;
        const el = e.target;
        if (S.view === 'admin') return adminChange(el);
        if (el.id === 'sort') { S.filter.sort = el.value; patch('grid'); }
    });

    app.addEventListener('keydown', (e) => {
        if (e.key !== 'Enter' || !S || S.view !== 'admin') return;
        if (e.target.id === 'a-vq') searchVehicles();
        if (e.target.id === 'a-lsearch') { A.logPage = 1; loadLogs(); }
    });

    window.addEventListener('keydown', (e) => {
        if (e.key !== 'Escape' || !S) return;
        if (!modal.hidden) return closeModal();
        if (S.previewing) return endPreview();
        post('close');
    });
})();
