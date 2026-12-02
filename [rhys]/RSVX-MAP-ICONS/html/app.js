const menu = document.getElementById('menu');
const iconSelect = document.getElementById('icon');
const labelInput = document.getElementById('label');

const post = (name, data = {}) =>
    fetch(`https://${GetParentResourceName()}/${name}`, { method: 'POST', body: JSON.stringify(data) });

// Text always goes in as text nodes: labels are typed by players.
function el(tag, props, ...children) {
    const node = Object.assign(document.createElement(tag), props);
    node.append(...children);
    return node;
}

function button(key, text, onclick, extra) {
    const node = el('button', { type: 'button', onclick, ...extra }, text);
    node.dataset.key = key;
    return node;
}

function render({ blips, icons, placed }) {
    const focused = document.activeElement && document.activeElement.dataset.key;

    document.getElementById('blips').replaceChildren(...(blips.length ? blips.map(b =>
        el('tr', { className: b.hidden ? 'off' : '' },
            el('th', { scope: 'row' }, `#${b.sprite}`),
            el('td', {}, String(b.count)),
            el('td', {}, b.count ? `${b.street || 'Unnamed road'}, ${b.distance} m` : 'None on your map right now'),
            el('td', {},
                button(`find-${b.sprite}`, 'Set waypoint', () => post('find', { sprite: b.sprite }), { disabled: !b.count }),
                button(`hide-${b.sprite}`, b.hidden ? 'Hidden' : 'Hide',
                    () => post('setHidden', { sprite: b.sprite, hidden: !b.hidden }),
                    { ariaPressed: String(b.hidden), className: 'toggle' })))
    ) : [el('tr', {}, el('td', { colSpan: 4 }, 'No other scripts have blips on your map.'))]));

    if (!iconSelect.options.length) iconSelect.append(...icons.map(i => el('option', { value: i.name }, i.label)));
    const names = Object.fromEntries(icons.map(i => [i.name, i.label]));

    document.getElementById('placed').replaceChildren(...(placed.length ? placed.map(p =>
        el('li', {},
            el('span', {}, el('strong', {}, p.label), ` ${names[p.icon] || p.icon}`),
            button(`remove-${p.id}`, 'Remove', () => post('remove', { id: p.id })))
    ) : [el('li', {}, 'Nothing placed in game yet.')]));

    const again = focused && document.querySelector(`[data-key="${focused}"]`);
    if (again) again.focus();
}

function close() {
    menu.hidden = true;
    post('close');
}

window.addEventListener('message', ({ data }) => {
    if (!data || data.action !== 'open') return;
    render(data);
    if (menu.hidden) {
        menu.hidden = false;
        document.getElementById('close').focus();
    }
});

window.addEventListener('keydown', e => {
    if (e.key === 'Escape' && !menu.hidden) close();
});

document.getElementById('close').onclick = close;

document.getElementById('add').onsubmit = e => {
    e.preventDefault();
    post('add', { icon: iconSelect.value, label: labelInput.value.trim() });
    labelInput.value = '';
};
