(() => {
    const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'RSVX_Billboards';
    const $ = id => document.getElementById(id);
    const h = (tag, attrs, ...kids) => {
        const n = document.createElement(tag);
        if (attrs) for (const k in attrs) {
            if (k === 'class') n.className = attrs[k];
            else if (k.startsWith('on')) n.addEventListener(k.slice(2), attrs[k]);
            else if (attrs[k] !== undefined && attrs[k] !== null && attrs[k] !== false) n.setAttribute(k, attrs[k] === true ? '' : attrs[k]);
        }
        kids.flat().forEach(c => c != null && n.appendChild(typeof c === 'string' || typeof c === 'number' ? document.createTextNode(String(c)) : c));
        return n;
    };
    const clone = o => JSON.parse(JSON.stringify(o));
    const uid = () => Math.random().toString(36).slice(2, 10);
    const round = v => Math.round(v * 100) / 100;

    const S = {
        boards: [], templates: [], presets: [], fonts: [],
        id: null, design: null, meta: null, saved: '',
        layer: null, tab: 'layer', scale: 1, search: '', page: 0, maxSlides: 8,
    };

    const arr = v => Array.isArray(v) ? v : [];
    const blankBg = () => ({ type: 'color', color: '#000000', color2: '#7d00fd', angle: 135, src: '', fit: 'cover' });
    function norm(d) {
        d.layers = arr(d.layers);
        d.extra = arr(d.extra).map(p => ({ background: p.background || blankBg(), layers: arr(p.layers) }));
        d.scroll = Object.assign({ seconds: 8, speed: 1.2, direction: 'up', mode: 'slides', pps: 120 }, d.scroll || {});
        return d;
    }
    function pg() {
        if (S.page > S.design.extra.length) S.page = 0;
        return S.page === 0 ? S.design : S.design.extra[S.page - 1];
    }

    function post(name, data) {
        return fetch(`https://${RES}/${name}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify(data || {}),
        }).then(r => r.json()).catch(() => false);
    }

    let toastTimer;
    function toast(msg, err) {
        const t = $('toast');
        t.textContent = msg;
        t.className = 'toast' + (err ? ' err' : '');
        clearTimeout(toastTimer);
        toastTimer = setTimeout(() => t.classList.add('hidden'), 2600);
    }

    let modalOk = null, modalGen = 0;
    function modal(title, body, okText, onOk, danger) {
        $('modal-title').textContent = title;
        const b = $('modal-body');
        b.innerHTML = '';
        [].concat(body).forEach(n => b.appendChild(typeof n === 'string' ? h('p', null, n) : n));
        $('modal-ok').textContent = okText || 'OK';
        $('modal-ok').className = 'btn solid' + (danger ? ' danger' : '');
        if (danger) $('modal-ok').style.background = 'var(--warn)', $('modal-ok').style.borderColor = 'var(--warn)';
        else $('modal-ok').style.background = '', $('modal-ok').style.borderColor = '';
        modalOk = onOk;
        modalGen++;
        $('modal').classList.remove('hidden');
        const first = b.querySelector('input, select');
        if (first) setTimeout(() => first.focus(), 30);
    }
    function closeModal() { $('modal').classList.add('hidden'); modalOk = null; }
    $('modal-cancel').onclick = closeModal;
    $('modal-ok').onclick = async () => {
        const gen = modalGen;
        if (modalOk && (await modalOk()) === false) return;
        if (gen === modalGen) closeModal();
    };

    const board = () => S.boards.find(b => b.id === S.id);
    const layer = () => S.design && pg().layers.find(l => l.id === S.layer);
    const snapshot = () => JSON.stringify({ d: S.design, m: S.meta });
    const dirty = () => S.id != null && snapshot() !== S.saved;

    let previewTimer;
    function changed(rerender = true) {
        if (rerender) drawStage();
        updateStatus();
        clearTimeout(previewTimer);
        previewTimer = setTimeout(() => { if (S.id != null) post('preview', { id: S.id, design: Object.assign({}, S.design, { pin: S.page }) }); }, 140);
    }

    function updateStatus() {
        const s = $('status');
        if (S.id == null) { s.textContent = ''; s.className = 'status'; return; }
        const d = dirty();
        s.textContent = d ? 'Unsaved changes - previewing live in world' : 'All changes saved';
        s.className = 'status' + (d ? ' dirty' : '');
        $('btn-save').disabled = !d;
        $('btn-revert').disabled = !d;
    }

    function fitDesign(d, w, hgt) {
        const out = norm(clone(d));
        if (d.width === w && d.height === hgt) return out;
        const sx = w / d.width, sy = hgt / d.height, s = Math.min(sx, sy);
        out.width = w; out.height = hgt;
        [out].concat(out.extra).forEach(p => p.layers.forEach(l => { l.x *= sx; l.w *= sx; l.y *= sy; l.h *= sy; if (l.size) l.size *= s; }));
        return out;
    }

    function select(id, keepWorking) {
        const b = S.boards.find(x => x.id === id);
        if (!b) return;
        if (!(keepWorking && S.id === id && S.design)) {
            if (S.id != null && S.id !== id && dirty()) post('revert', { id: S.id });
            S.id = id;
            S.design = norm(clone(b.design));
            S.page = 0;
            S.meta = {
                label: b.label, enabled: b.enabled, lit: b.lit, distance: b.distance,
                texture: b.texture ? clone(b.texture) : null,
                frame: (b.placement && b.placement.frame) || 0,
                glow: !!(b.placement && b.placement.glow),
                wrap: clone(arr(b.placement && b.placement.wrap)),
            };
            S.saved = snapshot();
            S.layer = null;
        }
        drawAll();
    }

    function trySelect(id) {
        if (S.id === id) return;
        if (dirty()) {
            modal('Discard changes?', 'This board has unsaved changes. Switching will throw them away.', 'Discard', () => {
                post('revert', { id: S.id });
                S.saved = snapshot();
                select(id);
            }, true);
            return;
        }
        select(id);
    }

    function drawAll() {
        drawBoards();
        drawTemplates();
        drawStage();
        drawSlides();
        drawPanel();
        updateStatus();
        const b = board();
        $('crumb').innerHTML = '';
        if (b) $('crumb').append('/ ', h('b', null, S.meta.label || b.label));
        const has = !!b;
        document.querySelectorAll('[data-add]').forEach(x => x.disabled = !has);
        $('btn-look').disabled = !has;
        $('btn-save-template').disabled = !has;
        $('empty').classList.toggle('hidden', has);
        $('frame').classList.toggle('hidden', !has);
        $('dims').textContent = has ? `${S.design.width} x ${S.design.height}px` : '';
    }

    function drawBoards() {
        const list = $('board-list');
        list.innerHTML = '';
        $('board-count').textContent = S.boards.length;
        const q = S.search.toLowerCase();
        const rows = S.boards.filter(b => !q || b.label.toLowerCase().includes(q) || String(b.id) === q);
        if (!rows.length) {
            list.appendChild(h('div', { class: 'none' }, S.boards.length ? 'No boards match.' : 'No billboards yet. Use Place billboard to cover one in the world.'));
            return;
        }
        rows.forEach(b => list.appendChild(h('div', { class: 'row' + (b.id === S.id ? ' on' : ''), onclick: () => trySelect(b.id) },
            h('span', { class: 'name' }, b.label),
            h('span', { class: 'meta' }, b.dist != null ? b.dist + 'm' : 'global'),
            h('span', { class: 'sub' },
                h('span', { class: 'tag brand' }, b.mode.toUpperCase()),
                b.enabled ? null : h('span', { class: 'tag off' }, 'OFF'),
                h('span', { class: 'tag' }, '#' + b.id)),
        )));
    }

    function drawTemplates() {
        const list = $('template-list');
        list.innerHTML = '';
        if (!S.templates.length) {
            list.appendChild(h('div', { class: 'none' }, 'Saved designs show here so you can reuse them across boards.'));
            return;
        }
        S.templates.forEach(t => list.appendChild(h('div', {
            class: 'row', onclick: () => {
                if (S.id == null) return toast('Select a board first', true);
                S.design = fitDesign(t.design, S.design.width, S.design.height);
                S.layer = null;
                S.page = 0;
                changed();
                drawSlides();
                drawPanel();
                toast(`Applied "${t.name}"`);
            },
        },
            h('span', { class: 'name' }, t.name),
            h('button', {
                class: 'x', title: 'Delete template', onclick: e => {
                    e.stopPropagation();
                    modal('Delete template', `Delete "${t.name}"? Boards already using it are not affected.`, 'Delete', async () => {
                        const res = await post('deleteTemplate', { id: t.id });
                        if (res) { S.templates = res; drawTemplates(); }
                    }, true);
                },
            }, '✕'),
        )));
    }

    function drawStage() {
        const frame = $('frame');
        frame.innerHTML = '';
        if (!S.design) return;
        const canvas = $('canvas');
        const pad = 40;
        const cw = canvas.clientWidth - pad * 2, ch = canvas.clientHeight - pad * 2;
        const s = Math.max(0.05, Math.min(cw / S.design.width, ch / S.design.height));
        S.scale = s;
        const w = S.design.width * s, hgt = S.design.height * s;
        frame.style.width = w + 'px';
        frame.style.height = hgt + 'px';
        frame.style.left = Math.round((canvas.clientWidth - w) / 2) + 'px';
        frame.style.top = Math.round((canvas.clientHeight - hgt) / 2) + 'px';
        const stage = RSVXRender.render(frame, S.design, S.page);
        stage.style.transform = `scale(${s})`;
        stage.style.setProperty('--line', (1.5 / s) + 'px');
        stage.style.setProperty('--h', (9 / s) + 'px');
        stage.addEventListener('pointerdown', stageDown);
        drawSelection();
    }

    function goPage(i) {
        S.page = i;
        S.layer = null;
        drawSlides();
        drawPanel();
        changed();
    }

    function drawSlides() {
        const el = $('slides');
        el.innerHTML = '';
        if (!S.design) return;
        const n = S.design.extra.length + 1;
        el.appendChild(h('span', { class: 'tool-label' }, 'Slides'));
        for (let i = 0; i < n; i++) {
            el.appendChild(h('button', { class: 'tool' + (i === S.page ? ' on' : ''), title: 'Slide ' + (i + 1), onclick: () => goPage(i) }, i + 1));
        }
        if (n < S.maxSlides) {
            el.appendChild(h('button', {
                class: 'tool', title: 'Add a slide - the board scrolls between them', onclick: () => {
                    S.design.extra.push({ background: clone(pg().background), layers: [] });
                    goPage(S.design.extra.length);
                },
            }, '+'));
        }
    }

    function duplicateSlide() {
        if (S.design.extra.length + 1 >= S.maxSlides) return toast(`Boards can have up to ${S.maxSlides} slides`, true);
        const c = clone({ background: pg().background, layers: pg().layers });
        c.layers.forEach(l => l.id = uid());
        S.design.extra.splice(S.page, 0, c);
        goPage(S.page + 1);
    }

    function deleteSlide() {
        const ex = S.design.extra;
        if (!ex.length) return;
        if (S.page === 0) {
            const first = ex.shift();
            S.design.background = first.background;
            S.design.layers = first.layers;
        } else {
            ex.splice(S.page - 1, 1);
        }
        goPage(Math.min(S.page, ex.length));
    }

    function moveSlide(dir) {
        const all = [{ background: S.design.background, layers: S.design.layers }].concat(S.design.extra);
        const j = S.page + dir;
        if (j < 0 || j >= all.length) return;
        [all[S.page], all[j]] = [all[j], all[S.page]];
        S.design.background = all[0].background;
        S.design.layers = all[0].layers;
        S.design.extra = all.slice(1);
        goPage(j);
    }

    function drawSelection() {
        const stage = $('frame').querySelector('.bb-stage');
        if (!stage) return;
        stage.querySelectorAll('.sel, .guide').forEach(n => n.remove());
        const l = layer();
        if (!l || l.hidden) return;
        const sel = h('div', { class: 'sel' }, ...['nw', 'ne', 'sw', 'se'].map(k => h('i', { 'data-h': k })));
        RSVXRender.place(sel, l);
        sel.style.opacity = 1;
        stage.appendChild(sel);
    }

    function syncNode(l) {
        const n = $('frame').querySelector(`[data-layer="${l.id}"]`);
        if (n) RSVXRender.place(n, l);
        const sel = $('frame').querySelector('.sel');
        if (sel) { RSVXRender.place(sel, l); sel.style.opacity = 1; }
    }

    function guides(list) {
        const stage = $('frame').querySelector('.bb-stage');
        stage.querySelectorAll('.guide').forEach(n => n.remove());
        const t = 1.5 / S.scale;
        list.forEach(g => {
            const n = h('div', { class: 'guide' });
            if (g.x != null) Object.assign(n.style, { left: g.x - t / 2 + 'px', top: 0, width: t + 'px', height: '100%' });
            else Object.assign(n.style, { top: g.y - t / 2 + 'px', left: 0, height: t + 'px', width: '100%' });
            stage.appendChild(n);
        });
    }

    function snapMove(l) {
        const W = S.design.width, H = S.design.height, tol = 8 / S.scale, found = [];
        const xs = [[l.x, 0], [l.x + l.w / 2, W / 2], [l.x + l.w, W]];
        for (const [edge, target] of xs) {
            if (Math.abs(edge - target) < tol) { l.x += target - edge; found.push({ x: target }); break; }
        }
        const ys = [[l.y, 0], [l.y + l.h / 2, H / 2], [l.y + l.h, H]];
        for (const [edge, target] of ys) {
            if (Math.abs(edge - target) < tol) { l.y += target - edge; found.push({ y: target }); break; }
        }
        return found;
    }

    function stageDown(e) {
        if (e.button !== 0) return;
        const handle = e.target.closest('.sel i');
        const node = e.target.closest('.bb-layer');
        if (!handle && !node) {
            S.layer = null;
            drawSelection();
            drawPanel();
            return;
        }
        if (node && !handle) {
            S.layer = node.dataset.layer;
            drawSelection();
            drawPanel();
        }
        const l = layer();
        if (!l) return;
        e.preventDefault();
        const start = { mx: e.clientX, my: e.clientY, x: l.x, y: l.y, w: l.w, h: l.h };
        const mode = handle ? handle.dataset.h : 'move';
        const ratio = start.w / start.h;
        let moved = false;

        const move = ev => {
            const dx = (ev.clientX - start.mx) / S.scale, dy = (ev.clientY - start.my) / S.scale;
            if (!moved && Math.abs(dx) + Math.abs(dy) < 2 / S.scale) return;
            moved = true;
            if (mode === 'move') {
                l.x = start.x + dx; l.y = start.y + dy;
                guides(ev.altKey ? [] : snapMove(l));
            } else {
                let x = start.x, y = start.y, w = start.w, hh = start.h;
                if (mode.includes('e')) w = start.w + dx;
                if (mode.includes('w')) { w = start.w - dx; x = start.x + dx; }
                if (mode.includes('s')) hh = start.h + dy;
                if (mode.includes('n')) { hh = start.h - dy; y = start.y + dy; }
                if (ev.shiftKey) {
                    hh = w / ratio;
                    if (mode.includes('n')) y = start.y + start.h - hh;
                }
                if (w < 4) { if (mode.includes('w')) x -= 4 - w; w = 4; }
                if (hh < 4) { if (mode.includes('n')) y -= 4 - hh; hh = 4; }
                Object.assign(l, { x, y, w, h: hh });
            }
            syncNode(l);
        };
        const up = () => {
            window.removeEventListener('pointermove', move);
            window.removeEventListener('pointerup', up);
            if (!moved) return;
            l.x = round(l.x); l.y = round(l.y); l.w = round(l.w); l.h = round(l.h);
            guides([]);
            changed(true);
            drawPanel();
        };
        window.addEventListener('pointermove', move);
        window.addEventListener('pointerup', up);
    }

    function field(label, input) {
        return h('div', { class: 'field' }, h('label', null, label), input);
    }

    function num(obj, key, opts = {}) {
        const scale = opts.scale || 1;
        const i = h('input', { class: 'input', type: 'number', step: opts.step || 1, min: opts.min, max: opts.max, value: round((obj[key] ?? opts.fallback ?? 0) * scale) });
        i.addEventListener('input', () => {
            let v = parseFloat(i.value);
            if (isNaN(v)) return;
            if (opts.min != null) v = Math.max(opts.min, v);
            if (opts.max != null) v = Math.min(opts.max, v);
            obj[key] = v / scale;
            (opts.onChange || changed)();
        });
        return i;
    }

    function text(obj, key, opts = {}) {
        const i = h(opts.area ? 'textarea' : 'input', { class: 'input', placeholder: opts.placeholder || '', spellcheck: 'false' });
        i.value = obj[key] || '';
        i.addEventListener('input', () => { obj[key] = i.value; (opts.onChange || changed)(); });
        return i;
    }

    function colour(obj, key) {
        const pick = h('input', { type: 'color', value: (obj[key] || '#000000').slice(0, 7) });
        const hex = h('input', { class: 'input', value: obj[key] || '#000000', maxlength: 9 });
        pick.addEventListener('input', () => { obj[key] = pick.value; hex.value = pick.value; changed(); });
        hex.addEventListener('input', () => {
            if (/^#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$/.test(hex.value)) { obj[key] = hex.value; pick.value = hex.value.slice(0, 7); changed(); }
        });
        return h('div', { class: 'colour' }, pick, hex);
    }

    function choice(obj, key, options, opts = {}) {
        const s = h('select', { class: 'input' }, options.map(o => {
            const [v, label] = Array.isArray(o) ? o : [o, o];
            return h('option', { value: v, selected: String(obj[key]) === String(v) }, label);
        }));
        s.addEventListener('change', () => { obj[key] = opts.number ? Number(s.value) : s.value; (opts.onChange || changed)(); });
        return s;
    }

    function seg(obj, key, options, onChange) {
        const wrap = h('div', { class: 'seg' });
        options.forEach(o => wrap.appendChild(h('button', {
            class: obj[key] === o ? 'on' : '', onclick: () => {
                obj[key] = o;
                wrap.querySelectorAll('button').forEach(b => b.classList.toggle('on', b.textContent === o));
                (onChange || changed)();
            },
        }, o)));
        return wrap;
    }

    function check(obj, key, label, onChange) {
        const i = h('input', { type: 'checkbox' });
        i.checked = !!obj[key];
        i.addEventListener('change', () => { obj[key] = i.checked; (onChange || changed)(); });
        return h('label', { class: 'check' }, i, label);
    }

    function group(title, ...kids) {
        return h('div', { class: 'group' }, title ? h('div', { class: 'group-title' }, title) : null, ...kids);
    }

    function drawPanel() {
        document.querySelectorAll('.tabs button').forEach(b => b.classList.toggle('on', b.dataset.tab === S.tab));
        const p = $('panel');
        const top = p.scrollTop;
        p.innerHTML = '';
        if (!S.design) {
            p.appendChild(h('div', { class: 'none' }, 'Nothing selected.'));
            return;
        }
        if (S.tab === 'layer') panelLayers(p);
        else if (S.tab === 'background') panelBackground(p);
        else panelBoard(p);
        p.scrollTop = top;
    }

    function moveLayer(i, dir) {
        const arr = pg().layers, j = i + dir;
        if (j < 0 || j >= arr.length) return;
        [arr[i], arr[j]] = [arr[j], arr[i]];
        changed(); drawPanel();
    }

    function duplicate(l) {
        const c = clone(l);
        c.id = uid(); c.name = l.name + ' copy'; c.x += 20; c.y += 20;
        pg().layers.push(c);
        S.layer = c.id;
        changed(); drawPanel();
    }

    function removeLayer(l) {
        pg().layers = pg().layers.filter(x => x !== l);
        if (S.layer === l.id) S.layer = null;
        changed(); drawPanel();
    }

    function panelLayers(p) {
        const list = h('div', { class: 'layers' });
        const layers = pg().layers;
        if (!layers.length) list.appendChild(h('div', { class: 'none' }, 'No layers. Add text, an image, a video or a shape from the toolbar.'));
        for (let i = layers.length - 1; i >= 0; i--) {
            const l = layers[i];
            list.appendChild(h('div', {
                class: 'lrow' + (l.id === S.layer ? ' on' : '') + (l.hidden ? ' off' : ''),
                onclick: () => { S.layer = l.id; drawSelection(); drawPanel(); },
            },
                h('span', { class: 'kind' }, l.type === 'rect' ? 'shape' : l.type),
                h('span', { class: 'lname' }, l.name || l.type),
                h('span', { class: 'lacts' },
                    h('button', { title: 'Bring forward', onclick: e => { e.stopPropagation(); moveLayer(i, 1); } }, '▲'),
                    h('button', { title: 'Send back', onclick: e => { e.stopPropagation(); moveLayer(i, -1); } }, '▼'),
                    h('button', { title: l.hidden ? 'Show' : 'Hide', onclick: e => { e.stopPropagation(); l.hidden = !l.hidden; changed(); drawPanel(); } }, l.hidden ? '○' : '●'),
                ),
            ));
        }
        p.appendChild(list);

        const l = layer();
        if (!l) return;

        p.appendChild(group('Layer',
            field('Name', text(l, 'name', { onChange: () => { updateStatus(); } })),
            h('div', { class: 'pair' }, field('X', num(l, 'x')), field('Y', num(l, 'y'))),
            h('div', { class: 'pair' }, field('Width', num(l, 'w', { min: 1 })), field('Height', num(l, 'h', { min: 1 }))),
            h('div', { class: 'pair' }, field('Rotation', num(l, 'rotation', { min: -360, max: 360 })), field('Opacity %', num(l, 'opacity', { min: 0, max: 100, scale: 100, fallback: 1 }))),
            h('div', { class: 'pair' },
                field('Animation', choice(l, 'anim', [['none', 'None'], ['pulse', 'Pulse'], ['blink', 'Blink'], ['fade', 'Fade in and out'], ['slide-left', 'Slide across'], ['slide-up', 'Slide up'], ['zoom', 'Zoom'], ['spin', 'Spin'], ['float', 'Float']])),
                field('Loop time (s)', num(l, 'animSpeed', { min: 0.2, max: 60, step: 0.1, fallback: 2 }))),
            h('div', { class: 'pair' },
                h('button', { class: 'btn', onclick: () => { l.x = (S.design.width - l.w) / 2; changed(); drawPanel(); } }, 'Centre X'),
                h('button', { class: 'btn', onclick: () => { l.y = (S.design.height - l.h) / 2; changed(); drawPanel(); } }, 'Centre Y')),
        ));

        if (l.type === 'text') {
            l.scroll = l.scroll || 'none';
            p.appendChild(group('Text',
                field('Content', text(l, 'text', { area: true })),
                field('Font', choice(l, 'font', S.fonts)),
                h('div', { class: 'pair' },
                    field('Size', num(l, 'size', { min: 4, max: 1200 })),
                    field('Weight', choice(l, 'weight', [[300, 'Light'], [400, 'Regular'], [600, 'Semibold'], [700, 'Bold'], [900, 'Black']], { number: true }))),
                field('Colour', colour(l, 'color')),
                field('Align', seg(l, 'align', ['left', 'center', 'right'])),
                field('Vertical', seg(l, 'valign', ['top', 'middle', 'bottom'])),
                h('div', { class: 'pair' },
                    field('Line height', num(l, 'lineHeight', { step: 0.05, min: 0.5, max: 3 })),
                    field('Spacing', num(l, 'letterSpacing', { step: 0.5, min: -20, max: 100 }))),
                h('div', { class: 'checks' }, check(l, 'uppercase', 'Uppercase'), check(l, 'italic', 'Italic'), check(l, 'shadow', 'Shadow')),
                field('Scrolling ticker', seg(l, 'scroll', ['none', 'left', 'right'], () => { changed(); drawPanel(); })),
                l.scroll !== 'none' ? field('Ticker speed (px per second)', num(l, 'scrollSpeed', { min: 10, max: 2000, step: 10, fallback: 120 })) : null,
                h('div', { class: 'pair' }, field('Outline', colour(l, 'strokeColor')), field('Outline px', num(l, 'strokeWidth', { min: 0, max: 40 }))),
            ));
        } else if (l.type === 'image' || l.type === 'video') {
            const ratioBtn = h('button', {
                class: 'btn block', onclick: () => {
                    const src = RSVXRender.safeUrl(l.src);
                    if (!src) return toast('Add a valid https link first', true);
                    if (l.type === 'video') {
                        const v = document.createElement('video');
                        v.onloadedmetadata = () => { l.h = round(l.w * v.videoHeight / v.videoWidth); changed(); drawPanel(); };
                        v.onerror = () => toast('Could not load that video', true);
                        v.src = src;
                    } else {
                        const img = new Image();
                        img.onload = () => { l.h = round(l.w * img.naturalHeight / img.naturalWidth); changed(); drawPanel(); };
                        img.onerror = () => toast('Could not load that image', true);
                        img.src = src;
                    }
                },
            }, 'Match media aspect');
            p.appendChild(group(l.type === 'video' ? 'Video' : 'Image',
                field('Link (https, png / jpg / gif / webp' + (l.type === 'video' ? ' / mp4 / webm' : '') + ')', text(l, 'src', { placeholder: 'https://...' })),
                field('Fit', seg(l, 'fit', ['cover', 'contain', 'fill'])),
                ratioBtn,
                l.type === 'video' ? h('p', { class: 'note' }, 'Videos loop silently. Keep them short and small - every player near the board streams the file.') : null,
            ));
        } else {
            p.appendChild(group('Shape',
                field('Fill', colour(l, 'color')),
                h('div', { class: 'pair' }, field('Border', colour(l, 'borderColor')), field('Border px', num(l, 'borderWidth', { min: 0, max: 200 }))),
            ));
        }

        p.appendChild(group(null, h('div', { class: 'pair' },
            h('button', { class: 'btn', onclick: () => duplicate(l) }, 'Duplicate'),
            h('button', { class: 'btn danger', onclick: () => removeLayer(l) }, 'Delete layer'))));
    }

    function panelBackground(p) {
        const bg = pg().background;
        const kids = [field('Type', seg(bg, 'type', ['color', 'gradient', 'image'], () => { changed(); drawPanel(); }))];
        kids.push(field(bg.type === 'gradient' ? 'From' : 'Colour', colour(bg, 'color')));
        if (bg.type === 'gradient') {
            kids.push(field('To', colour(bg, 'color2')));
            kids.push(field('Angle', num(bg, 'angle', { min: 0, max: 360 })));
        }
        if (bg.type === 'image') {
            kids.push(field('Image link', text(bg, 'src', { placeholder: 'https://...' })));
            kids.push(field('Fit', seg(bg, 'fit', ['cover', 'contain', 'fill'])));
        }
        p.appendChild(group('Background', ...kids));
        p.appendChild(group('Quick start',
            h('p', { class: 'note' }, 'Replace this board\'s design with a single full-size image - the fastest way to drop in finished artwork.'),
            h('button', {
                class: 'btn block', onclick: () => {
                    const input = h('input', { class: 'input', placeholder: 'https://...' });
                    modal('Full board image', [h('p', null, `Paste an image link. Artwork sized ${S.design.width} x ${S.design.height} fits exactly.`), input], 'Use image', () => {
                        const src = RSVXRender.safeUrl(input.value.trim());
                        if (!src) { toast('That needs to be an https link', true); return false; }
                        pg().background = { type: 'color', color: '#000000', color2: '#7d00fd', angle: 135, src: '', fit: 'cover' };
                        pg().layers = [{ id: uid(), type: 'image', name: 'Artwork', x: 0, y: 0, w: S.design.width, h: S.design.height, rotation: 0, opacity: 1, src, fit: 'cover' }];
                        S.layer = null;
                        changed(); drawPanel();
                    });
                },
            }, 'Use one image for the whole board')));
    }

    function panelBoard(p) {
        const b = board();
        const m = S.meta;
        p.appendChild(group('Board',
            field('Name', text(m, 'label', { onChange: () => { updateStatus(); $('crumb').innerHTML = ''; $('crumb').append('/ ', h('b', null, m.label)); } })),
            h('div', { class: 'checks' },
                check(m, 'enabled', 'Enabled', updateStatus),
                b.mode === 'overlay' ? check(m, 'lit', 'Lit at night', updateStatus) : null),
            field('Visible from (metres)', num(m, 'distance', { min: 25, max: 2000, step: 25, onChange: updateStatus })),
        ));

        const n = S.design.extra.length + 1;
        const sc = S.design.scroll;
        const loop = sc.mode === 'continuous';
        p.appendChild(group('Scrolling',
            field('Mode', seg(sc, 'mode', ['slides', 'continuous'], () => {
                if (sc.mode === 'continuous' && !['left', 'right'].includes(sc.direction)) sc.direction = 'left';
                changed(); drawPanel();
            })),
            h('p', { class: 'note' }, loop
                ? 'The whole design moves non-stop and wraps round on itself, in step for every player. Use Look in world to see it moving.'
                : n > 1
                    ? `This board scrolls between ${n} slides, in step for every player. You are editing slide ${S.page + 1}.`
                    : 'Add slides with the + button above the canvas and this board scrolls between them like a real scrolling billboard.'),
            loop ? h('div', { class: 'pair' },
                field('Speed (px per second)', num(sc, 'pps', { min: 10, max: 2000, step: 10, fallback: 120 })),
                field('Direction', choice(sc, 'direction', [['left', 'Left'], ['right', 'Right'], ['up', 'Up'], ['down', 'Down']]))) : null,
            !loop && n > 1 ? h('div', { class: 'pair' },
                field('Show each for (s)', num(sc, 'seconds', { min: 2, max: 600 })),
                field('Scroll time (s)', num(sc, 'speed', { min: 0.2, max: 10, step: 0.1 }))) : null,
            !loop && n > 1 ? field('Direction', choice(sc, 'direction', [['up', 'Scroll up'], ['down', 'Scroll down'], ['left', 'Scroll left'], ['right', 'Scroll right'], ['fade', 'Fade']])) : null,
            h('div', { class: 'stack' },
                h('button', { class: 'btn block', onclick: duplicateSlide }, 'Duplicate this slide'),
                n > 1 ? h('div', { class: 'pair' },
                    h('button', { class: 'btn', onclick: () => moveSlide(-1) }, 'Move earlier'),
                    h('button', { class: 'btn', onclick: () => moveSlide(1) }, 'Move later')) : null,
                n > 1 ? h('button', { class: 'btn danger block', onclick: deleteSlide }, 'Delete this slide') : null),
        ));

        if (b.mode === 'overlay') {
            const pl = b.placement;
            p.appendChild(group('Screen',
                h('p', { class: 'note' }, 'Makes the board read as a screen mounted on the wall.'),
                field('Frame width (metres, 0 for none)', num(m, 'frame', { min: 0, max: 3, step: 0.05, onChange: updateStatus })),
                check(m, 'glow', 'Glow onto surroundings at night', updateStatus),
            ));
            const sections = h('div', { class: 'targets' });
            const drawSections = () => {
                sections.innerHTML = '';
                m.wrap.forEach((s, i) => sections.appendChild(h('div', { class: 'trow' },
                    num(s, 'width', { min: 0.25, max: 60, step: 0.25, onChange: updateStatus }),
                    num(s, 'turn', { min: -170, max: 170, step: 5, onChange: updateStatus }),
                    h('button', { onclick: () => { m.wrap.splice(i, 1); updateStatus(); drawPanel(); } }, '\u2715'))));
            };
            drawSections();
            p.appendChild(group('Wrap round corners',
                h('p', { class: 'note' }, 'Carries the board on round the building from its right-hand edge, as one continuous strip. Each section is a width in metres and a turn in degrees: 90 for an outside corner, -90 for an inside corner. Changes show in the world when you save.'),
                m.wrap.length ? h('div', { class: 'targets' }, h('div', { class: 'trow' }, h('label', { class: 'note' }, 'Width (m)'), h('label', { class: 'note' }, 'Turn (degrees)'))) : null,
                sections,
                h('button', {
                    class: 'btn block', onclick: () => {
                        if (m.wrap.length >= 6) return toast('Boards can have up to 6 extra sections', true);
                        m.wrap.push({ width: pl.width, turn: 90 });
                        updateStatus(); drawPanel();
                    },
                }, 'Add section'),
            ));
            p.appendChild(group('Placement',
                h('p', { class: 'note' }, `${round(pl.width)}m x ${round(pl.height)}m at ${Math.round(pl.x)}, ${Math.round(pl.y)}, ${Math.round(pl.z)}. Moving or resizing keeps the design and rescales it.`),
                h('div', { class: 'stack' },
                    h('button', { class: 'btn block', onclick: () => guardDirty(() => post('reposition', { id: b.id })) }, 'Reposition in world'),
                    h('button', { class: 'btn block', onclick: () => post('teleport', { id: b.id }) }, 'Teleport to board')),
            ));
        } else {
            const t = m.texture;
            const rows = h('div', { class: 'targets' });
            const redraw = () => {
                rows.innerHTML = '';
                t.targets.forEach((pair, i) => {
                    const a = h('input', { class: 'input', value: pair[0], placeholder: 'txd' });
                    const c = h('input', { class: 'input', value: pair[1], placeholder: 'texture' });
                    a.oninput = () => { pair[0] = a.value; updateStatus(); };
                    c.oninput = () => { pair[1] = c.value; updateStatus(); };
                    rows.appendChild(h('div', { class: 'trow' }, a, c, h('button', { onclick: () => { t.targets.splice(i, 1); redraw(); updateStatus(); } }, '✕')));
                });
            };
            redraw();
            p.appendChild(group('Texture replace',
                h('p', { class: 'note' }, 'Swaps these game textures for this design on every client. Names come from OpenIV or CodeWalker (texture dictionary, then texture).'),
                rows,
                h('button', { class: 'btn block', onclick: () => { t.targets.push(['', '']); redraw(); updateStatus(); } }, 'Add texture'),
                b.texture.coords ? h('button', { class: 'btn block', style: 'margin-top:6px', onclick: () => post('teleport', { id: b.id }) }, 'Teleport to board') : null,
            ));
        }

        p.appendChild(group('Design',
            h('div', { class: 'stack' },
                h('button', { class: 'btn block', onclick: saveTemplate }, 'Save design as template'),
                h('button', {
                    class: 'btn block', onclick: () => modal('Apply to every board',
                        `This replaces the design on all ${S.boards.length} boards with this one, rescaled to fit each. It saves straight away.`, 'Apply to all', async () => {
                            const n = await post('applyAll', { design: S.design });
                            if (n === false) return toast('Could not apply design', true);
                            S.saved = snapshot();
                            toast(`Design applied to ${n} boards`);
                            updateStatus();
                        }),
                }, 'Apply design to every board'))));

        p.appendChild(group('Danger',
            h('button', {
                class: 'btn danger block', onclick: () => modal('Delete board', `Delete "${b.label}"? The original billboard shows again for everyone.`, 'Delete', async () => {
                    const ok = await post('delete', { id: b.id });
                    if (!ok) return toast('Could not delete board', true);
                    S.id = null; S.design = null; S.meta = null; S.saved = '';
                    toast('Board deleted');
                }, true),
            }, 'Delete board')));
    }

    function guardDirty(fn) {
        if (!dirty()) return fn();
        modal('Unsaved changes', 'Save your design first? Repositioning reloads the board from the server.', 'Save and continue', async () => {
            if (await save()) fn();
        });
    }

    function saveTemplate() {
        if (!S.design) return;
        const input = h('input', { class: 'input', placeholder: 'Template name', maxlength: 64, value: S.meta.label });
        modal('Save template', input, 'Save', async () => {
            const name = input.value.trim();
            if (!name) return false;
            const res = await post('saveTemplate', { name, design: S.design });
            if (!res) { toast('Could not save template', true); return; }
            S.templates = res;
            drawTemplates();
            toast('Template saved');
        });
    }

    async function save() {
        if (S.id == null || !dirty()) return true;
        const payload = { id: S.id, label: S.meta.label, enabled: S.meta.enabled, lit: S.meta.lit, distance: S.meta.distance, frame: S.meta.frame, glow: S.meta.glow, wrap: S.meta.wrap, texture: S.meta.texture, design: S.design };
        const ok = await post('save', { board: payload });
        if (!ok) { toast('Save failed - check the server console', true); return false; }
        S.saved = snapshot();
        updateStatus();
        toast('Saved - live for everyone');
        return true;
    }

    function addLayer(type) {
        if (!S.design) return;
        const W = S.design.width, H = S.design.height;
        const base = { id: uid(), type, rotation: 0, opacity: 1 };
        let l;
        if (type === 'text') {
            l = { ...base, name: 'Text', x: W * 0.08, y: H * 0.35, w: W * 0.84, h: H * 0.3, text: 'YOUR TEXT HERE', font: S.fonts[0] || 'Bahnschrift', size: Math.round(H * 0.16), color: '#ffffff', weight: 700, italic: false, align: 'center', valign: 'middle', lineHeight: 1.05, letterSpacing: 0, uppercase: false, shadow: false, strokeColor: '#000000', strokeWidth: 0 };
        } else if (type === 'image' || type === 'video') {
            l = { ...base, name: type === 'video' ? 'Video' : 'Image', x: W * 0.25, y: H * 0.2, w: W * 0.5, h: H * 0.6, src: '', fit: 'cover' };
        } else {
            l = { ...base, name: 'Shape', x: W * 0.3, y: H * 0.3, w: W * 0.4, h: H * 0.4, color: '#7d00fd', borderColor: '#000000', borderWidth: 0 };
        }
        ['x', 'y', 'w', 'h'].forEach(k => l[k] = Math.round(l[k]));
        pg().layers.push(l);
        S.layer = l.id;
        S.tab = 'layer';
        changed();
        drawPanel();
    }

    function textureDialog() {
        const presetSel = h('select', { class: 'input' },
            h('option', { value: '' }, 'Custom - enter texture names'),
            S.presets.map(p => h('option', { value: p.key }, p.label)));
        const label = h('input', { class: 'input', placeholder: 'Board name', maxlength: 64 });
        const txd = h('input', { class: 'input', placeholder: 'Texture dictionary e.g. dt1_22_bld2x' });
        const tex = h('input', { class: 'input', placeholder: 'Texture name e.g. dt1_22_cmk_tp02' });
        const w = h('input', { class: 'input', type: 'number', value: 1024 });
        const hh = h('input', { class: 'input', type: 'number', value: 512 });
        const custom = h('div', null, field('Texture dictionary', txd), field('Texture', tex), h('div', { class: 'pair' }, field('Width px', w), field('Height px', hh)));
        presetSel.onchange = () => custom.classList.toggle('hidden', !!presetSel.value);
        modal('New texture board', [
            h('p', null, 'Replaces a vanilla billboard texture directly, so it lights and streams exactly like the original. Use Place billboard instead if you don\'t know the texture names.'),
            field('Preset', presetSel), field('Name', label), custom,
        ], 'Create', async () => {
            const data = presetSel.value
                ? { preset: presetSel.value, label: label.value }
                : { label: label.value, width: Number(w.value), height: Number(hh.value), targets: [[txd.value.trim(), tex.value.trim()]] };
            if (!presetSel.value && (!data.targets[0][0] || !data.targets[0][1])) { toast('Enter both texture names', true); return false; }
            const id = await post('createTexture', data);
            if (!id) { toast('Could not create board', true); return false; }
            if (S.boards.some(b => b.id === id)) select(id);
            else pendingSelect = id;
        });
    }

    function placeDialog() {
        if (dirty()) return guardDirty(placeDialog);
        const label = h('input', { class: 'input', placeholder: 'Optional', maxlength: 64 });
        modal('Place billboard', [
            h('p', null, 'Aim at a billboard or any wall - the side of a building works the same. The outline sticks to the surface - click to lock it, then fine tune with the keys shown on screen and press Enter.'),
            field('Name', label),
        ], 'Start placing', () => { post('placeNew', { label: label.value.trim() }); });
    }

    let pendingSelect = null;

    function close() {
        if (dirty()) {
            modal('Close editor?', 'You have unsaved changes. Closing throws them away and puts the saved design back in the world.', 'Close anyway', () => {
                S.saved = snapshot();
                post('close');
            }, true);
            return;
        }
        post('close');
    }

    window.addEventListener('message', e => {
        const d = e.data || {};
        if (d.action === 'open') {
            S.boards = d.boards || [];
            S.templates = d.templates || [];
            S.presets = d.presets || [];
            S.fonts = d.fonts || ['Bahnschrift'];
            S.maxSlides = d.maxSlides || 8;
            $('app').classList.remove('hidden');
            const target = d.select ?? S.id;
            if (target != null && S.boards.some(b => b.id === target)) {
                select(target, target === S.id && dirty());
            } else {
                S.id = null; S.design = null; S.meta = null;
                drawAll();
            }
        } else if (d.action === 'close') {
            $('app').classList.add('hidden');
            closeModal();
        } else if (d.action === 'boards') {
            S.boards = d.boards || [];
            if (pendingSelect != null && S.boards.some(b => b.id === pendingSelect)) {
                const id = pendingSelect;
                pendingSelect = null;
                select(id);
                return;
            }
            if (S.id != null && !S.boards.some(b => b.id === S.id)) {
                S.id = null; S.design = null; S.meta = null; S.saved = '';
                drawAll();
                return;
            }
            const b = board();
            if (b && !dirty()) select(b.id);
            else { drawBoards(); if (S.tab === 'board') drawPanel(); }
        }
    });

    document.querySelectorAll('[data-add]').forEach(b => b.onclick = () => addLayer(b.dataset.add));
    document.querySelectorAll('.tabs button').forEach(b => b.onclick = () => { S.tab = b.dataset.tab; drawPanel(); });
    $('btn-close').onclick = close;
    $('btn-save').onclick = save;
    $('btn-revert').onclick = () => {
        if (S.id == null) return;
        post('revert', { id: S.id });
        S.saved = '';
        select(S.id);
    };
    $('btn-look').onclick = async () => {
        clearTimeout(previewTimer);
        await post('preview', { id: S.id, design: S.design });
        post('look', { id: S.id });
    };
    $('btn-place').onclick = placeDialog;
    $('btn-texture').onclick = textureDialog;
    $('btn-save-template').onclick = saveTemplate;
    $('board-search').oninput = e => { S.search = e.target.value; drawBoards(); };
    window.addEventListener('resize', () => drawStage());

    window.addEventListener('keydown', e => {
        if ($('app').classList.contains('hidden')) return;
        const typing = /INPUT|TEXTAREA|SELECT/.test(document.activeElement && document.activeElement.tagName);
        if (e.key === 'Escape') {
            e.preventDefault();
            if (!$('modal').classList.contains('hidden')) return closeModal();
            if (typing) return document.activeElement.blur();
            return close();
        }
        if (e.key === 'Enter' && !$('modal').classList.contains('hidden') && document.activeElement.tagName !== 'TEXTAREA') {
            e.preventDefault();
            return $('modal-ok').click();
        }
        if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 's') { e.preventDefault(); return save(); }
        if (typing) return;
        const l = layer();
        if (!l) return;
        if (e.key === 'Delete') { e.preventDefault(); return removeLayer(l); }
        if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'd') { e.preventDefault(); return duplicate(l); }
        const step = e.shiftKey ? 10 : 1;
        const arrows = { ArrowLeft: ['x', -step], ArrowRight: ['x', step], ArrowUp: ['y', -step], ArrowDown: ['y', step] };
        if (arrows[e.key]) {
            e.preventDefault();
            l[arrows[e.key][0]] += arrows[e.key][1];
            syncNode(l);
            changed(false);
            clearTimeout(window.__nudge);
            window.__nudge = setTimeout(drawPanel, 200);
        }
    });
})();
