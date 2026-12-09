const $ = (id) => document.getElementById(id);
let progTimer = null;
let mgRun = false, mgStart = 0, mgSpeed = 1;
// the minigame cursor is animated here (triangle wave 0 -> 1 -> 0), the game only sends the start + the final position
function mgFrame() {
    if (!mgRun) return;
    const phase = ((performance.now() - mgStart) / 1000 * mgSpeed) % 2;
    $('mg-cursor').style.left = ((phase < 1 ? phase : 2 - phase) * 100) + '%';
    requestAnimationFrame(mgFrame);
}
let repTimer = null;
function hideRep() {
    clearTimeout(repTimer);
    const box = $('rep');
    box.style.opacity = 0;
    repTimer = setTimeout(() => box.classList.add('hidden'), 400);
}

window.addEventListener('message', (e) => {
    const d = e.data;
    switch (d.action) {
        case 'adminOpen': $('admin').classList.remove('hidden'); break;
        case 'adminClose': $('admin').classList.add('hidden'); resetArm(); break;
        case 'adminData': A.data = d; if (d.selected == null) A.sel = null; renderAdmin(); break;

        case 'rep': {
            clearTimeout(repTimer);
            const box = $('rep'), arc = $('rep-arc'), C = 263.9;
            $('rep-center').textContent = d.center;
            $('rep-title').textContent = d.title;
            $('rep-level').textContent = d.level;
            $('rep-xp').textContent = (d.levelUp ? 'Level up! ' : '') + (d.to ? d.xp + ' / ' + d.to + ' rep' : d.xp + ' rep (max)');
            box.classList.remove('hidden');
            box.style.opacity = 1;
            arc.style.transition = 'none';
            arc.style.strokeDashoffset = C * (1 - d.fromFrac);
            void arc.getBoundingClientRect();
            arc.style.transition = 'stroke-dashoffset 1s ease';
            arc.style.strokeDashoffset = C * (1 - d.toFrac);
            repTimer = setTimeout(hideRep, 6500);
            break;
        }
        case 'repHide': hideRep(); break;

        case 'mgOpen': {
            const mg = $('mg');
            mg.classList.remove('hidden', 'hit', 'miss');
            $('mg-zone').style.left = (d.zoneStart * 100) + '%';
            $('mg-zone').style.width = (d.zoneW * 100) + '%';
            $('mg-cursor').style.left = '0%';
            mgSpeed = d.speed || 1;
            mgStart = performance.now();
            mgRun = true;
            requestAnimationFrame(mgFrame);
            break;
        }
        case 'mgResult':
            mgRun = false;
            if (d.pos != null) $('mg-cursor').style.left = (d.pos * 100) + '%';   // freeze where the game judged it
            $('mg').classList.add(d.ok ? 'hit' : 'miss');
            break;
        case 'mgClose': mgRun = false; $('mg').classList.add('hidden'); break;

        case 'progress': {
            clearInterval(progTimer);
            $('prog').classList.remove('hidden');
            $('p-label').textContent = d.label;
            const fill = $('p-fill');
            fill.style.transition = 'none';
            fill.style.width = '0%';
            void fill.offsetWidth;
            fill.style.transition = 'width ' + d.duration + 'ms linear';
            fill.style.width = '100%';
            const end = performance.now() + d.duration;
            const tick = () => { $('p-time').textContent = (Math.max(0, end - performance.now()) / 1000).toFixed(1) + 's'; };
            tick();
            progTimer = setInterval(tick, 100);
            break;
        }
        case 'progressStop':
            clearInterval(progTimer);
            $('prog').classList.add('hidden');
            break;
    }
});


/* ---------------- crate editor ---------------- */
const A = { data: null, sel: null, pt: null, style: null, stack: 2 };
const post = (name, body) => fetch('https://' + GetParentResourceName() + '/' + name, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body || {}),
});
const esc = (t) => String(t).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const label = (m) => { const s = (A.data.styles || []).find((x) => x.model === m); return s ? s.label : m; };
const options = (sel) => (A.data.styles || []).map((s) =>
    '<option value="' + esc(s.model) + '"' + (s.model === sel ? ' selected' : '') + '>' + esc(s.label) + '</option>').join('');
const segHtml = (cur, attr) => [1, 2, 3, 4].map((n) =>
    '<button class="' + (n === cur ? 'on' : '') + '" ' + attr + '="' + n + '">' + n + '</button>').join('');

function renderAdmin() {
    const data = A.data;
    if (!data) return;
    if (!A.style && data.styles.length) A.style = data.styles[0].model;
    const sb = $('a-save');
    sb.textContent = data.dirty ? 'Save all (unsaved changes)' : 'All saved';
    sb.style.opacity = data.dirty ? '1' : '0.55';
    const pb = $('pt-save');
    pb.textContent = data.dirty ? 'Save piles (unsaved changes)' : 'Piles saved';
    pb.style.opacity = data.dirty ? '1' : '0.55';
    const pts = data.points || [];
    $('pt-count').textContent = '(' + pts.length + ')';
    if (A.pt != null && !pts.some((p) => p.id === A.pt)) A.pt = null;
    $('pt-list').innerHTML = pts.map((p) => {
        const on = p.id === A.pt;
        let h = '<div class="crate' + (on ? ' sel' : '') + '" data-pid="' + p.id + '">' +
            '<div class="head" data-act="ptpick"><span>Pile ' + p.n + '</span><span class="meta">' + p.dist.toFixed(1) + ' m</span></div>';
        if (on) h += '<div class="detail"><div class="btns"><button data-act="ptgoto">Go there</button>' +
            '<button data-act="ptmove">Move here</button><button class="danger" data-act="ptremove">Remove</button></div></div>';
        return h + '</div>';
    }).join('');
    const rb = $('a-rep');
    rb.textContent = data.repEnabled === false ? 'Rep is OFF (click to enable)' : 'Rep is ON (click to disable)';
    rb.className = data.repEnabled === false ? 'danger' : '';
    const st = $('a-style'), all = $('a-all');
    if (!st.options.length) { st.innerHTML = options(A.style); all.innerHTML = options(A.style); }
    $('a-stack').innerHTML = segHtml(A.stack, 'data-s');
    $('a-count').textContent = '(nearest ' + data.crates.length + ' of ' + data.total + ')';

    if (A.sel != null && !data.crates.some((c) => c.id === A.sel)) A.sel = null;
    $('a-list').innerHTML = data.crates.map((c) => {
        const on = c.id === A.sel;
        let html = '<div class="crate' + (on ? ' sel' : '') + '" data-id="' + c.id + '">' +
            '<div class="head" data-act="pick"><span>' + esc(label(c.model)) + ' \u00d7' + c.stack +
            '</span><span class="meta">' + c.dist.toFixed(1) + ' m</span></div>';
        if (on) {
            html += '<div class="detail"><label>Style <select data-act="style">' + options(c.model) + '</select></label>' +
                '<div class="field">Stack <div class="seg">' + segHtml(c.stack, 'data-cs') + '</div></div>' +
                '<div class="btns"><button data-act="goto">Go there</button><button class="danger" data-act="remove">Remove</button></div></div>';
        }
        return html + '</div>';
    }).join('') || '<div class="hint">No crates yet. Add one above.</div>';
}

$('a-stack').addEventListener('click', (e) => {
    const n = e.target.dataset && e.target.dataset.s;
    if (n) { A.stack = +n; renderAdmin(); }
});
$('a-style').addEventListener('change', (e) => { A.style = e.target.value; });
$('a-rep').addEventListener('click', () => post('adminRep', { enabled: A.data && A.data.repEnabled === false }));
$('a-save').addEventListener('click', () => post('adminSave'));
$('pt-save').addEventListener('click', () => post('adminSave'));
$('pt-add').addEventListener('click', () => post('adminPointAdd'));
$('pt-list').addEventListener('click', (e) => {
    const card = e.target.closest('.crate');
    if (!card) return;
    const id = +card.dataset.pid;
    const act = e.target.dataset && e.target.dataset.act;
    if (act === 'ptgoto') return post('adminPointGoto', { id });
    if (act === 'ptmove') return post('adminPointMove', { id });
    if (act === 'ptremove') return post('adminPointRemove', { id });
    if (e.target.closest('.head')) {
        A.pt = (A.pt === id) ? null : id;
        post('adminPointSelect', { id: A.pt == null ? 0 : A.pt });
        renderAdmin();
    }
});
$('a-add').addEventListener('click', () => post('adminAdd', { model: A.style, stack: A.stack }));
$('a-allgo').addEventListener('click', () => post('adminAll', { model: $('a-all').value }));
$('a-close').addEventListener('click', () => post('adminClose'));

$('a-list').addEventListener('click', (e) => {
    const card = e.target.closest('.crate');
    if (!card) return;
    const id = +card.dataset.id;
    const cs = e.target.dataset && e.target.dataset.cs;
    const act = e.target.dataset && e.target.dataset.act;
    if (cs) return post('adminStack', { id, stack: +cs });
    if (act === 'remove') return post('adminRemove', { id });
    if (act === 'goto') return post('adminGoto', { id });
    if (e.target.closest('.head')) {
        A.sel = (A.sel === id) ? null : id;
        post('adminSelect', { id: A.sel == null ? 0 : A.sel });
        renderAdmin();
    }
});
$('a-list').addEventListener('change', (e) => {
    if (e.target.dataset.act !== 'style') return;
    const card = e.target.closest('.crate');
    post('adminStyle', { id: +card.dataset.id, model: e.target.value });
});

let armTimer = null;
function resetArm() { clearTimeout(armTimer); const b = $('a-reset'); b.classList.remove('armed'); b.textContent = 'Purge all crates'; }
$('a-reset').addEventListener('click', () => {
    const b = $('a-reset');
    if (b.classList.contains('armed')) { resetArm(); return post('adminPurge'); }
    b.classList.add('armed');
    b.textContent = 'Click again to delete ALL crates';
    armTimer = setTimeout(resetArm, 4000);
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape') post('adminClose'); });
