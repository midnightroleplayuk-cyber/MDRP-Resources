const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'RSVX_ShopRobbery';
const $ = (s, el = document) => el.querySelector(s);
const $$ = (s, el = document) => [...el.querySelectorAll(s)];
const list = (v) => (Array.isArray(v) ? v : v && typeof v === 'object' ? Object.values(v) : []);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const BUSY = ['THREATENED', 'INTIMIDATING', 'COMBINATION_REVEALED', 'ROBBERY_ACTIVE'];

function post(name, data = {}) {
  return fetch(`https://${RES}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data) })
    .then((r) => r.json())
    .catch(() => null);
}
const call = (name, ...args) => post('adminCall', { name, args });

function fmtTime(s) {
  s = Math.max(0, Math.floor(s));
  const m = Math.floor(s / 60);
  return m >= 60 ? `${Math.floor(m / 60)}h ${m % 60}m` : `${m}:${String(s % 60).padStart(2, '0')}`;
}
const fmtDate = (t) => (t ? new Date(t * 1000).toLocaleString('en-GB', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' }) : '-');
const fmtVec = (c) => (c ? `${(+c.x).toFixed(2)}, ${(+c.y).toFixed(2)}, ${(+c.z).toFixed(2)}${c.w !== undefined ? ` · ${(+c.w).toFixed(1)}°` : ''}` : 'not set');
const slug = (s) => s.toLowerCase().replace(/[^a-z0-9]+/g, '_').replace(/^_|_$/g, '').slice(0, 48);

/* branding */
function applyBranding(b) {
  if (!b) return;
  document.documentElement.style.setProperty('--accent', b.accent);
  document.documentElement.style.setProperty('--accent-2', b.accent2);
  $('#brandName').textContent = b.name;
  $('#brandSub').textContent = b.subtitle;
  const img = $('#brandLogo');
  img.onerror = () => img.classList.add('hidden');
  img.src = b.logo;
}

/* meter */
const meter = $('#meter');
function updateMeter(d) {
  if (!d.show) return meter.classList.add('hidden');
  meter.classList.remove('hidden');
  meter.classList.toggle('dropping', !d.active);
  $('#meterStatus').textContent = d.status;
  $('#meterPers').textContent = d.personality || '';
  $('#meterPct').textContent = `${Math.round(d.progress)}%`;
  $('#meterFill').style.width = `${d.progress}%`;
  if (d.labels) {
    $('[data-l=title]', meter).textContent = d.labels.title;
    $('#meterHint').textContent = d.labels.hint;
    $('#meterRegs').textContent = d.labels.registers;
    $('#meterCombo').textContent = d.labels.combo;
  }
}

let comboTimer;
function showCombo(codes) {
  meter.classList.add('hidden');
  const many = codes.length > 1;
  $('#comboCodes').innerHTML = codes.map((c) => `<div><b>${esc(c.code)}</b>${many ? `<span>Safe ${c.index}</span>` : ''}</div>`).join('');
  $('#combo').classList.remove('hidden');
  clearTimeout(comboTimer);
  comboTimer = setTimeout(() => $('#combo').classList.add('hidden'), 14000);
}

/* keypad */
const kp = { length: 4, code: '', busy: false };
function kpRender() {
  const d = $('#kpDisplay');
  d.innerHTML = Array.from({ length: kp.length }, (_, i) => `<span class="${i < kp.code.length ? 'f' : ''}">${kp.code[i] ?? '–'}</span>`).join('');
}
function kpOpen(d) {
  Object.assign(kp, { length: d.length, code: '', busy: false });
  const L = d.labels || {};
  $('#kpTitle').textContent = L.title || 'Security safe';
  $('#kpState').textContent = L.locked || 'Locked';
  $('#kpState').classList.remove('ok');
  $('#kpMsg').textContent = L.prompt || 'Enter security combination';
  $('#kpMsg').classList.remove('bad');
  $('#kpAttempts').textContent = `${d.attemptsLeft} attempts left`;
  $('#kpDisplay').className = 'kp-display';
  const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'clear', '0', 'enter'];
  $('#kpGrid').innerHTML = keys
    .map((k) => `<button data-k="${k}" class="${k === 'clear' ? 'fn' : k === 'enter' ? 'fn enter' : ''}">${k === 'clear' ? L.clear || 'Clear' : k === 'enter' ? L.enter || 'Enter' : k}</button>`)
    .join('');
  kpRender();
  $('#keypad').classList.remove('hidden');
}
function kpPress(k) {
  if (kp.busy) return;
  if (k === 'clear') kp.code = '';
  else if (k === 'back') kp.code = kp.code.slice(0, -1);
  else if (k === 'enter') return kpSubmit();
  else if (/^\d$/.test(k) && kp.code.length < kp.length) kp.code += k;
  kpRender();
}
async function kpSubmit() {
  if (kp.code.length !== kp.length) return;
  kp.busy = true;
  const res = await post('keypadSubmit', { code: kp.code });
  const msg = $('#kpMsg');
  const disp = $('#kpDisplay');
  if (res && res.ok) {
    disp.classList.add('good');
    $('#kpState').textContent = 'Unlocked';
    $('#kpState').classList.add('ok');
    msg.textContent = 'Combination accepted';
    msg.classList.remove('bad');
    return;
  }
  disp.classList.remove('shake');
  void disp.offsetWidth;
  disp.classList.add('shake');
  msg.classList.add('bad');
  if (res && res.lockout) msg.textContent = `Safe locked out for ${res.lockout}s`;
  else if (res && res.attemptsLeft !== undefined) {
    msg.textContent = 'Incorrect combination';
    $('#kpAttempts').textContent = `${res.attemptsLeft} attempts left`;
  } else msg.textContent = (res && res.error) || 'Unavailable';
  kp.code = '';
  setTimeout(() => {
    kp.busy = !!(res && res.lockout);
    kpRender();
  }, 350);
}
$('#kpGrid').addEventListener('click', (e) => {
  const b = e.target.closest('button');
  if (b) kpPress(b.dataset.k);
});

/* test hud */
function testHud(d) {
  const el = $('#testHud');
  if (!d.show) return el.classList.add('hidden');
  el.classList.remove('hidden');
  if (d.labels) {
    $('#thTitle').textContent = d.labels.title;
    $('#thHint').textContent = d.labels.hint;
  }
  if (d.state !== undefined) {
    $('#thState').textContent = d.state;
    $('#thRegs').textContent = d.registers;
    $('#thSafes').textContent = d.safes;
    $('#thCodes').textContent = d.codes || '-';
  }
}

/* admin */
const A = { boot: null, summary: null, view: 'dashboard', poll: null, wiz: null, loot: null, testing: false };
const admin = $('#admin');

function toast(msg, err) {
  const t = $('#toast');
  t.textContent = msg;
  t.className = `toast${err ? ' err' : ''}`;
  clearTimeout(t._t);
  t._t = setTimeout(() => t.classList.add('hidden'), 3800);
}

function modal(title, bodyHtml, okLabel = 'Confirm') {
  return new Promise((resolve) => {
    $('#modalTitle').textContent = title;
    $('#modalBody').innerHTML = bodyHtml;
    $('#modalOk').textContent = okLabel;
    $('#modal').classList.remove('hidden');
    const done = (v) => {
      $('#modal').classList.add('hidden');
      $('#modalOk').onclick = $('#modalCancel').onclick = null;
      resolve(v);
    };
    $('#modalOk').onclick = () => {
      const vals = {};
      $$('#modalBody [name]').forEach((i) => (vals[i.name] = i.value));
      done(vals);
    };
    $('#modalCancel').onclick = () => done(null);
  });
}

async function act(promise, okMsg) {
  const r = await promise;
  if (r && r.ok) {
    if (okMsg) toast(okMsg);
    return r;
  }
  toast((r && r.error) || 'Action failed', true);
  return null;
}

function openAdmin(data) {
  A.boot = data;
  A.testing = data.testing;
  $('#itemList').innerHTML = list(data.items).map((i) => `<option value="${esc(i.name)}">${esc(i.label)}</option>`).join('');
  admin.classList.remove('hidden');
  setSummary(data.summary);
  switchView('dashboard');
  clearInterval(A.poll);
  A.poll = setInterval(refreshSummary, 2000);
}

function closeAdmin() {
  clearInterval(A.poll);
  admin.classList.add('hidden');
  $('#modal').classList.add('hidden');
}

async function refreshSummary() {
  if (admin.classList.contains('hidden') || A.view !== 'dashboard') return;
  const r = await call('summary');
  if (r && r.ok) setSummary(r.data);
}

function setSummary(s) {
  A.summary = s;
  $('#emergency').checked = !!s.emergency;
  const ov = s.policeOverride ?? -1;
  if (document.activeElement !== $('#policeOv')) $('#policeOv').value = ov >= 0 ? ov : '';
  $('#policeOvNote').textContent = ov >= 0 ? `All shops need ${ov} police` : 'Each shop uses its own minimum';
  const st = s.stats;
  $('#stats').innerHTML = [
    ['Total shops', st.total, ''],
    ['Active robberies', st.active, 'warn'],
    ['Cooldown', st.cooldown, ''],
    ['Disabled', st.disabled, ''],
    ['Police on duty', s.police, 'accent'],
  ].map(([l, v, c]) => `<div class="stat ${c}"><span class="eyebrow">${l}</span><b>${v}</b></div>`).join('');
  $('#testingNote').textContent = A.testing ? 'A test robbery is running. Use /srtestend or the button in the wizard to stop it.' : '';
  renderLocList();
  const opts = '<option value="">All locations</option>' + list(s.locations).map((l) => `<option value="${esc(l.id)}">${esc(l.label)}</option>`).join('');
  if ($('#histFilter').options.length !== list(s.locations).length + 1) $('#histFilter').innerHTML = opts;
  if ($('#exportSel').options.length !== list(s.locations).length + 1) $('#exportSel').innerHTML = opts;
}

function stateLabel(l) {
  if (BUSY.includes(l.state)) return ['busy', l.state === 'INTIMIDATING' ? `Intimidating ${l.progress}%` : 'Being robbed'];
  if (l.state === 'COOLDOWN') return ['COOLDOWN', `Cooldown ${fmtTime(l.cooldown)}`];
  if (l.state === 'DISABLED') return ['DISABLED', l.enabled ? 'Disabled (emergency)' : 'Disabled'];
  return [l.state, (l.state || '').toLowerCase().replace(/^./, (c) => c.toUpperCase())];
}

function renderLocList() {
  const q = $('#search').value.trim().toLowerCase();
  const f = $('#filter').value;
  const rows = list(A.summary.locations).filter((l) => {
    if (q && !l.label.toLowerCase().includes(q) && !l.id.includes(q)) return false;
    if (f === 'busy') return BUSY.includes(l.state);
    return !f || l.state === f;
  });
  if (!rows.length) {
    $('#locList').innerHTML = `<div class="empty">${list(A.summary.locations).length ? 'No locations match.' : 'No robbery locations yet. Create one to get started.'}</div>`;
    return;
  }
  $('#locList').innerHTML = rows
    .map((l) => {
      const [cls, label] = stateLabel(l);
      const busy = BUSY.includes(l.state);
      return `<div class="loc" data-id="${esc(l.id)}">
        <div><h4>${esc(l.label)}</h4><small>${esc(l.id)} · ${l.registers} till${l.registers === 1 ? '' : 's'} · ${l.safes} safe${l.safes === 1 ? '' : 's'} · ${esc(l.difficulty)} · ${A.summary.policeOverride >= 0 ? `${A.summary.policeOverride} police (override)` : `${l.minPolice} police`}</small>
        ${list(l.participants).length ? `<small> · ${list(l.participants).map(esc).join(', ')}</small>` : ''}</div>
        <span class="badge ${cls}">${esc(label)}</span>
        <label class="switch"><input type="checkbox" data-a="toggle" ${l.enabled ? 'checked' : ''}><span></span><em>${l.enabled ? 'Enabled' : 'Off'}</em></label>
        <div class="actions">
          <button class="sm" data-a="edit">Edit</button>
          <button class="sm" data-a="tp">Teleport</button>
          <button class="sm" data-a="dup">Duplicate</button>
          <button class="sm" data-a="reset">Reset</button>
          ${busy ? '<button class="sm danger" data-a="end">Force end</button>' : ''}
          <button class="sm" data-a="export">Export</button>
          <button class="sm danger" data-a="del">Delete</button>
        </div></div>`;
    })
    .join('');
}

$('#locList').addEventListener('click', async (e) => {
  const el = e.target.closest('[data-a]');
  if (!el) return;
  const id = el.closest('.loc').dataset.id;
  const loc = list(A.summary.locations).find((l) => l.id === id);
  switch (el.dataset.a) {
    case 'toggle':
      await act(call('setEnabled', id, el.checked), el.checked ? 'Location enabled' : 'Location disabled');
      break;
    case 'edit': {
      const r = await act(call('getLocation', id));
      if (r) startWizard(r.data);
      break;
    }
    case 'tp':
      await act(call('teleport', id), 'Teleported');
      break;
    case 'dup': {
      const v = await modal('Duplicate location', `<label class="field"><span>New name</span><input name="label" value="${esc(loc.label)} copy"></label><label class="field"><span>New id</span><input name="id" value="${esc(id)}_copy"></label><p>The copy starts disabled so you can reposition it first.</p>`, 'Duplicate');
      if (v) await act(call('duplicate', id, v.id, v.label), 'Location duplicated');
      break;
    }
    case 'reset':
      if (await modal('Reset location', `<p>Reset <b>${esc(loc.label)}</b> to available? Any active robbery is cancelled and its cooldown cleared.</p>`, 'Reset')) await act(call('reset', id), 'Location reset');
      break;
    case 'end':
      if (await modal('Force-end robbery', `<p>End the robbery at <b>${esc(loc.label)}</b> and start its cooldown?</p>`, 'Force end')) await act(call('forceEnd', id), 'Robbery ended');
      break;
    case 'export': {
      const r = await act(call('export', id));
      if (r) {
        switchView('io');
        $('#exportSel').value = id;
        $('#exportOut').value = r.data;
      }
      break;
    }
    case 'del':
      if (await modal('Delete location', `<p>Permanently delete <b>${esc(loc.label)}</b> with its tills, safes and cooldown? This cannot be undone.</p>`, 'Delete')) await act(call('deleteLocation', id), 'Location deleted');
      break;
  }
  refreshSummary();
});
$('#search').addEventListener('input', renderLocList);
$('#filter').addEventListener('change', renderLocList);
$('#emergency').addEventListener('change', async (e) => {
  const on = e.target.checked;
  const ok = await modal(on ? 'Enable emergency disable' : 'Lift emergency disable', `<p>${on ? 'Every robbery location will be disabled immediately and active robberies force-ended.' : 'Enabled locations will become available again (cooldowns are kept).'}</p>`);
  if (!ok) return (e.target.checked = !on);
  await act(call('emergency', on), on ? 'All robberies disabled' : 'Robberies re-enabled');
  refreshSummary();
});

$('#policeOvSet').addEventListener('click', async () => {
  const v = $('#policeOv').value;
  if (v === '') return toast('Enter a number, or use Clear', true);
  await act(call('policeOverride', +v), `Police requirement set to ${+v} for every shop`);
  refreshSummary();
});
$('#policeOvClear').addEventListener('click', async () => {
  await act(call('policeOverride', null), 'Police override cleared');
  refreshSummary();
});

function switchView(v) {
  A.view = v;
  $$('.view').forEach((el) => el.classList.add('hidden'));
  $(`#view-${v}`).classList.remove('hidden');
  $$('nav button').forEach((b) => b.classList.toggle('active', b.dataset.view === v || (v === 'wizard' && b.dataset.view === 'dashboard')));
  if (v === 'loot') renderLoot();
  if (v === 'history') loadHistory();
  if (v === 'audit') loadAudit();
  if (v === 'dashboard') refreshSummary();
}
$$('nav button').forEach((b) => b.addEventListener('click', () => switchView(b.dataset.view)));
$('#adminClose').addEventListener('click', () => post('adminClose'));

/* wizard */
const STEPS = [
  ['General', 'Name and blip'],
  ['Shopkeeper', 'Ped and position'],
  ['Zone', 'Robbery area'],
  ['Registers', 'Tills'],
  ['Safes', 'Safes and loot'],
  ['Settings', 'Rules'],
  ['Testing', 'Dry run'],
  ['Publish', 'Save'],
];

function blankDef() {
  const d = A.boot.defaults;
  return {
    id: '', label: '', enabled: true, type: 'convenience',
    blip: { enabled: false, sprite: 52, colour: 27, scale: 0.7 },
    ped: { model: 'mp_m_shopkeep_01', coords: null, scenario: '', anim: null },
    zone: { type: 'box', coords: null, size: { x: 12, y: 12, z: 5 }, rotation: 0, radius: 10, points: [], thickness: 4 },
    settings: { ...d, weaponGroups: [] },
    registers: [], safes: [],
  };
}

function startWizard(def) {
  const isNew = !def;
  const base = blankDef();
  def = def ? JSON.parse(JSON.stringify(def)) : base;
  def.zone = { ...base.zone, ...def.zone };
  def.settings = { ...base.settings, ...def.settings, weaponGroups: list(def.settings && def.settings.weaponGroups) };
  def.registers = list(def.registers);
  def.safes = list(def.safes);
  def.zone.points = list(def.zone.points);
  def.ped.anim = def.ped.anim || null;
  A.wiz = { def, isNew, step: 0, idTouched: !isNew };
  $('#wizTitle').textContent = isNew ? 'Create robbery location' : `Edit ${def.label}`;
  $('#wizSub').textContent = isNew ? 'Work through each step. Nothing is saved until you publish.' : `Editing ${def.id}. Changes go live when you publish.`;
  switchView('wizard');
  renderStep();
}
$('#createBtn').addEventListener('click', () => startWizard(null));
$('#wizCancel').addEventListener('click', async () => {
  if (await modal('Leave wizard', '<p>Discard unsaved changes to this location?</p>', 'Discard')) switchView('dashboard');
});

function stepError(i) {
  const d = A.wiz.def;
  if (i === 0) {
    if (!d.label.trim()) return 'Give the location a name.';
    if (!/^[\w-]{1,48}$/.test(d.id)) return 'The id may only use letters, numbers, _ and - (max 48).';
    if (A.wiz.isNew && list(A.summary.locations).some((l) => l.id === d.id)) return 'That id is already used.';
  }
  if (i === 1 && (!d.ped.model || !d.ped.coords)) return 'Choose a model and place the shopkeeper.';
  if (i === 2) {
    const z = d.zone;
    if (z.type === 'poly' ? z.points.length < 3 : !z.coords) return 'Define the robbery zone.';
  }
  if (i === 4 && !d.registers.length && !d.safes.length) return 'Add at least one register or safe.';
  if (i === 5 && +d.settings.intimidationMax < +d.settings.intimidationMin) return 'Maximum intimidation time must be at least the minimum.';
  return '';
}

function renderStep() {
  const w = A.wiz;
  $('#steps').innerHTML = STEPS.map(([t, s], i) => `<li data-i="${i}" class="${i === w.step ? 'cur' : i < w.step ? 'done' : ''}"><b>${i + 1}. ${t}</b>${s}</li>`).join('');
  $('#wizErr').textContent = '';
  $('#wizPrev').disabled = w.step === 0;
  $('#wizNext').textContent = w.step === STEPS.length - 1 ? 'Publish location' : 'Next';
  const body = $('#stepBody');
  body.innerHTML = '';
  [stepGeneral, stepPed, stepZone, stepRegisters, stepSafes, stepSettings, stepTest, stepPublish][w.step](body, w.def);
}

$('#steps').addEventListener('click', (e) => {
  const li = e.target.closest('li');
  if (!li) return;
  const to = +li.dataset.i;
  for (let i = 0; i < to; i++) {
    const err = stepError(i);
    if (err) {
      A.wiz.step = i;
      renderStep();
      $('#wizErr').textContent = err;
      return;
    }
  }
  A.wiz.step = to;
  renderStep();
});
$('#wizPrev').addEventListener('click', () => {
  if (A.wiz.step > 0) {
    A.wiz.step--;
    renderStep();
  }
});
$('#wizNext').addEventListener('click', async () => {
  const err = stepError(A.wiz.step);
  if (err) return ($('#wizErr').textContent = err);
  if (A.wiz.step < STEPS.length - 1) {
    A.wiz.step++;
    return renderStep();
  }
  for (let i = 0; i < STEPS.length; i++) {
    const e2 = stepError(i);
    if (e2) {
      A.wiz.step = i;
      renderStep();
      return ($('#wizErr').textContent = e2);
    }
  }
  const r = await call('saveLocation', A.wiz.def, A.wiz.isNew);
  if (r && r.ok) {
    toast('Location published and live');
    switchView('dashboard');
  } else $('#wizErr').textContent = (r && r.error) || 'Publish failed';
});

function bind(el, obj, key, cast) {
  const ev = el.type === 'checkbox' ? 'change' : 'input';
  el.addEventListener(ev, () => {
    obj[key] = el.type === 'checkbox' ? el.checked : cast ? cast(el.value) : el.value;
  });
}
function h(html) {
  const t = document.createElement('template');
  t.innerHTML = html.trim();
  return t.content.firstElementChild;
}
const field = (label, input) => `<label class="field"><span>${label}</span>${input}</label>`;
const num = (v) => (v === '' ? '' : +v);

async function place(kind, model, heading) {
  return post('place', { kind, model, heading });
}

function stepGeneral(body, d) {
  const el = h(`<div class="grid2">
    ${field('Shop name', `<input id="gLabel" value="${esc(d.label)}" maxlength="100" placeholder="Sandy Shores Convenience Store">`)}
    ${field('Unique id', `<input id="gId" value="${esc(d.id)}" ${A.wiz.isNew ? '' : 'disabled'} maxlength="48">`)}
    ${field('Location type', `<select id="gType">${['convenience', 'liquor', 'supermarket', 'petrol', 'pharmacy', 'custom'].map((t) => `<option ${d.type === t ? 'selected' : ''}>${t}</option>`).join('')}</select>`)}
    <div class="field"><span class="eyebrow">Status</span><label class="switch"><input type="checkbox" id="gEnabled" ${d.enabled ? 'checked' : ''}><span></span><em>Enabled on publish</em></label></div>
  </div>`);
  body.appendChild(el);
  const blip = h(`<div class="card"><h3>Map blip</h3><div class="grid4">
    <div class="field"><span class="eyebrow">Show</span><label class="switch"><input type="checkbox" id="bOn" ${d.blip.enabled ? 'checked' : ''}><span></span><em>Visible blip</em></label></div>
    ${field('Sprite', `<input id="bSprite" type="number" value="${d.blip.sprite}">`)}
    ${field('Colour', `<input id="bColour" type="number" value="${d.blip.colour}">`)}
    ${field('Scale', `<input id="bScale" type="number" step="0.1" value="${d.blip.scale}">`)}
  </div></div>`);
  body.appendChild(blip);
  const lab = $('#gLabel'), id = $('#gId');
  lab.addEventListener('input', () => {
    d.label = lab.value;
    if (!A.wiz.idTouched) id.value = d.id = slug(lab.value);
  });
  id.addEventListener('input', () => {
    A.wiz.idTouched = true;
    d.id = id.value.trim();
  });
  bind($('#gType'), d, 'type');
  bind($('#gEnabled'), d, 'enabled');
  bind($('#bOn'), d.blip, 'enabled');
  bind($('#bSprite'), d.blip, 'sprite', num);
  bind($('#bColour'), d.blip, 'colour', num);
  bind($('#bScale'), d.blip, 'scale', num);
}

function stepPed(body, d) {
  const animMode = d.ped.anim ? 'anim' : 'scenario';
  body.appendChild(h(`<div class="grid2">
    ${field('Ped model', `<div class="row"><input id="pModel" value="${esc(d.ped.model)}"><button id="pCheck">Check</button></div>`)}
    <div class="field"><span class="eyebrow">Position</span><div class="row"><span class="coords ${d.ped.coords ? 'set' : ''}" id="pCoords">${fmtVec(d.ped.coords)}</span></div></div>
  </div>`));
  body.appendChild(h(`<div class="row">
    <button class="primary" id="pPlace">Place with preview</button>
    <button id="pPick">Select existing shopkeeper</button>
    <button id="pHere">Use my position</button>
    <button id="pPreview">Preview in world</button>
  </div>`));
  body.appendChild(h(`<div class="grid2">
    ${field('Heading', `<input id="pHeading" type="number" step="0.5" value="${d.ped.coords ? d.ped.coords.w : 0}">`)}
    ${field('Idle behaviour', `<select id="pMode"><option value="scenario" ${animMode === 'scenario' ? 'selected' : ''}>Scenario</option><option value="anim" ${animMode === 'anim' ? 'selected' : ''}>Animation</option></select>`)}
  </div>`));
  const extra = h('<div class="grid2"></div>');
  body.appendChild(extra);
  body.appendChild(h('<div class="callout">Tip: if the shop already has a clerk, use <b>Select existing shopkeeper</b> and aim at them; their model and spot are copied and the original is hidden in game. Otherwise stand behind the counter and use <b>Place with preview</b>. Scroll rotates the shopkeeper, PgUp/PgDn adjusts height, E confirms.</div>'));
  const drawExtra = () => {
    if ($('#pMode').value === 'anim') {
      d.ped.scenario = '';
      d.ped.anim = d.ped.anim || { dict: '', clip: '' };
      extra.innerHTML = field('Animation dictionary', `<input id="pDict" value="${esc(d.ped.anim.dict)}" placeholder="anim@amb@business@bgen@bgen_no_work@">`) + field('Animation clip', `<input id="pClip" value="${esc(d.ped.anim.clip)}" placeholder="stand_phone_phoneputdown_idle_nowork">`);
      bind($('#pDict'), d.ped.anim, 'dict');
      bind($('#pClip'), d.ped.anim, 'clip');
    } else {
      d.ped.anim = null;
      extra.innerHTML = field('Scenario', `<input id="pScenario" value="${esc(d.ped.scenario || '')}" placeholder="WORLD_HUMAN_STAND_IMPATIENT (blank for none)">`);
      bind($('#pScenario'), d.ped, 'scenario');
    }
  };
  drawExtra();
  $('#pMode').addEventListener('change', drawExtra);
  bind($('#pModel'), d.ped, 'model');
  const setCoords = (c) => {
    d.ped.coords = c;
    $('#pCoords').textContent = fmtVec(c);
    $('#pCoords').classList.add('set');
    $('#pHeading').value = c.w;
  };
  $('#pHeading').addEventListener('input', (e) => d.ped.coords && (d.ped.coords.w = +e.target.value));
  $('#pCheck').addEventListener('click', async () => toast((await post('validModel', { model: d.ped.model })) ? 'Model found' : 'Model not found in game files', false));
  $('#pPlace').addEventListener('click', async () => {
    if (!(await post('validModel', { model: d.ped.model }))) return toast('Model not found in game files', true);
    const r = await place('ped', d.ped.model, d.ped.coords ? d.ped.coords.w : undefined);
    if (r && r.coords) setCoords(r.coords);
  });
  $('#pHere').addEventListener('click', async () => {
    const c = await post('myPosition');
    if (c) setCoords(c);
  });
  $('#pPick').addEventListener('click', async () => {
    const r = await place('pedEntity');
    if (!r || !r.coords) return;
    d.ped.model = String(r.model);
    $('#pModel').value = d.ped.model;
    setCoords(r.coords);
    toast('Shopkeeper copied. The original clerk is hidden while the robbery ped is there.');
  });
  $('#pPreview').addEventListener('click', () => post('previewLocation', { def: d }));
}

function stepZone(body, d) {
  const z = d.zone;
  body.appendChild(h(`<div class="tabs" id="zTabs">${['box', 'sphere', 'poly'].map((t) => `<button data-t="${t}" class="${z.type === t ? 'on' : ''}">${t === 'poly' ? 'Polygon' : t[0].toUpperCase() + t.slice(1)}</button>`).join('')}</div>`));
  const inner = h('<div style="display:grid;gap:12px"></div>');
  body.appendChild(inner);
  body.appendChild(h('<div class="callout">The zone decides who counts as inside the shop. The shopkeeper, tills and safes should all sit inside it. Use <b>Preview in game</b> and walk the edges to check.</div>'));
  const draw = () => {
    $$('#zTabs button').forEach((b) => b.classList.toggle('on', b.dataset.t === z.type));
    let html = '';
    if (z.type === 'box' || z.type === 'sphere') {
      html += `<div class="row"><span class="eyebrow">Centre</span><span class="coords ${z.coords ? 'set' : ''}" id="zC">${fmtVec(z.coords)}</span><button id="zHere">Use my position</button><button id="zAim">Pick with crosshair</button>${d.ped.coords ? '<button id="zPed">Centre on shopkeeper</button>' : ''}</div>`;
    }
    if (z.type === 'box') {
      html += `<div class="grid4">${field('Length (x)', `<input type="number" step="0.5" id="zX" value="${z.size.x}">`)}${field('Width (y)', `<input type="number" step="0.5" id="zY" value="${z.size.y}">`)}${field('Height (z)', `<input type="number" step="0.5" id="zZ" value="${z.size.z}">`)}${field('Rotation', `<input type="number" step="1" id="zR" value="${z.rotation}">`)}</div>`;
    } else if (z.type === 'sphere') {
      html += `<div class="grid4">${field('Radius', `<input type="number" step="0.5" id="zRad" value="${z.radius}">`)}</div>`;
    } else {
      html += `<div class="row"><span class="eyebrow">Points</span><span class="coords ${z.points.length >= 3 ? 'set' : ''}">${z.points.length} placed</span><button id="zPoly">${z.points.length ? 'Redraw polygon' : 'Draw polygon'}</button></div>
      <div class="grid4">${field('Thickness', `<input type="number" step="0.5" id="zT" value="${z.thickness}">`)}</div>`;
    }
    html += '<div class="row"><button class="primary" id="zPrev">Preview in game</button></div>';
    inner.innerHTML = html;
    const setC = (c) => {
      z.coords = { x: c.x, y: c.y, z: c.z };
      draw();
    };
    $('#zHere') && $('#zHere').addEventListener('click', async () => { const c = await post('myPosition'); if (c) setC(c); });
    $('#zAim') && $('#zAim').addEventListener('click', async () => { const r = await place('point'); if (r && r.coords) setC(r.coords); });
    $('#zPed') && $('#zPed').addEventListener('click', () => setC(d.ped.coords));
    $('#zX') && bind($('#zX'), z.size, 'x', num);
    $('#zY') && bind($('#zY'), z.size, 'y', num);
    $('#zZ') && bind($('#zZ'), z.size, 'z', num);
    $('#zR') && bind($('#zR'), z, 'rotation', num);
    $('#zRad') && bind($('#zRad'), z, 'radius', num);
    $('#zT') && bind($('#zT'), z, 'thickness', num);
    $('#zPoly') && $('#zPoly').addEventListener('click', async () => { const pts = await place('poly'); if (pts) { z.points = list(pts); draw(); } });
    $('#zPrev').addEventListener('click', () => {
      if (z.type === 'poly' ? z.points.length < 3 : !z.coords) return toast('Define the zone first', true);
      post('previewZone', { zone: z });
    });
  };
  $('#zTabs').addEventListener('click', (e) => {
    const b = e.target.closest('button');
    if (b) { z.type = b.dataset.t; draw(); }
  });
  draw();
}

const lootOptions = (sel) => list(A.boot.loot).map((l) => `<option value="${esc(l.name)}" ${l.name === sel ? 'selected' : ''}>${esc(l.label)}</option>`).join('');

function pointList(body, d, key) {
  const isReg = key === 'registers';
  const arr = d[key];
  const defModel = isReg ? 'prop_till_01' : 'p_v_43_safe_s';
  const wrap = h('<div style="display:grid;gap:12px"></div>');
  body.appendChild(wrap);
  const draw = () => {
    wrap.innerHTML = `<div class="row">
      <button class="primary" data-add="entity">Target existing prop</button>
      <button data-add="prop">Spawn custom prop</button>
      <button data-add="here">Use my position</button>
      <input id="newModel" value="${defModel}" style="width:220px" title="Model for spawned props">
    </div>
    <div class="items">${arr.length ? arr.map((it, i) => `<div class="item ${isReg ? 'reg' : 'safe'}" data-i="${i}">
      <span class="idx">${i + 1}</span>
      <div class="field"><span class="eyebrow">Position</span><span class="coords set">${fmtVec(it.coords)}</span></div>
      ${field('Model', `<input data-k="model" value="${esc(it.model || '')}">`)}
      <label class="check" title="Spawn this prop (off if it already exists in the map)"><input type="checkbox" data-k="spawn" ${it.spawn ? 'checked' : ''}> Spawn</label>
      ${field('Loot table', `<select data-k="lootTable">${lootOptions(it.lootTable)}</select>`)}
      ${isReg ? field('Duration (s)', `<input type="number" data-k="duration" value="${(it.duration || A.boot.registerDuration) / 1000}">`) : field('Code length', `<select data-k="comboLength">${[4, 5, 6].map((n) => `<option ${+it.comboLength === n ? 'selected' : ''}>${n}</option>`).join('')}</select>`)}
      <div class="row"><button class="sm" data-move>Move</button><button class="sm danger" data-del>Remove</button></div>
    </div>`).join('') : `<div class="empty">No ${isReg ? 'registers' : 'safes'} yet.</div>`}</div>`;
    $$('.item', wrap).forEach((row) => {
      const it = arr[+row.dataset.i];
      $$('[data-k]', row).forEach((inp) => {
        const k = inp.dataset.k;
        bind(inp, it, k, k === 'duration' ? (v) => Math.round(+v * 1000) : k === 'comboLength' ? (v) => +v : null);
      });
      $('[data-del]', row).addEventListener('click', () => { arr.splice(+row.dataset.i, 1); draw(); });
      $('[data-move]', row).addEventListener('click', async () => {
        const r = await place(it.spawn ? 'prop' : 'point', it.model, it.coords.w);
        if (r && r.coords) { it.coords = r.coords; draw(); }
      });
    });
  };
  wrap.addEventListener('click', async (e) => {
    const b = e.target.closest('[data-add]');
    if (!b) return;
    const model = $('#newModel', wrap).value.trim() || defModel;
    let r;
    if (b.dataset.add === 'here') {
      const c = await post('myPosition');
      r = c && { coords: c, model };
    } else {
      if (b.dataset.add === 'prop' && !(await post('validModel', { model }))) return toast('Model not found in game files', true);
      r = await place(b.dataset.add, model);
    }
    if (!r || !r.coords) return;
    const base = { coords: r.coords, model: r.model || model, spawn: b.dataset.add === 'prop', lootTable: isReg ? 'register_default' : 'safe_default' };
    arr.push(isReg ? { ...base, duration: A.boot.registerDuration } : { ...base, comboLength: A.boot.safeLength });
    draw();
  });
  draw();
}

function stepRegisters(body, d) {
  body.appendChild(h('<div class="callout">Registers stay locked until the shopkeeper gives up the combination. <b>Target existing prop</b> works with map tills in default shops and MLOs; <b>Spawn custom prop</b> places a new one.</div>'));
  pointList(body, d, 'registers');
}

function stepSafes(body, d) {
  body.appendChild(h('<div class="callout">Each robbery generates a fresh combination per safe on the server. Wrong codes count towards a temporary lockout.</div>'));
  pointList(body, d, 'safes');
}

function stepSettings(body, d) {
  const s = d.settings;
  const opt = (arr, sel) => list(arr).map((o) => `<option value="${o.key}" ${o.key === sel ? 'selected' : ''}>${esc(o.label)}</option>`).join('');
  body.appendChild(h(`<div class="card"><h3>Robbery</h3><div class="grid4">
    ${field('Difficulty', `<select data-s="difficulty">${opt(A.boot.difficulties, s.difficulty)}</select>`)}
    ${field('Shopkeeper personality', `<select data-s="personality"><option value="random">Random each robbery</option>${opt(A.boot.personalities, s.personality)}</select>`)}
    ${field('Cooldown (minutes)', `<input type="number" data-s="cooldown" data-m="60" value="${s.cooldown / 60}">`)}
    ${field('Robbery time limit (minutes)', `<input type="number" data-s="robberyDuration" data-m="60" value="${s.robberyDuration / 60}">`)}
  </div></div>`));
  body.appendChild(h(`<div class="card"><h3>Intimidation</h3><div class="grid4">
    ${field('Minimum time (s)', `<input type="number" data-s="intimidationMin" value="${s.intimidationMin}">`)}
    ${field('Maximum time (s)', `<input type="number" data-s="intimidationMax" value="${s.intimidationMax}">`)}
    ${field('Gain per second (%)', `<input type="number" step="0.5" data-s="intimidationSpeed" value="${s.intimidationSpeed}">`)}
    ${field('Decay per second (%)', `<input type="number" step="0.5" data-s="intimidationDecay" value="${s.intimidationDecay}">`)}
  </div><div class="row" style="margin-top:12px"><label class="check"><input type="checkbox" data-s="requireLos" ${s.requireLos ? 'checked' : ''}> Require line of sight to the shopkeeper</label></div></div>`));
  body.appendChild(h(`<div class="card"><h3>Police and dispatch</h3><div class="grid4">
    ${field('Minimum police on duty', `<input type="number" data-s="minPolice" value="${s.minPolice}">`)}
    ${field('Alert chance (%)', `<input type="number" data-s="dispatchChance" value="${s.dispatchChance}">`)}
    ${field('Alert delay (s)', `<input type="number" data-s="dispatchDelay" value="${s.dispatchDelay}">`)}
    <div class="field"><span class="eyebrow">Silent alarm</span><label class="switch"><input type="checkbox" data-s="silentAlarm" ${s.silentAlarm ? 'checked' : ''}><span></span><em>Delay alert</em></label></div>
  </div></div>`));
  body.appendChild(h(`<div class="card"><h3>Allowed weapons</h3><p class="muted" style="margin-bottom:10px">Leave all unticked to use the server-wide defaults from config.lua.</p>
    <div class="chips">${list(A.boot.weaponGroups).map((g) => `<label><input type="checkbox" data-g="${g}" ${s.weaponGroups.includes(g) ? 'checked' : ''}>${g.replace('GROUP_', '').toLowerCase()}</label>`).join('')}</div></div>`));
  $$('[data-s]', body).forEach((el) => {
    const k = el.dataset.s;
    const m = +el.dataset.m || 1;
    bind(el, s, k, el.tagName === 'SELECT' ? null : (v) => (v === '' ? '' : +v * m));
  });
  $$('[data-g]', body).forEach((el) =>
    el.addEventListener('change', () => {
      s.weaponGroups = $$('[data-g]', body).filter((x) => x.checked).map((x) => x.dataset.g);
    })
  );
}

function stepTest(body, d) {
  body.appendChild(h(`<div class="callout">A test robbery runs the full sequence at this location using your current draft: intimidation, combination, tills and safes.
    <b>No rewards are paid, no dispatch alerts are sent and no real cooldown starts.</b> Only you can interact with the test. The panel closes while it runs; type <b>/srtestend</b> to stop early.</div>`));
  body.appendChild(h(`<div class="row">
    <button class="primary" id="tStart">Start test robbery</button>
    <button id="tEnd" ${A.testing ? '' : 'disabled'}>End running test</button>
    <button id="tPrev">Preview props and NPC</button>
  </div>`));
  $('#tStart').addEventListener('click', async () => {
    for (let i = 0; i < 6; i++) {
      const e = stepError(i);
      if (e) return toast(`Step ${i + 1}: ${e}`, true);
    }
    const r = await call('startTest', d);
    if (!(r && r.ok)) return toast((r && r.error) || 'Could not start test', true);
    A.testing = true;
  });
  $('#tEnd').addEventListener('click', async () => {
    if (await act(call('endTest'), 'Test ended')) { A.testing = false; renderStep(); }
  });
  $('#tPrev').addEventListener('click', () => post('previewLocation', { def: d }));
}

function stepPublish(body, d) {
  const s = d.settings;
  const z = d.zone;
  body.appendChild(h(`<div class="card"><h3>Summary</h3><dl class="summary">
    <dt>Name</dt><dd>${esc(d.label)} <span class="muted">(${esc(d.id)})</span></dd>
    <dt>Type</dt><dd>${esc(d.type)} · ${d.enabled ? 'enabled' : 'disabled'} · blip ${d.blip.enabled ? 'on' : 'off'}</dd>
    <dt>Shopkeeper</dt><dd>${esc(d.ped.model)} at <span class="coords set">${fmtVec(d.ped.coords)}</span></dd>
    <dt>Zone</dt><dd>${z.type === 'poly' ? `polygon, ${z.points.length} points` : z.type === 'box' ? `box ${z.size.x} × ${z.size.y} × ${z.size.z}` : `sphere r${z.radius}`}</dd>
    <dt>Registers / safes</dt><dd>${d.registers.length} / ${d.safes.length}</dd>
    <dt>Difficulty</dt><dd>${esc(s.difficulty)} · personality ${esc(s.personality)}</dd>
    <dt>Intimidation</dt><dd>${s.intimidationMin}-${s.intimidationMax}s · ${s.intimidationSpeed}%/s gain · ${s.intimidationDecay}%/s decay</dd>
    <dt>Police</dt><dd>${s.minPolice} required · ${s.dispatchChance}% alert after ${s.dispatchDelay}s</dd>
    <dt>Cooldown</dt><dd>${fmtTime(s.cooldown)} · time limit ${fmtTime(s.robberyDuration)}</dd>
  </dl></div>`));
  body.appendChild(h('<div class="callout">Publishing saves to the database and makes the location live straight away. No restart needed.</div>'));
}

/* loot */
function renderLoot() {
  const tables = list(A.boot.loot);
  if (!A.loot && tables.length) A.loot = JSON.parse(JSON.stringify(tables[0]));
  $('#lootList').innerHTML = tables.map((l) => `<button data-n="${esc(l.name)}" class="${A.loot && A.loot.name === l.name ? 'on' : ''}">${esc(l.label)}<small>${esc(l.name)}</small></button>`).join('');
  renderLootEdit();
}
$('#lootList').addEventListener('click', (e) => {
  const b = e.target.closest('button');
  if (!b) return;
  A.loot = JSON.parse(JSON.stringify(list(A.boot.loot).find((l) => l.name === b.dataset.n)));
  renderLoot();
});
$('#lootNew').addEventListener('click', () => {
  A.loot = { name: '', label: '', data: { type: 'cash', cashMin: 100, cashMax: 500, items: [], rare: [] }, isNew: true };
  renderLoot();
});

function renderLootEdit() {
  const el = $('#lootEdit');
  const l = A.loot;
  if (!l) return (el.innerHTML = '<div class="empty">Select a loot table.</div>');
  const d = l.data;
  d.items = list(d.items);
  d.rare = list(d.rare);
  const rows = (key) => d[key].map((it, i) => `<div class="lrow" data-key="${key}" data-i="${i}">
      <input list="itemList" data-f="name" value="${esc(it.name)}" placeholder="item name">
      <input type="number" data-f="min" value="${it.min}" title="Minimum quantity">
      <input type="number" data-f="max" value="${it.max}" title="Maximum quantity">
      <input type="number" data-f="chance" value="${it.chance}" title="Drop chance %">
      <button class="sm danger" data-rm>Remove</button></div>`).join('');
  el.innerHTML = `<div class="card"><div class="grid4">
      ${field('Id', `<input id="lName" value="${esc(l.name)}" ${l.isNew ? '' : 'disabled'}>`)}
      ${field('Label', `<input id="lLabel" value="${esc(l.label)}">`)}
      ${field('Reward type', `<select id="lType">${['cash', 'item', 'mixed'].map((t) => `<option ${d.type === t ? 'selected' : ''}>${t}</option>`).join('')}</select>`)}
      <div></div>
      ${field('Minimum cash', `<input type="number" id="lMin" value="${d.cashMin}">`)}
      ${field('Maximum cash', `<input type="number" id="lMax" value="${d.cashMax}">`)}
    </div></div>
    <div class="card"><h3>Items</h3><div class="lrow lhead"><span>Item</span><span>Min</span><span>Max</span><span>Chance %</span><span></span></div>${rows('items')}<button class="sm" data-addrow="items" style="margin-top:6px">Add item</button></div>
    <div class="card"><h3>Rare loot</h3><p class="muted" style="margin-bottom:8px">Rolled on top of the normal reward, whatever the reward type.</p><div class="lrow lhead"><span>Item</span><span>Min</span><span>Max</span><span>Chance %</span><span></span></div>${rows('rare')}<button class="sm" data-addrow="rare" style="margin-top:6px">Add rare item</button></div>
    <div class="row end">${l.isNew ? '' : '<button class="danger" id="lDel">Delete</button>'}<button class="primary" id="lSave">Save loot table</button></div>`;
  bind($('#lName'), l, 'name');
  bind($('#lLabel'), l, 'label');
  bind($('#lType'), d, 'type');
  bind($('#lMin'), d, 'cashMin', num);
  bind($('#lMax'), d, 'cashMax', num);
  $$('.lrow[data-key]', el).forEach((row) => {
    const it = d[row.dataset.key][+row.dataset.i];
    $$('[data-f]', row).forEach((inp) => bind(inp, it, inp.dataset.f, inp.dataset.f === 'name' ? null : num));
    $('[data-rm]', row).addEventListener('click', () => { d[row.dataset.key].splice(+row.dataset.i, 1); renderLootEdit(); });
  });
  $$('[data-addrow]', el).forEach((b) => b.addEventListener('click', () => { d[b.dataset.addrow].push({ name: '', min: 1, max: 1, chance: 25 }); renderLootEdit(); }));
  $('#lSave').addEventListener('click', async () => {
    const r = await act(call('saveLoot', l.name, l.label, d), 'Loot table saved');
    if (!r) return;
    const existing = list(A.boot.loot).filter((x) => x.name !== l.name);
    existing.push({ name: l.name, label: l.label || l.name, data: JSON.parse(JSON.stringify(d)) });
    existing.sort((a, b) => a.name.localeCompare(b.name));
    A.boot.loot = existing;
    A.loot = JSON.parse(JSON.stringify(existing.find((x) => x.name === l.name)));
    renderLoot();
  });
  $('#lDel') && $('#lDel').addEventListener('click', async () => {
    if (!(await modal('Delete loot table', `<p>Delete <b>${esc(l.label)}</b>? Tables in use by a location cannot be deleted.</p>`, 'Delete'))) return;
    if (await act(call('deleteLoot', l.name), 'Loot table deleted')) {
      A.boot.loot = list(A.boot.loot).filter((x) => x.name !== l.name);
      A.loot = null;
      renderLoot();
    }
  });
}

/* history and audit */
async function loadHistory() {
  const r = await call('history', $('#histFilter').value);
  const rows = r && r.ok ? list(r.data) : [];
  const names = Object.fromEntries(list(A.summary.locations).map((l) => [l.id, l.label]));
  $('#histTable').innerHTML = `<tr><th>Started</th><th>Location</th><th>Outcome</th><th>Duration</th><th>Participants</th><th>Payout</th></tr>` +
    (rows.length ? rows.map((x) => {
      let parts = [], pay = [];
      try { parts = list(JSON.parse(x.participants || '[]')); } catch (e) {}
      try { pay = list(JSON.parse(x.payout || '[]')); } catch (e) {}
      const cash = pay.reduce((a, p) => a + (+p.cash || 0), 0);
      const items = pay.flatMap((p) => list(p.items)).map((i) => `${i.count}x ${i.name}`);
      return `<tr><td class="mono">${fmtDate(x.started_at)}</td><td>${esc(names[x.location_id] || x.location_id)}</td><td>${esc(x.outcome || 'IN PROGRESS')}</td>
        <td class="mono">${x.ended_at ? fmtTime(x.ended_at - x.started_at) : '-'}</td><td>${parts.map((p) => esc(p.name)).join(', ') || '-'}</td>
        <td class="mono">$${cash}${items.length ? ` + ${esc(items.join(', '))}` : ''}</td></tr>`;
    }).join('') : '<tr><td colspan="6" class="muted">No robberies recorded.</td></tr>');
}
$('#histFilter').addEventListener('change', loadHistory);

async function loadAudit() {
  const r = await call('audit');
  const rows = r && r.ok ? list(r.data) : [];
  $('#auditTable').innerHTML = `<tr><th>When</th><th>Admin</th><th>Action</th><th>Target</th><th>Details</th></tr>` +
    (rows.length ? rows.map((x) => `<tr><td class="mono">${fmtDate(x.created_at)}</td><td>${esc(x.admin_name)}<br><span class="muted">${esc(x.admin_id)}</span></td>
      <td>${esc(x.action)}</td><td>${esc(x.target || '-')}</td><td class="mono">${esc(x.details || '')}</td></tr>`).join('') : '<tr><td colspan="5" class="muted">No admin actions recorded.</td></tr>');
}

/* import / export */
$('#exportBtn').addEventListener('click', async () => {
  const id = $('#exportSel').value;
  const r = await act(call('export', id || undefined));
  if (r) $('#exportOut').value = r.data;
});
$('#exportCopy').addEventListener('click', () => {
  if (!$('#exportOut').value) return toast('Generate an export first', true);
  post('copy', { text: $('#exportOut').value });
  toast('Copied to clipboard');
});
$('#importBtn').addEventListener('click', async () => {
  const raw = $('#importIn').value.trim();
  if (!raw) return toast('Paste JSON to import', true);
  const r = await act(call('import', raw, $('#importOverwrite').checked));
  if (!r) return;
  const x = r.extra || {};
  $('#importOut').textContent = `Imported ${x.imported || 0}, skipped ${x.skipped || 0}${list(x.errors).length ? `\nErrors:\n${list(x.errors).join('\n')}` : ''}`;
  toast('Import finished');
});

/* messages */
window.addEventListener('message', (e) => {
  const d = e.data;
  switch (d.action) {
    case 'branding': return applyBranding(d.data);
    case 'meter': return updateMeter(d);
    case 'combo': return showCombo(list(d.codes));
    case 'keypad': return d.show ? kpOpen(d) : $('#keypad').classList.add('hidden');
    case 'testHud': return testHud(d);
    case 'sound': {
      const a = new Audio(`sounds/${d.name}.ogg`);
      a.volume = 0.6;
      a.play().catch(() => {});
      return;
    }
    case 'admin':
      if (d.hidden !== undefined) return admin.classList.toggle('faded', d.hidden);
      return d.show ? openAdmin(d.data) : closeAdmin();
  }
});

window.addEventListener('keydown', (e) => {
  if (!$('#keypad').classList.contains('hidden')) {
    if (e.key === 'Escape') return post('keypadClose');
    if (/^\d$/.test(e.key)) return kpPress(e.key);
    if (e.key === 'Backspace') return kpPress('back');
    if (e.key === 'Enter') return kpPress('enter');
    return;
  }
  if (e.key === 'Escape' && !admin.classList.contains('hidden') && !admin.classList.contains('faded')) {
    if (!$('#modal').classList.contains('hidden')) return $('#modalCancel').click();
    post('adminClose');
  }
});
