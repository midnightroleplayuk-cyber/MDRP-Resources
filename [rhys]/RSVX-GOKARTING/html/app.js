(() => {
  const $ = (id) => document.getElementById(id);
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

  const fmt = (ms) => {
    if (ms == null) return '-';
    const m = Math.floor(ms / 60000);
    return m + ':' + ((ms % 60000) / 1000).toFixed(3).padStart(6, '0');
  };
  const fmtGap = (g) => {
    if (!g) return '';
    if (g.laps) return '+' + g.laps + (g.laps === 1 ? ' LAP' : ' LAPS');
    return '+' + (g.ms / 1000).toFixed(3);
  };
  const fmtClock = (ms) => {
    const s = Math.max(0, Math.ceil(ms / 1000));
    return Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0');
  };

  let me = 0;
  let lapStart = null;      // performance.now() when the current lap began
  let frozenUntil = 0;      // keep the finished lap on screen for a moment
  let clockEnd = null;      // performance.now() when the session clock hits zero
  let clockText = '';
  let toastTimer, boardTimer;

  function tick() {
    const now = performance.now();
    if (lapStart !== null && now >= frozenUntil) {
      const el = $('l-time');
      el.className = '';
      el.textContent = fmt(now - lapStart);
    }
    $('t-clock').textContent = clockEnd !== null ? fmtClock(clockEnd - now) : clockText;
    requestAnimationFrame(tick);
  }
  requestAnimationFrame(tick);

  function resetLapBox() {
    lapStart = null;
    frozenUntil = 0;
    $('l-time').className = '';
    $('l-time').textContent = '0:00.000';
    $('l-lap').textContent = 'OUT LAP';
    $('l-last').textContent = '-';
    $('l-best').textContent = '-';
    ['s1', 's2', 's3'].forEach((id) => { $(id).className = 'sec'; $(id).lastElementChild.textContent = '-'; });
  }

  function toast(text, sub, warn) {
    const el = $('toast');
    el.firstElementChild.textContent = text;
    el.lastElementChild.textContent = sub || '';
    el.className = warn ? 'warn' : '';
    el.hidden = false;
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => { el.hidden = true; }, 3500);
  }

  function standings(snap) {
    if (!snap) { $('t-rows').innerHTML = ''; return; }
    $('t-mode').textContent = snap.label.toUpperCase();
    $('t-flag').dataset.flag = snap.state === 'chequered' || snap.state === 'results' ? 'chequered' : snap.flag;

    if (snap.remaining != null) {
      clockEnd = performance.now() + snap.remaining;
    } else {
      clockEnd = null;
      const lead = snap.rows[0];
      if (snap.paused) clockText = 'STOPPED';
      else if (snap.laps && lead) clockText = 'LAP ' + Math.min(lead.laps + 1, snap.laps) + '/' + snap.laps;
      else clockText = '';
    }

    $('t-rows').innerHTML = snap.rows.map((r, i) => {
      const cls = [r.src === me ? 'me' : '', r.fin ? 'fin' : '', r.dsq ? 'dsq' : ''].join(' ');
      let right;
      if (r.dsq) right = 'DSQ';
      else if (i === 0) right = snap.mode === 'race' ? (r.last ? fmt(r.last) : '') : fmt(r.best);
      else right = fmtGap(r.gap) || (snap.mode === 'race' ? '' : fmt(r.best));
      return `<li class="${cls}"><span class="pos">${i + 1}</span><span class="no">${r.no}</span>` +
        `<span class="name">${esc(r.name).toUpperCase()}</span><span class="gap">${right}</span></li>`;
    }).join('');
  }

  function board(kicker, title, head, rows, closable, holdMs) {
    $('b-kicker').textContent = kicker;
    $('b-title').textContent = title;
    $('b-head').innerHTML = '<tr>' + head.map((h) => `<th class="${h[1] || ''}">${h[0]}</th>`).join('') + '</tr>';
    $('b-rows').innerHTML = rows.length ? rows.join('') : `<tr><td class="empty" colspan="${head.length}">No laps set yet</td></tr>`;
    $('b-close').hidden = !closable;
    $('board').hidden = false;
    clearTimeout(boardTimer);
    if (holdMs) boardTimer = setTimeout(() => { $('board').hidden = true; }, holdMs);
  }

  function closeBoard() {
    if ($('board').hidden) return;
    $('board').hidden = true;
    if (!$('b-close').hidden && typeof GetParentResourceName === 'function') {
      fetch(`https://${GetParentResourceName()}/close`, { method: 'POST', body: '{}' });
    }
  }
  $('b-close').addEventListener('click', closeBoard);
  window.addEventListener('keyup', (e) => {
    if (e.key !== 'Escape' && e.key !== 'Backspace') return;
    if (!$('panel').hidden) { if (e.key === 'Escape') send('close'); return; }
    closeBoard();
  });

  const handlers = {
    hud(d) {
      if (d.me) me = d.me;
      $('hud').hidden = !d.show;
      document.body.classList.toggle('spectator', !!d.spectator);
      if (!d.show) { $('lights').hidden = true; $('toast').hidden = true; return; }
      if (!d.spectator) {
        resetLapBox();
        $('l-no').textContent = d.no;
        $('t-mode').textContent = (d.label || '').toUpperCase();
      }
    },
    standings(d) { if (d.me) me = d.me; standings(d.data); },
    lapstart(d) {
      lapStart = performance.now();
      $('l-lap').textContent = 'LAP ' + d.no;
      // the sector cells keep the finished lap's colours until S1 of the new lap comes in
    },
    sector(d) {
      if (d.k === 1) ['s2', 's3'].forEach((id) => { $(id).className = 'sec'; $(id).lastElementChild.textContent = '-'; });
      const el = $('s' + d.k);
      el.className = 'sec ' + d.class;
      el.lastElementChild.textContent = (d.ms / 1000).toFixed(3);
    },
    lap(d) {
      const lap = d.lap, el = $('l-time');
      frozenUntil = performance.now() + 3000;
      if (lap.invalid) { el.className = 'bad'; el.textContent = 'INVALID'; return; }
      el.textContent = fmt(lap.ms);
      el.className = lap.sb ? 'sb' : lap.pb ? 'pb' : 'done';
      $('l-last').textContent = fmt(lap.ms);
      $('l-best').textContent = fmt(lap.best);
    },
    lights(d) {
      const el = $('lights');
      el.hidden = false;
      el.className = d.go ? 'go' : d.n === 0 ? 'ready' : '';
      [...el.children].forEach((lamp, i) => lamp.classList.toggle('on', !d.go && i < d.n));
      if (d.go) setTimeout(() => { el.hidden = true; }, 1800);
    },
    flag(d) {
      $('t-flag').dataset.flag = d.flag;
      if (d.flag === 'yellow') toast('YELLOW FLAG', 'slow down, no overtaking');
      else if (d.flag === 'red') toast('RED FLAG', 'session stopped, pit speed', true);
      else if (d.flag === 'green' && !$('hud').hidden && lapStart !== null) toast('GREEN FLAG', 'track clear');
    },
    toast(d) { toast(d.text, d.sub, d.warn); },
    results(d) {
      if (d.me) me = d.me;
      const race = d.data.mode === 'race';
      const first = d.data.rows[0];
      const rows = d.data.rows.map((r) => {
        let gap = '';
        if (r.dsq) gap = 'DSQ';
        else if (race) gap = r.pos === 1 ? '' : (first.laps - r.laps > 0 ? '+' + (first.laps - r.laps) + ' LAP' : '');
        else if (r.pos > 1 && r.best && first.best) gap = '+' + ((r.best - first.best) / 1000).toFixed(3);
        return `<tr class="${r.src === me ? 'me' : ''}"><td class="p">${r.dsq ? '-' : r.pos}</td><td>${r.no}</td>` +
          `<td>${esc(r.name).toUpperCase()}</td><td class="n">${r.laps}</td><td class="n t">${fmt(r.best)}</td><td class="n">${gap}</td></tr>`;
      });
      board('CLASSIFICATION', d.data.label.toUpperCase(),
        [['POS'], ['KART'], ['DRIVER'], ['LAPS', 'n'], ['BEST LAP', 'n'], ['GAP', 'n']], rows, false, d.hold);
    },
    records(d) {
      const rows = d.rows.map((r, i) =>
        `<tr><td class="p">${i + 1}</td><td>${esc(r.name).toUpperCase()}</td><td class="n t">${fmt(r.lap_ms)}</td>` +
        `<td class="n">${r.s1_ms ? (r.s1_ms / 1000).toFixed(3) : '-'}</td><td class="n">${r.s2_ms ? (r.s2_ms / 1000).toFixed(3) : '-'}</td>` +
        `<td class="n">${r.s3_ms ? (r.s3_ms / 1000).toFixed(3) : '-'}</td><td class="n">${esc(r.set_on || '')}</td></tr>`);
      board('LAP RECORDS', 'FASTEST LAPS',
        [['POS'], ['DRIVER'], ['LAP', 'n'], ['S1', 'n'], ['S2', 'n'], ['S3', 'n'], ['SET', 'n']], rows, true);
    },
  };

  // ---------------------------------------------------------------- race control screen
  const send = (action, extra) => {
    if (typeof GetParentResourceName !== 'function') return;
    fetch(`https://${GetParentResourceName()}/panel`, { method: 'POST', body: JSON.stringify(Object.assign({ action }, extra || {})) });
  };
  let modes = [];
  let pstate = null;
  let pview = '';
  const form = { mode: 'race', laps: 8, minutes: 5, collisions: true, gridFromQuali: false, spectate: false };
  const STATUS = { lobby: 'SIGNING ON', grid: 'ON THE GRID', green: 'ON TRACK', chequered: 'CHEQUERED FLAG', results: 'FINISHED' };

  function renderCreate() {
    const st = pstate, m = modes.find((x) => x.key === form.mode) || modes[0];
    let opts = '';
    if (form.mode === 'race') opts += `<div class="opt"><span>Laps</span><div class="step"><button data-step="laps" data-by="-1">&minus;</button><b>${form.laps}</b><button data-step="laps" data-by="1">+</button></div></div>`;
    if (m.timed) opts += `<div class="opt"><span>Minutes</span><div class="step"><button data-step="minutes" data-by="-1">&minus;</button><b>${form.minutes}</b><button data-step="minutes" data-by="1">+</button></div></div>`;
    if (form.mode !== 'timetrial') opts += `<div class="opt"><span>Karts can make contact</span><button class="tick ${form.collisions ? 'on' : ''}" data-tick="collisions">&#10003;</button></div>`;
    if (form.mode === 'race' && st.hasQuali) opts += `<div class="opt"><span>Grid from last qualifying</span><button class="tick ${form.gridFromQuali ? 'on' : ''}" data-tick="gridFromQuali">&#10003;</button></div>`;
    if (st.marshal) opts += `<div class="opt"><span>Run it without driving</span><button class="tick ${form.spectate ? 'on' : ''}" data-tick="spectate">&#10003;</button></div>`;

    $('p-title').textContent = 'NEW SESSION';
    $('p-body').innerHTML =
      `<p class="p-label">SESSION TYPE</p><div class="modes">` +
      modes.map((x) => `<button class="mode ${x.key === form.mode ? 'on' : ''}" data-mode="${x.key}"><b>${esc(x.label)}</b><span>${esc(x.blurb || '')}</span></button>`).join('') +
      `</div>` + (opts ? `<p class="p-label">SETTINGS</p><div class="opts">${opts}</div>` : '') +
      `<button class="go" data-act="create">${form.mode === 'timetrial' ? 'START TIME TRIAL' : 'CREATE SESSION'}</button>`;
  }

  function renderSession() {
    const st = pstate, s = st.session;
    const lobby = s.state === 'lobby';
    const boss = st.owner || st.marshal;
    const late = s.state === 'green' && (s.mode === 'timetrial' || s.mode === 'practice');
    const length = s.laps ? s.laps + ' LAPS' : s.minutes ? s.minutes + ' MIN' : 'OPEN';

    const rows = s.rows.map((r) =>
      `<li class="${r.src === st.me ? 'me' : ''}"><span class="no">${r.no}</span><span>${esc(r.name).toUpperCase()}</span>` +
      `<span class="tag">${r.src === s.host ? 'HOST' : r.dsq ? 'EXCLUDED' : r.best ? fmt(r.best) : ''}</span></li>`).join('');

    let buttons = '';
    if (lobby) {
      if (boss) buttons += `<button class="go" data-act="start" ${s.rows.length ? '' : 'disabled'}>START ${s.label.toUpperCase()}</button>`;
      const side = [];
      if (st.joined) side.push(`<button class="go quiet" data-act="leave">WITHDRAW</button>`);
      else side.push(`<button class="go ${boss ? 'quiet' : ''}" data-act="join" ${s.rows.length >= s.max ? 'disabled' : ''}>SIGN ON</button>`);
      if (boss) side.push(`<button class="go quiet" data-act="finish">CANCEL SESSION</button>`);
      buttons += `<div class="row ${side.length === 1 ? 'one' : ''}">${side.join('')}</div>`;
    } else {
      const side = [];
      if (st.joined && st.driving) side.push(`<button class="go quiet" data-act="leave">RETIRE</button>`);
      else if (late) side.push(`<button class="go" data-act="join" ${s.rows.length >= s.max ? 'disabled' : ''}>TAKE A KART</button>`);
      if (!st.driving) side.push(`<button class="go quiet" data-act="watch">${st.watching ? 'HIDE LIVE TIMING' : 'WATCH LIVE TIMING'}</button>`);
      if (boss && s.state === 'green') side.push(`<button class="go quiet" data-act="finish">${s.mode === 'timetrial' ? 'END TIME TRIAL' : 'SHOW CHEQUERED FLAG'}</button>`);
      buttons += `<div class="row ${side.length === 1 ? 'one' : ''}">${side.join('')}</div>`;
    }

    const hint = lobby && !boss ? `<p class="note">Waiting for ${esc(s.hostName || 'the host')} to start. Karts are handed out on the grid when the session begins.</p>` : '';

    $('p-title').textContent = s.label.toUpperCase();
    $('p-body').innerHTML =
      `<div class="strip"><div>STATUS<b>${STATUS[s.state] || ''}</b></div><div>LENGTH<b>${length}</b></div>` +
      `<div>CONTACT<b>${s.collisions ? 'ON' : 'GHOST'}</b></div><div>HOST<b>${esc(s.hostName || '-')}</b></div></div>` +
      `<p class="p-label">DRIVERS ${s.rows.length}/${s.max}</p><ol class="grid">${rows || '<li class="empty">Nobody has signed on yet</li>'}</ol>` + hint + buttons;
  }

  function renderPanel() {
    const st = pstate;
    $('p-track').textContent = st.track && st.track.label ? st.track.label.toUpperCase() : 'RSVX KARTING';
    let view;
    if (!st.placed) view = 'unplaced';
    else if (st.session) view = 'session';
    else if (st.canHost) view = 'create';
    else view = 'closed';

    if (view === 'session') renderSession();
    else if (view === 'create') { if (pview !== 'create') renderCreate(); }
    else {
      $('p-title').textContent = 'RACE CONTROL';
      $('p-body').innerHTML = `<p class="note">${view === 'unplaced' ? 'The circuit has not been placed yet. An admin needs to do that first.' : 'The track is free, but only a marshal can open a session here.'}</p>`;
    }
    pview = view;

    $('p-foot').innerHTML = (st.placed ? `<button data-act="records">LAP RECORDS</button>` : '') + `<span class="gap"></span>` +
      (st.marshal || st.admin ? `<button data-act="tools">${st.marshal ? 'MARSHAL TOOLS' : 'ADMIN TOOLS'}</button>` : '');
  }

  $('panel').addEventListener('click', (e) => {
    const el = e.target.closest('button');
    if (!el || el.disabled) return;
    const d = el.dataset;
    if (el.id === 'p-close') return send('close');
    if (d.mode) {
      form.mode = d.mode;
      const m = modes.find((x) => x.key === d.mode);
      if (m.laps) form.laps = m.laps;
      if (m.minutes) form.minutes = m.minutes;
      return renderCreate();
    }
    if (d.step) {
      const max = d.step === 'laps' ? 50 : 30;
      form[d.step] = Math.min(max, Math.max(1, form[d.step] + Number(d.by)));
      return renderCreate();
    }
    if (d.tick) { form[d.tick] = !form[d.tick]; return renderCreate(); }
    if (d.act === 'create') return send('create', { opts: Object.assign({}, form) });
    if (d.act) send(d.act);
  });

  handlers.panel = (d) => {
    if (!d.show) { $('panel').hidden = true; pview = ''; return; }
    if (d.modes) modes = d.modes;
    pstate = d.state;
    $('panel').hidden = false;
    renderPanel();
  };

  window.addEventListener('message', (e) => {
    const fn = e.data && handlers[e.data.a];
    if (fn) fn(e.data);
  });

  // Open html/index.html?demo in a browser to restyle the HUD without the game.
  if (location.search.includes('demo')) {
    document.body.style.background = '#4b4e55';
    const post = (d) => window.postMessage(d, '*');
    const names = ['Rhys Lloyd', 'Tom Hale', 'Priya Nair', 'Dan Okafor', 'Megan Price', 'Sam Whitlock'];
    post({ a: 'hud', show: true, mode: 'race', label: 'Race', no: 4, laps: 8, me: 3 });
    post({ a: 'standings', me: 3, data: { mode: 'race', label: 'Race', state: 'green', flag: 'green', laps: 8, rows: names.map((n, i) => ({
      src: i + 1, no: [7, 2, 4, 9, 1, 5][i], name: n, laps: i === 5 ? 3 : 4, last: 31240 + i * 180, best: 30980 + i * 150,
      gap: i === 0 ? null : i === 5 ? { laps: 1 } : { ms: i * 1370 + 212 }, fin: false, dsq: false })) } });
    post({ a: 'lapstart', no: 5 });
    post({ a: 'sector', k: 1, ms: 9812, class: 'sb' });
    post({ a: 'sector', k: 2, ms: 11204, class: 'pb' });
    if (location.search.includes('lights')) post({ a: 'lights', n: 3 });
    const demoModes = [
      { key: 'race', label: 'Race', blurb: 'Grid start under the lights. First to the flag wins.', laps: 8 },
      { key: 'qualifying', label: 'Qualifying', blurb: 'Fastest lap sets the grid for the next race.', timed: true, minutes: 4 },
      { key: 'practice', label: 'Practice', blurb: 'Open track. Drivers can sign on late.', timed: true, minutes: 5 },
      { key: 'timetrial', label: 'Time Trial', blurb: 'Ghost karts, no contact. Chase the lap record.' }];
    if (location.search.includes('create')) { post({ a: 'hud', show: false }); post({ a: 'panel', show: true, modes: demoModes,
      state: { placed: true, canHost: true, hasQuali: true, marshal: false, me: 3 } }); }
    if (location.search.includes('lobby')) { post({ a: 'hud', show: false }); post({ a: 'panel', show: true, modes: demoModes,
      state: { placed: true, canHost: true, owner: true, joined: true, me: 1, session: { mode: 'race', label: 'Race', state: 'lobby', laps: 8, collisions: true,
        host: 1, hostName: 'Rhys Lloyd', max: 10, rows: names.slice(0, 4).map((n, i) => ({ src: i + 1, no: i + 1, name: n })) } } }); }
    if (location.search.includes('results')) post({ a: 'results', me: 3, data: { mode: 'race', label: 'Race', rows: names.map((n, i) => ({
      pos: i + 1, src: i + 1, no: [7, 2, 4, 9, 1, 5][i], name: n, laps: i === 5 ? 7 : 8, best: 30980 + i * 150, dsq: false })) } });
  }
})();
