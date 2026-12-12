'use strict';

const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'rsvx_firerescue';
const $ = (s) => document.querySelector(s);
const esc = (v) => String(v ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

async function post(name, body) {
  try {
    const r = await fetch(`https://${RES}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body || {}) });
    return await r.json();
  } catch (e) {
    return { ok: false, err: 'No response' };
  }
}

async function api(action, data) {
  const r = await post('req', { action, data });
  if (!r.ok && r.err) toast(r.err, true);
  return r;
}

function toast(msg, err) {
  const d = document.createElement('div');
  d.textContent = msg;
  if (err) d.className = 'err';
  $('#toast').appendChild(d);
  setTimeout(() => d.remove(), 4000);
}

function ts(v) {
  if (v == null) return null;
  if (typeof v === 'number') return new Date(v > 1e11 ? v : v * 1000);
  const d = new Date(String(v).replace(' ', 'T'));
  return isNaN(d) ? null : d;
}
const pad = (n) => String(n).padStart(2, '0');
function hm(v) { const d = ts(v); return d ? `${pad(d.getHours())}:${pad(d.getMinutes())}` : '--:--'; }
function dt(v) { const d = ts(v); return d ? `${pad(d.getDate())}/${pad(d.getMonth() + 1)}/${d.getFullYear()} ${hm(d)}` : '-'; }

const S = { boot: null, view: 'dashboard', params: {}, incidents: [], incTab: 'overview', timer: null };
const can = (p) => S.boot && S.boot.perms && S.boot.perms[p];
const statusLabel = (k) => (S.boot && S.boot.statuses[k] ? S.boot.statuses[k].label : k);
const statusColour = (k) => (S.boot && S.boot.statuses[k] ? S.boot.statuses[k].colour : '#666');
const qualLabel = (k) => { const q = S.boot.qualifications.find((x) => x.key === k); return q ? q.label : k; };
const incStatus = { pending: 'Pending', dispatched: 'Dispatched', in_progress: 'In progress', under_control: 'Under control', closed: 'Closed', cancelled: 'Cancelled' };

function chipStatus(s) {
  const col = { pending: 'p2', dispatched: 'p2', in_progress: 'p1', under_control: 'p3', closed: 'p4', cancelled: 'p4' }[s] || 'p4';
  return `<span class="chip ${col}">${esc(incStatus[s] || s)}</span>`;
}
const pri = (p) => `<span class="chip p${p}">P${p}</span>`;
const sev = (n) => `<span class="sev">${'■'.repeat(n)}<span class="mute">${'■'.repeat(5 - n)}</span></span>`;
const unit = (k) => `<span class="sq" style="background:${statusColour(k)}"></span>${esc(statusLabel(k))}`;

const NAV = [
  ['grp', 'Operations'],
  ['dashboard', 'Live incidents', null],
  ['create', 'Create incident', 'incident.create'],
  ['dispatch', 'Dispatch & units', null],
  ['grp', 'Service'],
  ['personnel', 'Personnel', 'personnel.view'],
  ['appliances', 'Appliances', null],
  ['station', 'Stations', null],
  ['training', 'Training records', 'personnel.view'],
  ['grp', 'Records'],
  ['reports', 'Incident reports', null],
  ['investigations', 'Fire investigation', 'investigate'],
  ['audit', 'Operational log', 'station.manage'],
];

function nav() {
  $('#nav').innerHTML = NAV.map(([k, label, perm]) => {
    if (k === 'grp') return `<div class="grp">${label}</div>`;
    if (perm && !can(perm)) return '';
    const n = k === 'dashboard' ? `<span class="n">${S.incidents.length}</span>` : '';
    const on = S.view === k || (k === 'dashboard' && S.view === 'incident') || (k === 'personnel' && S.view === 'person') || (k === 'reports' && S.view === 'report') || (k === 'investigations' && S.view === 'investigation');
    return `<a class="${on ? 'on' : ''}" data-act="go" data-view="${k}">${label}${n}</a>`;
  }).join('');
}

function go(view, params) {
  S.view = view;
  S.params = params || {};
  if (view !== 'incident') S.incTab = 'overview';
  render();
}

async function render() {
  nav();
  clearInterval(S.timer);
  const fn = V[S.view] || V.dashboard;
  const html = await fn(S.params);
  $('#view').innerHTML = html;
  if (S.view === 'incident') {
    S.timer = setInterval(() => {
      const a = document.activeElement;
      if (a && ['INPUT', 'TEXTAREA', 'SELECT'].includes(a.tagName)) return;
      if (S.view === 'incident') render();
    }, 5000);
  }
}

const V = {};

V.dashboard = async () => {
  const r = await api('incidents');
  S.incidents = r.data || [];
  nav();
  const list = S.incidents;
  const fires = list.reduce((a, i) => a + i.burning, 0);
  const crews = list.reduce((a, i) => a + i.attending.length, 0);
  const cas = list.reduce((a, i) => a + i.casualties, 0);
  const rows = list.map((i) => `
    <tr class="click" data-act="incident" data-id="${i.id}">
      <td class="ref">${esc(i.ref)}</td><td>${pri(i.priority)}</td><td><b>${esc(i.label)}</b><div class="mute">${esc(i.street || '')}</div></td>
      <td>${sev(i.severity)}</td><td>${chipStatus(i.status)}</td><td>${esc(i.commander || '-')}</td>
      <td class="mono">${i.attending.length}</td><td class="mono">${Object.keys(i.appliances || {}).length}</td>
      <td class="mono ${i.burning ? 'danger-t' : ''}">${i.burning}/${i.fires}</td><td class="mono ${i.hazardsOpen ? 'warn-t' : ''}">${i.hazardsOpen}</td><td class="mono">${hm(i.created)}</td>
    </tr>`).join('');
  return `
    <h1>Live incidents</h1><p class="lead">Updates automatically. Select an incident to open the command view.</p>
    <div class="stats">
      <div class="stat"><div class="v">${list.length}</div><div class="k">Active incidents</div></div>
      <div class="stat"><div class="v danger-t">${fires}</div><div class="k">Fires burning</div></div>
      <div class="stat"><div class="v">${crews}</div><div class="k">Personnel committed</div></div>
      <div class="stat"><div class="v">${cas}</div><div class="k">Casualties</div></div>
      <div class="stat"><div class="v">${list.filter((i) => i.priority === 1).length}</div><div class="k">Priority 1</div></div>
    </div>
    <h2>Incidents</h2>
    ${list.length ? `<table><tr><th>Ref</th><th>Pri</th><th>Incident</th><th>Severity</th><th>Status</th><th>IC</th><th>Crew</th><th>Appl.</th><th>Fires</th><th>Hazards</th><th>Time</th></tr>${rows}</table>` : '<div class="empty">No active incidents.</div>'}`;
};

V.incident = async (p) => {
  const r = await api('incident', { id: p.id });
  const i = r.data;
  if (!i) return '<div class="empty">Incident closed or not found.</div>';
  const me = S.boot.me.citizenid;
  const attached = i.attending.some((a) => a.citizenid === me);
  const tabs = [['overview', 'Overview'], ['command', 'Command'], ['ba', `BA board (${i.ba.entries.filter((e) => !e.exited).length})`]];
  if (i.kind !== 'fire' || Object.keys(i.vehicles || {}).length) tabs.push(['rescue', 'Rescue']);
  tabs.push(['log', 'Log']);
  const body = T[S.incTab] ? T[S.incTab](i) : T.overview(i);
  return `
    <div class="row" style="justify-content:space-between">
      <div><h1><span class="ref">${esc(i.ref)}</span> &nbsp;${esc(i.label)}</h1>
      <div class="row">${pri(i.priority)} ${chipStatus(i.status)} ${sev(i.severity)} <span class="mute">${esc(i.street || 'Locating...')}</span> <span class="mute mono">created ${hm(i.created)}</span></div></div>
      <div class="row">
        <button data-act="waypoint" data-x="${i.coords.x}" data-y="${i.coords.y}">Waypoint</button>
        ${attached ? `<button data-act="detach" data-id="${i.id}">Detach</button>` : `<button class="pri" data-act="attach" data-id="${i.id}">Attach</button>`}
      </div>
    </div>
    ${i.description ? `<p class="lead">${esc(i.description)}</p>` : ''}
    <div class="tabs">${tabs.map(([k, l]) => `<a class="${S.incTab === k ? 'on' : ''}" data-act="inctab" data-tab="${k}">${l}</a>`).join('')}</div>
    ${body}`;
};

const T = {};

T.overview = (i) => {
  const attend = i.attending.map((a) => `<tr><td class="mono">${esc(a.callsign)}</td><td>${esc(a.name)}</td><td>${esc(a.role)}</td><td>${a.arrived ? '<span class="ok-t">In attendance</span>' : '<span class="warn-t">En route</span>'}</td><td>${unit(a.status)}</td></tr>`).join('');
  const appl = Object.entries(i.appliances || {}).map(([plate, cs]) => `<tr><td class="mono">${esc(cs)}</td><td class="mono mute">${esc(plate)}</td></tr>`).join('');
  const cas = (i.casualtyList || []).map((c) => `<tr><td class="mono">${esc(c.id)}</td><td>${esc(c.kind)}</td><td>${esc(c.state)}</td><td>${esc(c.entrap || '-')}</td><td><div class="bar-meter"><i style="width:${c.condition}%;background:${c.condition < 30 ? 'var(--red)' : c.condition < 60 ? 'var(--amber)' : 'var(--green)'}"></i></div><span class="mono mute">${c.condition}%</span></td></tr>`).join('');
  const equip = Object.entries(i.equipment || {}).map(([k, n]) => `${esc(k)} <span class="mute">x${n}</span>`).join(' &middot; ');
  return `
    <div class="grid2">
      <div>
        <h2>Incident</h2>
        <div class="box kv">
          <div>Commander</div><div>${esc(i.commander || 'Not assigned')}</div>
          <div>Type</div><div>${esc(i.type)} (${esc(i.kind)})</div>
          <div>Fires</div><div class="${i.burning ? 'danger-t' : 'ok-t'}">${i.burning} burning / ${i.fires} total</div>
          <div>Structure</div><div><div class="bar-meter"><i style="width:${i.integrity}%;background:${i.integrity < 40 ? 'var(--red)' : 'var(--accent)'}"></i></div><span class="mono mute">${i.integrity}%</span></div>
          <div>Wind / spread</div><div>${i.wind != null ? `<span class="mono" style="display:inline-block;transform:rotate(${-i.wind}deg)">&#8593;</span> spreading towards ${['N', 'NW', 'W', 'SW', 'S', 'SE', 'E', 'NE'][Math.round(((i.wind % 360) + 360) % 360 / 45) % 8]}` : '-'}</div>
          <div>Turnout</div><div>${i.turnout != null ? `${Math.floor(i.turnout / 60)}:${String(i.turnout % 60).padStart(2, '0')}` : '<span class="mute">Awaiting</span>'}</div>
          <div>Equipment used</div><div>${equip || '<span class="mute">None recorded</span>'}</div>
        </div>
        <h2>Appliances in attendance</h2>
        ${appl ? `<table>${appl}</table>` : '<div class="empty">None yet.</div>'}
      </div>
      <div>
        <h2>Personnel attending</h2>
        ${attend ? `<table><tr><th>Callsign</th><th>Name</th><th>Role</th><th>Attendance</th><th>Status</th></tr>${attend}</table>` : '<div class="empty">No crews attached.</div>'}
        <h2>Casualties</h2>
        ${cas ? `<table><tr><th>ID</th><th>Type</th><th>State</th><th>Entrapment</th><th>Condition</th></tr>${cas}</table>` : '<div class="empty">No casualties reported.</div>'}
      </div>
    </div>`;
};

T.command = (i) => {
  const people = i.attending.map((a) => `<option value="${esc(a.citizenid)}">${esc(a.callsign)} ${esc(a.name)}</option>`).join('');
  const sectors = i.sectors.map((s, idx) => `
    <div class="sector"><div class="row" style="justify-content:space-between"><b>${esc(s.name)}</b><button class="danger" data-act="cmd" data-op="removeSector" data-index="${idx + 1}">Close</button></div>
    <div class="mute">${esc(s.task || 'No task set')}</div><div>${s.crew.map((c) => esc(c.name)).join(', ') || '<span class="mute">No crew</span>'}</div>
    <div class="row" style="margin-top:6px"><select id="sec-p-${idx}">${people}</select><input id="sec-t-${idx}" placeholder="Task (optional)"><button data-act="assign" data-index="${idx}">Allocate</button></div></div>`).join('');
  const hazards = i.hazards.map((h) => `<tr><td class="${h.cleared ? 'mute' : 'warn-t'}">${esc(h.label)}</td><td class="mute">${esc(h.by)}</td><td>${h.cleared ? '<span class="ok-t">Controlled</span>' : `<button data-act="cmd" data-op="clearHazard" data-hid="${h.id}">Controlled</button>`}</td></tr>`).join('');
  const decisions = i.decisions.map((d) => `<div><span class="t">${hm(d.t)}</span>${esc(d.text)}<span class="by">${esc(d.by)}</span></div>`).join('');
  const requests = i.requests.map((d) => `<div><span class="t">${hm(d.t)}</span>${esc(d.kind)} ${esc(d.note || '')}<span class="by">${esc(d.by)}</span></div>`).join('');
  return `
    <div class="grid2">
      <div>
        <h2>Command</h2>
        <div class="box">
          <div class="row"><select id="ic-p">${people}</select><button data-act="setic">Set incident commander</button></div>
          <div class="row" style="margin-top:8px"><select id="role-p">${people}</select><input id="role-t" placeholder="Role e.g. Sector Commander"><button data-act="setrole">Assign role</button></div>
          <div class="row" style="margin-top:8px"><select id="prio">${[1, 2, 3, 4].map((n) => `<option ${n === i.priority ? 'selected' : ''}>${n}</option>`).join('')}</select><button data-act="prio">Set priority</button></div>
          <div class="row" style="margin-top:12px">
            <button data-act="cmd" data-op="underControl" ${i.status === 'under_control' ? 'disabled' : ''}>Declare under control</button>
            <button class="danger" data-act="cmd" data-op="evacuate" data-confirm="Order emergency evacuation of all BA crews?">Evacuate</button>
            ${can('incident.close') ? `<button class="pri" data-act="cmd" data-op="close" data-confirm="Close incident ${esc(i.ref)}?">Close incident</button>` : ''}
            ${can('incident.cancel') ? `<button class="danger" data-act="cmd" data-op="cancel" data-confirm="Cancel incident ${esc(i.ref)}?">Cancel</button>` : ''}
          </div>
        </div>
        <h2>Sectors <span class="r"><input id="sec-n" placeholder="Sector name"><button data-act="addsector">Open sector</button></span></h2>
        ${sectors || '<div class="empty">No sectors.</div>'}
      </div>
      <div>
        <h2>Hazards <span class="r"><input id="hz" placeholder="New hazard"><button data-act="addhazard">Record</button></span></h2>
        ${hazards ? `<table>${hazards}</table>` : '<div class="empty">No hazards recorded.</div>'}
        <h2>Tactical decisions</h2>
        <div class="row"><input id="dec" style="flex:1" placeholder="Decision and rationale"><button data-act="decision">Record</button></div>
        <div class="log" style="max-height:150px">${decisions || '<div class="mute">None.</div>'}</div>
        <h2>Resource requests</h2>
        <div class="row"><select id="rq">${S.boot.requests.map((k) => `<option>${esc(k)}</option>`).join('')}</select><input id="rq-n" placeholder="Note"><button data-act="request">Request</button></div>
        <div class="log" style="max-height:130px">${requests || '<div class="mute">None.</div>'}</div>
      </div>
    </div>`;
};

T.ba = (i) => {
  const now = Date.now() / 1000;
  const rows = i.ba.entries.map((e) => {
    const left = Math.max(0, e.whistle - now);
    return `<tr class="${e.distress ? 'danger-t' : ''}"><td>${esc(e.name)}</td><td class="mono">${esc(e.serial)}</td><td class="mono">${hm(e.entered)}</td><td class="mono">${e.entryPressure}</td>
      <td class="mono ${e.pressure <= 55 ? 'danger-t' : ''}">${e.pressure}</td><td class="mono ${e.overdue ? 'danger-t' : ''}">${e.exited ? '-' : hm(e.whistle)} ${e.exited ? '' : `(${Math.floor(left / 60)}:${pad(Math.floor(left % 60))})`}</td>
      <td>${e.exited ? `<span class="mute">Out ${hm(e.exited)}</span>` : e.distress ? '<span class="chip p1">Distress</span>' : e.overdue ? '<span class="chip p1">Overdue</span>' : '<span class="chip p3">Committed</span>'}</td></tr>`;
  }).join('');
  return `
    <h2>Entry control</h2>
    <div class="box kv"><div>Entry control</div><div>${i.ba.eco ? esc(i.ba.eco.name) : '<span class="warn-t">Not established - use Incident operations on scene</span>'}</div>
    <div>Status</div><div>${i.ba.evacuating ? '<span class="danger-t">EVACUATION IN PROGRESS</span>' : 'Normal'}</div></div>
    <h2>Wearers</h2>
    ${rows ? `<table><tr><th>Wearer</th><th>Set</th><th>In</th><th>Entry bar</th><th>Live bar</th><th>Time of whistle</th><th>Status</th></tr>${rows}</table>` : '<div class="empty">No BA wearers committed.</div>'}`;
};

T.rescue = (i) => {
  let out = '';
  if (i.rescue) {
    out += `<h2>${esc(i.rescue.label)}</h2><div class="box kv"><div>Progress</div><div>${i.rescue.finished ? '<span class="ok-t">Procedure complete</span>' : `Stage ${i.rescue.stage} of ${i.rescue.total}`}</div>
      ${Object.entries(i.rescue.done || {}).map(([k, by]) => `<div>${esc(k)}</div><div class="ok-t">Done by ${esc(by)}</div>`).join('')}</div>`;
  }
  const vehs = Object.entries(i.vehicles || {});
  if (vehs.length) {
    out += `<h2>Vehicles</h2><table><tr><th>Vehicle</th><th>Hazards</th><th>Completed stages</th></tr>${vehs.map(([, v]) => `<tr><td>${esc(v.label)}</td><td>${v.ev ? '<span class="chip p2">EV</span> ' : ''}${v.leak ? '<span class="chip p1">Fuel leak</span>' : ''}</td><td>${Object.keys(v.done || {}).filter((k) => v.done[k]).map(esc).join(', ') || '<span class="mute">None</span>'}</td></tr>`).join('')}</table>`;
  }
  return out || '<div class="empty">No rescue operations.</div>';
};

T.log = (i) => `<h2>Incident log</h2><div class="log">${i.log.slice().reverse().map((l) => `<div><span class="t">${hm(l.t)}</span>${esc(l.msg)}<span class="by">${esc(l.by)}</span></div>`).join('')}</div>`;

V.create = async () => {
  const types = S.boot.types.map((t) => `<option value="${t.key}">${esc(t.label)}</option>`).join('');
  return `
    <h1>Create incident</h1><p class="lead">Manual mobilisation. Fire spread, casualties and hazards are generated from the incident type.</p>
    <div class="form">
      <label>Incident type</label><select id="c-type">${types}</select>
      <label>RTC scenario</label><select id="c-scn"><option value="">Random</option>${S.boot.rtcScenarios.map((s) => `<option>${esc(s)}</option>`).join('')}</select>
      <label>Priority</label><select id="c-pri"><option value="">Type default</option><option>1</option><option>2</option><option>3</option><option>4</option></select>
      <label>Location</label><select id="c-where"><option value="here">My position</option><option value="waypoint">Map waypoint</option><option value="random">Pre-set location for this type</option></select>
      <label>Details</label><textarea id="c-desc" placeholder="Caller information, persons reported, access..."></textarea>
      <span></span><div><button class="pri" data-act="create">Mobilise</button></div>
    </div>`;
};

V.dispatch = async () => {
  const [units, log] = await Promise.all([api('onduty'), api('dispatchLog')]);
  const u = (units.data || []).map((p) => `<tr><td class="mono">${esc(p.callsign)}</td><td>${esc(p.name)}</td><td>${esc(p.rank)}</td><td>${esc(p.station || '-')}</td><td>${unit(p.status)}</td></tr>`).join('');
  const l = (log.data || []).map((d) => `<div><span class="t">${dt(d.created_at)}</span><span class="ref">${esc(d.incident_ref || '')}</span> ${esc(d.message)}</div>`).join('');
  const statuses = Object.entries(S.boot.statuses).map(([k, s]) => `<button data-act="mystatus" data-status="${k}"><span class="sq" style="background:${s.colour}"></span>${esc(s.label)}</button>`).join('');
  return `
    <h1>Dispatch &amp; units</h1>
    <h2>My status</h2><div class="row">${statuses}</div>
    <div class="grid2">
      <div><h2>On-duty personnel</h2>${u ? `<table><tr><th>Callsign</th><th>Name</th><th>Rank</th><th>Station</th><th>Status</th></tr>${u}</table>` : '<div class="empty">Nobody on duty.</div>'}</div>
      <div><h2>Dispatch history</h2><div class="log">${l || '<div class="mute">Empty.</div>'}</div></div>
    </div>`;
};

V.personnel = async () => {
  const r = await api('roster');
  const rows = (r.data || []).map((p) => `<tr class="click" data-act="person" data-cid="${esc(p.citizenid)}"><td class="mono">${esc(p.callsign)}</td><td>${esc(p.name)}</td><td>${esc(p.rank)}</td><td>${esc(p.station || '-')}</td>
    <td>${p.onduty ? unit(p.status) : `<span class="mute">${p.online ? 'Off duty' : 'Offline'}</span>`}</td><td class="mono">${p.qualifications.length}</td><td class="mono">${Math.floor((p.duty_minutes || 0) / 60)}h</td></tr>`).join('');
  return `
    <h1>Personnel</h1><p class="lead">Fire service roster. Select a member for qualifications, training and management.</p>
    ${can('personnel.manage') ? `<h2>Recruit</h2><div class="row"><input id="h-id" type="number" placeholder="Server ID" style="width:120px"><select id="h-g">${Object.entries(S.boot.grades).map(([g, n]) => `<option value="${g}">${esc(n)}</option>`).join('')}</select><button class="pri" data-act="hire">Appoint</button></div>` : ''}
    <h2>Roster</h2><table><tr><th>Callsign</th><th>Name</th><th>Rank</th><th>Station</th><th>Status</th><th>Quals</th><th>Duty</th></tr>${rows}</table>`;
};

V.person = async (p) => {
  const r = await api('person', { citizenid: p.cid });
  const d = r.data;
  if (!d) return '<div class="empty">Not found.</div>';
  const held = new Set(d.qualifications.map((q) => q.qualification));
  const quals = S.boot.qualifications.map((q) => `<tr><td>${esc(q.label)}</td><td>${held.has(q.key) ? `<span class="ok-t">Qualified</span> <span class="mute">${esc((d.qualifications.find((x) => x.qualification === q.key) || {}).awarded_by || '')}</span>` : '<span class="mute">-</span>'}</td>
    <td>${can('qualification.award') ? (held.has(q.key) ? `<button class="danger" data-act="qual" data-op="qualRevoke" data-q="${q.key}">Revoke</button>` : `<button data-act="qual" data-op="qualGrant" data-q="${q.key}">Award</button>`) : ''}</td></tr>`).join('');
  const training = d.training.map((t) => `<tr><td>${esc(qualLabel(t.qualification))}</td><td class="mono">${t.score}%</td><td>${t.passed ? '<span class="ok-t">Pass</span>' : '<span class="danger-t">Fail</span>'}</td><td>${esc(t.instructor)}</td><td class="mono">${dt(t.created_at)}</td></tr>`).join('');
  const ba = d.ba.map((b) => `<tr><td class="ref">${esc(b.incident_ref)}</td><td class="mono">${esc(b.serial)}</td><td class="mono">${b.entry_pressure} &rarr; ${b.exit_pressure ?? '-'}</td><td class="mono">${dt(b.entered_at)}</td></tr>`).join('');
  S.params.cid = d.person.citizenid;
  return `
    <div class="row" style="justify-content:space-between"><div><h1>${esc(d.person.name)}</h1><div class="row"><span class="mono ref">${esc(d.person.callsign)}</span><span>${esc(d.rank)}</span><span class="mute">${esc(d.person.station || '')}</span></div></div><button data-act="go" data-view="personnel">Back</button></div>
    <div class="grid2">
      <div>
        <h2>Qualifications</h2><table>${quals}</table>
      </div>
      <div>
        ${can('personnel.callsign') ? `<h2>Callsign</h2><div class="row"><input id="p-cs" value="${esc(d.person.callsign)}"><button data-act="callsign">Update</button></div>` : ''}
        ${can('personnel.manage') ? `<h2>Rank</h2><div class="row"><select id="p-g">${Object.entries(S.boot.grades).map(([g, n]) => `<option value="${g}" ${Number(g) === d.person.grade ? 'selected' : ''}>${esc(n)}</option>`).join('')}</select><button data-act="grade">Apply</button><button class="danger" data-act="dismiss" data-confirm="Dismiss ${esc(d.person.name)} from the service?">Dismiss</button></div>` : ''}
        <h2>Training record</h2>${training ? `<table><tr><th>Course</th><th>Score</th><th>Result</th><th>Instructor</th><th>Date</th></tr>${training}</table>` : '<div class="empty">No assessments.</div>'}
        <h2>BA wears</h2>${ba ? `<table><tr><th>Incident</th><th>Set</th><th>Bar</th><th>Date</th></tr>${ba}</table>` : '<div class="empty">None.</div>'}
      </div>
    </div>`;
};

V.appliances = async () => {
  const r = await api('appliances');
  const d = r.data || { live: [], fleet: [] };
  const live = d.live.map((a) => `<tr><td class="mono">${esc(a.callsign)}</td><td>${esc(a.label)}</td><td>${esc(a.station)}</td><td>${esc(a.driver || '-')}</td><td>${unit(a.status)}</td>
    <td>${a.waterMax ? `<div class="bar-meter"><i style="width:${(a.water / a.waterMax) * 100}%"></i></div><span class="mono mute">${a.water} L</span>` : '<span class="mute">-</span>'}</td>
    <td class="mono">${a.foamMax ? a.foam + ' L' : '-'}</td><td class="mono">${a.hoses}/${a.hoses + a.hosesOut}</td><td>${a.pumpOn ? '<span class="ok-t">Engaged</span>' : '<span class="mute">Off</span>'}${a.feed ? ' <span class="chip p3">Hydrant</span>' : ''}</td></tr>`).join('');
  const fleet = d.fleet.map((f) => `<tr><td class="mono">${esc(f.callsign)}</td><td class="mono mute">${esc(f.plate)}</td><td>${esc(f.label)}</td><td>${esc(f.station)}</td><td>${f.stored ? 'In station' : '<span class="warn-t">Mobile</span>'}</td>
    <td class="mono ${f.body < 600 ? 'danger-t' : ''}">${Math.round(f.body / 10)}%</td><td class="mono ${f.engine < 600 ? 'danger-t' : ''}">${Math.round(f.engine / 10)}%</td><td class="mono">${Math.round(f.fuel)}%</td><td class="mono">${dt(f.last_service)}</td></tr>`).join('');
  return `
    <h1>Appliances</h1>
    <h2>Mobile appliances</h2>${live ? `<table><tr><th>Callsign</th><th>Type</th><th>Station</th><th>Crew</th><th>Status</th><th>Water</th><th>Foam</th><th>Hose</th><th>Pump</th></tr>${live}</table>` : '<div class="empty">No appliances booked out.</div>'}
    <h2>Fleet</h2>${fleet ? `<table><tr><th>Callsign</th><th>Plate</th><th>Type</th><th>Station</th><th>Location</th><th>Body</th><th>Engine</th><th>Fuel</th><th>Last service</th></tr>${fleet}</table>` : '<div class="empty">No fleet records yet.</div>'}`;
};

V.station = async (p) => {
  const st = p.station || (S.boot.stations[0] && S.boot.stations[0].key);
  const r = await api('station', { station: st });
  const d = r.data || { notices: [], inspections: [], maintenance: [] };
  const list = (arr) => arr.map((n) => `<div><span class="t">${dt(n.created_at)}</span>${esc(n.message)}<span class="by">${esc(n.author)}</span></div>`).join('') || '<div class="mute">Nothing logged.</div>';
  return `
    <h1>Stations</h1>
    <div class="row"><select id="st-sel">${S.boot.stations.map((s) => `<option value="${s.key}" ${s.key === st ? 'selected' : ''}>${esc(s.label)}</option>`).join('')}</select><button data-act="station">View</button></div>
    <h2>Noticeboard</h2>
    ${can('station.notice') ? `<div class="row"><input id="st-n" style="flex:1" placeholder="New notice"><button data-act="notice" data-station="${st}">Post</button></div>` : ''}
    <div class="log" style="max-height:200px">${list(d.notices)}</div>
    <div class="grid2"><div><h2>Equipment inspections</h2><div class="log">${list(d.inspections)}</div></div><div><h2>Maintenance &amp; BA servicing</h2><div class="log">${list(d.maintenance)}</div></div></div>`;
};

V.training = async () => {
  const r = await api('training');
  const rows = (r.data || []).map((t) => `<tr><td>${esc(t.name || '-')}</td><td>${esc(qualLabel(t.qualification))}</td><td class="mono">${t.score}%</td><td>${t.passed ? '<span class="ok-t">Pass</span>' : '<span class="danger-t">Fail</span>'}</td><td>${esc(t.instructor)}</td><td class="mono">${dt(t.created_at)}</td></tr>`).join('');
  return `<h1>Training records</h1><p class="lead">Assessments are started by an instructor in a station training room.</p>
    ${rows ? `<table><tr><th>Trainee</th><th>Course</th><th>Score</th><th>Result</th><th>Instructor</th><th>Date</th></tr>${rows}</table>` : '<div class="empty">No assessments yet.</div>'}`;
};

V.reports = async (p) => {
  const r = await api('reports', { search: p.search || '' });
  const rows = (r.data || []).map((i) => `<tr class="click" data-act="report" data-id="${i.id}"><td class="ref">${esc(i.ref)}</td><td>${esc(i.label)}</td><td>${esc(i.street || '-')}</td><td>${chipStatus(i.status)}</td><td>${esc(i.classification || '-')}</td><td>${esc(i.commander || '-')}</td><td>${i.reviewed_by ? '<span class="ok-t">Reviewed</span>' : '<span class="mute">Pending</span>'}</td><td class="mono">${dt(i.closed_at)}</td></tr>`).join('');
  return `<h1>Incident reports</h1>
    <div class="row"><input id="r-q" placeholder="Search ref, type, street or commander" style="width:360px" value="${esc(p.search || '')}"><button data-act="search">Search</button></div>
    <h2>Closed incidents</h2>${rows ? `<table><tr><th>Ref</th><th>Incident</th><th>Location</th><th>Status</th><th>Classification</th><th>IC</th><th>Review</th><th>Closed</th></tr>${rows}</table>` : '<div class="empty">No reports.</div>'}`;
};

function reportText(r) {
  const lines = [
    `INCIDENT REPORT ${r.ref}`, `Type: ${r.label}`, `Location: ${r.street || ''} (${Math.round(r.x)}, ${Math.round(r.y)})`,
    `Opened: ${dt(r.created_at)}   Closed: ${dt(r.closed_at)}`, `Classification: ${r.classification || '-'}`, `Incident commander: ${r.commander || '-'}`,
    `Personnel: ${r.attending.map((a) => `${a.callsign} ${a.name} (${a.role})`).join('; ')}`, `Appliances: ${Object.values(r.appliances).join(', ')}`,
    `Casualties: ${r.casualties.map((c) => `${c.id} ${c.state} ${c.condition}%`).join('; ') || 'None'}`, `Equipment: ${Object.entries(r.equipment).map(([k, n]) => `${k} x${n}`).join(', ')}`,
    `Outcome: ${r.outcome || ''}`, '', 'Summary:', r.summary || '', '', 'Actions:', ...r.log.map((l) => `${hm(l.t)} ${l.msg} [${l.by}]`),
  ];
  return lines.join('\n');
}

V.report = async (p) => {
  const res = await api('report', { id: p.id });
  const r = res.data;
  if (!r) return '<div class="empty">Not found.</div>';
  S.report = r;
  const edit = can('reports.edit');
  return `
    <div class="row" style="justify-content:space-between"><h1><span class="ref">${esc(r.ref)}</span> &nbsp;${esc(r.label)}</h1>
      <div class="row"><button data-act="export">Copy report</button>${can('reports.review') && !r.reviewed_by ? '<button data-act="review">Mark reviewed</button>' : ''}<button data-act="go" data-view="reports">Back</button></div></div>
    <div class="grid2">
      <div>
        <h2>Details</h2>
        <div class="box kv">
          <div>Location</div><div>${esc(r.street || '-')}</div><div>Opened</div><div class="mono">${dt(r.created_at)}</div><div>Closed</div><div class="mono">${dt(r.closed_at)}</div>
          <div>Commander</div><div>${esc(r.commander || '-')}</div><div>Severity</div><div>${sev(r.severity)}</div>
          <div>Reviewed</div><div>${esc(r.reviewed_by || 'Not reviewed')}</div>
          <div>Investigation</div><div>${r.investigation ? `${esc(r.investigation.status)} ${r.investigation.cause ? '- ' + esc(S.boot.causes[r.investigation.cause]) : ''}` : '-'}</div>
        </div>
        <h2>Report</h2>
        <div class="form" style="grid-template-columns:120px 1fr">
          <label>Classification</label><select id="rp-c" ${edit ? '' : 'disabled'}><option value="">-</option>${S.boot.classifications.map((c) => `<option ${c === r.classification ? 'selected' : ''}>${esc(c)}</option>`).join('')}</select>
          <label>Outcome</label><input id="rp-o" value="${esc(r.outcome || '')}" ${edit ? '' : 'disabled'}>
          <label>Summary</label><textarea id="rp-s" ${edit ? '' : 'disabled'}>${esc(r.summary || '')}</textarea>
          <span></span><div>${edit ? '<button class="pri" data-act="savereport">Save report</button>' : ''}</div>
        </div>
        <h2>Personnel</h2><table>${r.attending.map((a) => `<tr><td class="mono">${esc(a.callsign)}</td><td>${esc(a.name)}</td><td>${esc(a.role)}</td></tr>`).join('')}</table>
        <h2>Casualties</h2>${r.casualties.length ? `<table>${r.casualties.map((c) => `<tr><td class="mono">${esc(c.id)}</td><td>${esc(c.kind)}</td><td>${esc(c.state)}</td><td class="mono">${c.condition}%</td></tr>`).join('')}</table>` : '<div class="empty">None.</div>'}
      </div>
      <div>
        <h2>Actions undertaken</h2><div class="log">${r.log.map((l) => `<div><span class="t">${hm(l.t)}</span>${esc(l.msg)}<span class="by">${esc(l.by)}</span></div>`).join('')}</div>
      </div>
    </div>`;
};

V.investigations = async () => {
  const r = await api('investigations');
  const d = r.data || { open: [], history: [] };
  const open = d.open.map((v) => `<tr class="click" data-act="investigation" data-id="${v.id}"><td class="ref">${esc(v.ref)}</td><td>${esc(v.label)}</td><td>${v.originFound ? '<span class="ok-t">Found</span>' : '<span class="warn-t">Not found</span>'}</td><td class="mono">${v.evidence.length}</td><td class="mono">${v.photos.length}</td><td class="mono">${v.statements.length}</td><td>${esc(v.investigator || '-')}</td></tr>`).join('');
  const hist = d.history.filter((h) => h.status !== 'open').map((h) => `<tr><td class="ref">${esc(h.ref)}</td><td>${esc(h.label)}</td><td>${esc(S.boot.causes[h.cause] || '-')}</td><td>${esc(h.ignition_source || '-')}</td><td>${esc(h.investigator || '-')}</td><td class="mono">${dt(h.updated_at)}</td></tr>`).join('');
  return `<h1>Fire investigation</h1><p class="lead">On scene, use /fireinvestigate to examine burn patterns, recover evidence, photograph and take statements.</p>
    <h2>Open investigations</h2>${open ? `<table><tr><th>Ref</th><th>Incident</th><th>Origin</th><th>Evidence</th><th>Photos</th><th>Statements</th><th>Investigator</th></tr>${open}</table>` : '<div class="empty">None open.</div>'}
    <h2>Closed investigations</h2>${hist ? `<table><tr><th>Ref</th><th>Incident</th><th>Cause</th><th>Ignition source</th><th>Investigator</th><th>Closed</th></tr>${hist}</table>` : '<div class="empty">None.</div>'}`;
};

V.investigation = async (p) => {
  const r = await api('investigations');
  const v = ((r.data || {}).open || []).find((x) => x.id === Number(p.id));
  if (!v) return '<div class="empty">Investigation closed or not found.</div>';
  return `
    <div class="row" style="justify-content:space-between"><h1>Investigation <span class="ref">${esc(v.ref)}</span></h1><div class="row"><button data-act="waypoint" data-x="${v.coords.x}" data-y="${v.coords.y}">Waypoint</button><button data-act="go" data-view="investigations">Back</button></div></div>
    <div class="grid2">
      <div>
        <h2>Findings</h2>
        <div class="form" style="grid-template-columns:130px 1fr">
          <label>Point of origin</label><div>${v.originFound ? '<span class="ok-t">Identified</span>' : '<span class="warn-t">Not yet identified</span>'}</div>
          <label>Ignition source</label><input id="iv-i" value="${esc(v.ignition || '')}" placeholder="e.g. Chip pan on hob">
          <label>Cause</label><select id="iv-c"><option value="">Unclassified</option>${Object.entries(S.boot.causes).map(([k, l]) => `<option value="${k}" ${k === v.cause ? 'selected' : ''}>${esc(l)}</option>`).join('')}</select>
          <label>Notes</label><textarea id="iv-n">${esc(v.notes || '')}</textarea>
          <span></span><div class="row"><button data-act="saveinv" data-id="${v.id}">Save</button><button class="pri" data-act="closeinv" data-id="${v.id}" data-confirm="Close this investigation? Deliberate fires are referred to police.">Close investigation</button></div>
        </div>
        <h2>Witness statements</h2>
        <div class="row"><input id="iv-w" placeholder="Witness name"></div>
        <textarea id="iv-s" placeholder="Statement" style="margin-top:6px"></textarea>
        <div style="margin-top:6px"><button data-act="statement" data-id="${v.id}">Add statement</button></div>
        <div class="log" style="margin-top:8px">${v.statements.map((s) => `<div><b>${esc(s.witness)}</b> <span class="t">${esc(s.t)}</span><div>${esc(s.statement)}</div><span class="by">${esc(s.by)}</span></div>`).join('') || '<div class="mute">None.</div>'}</div>
      </div>
      <div>
        <h2>Evidence</h2><div class="log">${v.evidence.map((e) => `<div>${esc(e.description)}<span class="by">${esc(e.by)} ${esc(e.collected)}</span></div>`).join('') || '<div class="mute">None recovered.</div>'}</div>
        <h2>Photographs</h2><div class="log">${v.photos.map((ph, n) => `<div><span class="t">#${n + 1}</span>${esc(ph.caption)}<span class="by">${esc(ph.by)} ${esc(ph.t)}</span></div>`).join('') || '<div class="mute">None.</div>'}</div>
      </div>
    </div>`;
};

V.audit = async () => {
  const r = await api('audit');
  return `<h1>Operational log</h1><p class="lead">Audit trail of administrative and management actions.</p>
    <table><tr><th>When</th><th>Who</th><th>Action</th><th>Details</th></tr>${(r.data || []).map((a) => `<tr><td class="mono">${dt(a.created_at)}</td><td>${esc(a.actor)}</td><td>${esc(a.action)}</td><td class="mono mute">${esc(a.details || '')}</td></tr>`).join('')}</table>`;
};

const val = (id) => { const e = document.getElementById(id); return e ? e.value : ''; };
const reloadAfter = async (p) => { const r = await p; if (r.ok) { toast('Done'); render(); } return r; };
const cmd = (op, extra) => reloadAfter(api('command', Object.assign({ id: S.params.id, op }, extra || {})));

const A = {
  close: () => { post('close'); $('#mdt').classList.add('hidden'); clearInterval(S.timer); },
  go: (el) => go(el.dataset.view),
  incident: (el) => go('incident', { id: Number(el.dataset.id) }),
  inctab: (el) => { S.incTab = el.dataset.tab; render(); },
  waypoint: (el) => { post('waypoint', { x: Number(el.dataset.x), y: Number(el.dataset.y) }); toast('Waypoint set'); },
  attach: (el) => reloadAfter(api('attach', { id: Number(el.dataset.id) })),
  detach: (el) => reloadAfter(api('detach', { id: Number(el.dataset.id) })),
  cmd: (el) => cmd(el.dataset.op, { index: Number(el.dataset.index), hid: Number(el.dataset.hid) }),
  setic: () => cmd('setCommander', { citizenid: val('ic-p') }),
  setrole: () => cmd('setRole', { citizenid: val('role-p'), role: val('role-t') }),
  prio: () => cmd('setPriority', { priority: Number(val('prio')) }),
  addsector: () => cmd('addSector', { name: val('sec-n') }),
  assign: (el) => cmd('assignSector', { index: Number(el.dataset.index) + 1, citizenid: val('sec-p-' + el.dataset.index), task: val('sec-t-' + el.dataset.index) || undefined }),
  addhazard: () => cmd('addHazard', { label: val('hz') }),
  decision: () => cmd('decision', { text: val('dec') }),
  request: () => cmd('request', { kind: val('rq'), note: val('rq-n') }),
  create: async () => {
    const r = await api('createIncident', { type: val('c-type'), scenario: val('c-scn') || undefined, priority: val('c-pri') ? Number(val('c-pri')) : undefined, where: val('c-where'), description: val('c-desc') });
    if (r.ok) { toast('Incident created'); go('incident', { id: r.data }); }
  },
  mystatus: (el) => reloadAfter(api('status', { status: el.dataset.status })),
  person: (el) => go('person', { cid: el.dataset.cid }),
  hire: () => reloadAfter(api('personnel', { op: 'hire', target: Number(val('h-id')), grade: Number(val('h-g')) })),
  qual: (el) => reloadAfter(api('personnel', { op: el.dataset.op, citizenid: S.params.cid, qualification: el.dataset.q })),
  callsign: () => reloadAfter(api('personnel', { op: 'callsign', citizenid: S.params.cid, callsign: val('p-cs') })),
  grade: () => reloadAfter(api('personnel', { op: 'grade', citizenid: S.params.cid, grade: Number(val('p-g')) })),
  dismiss: async () => { const r = await api('personnel', { op: 'dismiss', citizenid: S.params.cid }); if (r.ok) go('personnel'); },
  station: () => go('station', { station: val('st-sel') }),
  notice: (el) => reloadAfter(api('postNotice', { station: el.dataset.station, text: val('st-n') })),
  search: () => go('reports', { search: val('r-q') }),
  report: (el) => go('report', { id: Number(el.dataset.id) }),
  savereport: () => reloadAfter(api('reportSave', { id: S.params.id, classification: val('rp-c') || null, outcome: val('rp-o'), summary: val('rp-s') })),
  review: () => reloadAfter(api('reportReview', { id: S.params.id })),
  export: () => {
    const t = document.createElement('textarea');
    t.value = reportText(S.report);
    document.body.appendChild(t);
    t.select();
    document.execCommand('copy');
    t.remove();
    toast('Report copied to clipboard');
  },
  investigation: (el) => go('investigation', { id: Number(el.dataset.id) }),
  saveinv: (el) => reloadAfter(api('investUpdate', { id: Number(el.dataset.id), notes: val('iv-n'), ignition: val('iv-i'), cause: val('iv-c') || undefined })),
  closeinv: async (el) => { const r = await api('investUpdate', { id: Number(el.dataset.id), notes: val('iv-n'), ignition: val('iv-i'), cause: val('iv-c') || undefined, close: true }); if (r.ok) { toast('Investigation closed'); go('investigations'); } },
  statement: (el) => reloadAfter(api('investStatement', { id: Number(el.dataset.id), witness: val('iv-w'), text: val('iv-s') })),
};

document.addEventListener('click', (e) => {
  const el = e.target.closest('[data-act]');
  if (!el || !A[el.dataset.act]) return;
  if (el.dataset.confirm && !el.dataset.armed) {
    el.dataset.armed = '1';
    const label = el.textContent;
    el.textContent = 'Confirm?';
    el.title = el.dataset.confirm;
    toast(el.dataset.confirm);
    setTimeout(() => { delete el.dataset.armed; el.textContent = label; }, 3500);
    return;
  }
  A[el.dataset.act](el);
});

document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape' && !$('#mdt').classList.contains('hidden')) A.close();
});

setInterval(() => { const d = new Date(); $('#clock').textContent = `${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`; }, 1000);

async function open(route) {
  $('#mdt').classList.remove('hidden');
  const r = await api('bootstrap');
  if (!r.ok) return A.close();
  S.boot = r.data;
  $('#dept').textContent = S.boot.me.department;
  $('#me').innerHTML = `<b>${esc(S.boot.me.callsign)} ${esc(S.boot.me.name)}</b><br>${esc(S.boot.me.rank)} &middot; ${S.boot.me.onduty ? '<span class="ok-t">On duty</span>' : '<span class="mute">Off duty</span>'}`;
  if (route && route.view) {
    S.incTab = route.tab || 'overview';
    S.view = route.view;
    S.params = { id: route.id };
    render();
  } else {
    go('dashboard');
  }
}

// Alarm tones without audio assets.
const Tones = {
  ctx: null,
  loops: {},
  tone(freq, ms, type, vol) {
    this.ctx = this.ctx || new (window.AudioContext || window.webkitAudioContext)();
    const o = this.ctx.createOscillator();
    const g = this.ctx.createGain();
    o.type = type || 'square';
    o.frequency.value = freq;
    g.gain.value = vol || 0.08;
    o.connect(g).connect(this.ctx.destination);
    o.start();
    o.stop(this.ctx.currentTime + ms / 1000);
  },
  loop(name, fn, every) {
    if (this.loops[name]) return;
    fn();
    this.loops[name] = setInterval(fn, every);
  },
  stop(name) { clearInterval(this.loops[name]); delete this.loops[name]; },
};

const ba = { samples: [] };
function updateBA(m) {
  $('#ba').classList.toggle('hidden', !m.show);
  if (!m.show) { Tones.stop('whistle'); Tones.stop('distress'); ba.samples = []; return; }
  const p = m.pressure;
  $('#ba-serial').textContent = m.serial || '';
  $('#ba-bar').textContent = p;
  $('#ba-fill').style.width = `${(p / m.capacity) * 100}%`;
  $('#ba-fill').style.background = p <= m.whistle ? 'var(--red)' : p <= m.whistle * 2 ? 'var(--amber)' : 'var(--green)';
  $('#ba-whistle').style.left = `${(m.whistle / m.capacity) * 100}%`;
  ba.samples.push([Date.now(), p]);
  if (ba.samples.length > 12) ba.samples.shift();
  const [t0, p0] = ba.samples[0];
  const rate = (p0 - p) / ((Date.now() - t0) / 60000);
  $('#ba-time').textContent = rate > 0.5 && p > m.whistle ? `~${Math.floor((p - m.whistle) / rate)} min to whistle` : '';
  if (m.warn) {
    $('#ba-alert').textContent = p <= 0 ? 'CYLINDER EMPTY' : 'LOW AIR - WITHDRAW';
    $('#ba-alert').classList.remove('hidden');
    Tones.loop('whistle', () => Tones.tone(2900, 500, 'sine', 0.06), 1200);
  } else {
    $('#ba-alert').classList.add('hidden');
    Tones.stop('whistle');
  }
}

function quiz(q) {
  const box = $('#quiz');
  box.classList.remove('hidden');
  box.innerHTML = `<h1>${esc(q.label)} assessment</h1><p class="lead">Assessed by ${esc(q.instructor)}. Choose one answer for each question.</p>
    ${q.questions.map((item, i) => `<div class="q"><p>${i + 1}. ${esc(item.q)}</p>${item.a.map((a, j) => `<label><input type="radio" name="q${i}" value="${j + 1}">${esc(a)}</label>`).join('')}</div>`).join('')}
    <button class="pri" id="quiz-go">Submit answers</button>`;
  $('#quiz-go').onclick = async () => {
    const answers = q.questions.map((_, i) => { const c = document.querySelector(`input[name=q${i}]:checked`); return c ? Number(c.value) : 0; });
    const r = await post('quizSubmit', { answers });
    box.innerHTML = `<h1>${r && r.passed ? 'Passed' : 'Not passed'}</h1><p class="lead">Score: ${r ? r.score : 0}%</p>`;
    setTimeout(() => box.classList.add('hidden'), 3500);
  };
}

window.addEventListener('message', (e) => {
  const m = e.data || {};
  switch (m.type) {
    case 'open': open(m.route); break;
    case 'push':
      if (m.kind === 'incidents') { S.incidents = m.data || []; if (!$('#mdt').classList.contains('hidden')) { nav(); if (S.view === 'dashboard') render(); } }
      break;
    case 'ba': updateBA(m); break;
    case 'prealarm': Tones.tone(1800, 150); setTimeout(() => Tones.tone(1800, 150), 300); break;
    case 'distress':
      if (m.active) Tones.loop('distress', () => { Tones.tone(3100, 250, 'square', 0.1); setTimeout(() => Tones.tone(2300, 250, 'square', 0.1), 280); }, 600);
      else Tones.stop('distress');
      if (!m.self && m.active) setTimeout(() => Tones.stop('distress'), 6000);
      break;
    case 'evacuate': {
      let n = 0;
      Tones.stop('evac');
      Tones.loop('evac', () => { Tones.tone(n++ % 2 ? 900 : 650, 450, 'sawtooth', 0.09); if (n > 16) Tones.stop('evac'); }, 500);
      break;
    }
    case 'quiz': quiz(m.quiz); break;
    case 'turnout':
      if (m.stop || !m.volume) { Tones.stop('turnout'); break; }
      Tones.turnoutVol = m.volume;
      Tones.loop('turnout', () => {
        const v = 0.14 * Tones.turnoutVol;
        if (m.priority <= 1) { Tones.tone(960, 220, 'square', v); setTimeout(() => Tones.tone(760, 220, 'square', v), 240); }
        else Tones.tone(880, 520, 'sine', v);
      }, m.priority <= 1 ? 500 : 1100);
      break;
    case 'pump': Pump.show(m); break;
    default: break;
  }
});


// Pump control panel ------------------------------------------------------------
const Pump = {
  info: null,
  dragging: false,
  show(m) {
    $('#pump').classList.toggle('hidden', !m.show);
    if (!m.show) { this.info = null; return; }
    const i = this.info = m.info;
    $('#pp-call').textContent = i.callsign;
    $('#pp-label').textContent = `${i.label} · ${i.plate}`;
    const wp = i.waterMax > 0 ? i.water / i.waterMax : 0;
    $('#pp-water').style.height = `${wp * 100}%`;
    $('#pp-water-t').textContent = i.waterMax > 0 ? `${i.water} / ${i.waterMax} L` : 'No tank';
    $('#pp-foam').style.height = `${i.foamMax > 0 ? (i.foam / i.foamMax) * 100 : 0}%`;
    $('#pp-foam-t').textContent = i.foamMax > 0 ? `${i.foam} / ${i.foamMax} L` : 'No foam';
    const out = i.pumpOn ? i.pressure : 0;
    const frac = Math.min(1, out / i.maxPressure);
    $('#pp-arc').style.strokeDashoffset = 283 * (1 - frac);
    $('#pp-needle').style.transform = `rotate(${-90 + frac * 180}deg)`;
    $('#pp-bar').textContent = out.toFixed(1);
    $('#pp-rpm').textContent = `${i.engine ? Math.round(i.pumpOn ? 850 + frac * 1650 : 750) : 0} rpm`;
    const eng = $('#pp-engage');
    eng.textContent = !i.hasPump ? 'No pump fitted' : i.pumpOn ? 'Pump engaged - disengage' : 'Engage pump';
    eng.classList.toggle('on', i.pumpOn);
    eng.disabled = !i.hasPump;
    const r = $('#pp-range');
    r.max = i.maxPressure;
    if (!this.dragging) r.value = i.pressure;
    $('#pp-set').textContent = `${Number(i.pressure).toFixed(1)} bar`;
    $('#pp-ratio').innerHTML = i.foamRatios.map((v) => `<button data-pp="foamRatio" data-v="${v}" class="${v === i.foamRatio ? 'on' : ''}">${v}%</button>`).join('');
    $('#pp-hyd').innerHTML = i.feed ? '<span class="ok-g">Connected</span>' : (i.hydrant ? 'In reach' : '<span class="mute">None in reach</span>');
    const hb = $('#pp-hyd-b');
    hb.dataset.pp = i.feed ? 'hydrantOff' : 'hydrant';
    hb.textContent = i.feed ? 'Disconnect hydrant' : 'Connect nearest hydrant';
    hb.disabled = !i.feed && (!i.hydrant || i.waterMax <= 0);
    const f = $('#pp-fill');
    f.textContent = i.tankFill ? 'Open' : 'Closed';
    f.classList.toggle('on', i.tankFill);
    $('#pp-relay').innerHTML = i.supplyFrom ? `<span class="ok-g">${esc(i.supplyFrom)}</span>` : '<span class="mute">None</span>';
    const canXfer = i.category === 'tanker' || i.category === 'tender';
    $('#pp-xfer-box').classList.toggle('hidden', !canXfer);
    $('#pp-xfer').innerHTML = i.transferTo ? `<span class="ok-g">${esc(i.transferTo)}</span>` : '<span class="mute">Off</span>';
    const xb = $('#pp-xfer-b');
    xb.dataset.pp = i.transferTo ? 'transferOff' : 'transfer';
    xb.textContent = i.transferTo ? 'Stop transfer' : 'Transfer to nearest appliance';
    $('#pp-del').innerHTML = i.deliveries.length ? i.deliveries.map((d) => `<tr><td>${esc(d.name)}</td><td>${esc(d.hose)}${d.agent === 'foam' ? ' (F)' : ''}</td><td>${d.length}</td><td class="${d.pressure < 2 ? 'low' : ''}">${Number(d.pressure).toFixed(1)}</td></tr>`).join('') : '<tr><td colspan="4" class="mute">No lines charged</td></tr>';
    $('#pp-reel').disabled = !i.reels || i.spraying || !i.hasPump;
    $('#pp-mon').disabled = !i.monitor || i.spraying;
    $('#pp-stow').disabled = !i.spraying;
    document.querySelectorAll('[data-v="main"],[data-v="hp"]').forEach((b) => { b.disabled = i.spraying || !i.hasPump || i.hoses <= 0; });
  },
  act(act, value) { return post('pump', { act, value }); },
};

document.addEventListener('click', (e) => {
  const b = e.target.closest('[data-pp]');
  if (!b || !Pump.info || b.disabled) return;
  const i = Pump.info;
  const a = b.dataset.pp;
  if (a === 'pump') Pump.act('pump', !i.pumpOn);
  else if (a === 'tankFill') Pump.act('tankFill', !i.tankFill);
  else if (a === 'foamRatio') Pump.act('foamRatio', Number(b.dataset.v));
  else if (a === 'up' || a === 'down') Pump.act('pressure', Math.max(0, Math.min(i.maxPressure, i.pressure + (a === 'up' ? 0.5 : -0.5))));
  else Pump.act(a, b.dataset.v);
});
$('#pp-range').addEventListener('input', (e) => { Pump.dragging = true; $('#pp-set').textContent = `${Number(e.target.value).toFixed(1)} bar`; });
$('#pp-range').addEventListener('change', (e) => { Pump.dragging = false; Pump.act('pressure', Number(e.target.value)); });
window.addEventListener('keydown', (e) => { if (e.key === 'Escape' && Pump.info) Pump.act('close'); });
