const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'RSVX_Darts';
const post = (name, data = {}) =>
    fetch(`https://${RES}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data),
    }).catch(() => {});

const $ = (s) => document.querySelector(s);
const $$ = (s) => document.querySelectorAll(s);

function el(tag, cls, text) {
    const e = document.createElement(tag);
    if (cls) e.className = cls;
    if (text !== undefined) e.textContent = text;
    return e;
}

const show = (s) => $(s).classList.remove('hidden');
const hide = (s) => $(s).classList.add('hidden');

const tpl = $('#brand-tpl');
$$('[data-brand]').forEach((h) => h.appendChild(tpl.content.cloneNode(true)));

function applyBrand(b) {
    if (!b) return;
    $$('.brand').forEach((node) => {
        if (b.name) node.querySelector('.brand-word').textContent = b.name;
        const tag = node.querySelector('.brand-tag');
        tag.textContent = b.tagline || '';
        tag.classList.toggle('hidden', !b.tagline);
        const img = node.querySelector('.brand-logo');
        if (img && b.logo) img.src = b.logo;
    });
    if (b.accent) document.documentElement.style.setProperty('--accent', b.accent);
    if (b.violet) document.documentElement.style.setProperty('--violet', b.violet);
    if (b.name) document.title = `${b.name} Darts`;
}

const S = {
    setup: null,
    mode: null,
    legs: null,
    doubleOut: true,
    state: null,
    me: null,
    eventKey: '',
    deadline: 0,
};

const money = (n) => `${S.currency || '£'}${Number(n || 0).toLocaleString('en-GB')}`;

/* checkout */

const THROWS = (() => {
    const t = [];
    for (let n = 20; n >= 1; n--) t.push({ l: `T${n}`, v: n * 3 });
    t.push({ l: 'BULL', v: 50 }, { l: '25', v: 25 });
    for (let n = 20; n >= 1; n--) t.push({ l: `S${n}`, v: n });
    for (let n = 20; n >= 1; n--) t.push({ l: `D${n}`, v: n * 2 });
    return t;
})();
const FINISH = [20, 16, 18, 12, 10, 8, 19, 17, 15, 14, 13, 11, 9, 7, 6, 5, 4, 3, 2, 1].map((n) => ({ l: `D${n}`, v: n * 2 }));
FINISH.push({ l: 'BULL', v: 50 });

function checkout(score, darts) {
    if (score > 170 || score < 2 || darts < 1) return null;
    for (const f of FINISH) if (f.v === score) return [f.l];
    if (darts < 2) return null;
    for (const a of THROWS) for (const f of FINISH) if (a.v + f.v === score) return [a.l, f.l];
    if (darts < 3) return null;
    for (const a of THROWS) for (const b of THROWS) for (const f of FINISH) if (a.v + b.v + f.v === score) return [a.l, b.l, f.l];
    return null;
}

/* setup */

function segButtons(container, items, current, onPick) {
    container.innerHTML = '';
    items.forEach((it) => {
        const b = el('button', it.v === current ? 'on' : '', it.label);
        b.onclick = () => {
            container.querySelectorAll('button').forEach((x) => x.classList.remove('on'));
            b.classList.add('on');
            onPick(it.v);
        };
        container.appendChild(b);
    });
}

function showSetup(d) {
    S.setup = d;
    S.currency = d.currency;
    S.mode = d.modes[0].id;
    S.legs = d.legs[0];
    S.doubleOut = true;

    $('#setup-board').textContent = d.label;
    $('#setup-currency').textContent = d.currency;

    const syncDouble = () => {
        const m = d.modes.find((x) => x.id === S.mode);
        $('#setup-double-row').classList.toggle('hidden', !m || m.type !== 'x01');
    };

    segButtons($('#setup-modes'), d.modes.map((m) => ({ v: m.id, label: m.label })), S.mode, (v) => {
        S.mode = v;
        syncDouble();
    });
    segButtons($('#setup-legs'), d.legs.map((n) => ({ v: n, label: `${n} ${n === 1 ? 'leg' : 'legs'}` })), S.legs, (v) => (S.legs = v));
    segButtons($('#setup-double'), [{ v: true, label: 'Double out' }, { v: false, label: 'Straight out' }], true, (v) => (S.doubleOut = v));
    syncDouble();

    $('#setup-wager-row').classList.toggle('hidden', !d.wager.enabled);
    $('#setup-wager').value = 0;
    $('#setup-wager').max = d.wager.max;
    $('#setup-wager-range').textContent = `${money(d.wager.min)}–${money(d.wager.max)}`;

    hide('#lobby');
    show('#setup');
}

$('#setup-create').onclick = () => {
    post('create', {
        boardId: S.setup.boardId,
        mode: S.mode,
        legs: S.legs,
        doubleOut: S.doubleOut,
        wager: Math.max(0, Math.floor(Number($('#setup-wager').value) || 0)),
    });
    hide('#setup');
};

/* lobby */

function showLobby({ state, me, open }) {
    S.state = state;
    S.me = me;
    if (!open && $('#lobby').classList.contains('hidden')) return;

    hide('#setup');
    hide('#game');
    show('#lobby');

    $('#lobby-mode').textContent = state.modeLabel;
    const rules = [`First to ${state.legsToWin} ${state.legsToWin === 1 ? 'leg' : 'legs'}`];
    if (state.type === 'x01') rules.push(state.doubleOut ? 'double out' : 'straight out');
    rules.push(state.wager > 0 ? `${money(state.wager)} a head` : 'no wager');
    $('#lobby-rules').textContent = rules.join(' · ');

    const list = $('#lobby-players');
    list.innerHTML = '';
    const max = state.maxPlayers || 4;
    for (let i = 0; i < Math.max(max, state.players.length); i++) {
        const p = state.players[i];
        if (!p) {
            list.appendChild(el('li', 'empty', 'Open seat'));
            continue;
        }
        const li = el('li');
        li.appendChild(el('span', '', p.name));
        if (p.src === state.host) li.appendChild(el('span', 'tag', 'Host'));
        else if (p.src === me) li.appendChild(el('span', 'tag', 'You'));
        list.appendChild(li);
    }
    $('#lobby-count').textContent = `${state.players.length}/${max}`;

    const host = state.host === me;
    const startBtn = $('#lobby-start');
    startBtn.classList.toggle('hidden', !host);
    const needsTwo = state.wager > 0 && state.players.length < 2;
    startBtn.disabled = needsTwo;

    let note = host
        ? 'Others can join from the board. Start when everyone is stood at the oche.'
        : 'Waiting for the host to start.';
    if (host && needsTwo) note = 'Wagered games need a second player.';
    if (state.wager > 0) note += ` Wagers are taken when the game starts and the winner takes ${money(state.wager * state.players.length)}.`;
    $('#lobby-note').textContent = note;
}

$('#lobby-start').onclick = () => post('start');
$('#lobby-leave').onclick = () => {
    hide('#lobby');
    post('leave');
};

/* game */

const BANNERS = {
    bust: (e) => ({ t: 'Bust', s: e.name, bad: true }),
    180: () => ({ t: 'One hundred and eighty' }),
    checkout: (e) => ({ t: `${e.value} checkout`, s: e.name }),
    leg: (e) => ({ t: 'Game shot', s: `Leg to ${e.name}` }),
    match: (e) => ({ t: 'Game shot and the match', s: e.name }),
    timeout: (e) => ({ t: 'Time', s: e.name, bad: true }),
    forfeit: (e) => ({ t: 'Forfeit', s: e.name, bad: true }),
};

function banner(state) {
    const e = state.event;
    const key = JSON.stringify([state.turn, state.leg, state.darts.length, e]);
    if (key === S.eventKey) return;
    S.eventKey = key;

    const b = $('#banner');
    const make = e && BANNERS[e.kind];
    if (!make) {
        b.classList.add('hidden');
        return;
    }
    const c = make(e);
    b.className = c.bad ? 'bad' : '';
    b.textContent = c.t;
    if (c.s) b.appendChild(el('small', '', c.s));
    void b.offsetWidth;
}

function renderScoreboard(state) {
    $('#sb-mode').textContent = state.modeLabel + (state.type === 'x01' && !state.doubleOut ? ' · straight' : '');
    $('#sb-leg').textContent = `Leg ${state.leg} · first to ${state.legsToWin}`;

    const list = $('#sb-players');
    list.innerHTML = '';
    state.players.forEach((p, i) => {
        const li = el('li', i + 1 === state.turn && state.state === 'playing' ? 'active' : '');
        li.appendChild(el('span', 'name', p.name + (p.src === S.me ? ' (you)' : '')));
        const score = state.type === 'x01' ? p.score : p.target === 25 ? 'BULL' : p.target;
        li.appendChild(el('span', 'score', score));
        const sub = el('div', 'sub');
        const legs = el('span', 'legs');
        for (let n = 0; n < state.legsToWin; n++) legs.appendChild(el('i', n < p.legs ? 'won' : ''));
        sub.appendChild(legs);
        if (state.type === 'x01') sub.appendChild(el('span', '', `avg ${p.avg.toFixed(2)}`));
        else sub.appendChild(el('span', '', 'target'));
        li.appendChild(sub);
        list.appendChild(li);
    });

    const pot = $('#sb-pot');
    pot.classList.toggle('hidden', !state.pot);
    pot.innerHTML = '';
    if (state.pot) {
        pot.append('Pot ');
        pot.appendChild(el('b', '', money(state.pot)));
    }
}

function renderTurn(state) {
    const p = state.players[state.turn - 1];
    $('#thrower').textContent = p ? p.name : '—';

    const row = $('#turn-darts');
    row.innerHTML = '';
    for (let i = 0; i < 3; i++) {
        const d = state.darts[i];
        const cell = el('div', d ? '' : 'empty', d ? d.label : '—');
        if (!d && i === state.darts.length && !state.pending) cell.classList.add('next');
        row.appendChild(cell);
    }

    const hint = $('#checkout');
    hint.innerHTML = '';
    if (p && state.type === 'x01' && state.doubleOut && !state.pending) {
        const route = checkout(p.score, 3 - state.darts.length);
        if (route) {
            hint.appendChild(el('span', '', 'Checkout'));
            hint.append(route.join('  '));
        }
    } else if (p && state.type === 'atc') {
        hint.appendChild(el('span', '', 'Target'));
        hint.append(p.target === 25 ? 'Bull' : String(p.target));
    }
}

function showGame({ state, me, myTurn }) {
    S.state = state;
    S.me = me;
    S.deadline = state.timeLeft != null ? Date.now() + state.timeLeft * 1000 : 0;

    hide('#setup');
    hide('#lobby');

    if (state.state === 'finished') {
        hide('#game');
        showResult(state);
        return;
    }

    show('#game');
    $('#game').classList.toggle('watching', !myTurn);

    renderScoreboard(state);
    renderTurn(state);
    banner(state);
}

function showResult(state) {
    S.currency = S.currency || '£';
    $('#result-winner').textContent = state.winner || 'No winner';
    $('#result-pot').textContent = state.payout ? `Takes the pot of ${money(state.payout)}` : '';

    const t = $('#result-table');
    t.innerHTML = '';
    const head = el('tr');
    ['#', 'Player', 'Legs', state.type === 'x01' ? '3-dart avg' : ''].forEach((h) => head.appendChild(el('th', '', h)));
    t.appendChild(head);
    [...state.players]
        .sort((a, b) => b.legs - a.legs)
        .forEach((p, i) => {
            const tr = el('tr', i === 0 ? 'top' : '');
            [i + 1, p.name, p.legs, state.type === 'x01' ? p.avg.toFixed(2) : ''].forEach((v) => tr.appendChild(el('td', '', v)));
            t.appendChild(tr);
        });
    show('#result');
}

$('#result-close').onclick = () => {
    hide('#result');
    post('closeResult');
};

/* leaderboard */

function showLeaderboard(d) {
    S.currency = d.currency || S.currency;
    const t = $('#lb-table');
    t.innerHTML = '';
    const head = el('tr');
    ['#', 'Player', 'Won', 'Played', 'Avg', '180s', 'High out', 'Best leg'].forEach((h) => head.appendChild(el('th', '', h)));
    t.appendChild(head);

    const avg = (r) => (r.x01_darts > 0 ? ((r.x01_scored / r.x01_darts) * 3).toFixed(2) : '—');
    if (!d.top.length) {
        const tr = el('tr');
        const td = el('td', '', 'Nobody has played yet.');
        td.colSpan = 8;
        tr.appendChild(td);
        t.appendChild(tr);
    }
    d.top.forEach((r, i) => {
        const tr = el('tr', i === 0 ? 'top' : '');
        [i + 1, r.name, r.won, r.played, avg(r), r.ton80, r.high_checkout || '—', r.best_leg ? `${r.best_leg} darts` : '—'].forEach((v) =>
            tr.appendChild(el('td', '', v))
        );
        t.appendChild(tr);
    });

    const me = $('#lb-me');
    me.innerHTML = '';
    if (d.me) {
        me.append('You: ');
        me.appendChild(el('b', '', `${d.me.won}W / ${d.me.played}P`));
        me.append(`  avg ${avg(d.me)}  ·  180s ${d.me.ton80}  ·  bulls ${d.me.bulls}  ·  earnings ${money(d.me.earnings)}`);
    } else {
        me.textContent = 'Play a game against someone to get on the board.';
    }
    show('#leaderboard');
}

$('#lb-close').onclick = () => {
    hide('#leaderboard');
    post('close');
};

window.addEventListener('keydown', (ev) => {
    if (ev.key === 'Escape') {
        if (!$('#leaderboard').classList.contains('hidden')) return $('#lb-close').click();
        if (!$('#result').classList.contains('hidden')) return $('#result-close').click();
        if (!$('#setup').classList.contains('hidden')) {
            hide('#setup');
            return post('close');
        }
        if (!$('#lobby').classList.contains('hidden')) {
            hide('#lobby');
            return post('close');
        }
    }
});

$$('[data-close]').forEach((b) => (b.onclick = () => {
    b.closest('.panel').classList.add('hidden');
    post('close');
}));

function setBreath(v) {
    const meter = $('#breath');
    meter.style.width = `${v}%`;
    meter.classList.toggle('low', v < 25);
}

setInterval(() => {
    const tEl = $('#sb-timer');
    if (!S.deadline) {
        tEl.textContent = '';
        return;
    }
    const left = Math.max(0, Math.ceil((S.deadline - Date.now()) / 1000));
    tEl.textContent = left;
    tEl.classList.toggle('low', left <= 10);
}, 250);

/* messages */

function closeAll() {
    ['#setup', '#lobby', '#game', '#result', '#leaderboard'].forEach(hide);
    S.state = null;
}

window.addEventListener('message', (e) => {
    const { action, data } = e.data || {};
    if (action === 'setup') showSetup(data);
    else if (action === 'lobby') showLobby(data);
    else if (action === 'game') showGame(data);
    else if (action === 'leaderboard') showLeaderboard(data);
    else if (action === 'close') closeAll();
    else if (action === 'brand') applyBrand(data);
    else if (action === 'breath') setBreath(data);
});

post('ready');
