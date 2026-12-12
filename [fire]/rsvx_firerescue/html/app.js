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

window.addEventListener('message', (e) => {
  const m = e.data || {};
  switch (m.type) {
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
