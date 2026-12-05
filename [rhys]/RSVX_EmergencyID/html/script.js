const stage = document.getElementById('stage');
const notice = document.getElementById('notice');
const hint = document.getElementById('hint');
const hintBar = hint.querySelector('.hint-bar i');

const OUT_MS = { booklet: 1350, medical: 600, fire: 500 };
let current = null;
let noticeTimer = null;

function fill(root, card) {
    root.querySelectorAll('[data-f]').forEach(el => {
        const v = card[el.dataset.f];
        el.textContent = v == null ? '—' : String(v);
    });
    root.querySelectorAll('[data-if]').forEach(el => {
        el.hidden = !card[el.dataset.if];
    });
    root.querySelectorAll('[data-logo]').forEach(el => { el.src = card.logo; });
    root.querySelectorAll('[data-status]').forEach(el => el.classList.toggle('expired', card.status !== 'VALID'));
}

function setPhoto(root, url) {
    if (!url) return;
    root.querySelectorAll('[data-photo]').forEach(img => {
        img.onload = () => img.classList.add('loaded');
        img.onerror = () => img.classList.remove('loaded');
        img.src = url;
    });
}

function applyTheme(card) {
    const c = card.colours || {};
    for (const k of ['primary', 'secondary', 'accent', 'text']) {
        if (c[k]) document.documentElement.style.setProperty('--' + k, c[k]);
    }
    document.documentElement.style.setProperty('--logo', `url("${card.logo}")`);
}

function removeNow() {
    if (current) {
        clearTimeout(current.outTimer);
        current.el.remove();
    }
    current = null;
}

function show(msg) {
    removeNow();
    if (msg.scale) stage.style.zoom = msg.scale;
    const card = msg.card;
    applyTheme(card);

    const tpl = document.getElementById('tpl-' + card.style);
    if (!tpl) return;
    const el = tpl.content.firstElementChild.cloneNode(true);
    fill(el, card);
    if (card.photo) setPhoto(el, card.photo);

    const wrap = document.createElement('div');
    if (!msg.self) wrap.className = 'viewer';
    wrap.appendChild(el);
    stage.appendChild(wrap);
    current = { id: msg.id, el: wrap, card: el, style: card.style };

    requestAnimationFrame(() => requestAnimationFrame(() => {
        el.classList.add('in');
        if (card.style === 'booklet') current.openTimer = setTimeout(() => el.classList.add('open'), 450);
    }));

    if (msg.self) {
        hint.querySelector('.hint-key').textContent = msg.key || 'X';
        hintBar.style.transition = 'none';
        hintBar.style.transform = 'scaleX(1)';
        hint.classList.add('show');
        requestAnimationFrame(() => requestAnimationFrame(() => {
            hintBar.style.transition = `transform ${Math.max(0, msg.duration)}ms linear`;
            hintBar.style.transform = 'scaleX(0)';
        }));
    } else {
        notice.querySelector('.notice-text').textContent = `${msg.presenter} · ${card.departmentLabel}`;
        notice.classList.add('show');
        clearTimeout(noticeTimer);
        noticeTimer = setTimeout(() => notice.classList.remove('show'), 4500);
    }
}

function hide() {
    hint.classList.remove('show');
    notice.classList.remove('show');
    if (!current) return;
    const c = current;
    clearTimeout(c.openTimer);
    c.card.classList.add('out');
    c.outTimer = setTimeout(() => {
        c.el.remove();
        if (current === c) current = null;
    }, OUT_MS[c.style] || 600);
    current = null;
}

const countdown = document.getElementById('countdown');
const flash = document.getElementById('flash');

function crop(data) {
    const img = new Image();
    img.onload = () => {
        const canvas = document.createElement('canvas');
        canvas.width = data.w; canvas.height = data.h;
        const sh = img.height * 0.62;
        const sw = sh * data.w / data.h;
        const sx = (img.width - sw) / 2;
        const sy = Math.max(0, (img.height - sh) / 2 - img.height * 0.04);
        canvas.getContext('2d').drawImage(img, sx, sy, sw, sh, 0, 0, data.w, data.h);
        send({ image: canvas.toDataURL('image/jpeg', data.q) });
    };
    img.onerror = () => send({ image: false });
    img.src = data.image;
}

function send(body) {
    fetch(`https://${GetParentResourceName()}/cropped`, { method: 'POST', body: JSON.stringify(body) });
}

window.addEventListener('message', ({ data }) => {
    switch (data.action) {
        case 'countdown':
            countdown.classList.remove('show');
            if (data.text) { void countdown.offsetWidth; countdown.textContent = data.text; countdown.classList.add('show'); }
            return;
        case 'flash':
            flash.classList.remove('go'); void flash.offsetWidth; flash.classList.add('go');
            return;
        case 'crop': return crop(data);
        case 'show': return show(data);
        case 'hide': return hide();
        case 'photo':
            if (current && current.id === data.id) setPhoto(current.card, data.url);
            return;
        case 'update':
            if (current && current.id === data.id) {
                applyTheme(data.card);
                fill(current.card, data.card);
                if (data.card.photo) setPhoto(current.card, data.card.photo);
            }
            return;
    }
});
