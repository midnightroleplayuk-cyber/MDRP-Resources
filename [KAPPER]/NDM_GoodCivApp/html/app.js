/* GoodCiv phone app. Talks to its own server (server/main.lua) through ApexPhone.call, and gets live
   updates with ApexPhone.on('event:state' | 'event:stats'). Plain ES5 like the SDK. */
(function () {
  'use strict';
  var $ = function (id) { return document.getElementById(id); };
  var list = ApexPhone.util.list;

  var S = {
    tab: 'respond', state: null, stats: null, period: 'month', open: null, paused: false,
    settings: { alerts: true, outcomes: true, sound: true }, lastSaves: null, activeId: null, seenAlerts: {}
  };

  var pages = { respond: $('pageRespond'), stats: $('pageStats'), leaders: $('pageLeaders'), defibs: $('pageDefibs') };
  var titles = { respond: 'Respond', stats: 'Impact', leaders: 'Leaderboard', defibs: 'Public defibs' };

  /* ---------- requests to our own server ----------
     Not ApexPhone.call: apex_phone refuses RegisterAppRPC handlers from other resources. The page is served
     from nui://<resource>/ (newer CEF: https://cfx-nui-<resource>/), so POST to that resource's NUI callback,
     which client/main.lua relays to the server. */
  var RES = (function () {
    var m = /[?&]res=([\w.-]+)/.exec(location.search || '');   /* set by server/main.lua in the app url */
    if (m) return m[1];
    var h = (location.hostname || '').replace(/^cfx-nui-/, '');
    return h && h !== 'apex_phone' ? h : 'NDM_GoodCivApp';
  })();
  function rpc(name, data) {
    return fetch('https://' + RES + '/call', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify({ name: name, data: data || {} })
    }).then(function (r) { return r.text(); }, function () { var e = new Error('nophone'); e.code = ApexPhone.inPhone ? 'timeout' : 'nophone'; throw e; })
      .then(function (txt) {
        /* empty body = nobody answered the callback (client script not loaded, or wrong resource) */
        var res; try { res = txt ? JSON.parse(txt) : null; } catch (err) { res = null; }
        if (!res) { console.warn('[goodcivapp] empty reply from https://' + RES + '/call'); var x = new Error('norelay'); x.code = 'norelay'; throw x; }
        if (res && res.error) { var e = new Error(res.error); e.code = res.error; throw e; }
        return res;
      });
  }

  /* ---------- helpers ---------- */
  function sound(n) { if (S.settings.sound) ApexPhone.sound(n); }
  function toast(msg) { var t = $('toast'); t.textContent = msg; t.classList.add('in'); clearTimeout(toast.t); toast.t = setTimeout(function () { t.classList.remove('in'); }, 2000); }
  var MSG = {
    norelay: 'GoodCiv app not loaded. Reconnect to the server and try again.',
    unavailable: 'That call is no longer available.', offline: 'GoodCiv is offline right now.',
    noplayer: 'Your character is still loading.', nohandler: 'The GoodCiv app server is not running.',
    ratelimit: 'Too fast. Try again in a moment.', timeout: 'No signal. Try again.', nophone: 'Open this inside the phone.'
  };
  function fail(e) { var code = e && e.code ? e.code : String(e); toast(MSG[code] || ('Error: ' + code)); sound('error'); }
  function dist(m) { if (m == null) return '?'; return m >= 1000 ? (m / 1000).toFixed(1) + ' km' : m + ' m'; }
  function ago(ms) { var d = Math.max(0, Date.now() - ms); if (d < 60e3) return 'just now'; if (d < 3600e3) return Math.floor(d / 60e3) + ' min ago'; return Math.floor(d / 3600e3) + ' h ago'; }
  function day(ms) { var d = new Date(ms); return d.toLocaleDateString(undefined, { day: 'numeric', month: 'short' }); }
  function plural(n, one, many) { return n + ' ' + (n === 1 ? one : many); }
  function el(tag, cls, text) { var e = document.createElement(tag); if (cls) e.className = cls; if (text != null) e.textContent = text; return e; }
  function icon(path) { var d = el('div', 'ap-li-icon'); d.innerHTML = '<svg viewBox="0 0 24 24">' + path + '</svg>'; return d; }
  var SVG_SIREN = '<path d="M7 18v-6a5 5 0 0 1 10 0v6"/><path d="M5 18h14"/>';
  var SVG_AED = '<rect x="4" y="4" width="16" height="16" rx="3"/><path d="M13 7l-3 5h4l-3 5"/>';
  function fillTags(box, tags) {
    box.textContent = '';
    list(tags).forEach(function (t) { box.appendChild(el('span', 'gc-tag', t)); });
  }
  function press(el, e) { var r = el.getBoundingClientRect(); el.style.setProperty('--px', (e.clientX - r.left) + 'px'); el.style.setProperty('--py', (e.clientY - r.top) + 'px'); el.classList.remove('ap-press'); void el.offsetWidth; el.classList.add('ap-press'); }

  /* ---------- tabs ---------- */
  function go(tab) {
    if (!pages[tab]) return;
    S.tab = tab;
    Object.keys(pages).forEach(function (k) { pages[k].hidden = k !== tab; });
    Array.prototype.forEach.call(document.querySelectorAll('.ap-tab'), function (t) { t.classList.toggle('on', t.getAttribute('data-tab') === tab); });
    $('navTitle').textContent = titles[tab];
    onScroll();
    if (tab === 'stats') loadStats();
    if (tab === 'leaders') loadLeaders();
    if (tab === 'defibs') loadDefibs();
    sound('click');
  }
  $('tabbar').addEventListener('click', function (e) { var t = e.target.closest('.ap-tab'); if (t) go(t.getAttribute('data-tab')); });
  $('tabbar').addEventListener('pointerdown', function (e) { var p = e.target.closest('.ap-tb-pill'); if (p) press(p, e); });
  function onScroll() { var p = pages[S.tab]; $('nav').classList.toggle('ap-show-title', p.scrollTop > 38); $('nav').classList.toggle('ap-solid', p.scrollTop > 6); }
  Object.keys(pages).forEach(function (k) { pages[k].addEventListener('scroll', onScroll, { passive: true }); });

  /* ---------- respond: duty, current call, alerts ---------- */
  function stepOf(a) {
    if (a.transport) return { key: 'handover', text: 'Drive to ' + a.transport, sub: 'Press G at the hospital to hand over' };
    if (!a.assessed) return { key: 'assess', text: 'Assess the patient', sub: 'Check if they are breathing' };
    if (!a.breathing) return { key: 'treat', text: 'Start CPR', sub: 'They are not breathing' };
    if (a.bleeding === 'major') return { key: 'treat', text: 'Control the bleeding', sub: 'Apply a tourniquet' };
    if (!a.conscious) return { key: 'transport', text: 'Get them to hospital', sub: 'Try to rouse them, or load them into a vehicle' };
    return { key: 'transport', text: 'Patient stable', sub: 'Load them into a vehicle for the hospital' };
  }
  var ORDER = ['assess', 'treat', 'transport', 'handover'];

  function renderActive(a) {
    $('activeWrap').hidden = !a;
    $('alertsWrap').hidden = !!a;
    if (!a) {
      if (S.activeId != null) { ApexPhone.activity.stop('goodciv-call'); S.activeId = null; }
      return;
    }
    var st = stepOf(a);
    $('aStep').textContent = st.text;
    var far = a.distance != null && a.distance > 25 && !a.transport;
    $('aMeta').textContent = (far ? 'En route, ' + dist(a.distance) + ' away. ' : '') + st.sub;
    fillTags($('aTags'), a.tags);
    var idx = ORDER.indexOf(st.key);
    Array.prototype.forEach.call($('aSteps').children, function (d, i) { d.classList.toggle('done', i < idx); d.classList.toggle('now', i === idx); });
    $('btnActiveWaypoint').classList.toggle('ap-dis', a.x == null);
    var data = { title: 'GoodCiv call', subtitle: st.text, state: a.transport ? 'Transport' : 'Responding', icon: 'ndm_goodciv', progress: (idx + 1) / ORDER.length };
    if (S.activeId !== a.id) { ApexPhone.activity.start('goodciv-call', data); S.activeId = a.id; }
    else ApexPhone.activity.update('goodciv-call', data);
  }

  function alertRow(a) {
    var row = el('div', 'ap-li ap-has-icon gc-alert');
    row.appendChild(icon(SVG_SIREN));
    var body = el('div', 'ap-li-body');
    body.appendChild(el('div', 'ap-li-label', list(a.tags).join(', ') || 'Medical emergency'));
    body.appendChild(el('div', 'ap-li-sub', a.responders + ' of ' + (a.max || 2) + ' responding' + (a.hospital ? ', near ' + a.hospital : '')));
    row.appendChild(body);
    var right = el('div', 'gc-alert-right');
    right.appendChild(el('span', 'gc-alert-dist', dist(a.distance)));
    right.appendChild(el('span', 'gc-alert-time', ago(a.at)));
    row.appendChild(right);
    row.onclick = function () { openAlert(a.id); };
    if (!S.seenAlerts[a.id]) { S.seenAlerts[a.id] = true; row.classList.add('ap-new'); }
    return row;
  }

  function renderState(st) {
    S.state = st;
    var on = st && st.running;
    $('offline').hidden = !!on;
    $('dutyGroup').hidden = !on;
    if (!on) {
      $('respondSub').textContent = 'Offline';
      $('activeWrap').hidden = true; $('alertsWrap').hidden = true; $('dutyFoot').textContent = '';
      setBadge(0);
      return;
    }
    if (st.name) $('aboutName').textContent = st.name;
    $('aboutMedics').textContent = String(st.medics || 0);
    $('tabDefibs').hidden = st.defibs === false;

    var t = $('dutyToggle');
    t.checked = !!st.onDuty;
    t.disabled = !st.certified && !st.onDuty;
    $('dutyRow').classList.toggle('ap-dis', t.disabled);
    if (!st.certified) {
      $('dutySub').textContent = 'Not certified';
      $('dutyFoot').textContent = 'Visit a GoodCiv sign-up point and pass the first aid quiz to become a volunteer.';
    } else if (st.onDuty) {
      $('dutySub').textContent = 'You will receive emergency alerts';
      $('dutyFoot').textContent = st.medics > 0 ? 'Paramedics are on duty, so alerts go to them first.' : 'No paramedics on duty: you may be the first on scene.';
    } else {
      $('dutySub').textContent = st.ineligible || 'Off duty';
      $('dutyFoot').textContent = 'Go on duty to be alerted when someone nearby is unconscious, not breathing or bleeding heavily.';
    }

    var alerts = list(st.alerts);
    $('respondSub').textContent = st.active ? 'Responding to a call' : !st.onDuty ? 'Off duty' : alerts.length ? plural(alerts.length, 'emergency nearby', 'emergencies nearby') : 'On duty, all quiet';

    renderActive(st.active);

    var box = $('alertList');
    box.textContent = '';
    alerts.forEach(function (a) { box.appendChild(alertRow(a)); });
    box.hidden = alerts.length === 0;
    $('alertsEmpty').hidden = alerts.length > 0;
    $('alertsEmptyText').textContent = st.onDuty ? 'You\'ll get a notification when someone nearby needs help.' : 'Go on duty to receive emergency alerts.';
    setBadge(alerts.length);

    if (S.open != null) {
      var still = alertById(S.open);
      if (still) fillAlert(still); else closeAlert();
    }
  }

  function setBadge(n) { $('tabBadge').textContent = n > 0 ? String(n) : ''; ApexPhone.setBadge(n); }

  function loadState() { return rpc('state').then(renderState).catch(fail); }

  $('dutyToggle').addEventListener('change', function () {
    var t = $('dutyToggle');
    t.disabled = true;
    rpc('duty').then(function (r) {
      renderState(r.state);
      sound(r.state && r.state.onDuty ? 'success' : 'click');
      toast(r.state && r.state.onDuty ? 'You are on duty' : 'You are off duty');
    }).catch(function (e) { fail(e); loadState(); });
  });

  /* ---------- alert sheet ---------- */
  function alertById(id) { var a = S.state ? list(S.state.alerts) : []; for (var i = 0; i < a.length; i++) if (a[i].id === id) return a[i]; return null; }
  function fillAlert(a) {
    $('dTitle').textContent = list(a.tags).join(', ') || 'Medical emergency';
    $('dMeta').textContent = 'Alerted ' + ago(a.at);
    fillTags($('dTags'), []);
    $('dDist').textContent = dist(a.distance);
    $('dResp').textContent = a.responders + ' of ' + (a.max || 2);
    $('dHosp').textContent = a.hospital || '-';
    $('btnAlertWaypoint').classList.toggle('ap-dis', a.x == null);
  }
  function openAlert(id) { var a = alertById(id); if (!a) return; S.open = id; fillAlert(a); $('alertSheet').classList.add('in'); sound('click'); }
  function closeAlert() { S.open = null; $('alertSheet').classList.remove('in'); }
  $('alertSheetClose').addEventListener('click', closeAlert);
  $('alertSheet').addEventListener('click', function (e) { if (e.target === $('alertSheet')) closeAlert(); });

  $('btnAccept').addEventListener('click', function () {
    var id = S.open; if (id == null) return;
    var b = $('btnAccept'); b.classList.add('ap-dis');
    rpc('accept', { id: id }).then(function (r) {
      closeAlert(); renderState(r.state); sound('success'); toast('Responding. Follow the GPS route.');
    }).catch(function (e) { closeAlert(); fail(e); loadState(); }).then(function () { b.classList.remove('ap-dis'); });
  });
  $('btnDecline').addEventListener('click', function () {
    var id = S.open; if (id == null) return;
    rpc('decline', { id: id }).then(function (r) { closeAlert(); renderState(r.state); toast('Declined'); }).catch(fail);
  });
  $('btnAlertWaypoint').addEventListener('click', function () {
    var a = alertById(S.open); if (!a || a.x == null) return;
    ApexPhone.setWaypoint(a.x, a.y, 'GoodCiv emergency'); toast('Waypoint set');
  });

  /* ---------- current call buttons ---------- */
  $('btnActiveWaypoint').addEventListener('click', function () {
    var a = S.state && S.state.active; if (!a || a.x == null) return;
    ApexPhone.setWaypoint(a.x, a.y, 'GoodCiv patient'); toast('Waypoint set');
  });
  $('btnAbandon').addEventListener('click', function () { $('confirmAbandon').classList.add('in'); });
  $('abandonNo').addEventListener('click', function () { $('confirmAbandon').classList.remove('in'); });
  $('abandonYes').addEventListener('click', function () {
    $('confirmAbandon').classList.remove('in');
    rpc('abandon').then(function (r) { renderState(r.state); toast('You stood down'); }).catch(fail);
  });

  /* ---------- stats ---------- */
  function renderStats(st) {
    if (!st) return;
    S.stats = st;
    var saves = st.saves || 0;
    $('sSaves').textContent = String(saves);
    $('sSavesLabel').textContent = saves === 1 ? 'life saved' : 'lives saved';
    var sub = [];
    if (st.rank) sub.push('#' + st.rank + ' on the server');
    if (st.lastSave) sub.push('last save ' + day(st.lastSave));
    $('sHeroSub').textContent = sub.join(' · ');
    $('statsSub').textContent = saves > 0 ? 'Thank you for volunteering' : 'Every save counts';
    Array.prototype.forEach.call(document.querySelectorAll('#statGrid .ap-stat'), function (d) { d.textContent = String(st[d.getAttribute('data-k')] || 0); });
    if (S.lastSaves != null && saves > S.lastSaves) {
      var hero = document.querySelector('.gc-hero'); hero.classList.remove('ap-new'); void hero.offsetWidth; hero.classList.add('ap-new');
    }
    S.lastSaves = saves;
    ApexPhone.widget({
      id: 'saves', name: 'Lives saved', size: '2x2', template: 'stat',
      data: { title: 'Lives saved', value: String(saves), sub: st.rank ? '#' + st.rank + ' GoodCiv volunteer' : 'GoodCiv volunteer', color: '#00A651' }
    });
  }
  function loadStats() { return rpc('stats').then(renderStats).catch(fail); }

  /* ---------- leaderboard ---------- */
  function renderLeaders(r) {
    var box = $('lbList'); box.textContent = '';
    var rows = list(r && r.rows);
    rows.forEach(function (p) {
      var row = el('div', 'ap-li ap-static' + (p.rank <= 3 ? ' gc-top' + p.rank : '') + (p.me ? ' gc-me' : ''));
      row.appendChild(el('div', 'gc-rank', String(p.rank)));
      var body = el('div', 'ap-li-body'); body.appendChild(el('div', 'ap-li-label', p.name + (p.me ? ' (you)' : ''))); row.appendChild(body);
      row.appendChild(el('div', 'gc-lb-val', String(p.value)));
      box.appendChild(row);
    });
    box.hidden = rows.length === 0;
    $('lbEmpty').hidden = rows.length > 0;
    var me = r && r.me;
    var when = S.period === 'month' ? 'this month' : 'in total';
    $('lbMe').textContent = me && me.value > 0
      ? 'You are #' + me.rank + ' with ' + plural(me.value, 'life', 'lives') + ' saved ' + when + '.'
      : 'You haven\'t saved a life ' + when + ' yet.';
  }
  function loadLeaders() { return rpc('leaderboard', { period: S.period }).then(renderLeaders).catch(fail); }
  $('segPeriod').addEventListener('click', function (e) {
    var d = e.target.closest('[data-p]'); if (!d) return;
    S.period = d.getAttribute('data-p');
    Array.prototype.forEach.call($('segPeriod').children, function (x) { x.classList.toggle('on', x === d); });
    sound('click'); loadLeaders();
  });

  /* ---------- defibs ---------- */
  var DSTATE = { ready: ['Available', 'ap-pill ap-green'], out: ['In use', 'ap-pill ap-orange'], restock: ['Needs restock', 'ap-pill gc-pill-red'] };
  function renderDefibs(r) {
    var box = $('defibList'); box.textContent = '';
    var items = list(r && r.items);
    if (!r || r.enabled === false || r.running === false) {
      $('defibSub').textContent = 'Not available';
      $('defibEmptyText').textContent = 'The public defibrillator network is offline.';
    } else {
      $('defibSub').textContent = r.unlocked ? 'Unlocked: no paramedics on duty' : 'Locked while paramedics are on duty';
      $('defibEmptyText').textContent = 'There are no public defibrillator cabinets on the map yet.';
    }
    items.forEach(function (d) {
      var s = DSTATE[d.state] || DSTATE.ready;
      var row = el('div', 'ap-li ap-has-icon gc-defib gc-' + d.state);
      row.appendChild(icon(SVG_AED));
      var body = el('div', 'ap-li-body');
      body.appendChild(el('div', 'ap-li-label', d.label));
      body.appendChild(el('div', 'ap-li-sub', dist(d.distance) + ' away'));
      row.appendChild(body);
      row.appendChild(el('span', s[1], s[0]));
      row.onclick = function () { if (d.x == null) return; ApexPhone.setWaypoint(d.x, d.y, d.label); sound('click'); toast('Waypoint set: ' + d.label); };
      box.appendChild(row);
    });
    box.hidden = items.length === 0;
    $('defibEmpty').hidden = items.length > 0;
  }
  function loadDefibs() { return rpc('defibs').then(renderDefibs).catch(fail); }

  /* ---------- settings (saved per character on the server; the server reads alerts / outcomes) ---------- */
  var SET = { alerts: 'setAlerts', outcomes: 'setOutcomes', sound: 'setSound' };
  function showSettings() { Object.keys(SET).forEach(function (k) { $(SET[k]).checked = S.settings[k] !== false; }); }
  Object.keys(SET).forEach(function (k) {
    $(SET[k]).addEventListener('change', function () {
      S.settings[k] = $(SET[k]).checked;
      ApexPhone.storage.set('settings', S.settings).then(function () { sound('click'); }).catch(fail);
    });
  });
  $('btnSettings').addEventListener('pointerdown', function (e) { press(e.currentTarget, e); });
  $('btnSettings').addEventListener('click', function () { showSettings(); $('settingsSheet').classList.add('in'); sound('click'); });
  $('settingsDone').addEventListener('click', function () { $('settingsSheet').classList.remove('in'); });
  $('settingsSheet').addEventListener('click', function (e) { if (e.target === $('settingsSheet')) $('settingsSheet').classList.remove('in'); });

  /* ---------- live pushes from the server ---------- */
  ApexPhone.on('event:state', function (st) {
    var before = S.state ? list(S.state.alerts).length : 0;
    renderState(st);
    if (list(st && st.alerts).length > before && !S.paused) sound('notify');
  });
  ApexPhone.on('event:stats', function (st) { renderStats(st); });
  ApexPhone.on('pause', function () { S.paused = true; });
  ApexPhone.on('resume', function () {
    S.paused = false; loadState();
    if (S.tab === 'stats') loadStats(); else if (S.tab === 'leaders') loadLeaders(); else if (S.tab === 'defibs') loadDefibs();
  });

  /* "2 min ago" labels and distances stay fresh while the app is open */
  setInterval(function () { if (!S.paused && S.tab === 'respond') loadState(); }, 20000);

  /* ---------- boot ---------- */
  ApexPhone.ready().then(function () {
    ApexPhone.storage.get('settings').then(function (s) {
      if (s && typeof s === 'object') Object.keys(SET).forEach(function (k) { if (typeof s[k] === 'boolean') S.settings[k] = s[k]; });
    }).catch(function () {});
    loadState();
    loadStats();
  }).catch(function (e) { if (e && e.code === 'nophone') renderState({ running: false }); });
})();
