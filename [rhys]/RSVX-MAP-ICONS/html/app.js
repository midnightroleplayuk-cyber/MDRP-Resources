const menu = document.getElementById('menu');
const iconSelect = document.getElementById('icon');
const labelInput = document.getElementById('label');
const byNumber = document.getElementById('bynumber');
const spriteInput = document.getElementById('sprite');
const colourSelect = document.getElementById('colour');
const saveButton = document.getElementById('save');
const cancelButton = document.getElementById('cancel');
const moveRow = document.getElementById('moverow');
const moveBox = document.getElementById('move');

let last = null;
let editing = null;

// GTA blip colours by number, from the FiveM blip list
const COLOURS = [["#fefefe","White"],["#e03232","Red"],["#71cb71","Green"],["#5db6e5","Blue"],["#fefefe","White"],["#eec64e","Yellow"],["#c25050","Light Red"],["#9c6eaf","Violet"],["#fe7ac3","Pink"],["#f59d79","Light Orange"],["#b18f83","Light Brown"],["#8dcea7","Light Green"],["#70a8ae","Light Blue"],["#d3d1e7","Light Purple"],["#8f7e98","Dark Purple"],["#6ac4bf","Cyan"],["#d5c398","Light Yellow"],["#ea8e50","Orange"],["#97cae9","Light Blue"],["#b26287","Dark Pink"],["#8f8d79","Dark Yellow"],["#a6755e","Dark Orange"],["#afa8a8","Light Gray"],["#e78d9a","Light Pink"],["#bbd65b","Lemon Green"],["#0c7b56","Forest Green"],["#7ac3fe","Electric Blue"],["#ab3ce6","Bright Purple"],["#cda80c","Dark Yellow"],["#4561ab","Dark Blue"],["#29a5b8","Dark Cyan"],["#b89b7b","Light Brown"],["#c8e0fe","Light Blue"],["#f0f096","Light Yellow"],["#ed8ca1","Light Pink"],["#f98a8a","Light Red"],["#fbeea5","Beige"],["#fefefe","White"],["#2c6db8","Blue"],["#9a9a9a","Light Gray"],["#4c4c4c","Dark Gray"],["#F29D9D","Pink Red"],["#6CB7D6","Blue"],["#AFEDAE","Light Green"],["#FFA75F","Light Orange"],["#F1F1F1","White"],["#ECF029","Gold"],["#FF9A18","Orange"],["#F644A5","Brilliant Rose"],["#E03A3A","Red"],["#8A6DE3","Medium Purple"],["#FF8B5C","Salmon"],["#416C41","Dark Green"],["#B3DDF3","Blizzard Blue"],["#3A6479","Oracle Blue"],["#A0A0A0","Silver"],["#847232","Brown"],["#65B9E7","Blue"],["#4B4175","East Bay"],["#E13B3B","Red"],["#F0CB58","Yellow Orange"],["#CD3F98","Mulberry Pink"],["#CFCFCF","Alto Gray"],["#276A9F","Jelly Bean Blue"],["#D87B1B","Dark Orange"],["#8E8393","Mamba"],["#F0CB57","Yellow Orange"],["#65B9E7","Blue"],["#65B9E7","Blue"],["#79CD79","Green"],["#EFCA57","Yellow Orange"],["#EFCA57","Yellow Orange"],["#3D3D3D","Transparent Black"],["#EFCA57","Yellow Orange"],["#65B9E7","Blue"],["#e03232","Red"],["#782323","Deep red"],["#65B9E7","Blue"],["#3A6479","Oracle Blue"],["#e03232","Transparent Red"],["#65B9E7","Transparent Blue"],["#F2A40C","Orange"],["#A4CCAA","Light Green"],["#A854F2","Purple"],["#65B9E7","Blue"],["#3D3D3D","Transparent Black"]];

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

function render({ groups, icons, placed }) {
    const focused = document.activeElement && document.activeElement.dataset.key;
    if (editing !== null && !placed.some(p => p.id === editing)) setEditing(null, false);

    const open = new Set([...document.querySelectorAll('#blips details[open]')].map(d => d.dataset.sprite));

    document.getElementById('blips').replaceChildren(...(groups.length ? groups.map(g => {
        const here = g.blips.filter(b => b.distance !== undefined).length;
        const single = g.blips.filter(b => b.spot).length;
        const node = el('details', { open: open.has(String(g.sprite)), className: g.hidden ? 'off' : '' },
            el('summary', {},
                el('strong', {}, `#${g.sprite}`),
                el('span', {}, `${here} on map${single ? `, ${single} hidden` : ''}`),
                button(`hide-${g.sprite}`, g.hidden ? 'All hidden' : 'Hide all',
                    () => post('setHidden', { sprite: g.sprite, hidden: !g.hidden }),
                    { ariaPressed: String(g.hidden), className: 'toggle' })),
            el('ul', {}, ...(g.blips.length ? g.blips.map((b, i) =>
                el('li', { className: b.spot ? 'off' : '' },
                    el('span', {}, b.distance === undefined ? 'Not on your map right now' : `${b.street || 'Unnamed road'}, ${b.distance} m`),
                    button(`find-${g.sprite}-${i}`, 'Set waypoint', () => post('find', { x: b.x, y: b.y })),
                    button(`one-${g.sprite}-${i}`, b.spot ? 'Hidden' : 'Hide',
                        () => (b.spot ? post('showBlip', { spot: b.spot }) : post('hideBlip', { sprite: g.sprite, x: b.x, y: b.y })),
                        { ariaPressed: String(!!b.spot), className: 'toggle', disabled: g.hidden && !b.spot }))
            ) : [el('li', {}, el('span', {}, 'None on your map right now'))])));
        node.dataset.sprite = g.sprite;
        return node;
    }) : [el('p', {}, 'No other scripts have blips on your map.')]));

    if (!iconSelect.options.length) {
        iconSelect.append(...icons.map(i => el('option', { value: i.name }, i.label)), el('option', { value: '' }, 'Any blip by number'));
    }
    const names = Object.fromEntries(icons.map(i => [i.name, i.label]));

    document.getElementById('placed').replaceChildren(...(placed.length ? placed.map(p =>
        el('li', {},
            el('span', {}, el('strong', {}, p.label), names[p.icon] || `Blip ${p.icon}, colour ${p.colour || 0}`),
            button(`edit-${p.id}`, editing === p.id ? 'Editing' : 'Edit', () => setEditing(editing === p.id ? null : p),
                { ariaPressed: String(editing === p.id), className: 'toggle' }),
            button(`remove-${p.id}`, 'Remove', () => post('remove', { id: p.id })))
    ) : [el('li', {}, 'Nothing placed in game yet.')]));

    const again = focused && document.querySelector(`[data-key="${focused}"]`);
    if (again) again.focus();
}

// Puts a placed icon into the form for editing, or clears the form back to placing a new one.
function setEditing(p, redraw = true) {
    editing = p ? p.id : null;
    saveButton.textContent = p ? 'Save changes' : "Place where I'm standing";
    cancelButton.hidden = moveRow.hidden = !p;
    moveBox.checked = false;
    labelInput.value = p ? p.label : '';
    if (p) {
        const named = [...iconSelect.options].some(o => o.value === p.icon);
        iconSelect.value = named ? p.icon : '';
        if (!named) {
            spriteInput.value = p.icon;
            colourSelect.value = p.colour || 0;
            showSwatch();
        }
        iconSelect.onchange();
    }
    if (redraw && last) render(last);
}

function close() {
    menu.hidden = true;
    post('close');
}

window.addEventListener('message', ({ data }) => {
    if (!data || data.action !== 'open') return;
    last = data;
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

colourSelect.append(...COLOURS.map(([, name], i) => el('option', { value: i }, `${i} ${name}`)));
const showSwatch = () => { document.getElementById('swatch').style.background = COLOURS[colourSelect.value][0]; };
colourSelect.onchange = showSwatch;
showSwatch();

iconSelect.onchange = () => {
    byNumber.hidden = iconSelect.value !== '';
    spriteInput.required = !byNumber.hidden;
};

document.getElementById('add').onsubmit = e => {
    e.preventDefault();
    const icon = {
        icon: iconSelect.value || Number(spriteInput.value),
        label: labelInput.value.trim(),
        colour: Number(colourSelect.value),
    };
    if (editing === null) post('add', icon);
    else post('edit', { id: editing, move: moveBox.checked, ...icon });
    setEditing(null);
};

cancelButton.onclick = () => setEditing(null);
