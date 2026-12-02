const RSVXRender = (() => {
    const GOOGLE = ['Anton', 'Bebas Neue', 'Oswald', 'Montserrat', 'Archivo Black', 'Playfair Display', 'Permanent Marker', 'Courier Prime'];
    const arr = v => Array.isArray(v) ? v : [];
    const ANIMS = ['pulse', 'blink', 'fade', 'slide-left', 'slide-up', 'zoom', 'spin', 'float'];
    let timer = 0, raf = 0;

    function loadFonts() {
        if (document.getElementById('rsvx-fonts')) return;
        const marker = document.createElement('meta');
        marker.id = 'rsvx-fonts';
        document.head.appendChild(marker);
        GOOGLE.forEach(f => {
            const link = document.createElement('link');
            link.rel = 'stylesheet';
            link.href = 'https://fonts.googleapis.com/css2?family=' + f.replace(/ /g, '+') + '&display=block';
            document.head.appendChild(link);
        });
    }

    function safeUrl(src) {
        if (!src) return '';
        if (/^assets\/[\w\-.]+$/.test(src)) return src;
        if (/^https:\/\/[^"'<>\\\s]+$/.test(src)) return src;
        return '';
    }

    function background(stage, bg) {
        bg = bg || {};
        if (bg.type === 'gradient') {
            stage.style.background = `linear-gradient(${bg.angle || 0}deg, ${bg.color}, ${bg.color2})`;
        } else if (bg.type === 'image' && safeUrl(bg.src)) {
            stage.style.backgroundColor = bg.color || '#000';
            stage.style.backgroundImage = `url("${safeUrl(bg.src)}")`;
            stage.style.backgroundSize = bg.fit === 'fill' ? '100% 100%' : bg.fit;
            stage.style.backgroundPosition = 'center';
            stage.style.backgroundRepeat = 'no-repeat';
        } else {
            stage.style.background = bg.color || '#000';
        }
    }

    function textNode(l, still) {
        const box = document.createElement('div');
        box.className = 'bb-text';
        box.style.justifyContent = { top: 'flex-start', middle: 'center', bottom: 'flex-end' }[l.valign || 'top'];
        const span = document.createElement('div');
        span.textContent = l.text || '';
        const fam = l.font || 'Bahnschrift';
        span.style.fontFamily = `"${fam}", "Bahnschrift", Arial, sans-serif`;
        span.style.fontSize = (l.size || 64) + 'px';
        span.style.color = l.color || '#fff';
        span.style.fontWeight = l.weight || 700;
        span.style.fontStyle = l.italic ? 'italic' : 'normal';
        span.style.textAlign = l.align || 'left';
        span.style.lineHeight = l.lineHeight || 1.1;
        span.style.letterSpacing = (l.letterSpacing || 0) + 'px';
        span.style.textTransform = l.uppercase ? 'uppercase' : 'none';
        if (l.strokeWidth > 0) {
            span.style.webkitTextStroke = `${l.strokeWidth}px ${l.strokeColor || '#000'}`;
            span.style.paintOrder = 'stroke fill';
        }
        if (l.shadow) span.style.textShadow = `0 ${Math.max(2, (l.size || 64) * 0.05)}px ${Math.max(4, (l.size || 64) * 0.12)}px rgba(0,0,0,.6)`;
        if (!still && (l.scroll === 'left' || l.scroll === 'right')) {
            box.classList.add('bb-marquee');
            span.dataset.marquee = l.scroll;
            span.dataset.speed = l.scrollSpeed || 120;
            span.style.setProperty('--bw', l.w + 'px');
            span.style.animationName = 'bb-' + l.scroll;
        }
        box.appendChild(span);
        return box;
    }

    function mediaNode(l, still) {
        const src = safeUrl(l.src);
        const fit = l.fit || 'cover';
        if (l.type === 'video') {
            const v = document.createElement('video');
            v.muted = true; v.loop = true; v.autoplay = !still; v.playsInline = true;
            if (still) v.preload = 'metadata';
            if (src) v.src = src;
            v.style.objectFit = fit;
            v.className = 'bb-media';
            return v;
        }
        const img = document.createElement('img');
        img.className = 'bb-media';
        img.draggable = false;
        if (src) img.src = src;
        img.style.objectFit = fit;
        return img;
    }

    function rectNode(l) {
        const r = document.createElement('div');
        r.style.background = l.color || '#7d00fd';
        if (l.borderWidth > 0) r.style.border = `${l.borderWidth}px solid ${l.borderColor || '#000'}`;
        return r;
    }

    function layerNode(l, still) {
        let inner;
        if (l.type === 'text') inner = textNode(l, still);
        else if (l.type === 'image' || l.type === 'video') inner = mediaNode(l, still);
        else inner = rectNode(l);
        inner.classList.add('bb-fill');
        if (!still && ANIMS.includes(l.anim)) {
            const timing = l.anim === 'spin' || l.anim === 'blink' ? 'linear' : 'ease-in-out';
            inner.style.animation = `bb-a-${l.anim} ${Math.max(0.2, Number(l.animSpeed) || 2)}s ${timing} infinite`;
        }
        const n = document.createElement('div');
        n.className = 'bb-layer';
        n.dataset.layer = l.id;
        n.appendChild(inner);
        place(n, l);
        return n;
    }

    function place(n, l) {
        n.style.left = l.x + 'px';
        n.style.top = l.y + 'px';
        n.style.width = l.w + 'px';
        n.style.height = l.h + 'px';
        n.style.opacity = l.opacity == null ? 1 : l.opacity;
        n.style.transform = l.rotation ? `rotate(${l.rotation}deg)` : '';
        n.style.display = l.hidden ? 'none' : '';
    }

    function marquees(el) {
        el.querySelectorAll('[data-marquee]').forEach(span => {
            const box = parseFloat(span.style.getPropertyValue('--bw')) || 0;
            const own = span.offsetWidth || span.textContent.length * parseFloat(span.style.fontSize) * 0.55;
            span.style.animationDuration = Math.max(1, (box + own) / (Number(span.dataset.speed) || 120)) + 's';
        });
    }

    function pages(design) {
        return [design].concat(arr(design.extra));
    }

    function stageFor(design, page, still) {
        const stage = document.createElement('div');
        stage.className = 'bb-stage';
        stage.style.width = design.width + 'px';
        stage.style.height = design.height + 'px';
        background(stage, page.background);
        arr(page.layers).forEach(l => stage.appendChild(layerNode(l, still)));
        return stage;
    }

    function stop() {
        clearTimeout(timer);
        cancelAnimationFrame(raf);
        timer = 0; raf = 0;
    }

    function render(root, design, index, still) {
        stop();
        loadFonts();
        root.innerHTML = '';
        const list = pages(design);
        const stage = stageFor(design, list[Math.min(index || 0, list.length - 1)], still);
        root.appendChild(stage);
        marquees(stage);
        return stage;
    }

    function renderLoop(root, design, list) {
        stop();
        loadFonts();
        root.innerHTML = '';

        const sc = design.scroll;
        const dir = ['left', 'right', 'up', 'down'].includes(sc.direction) ? sc.direction : 'left';
        const horiz = dir === 'left' || dir === 'right';
        const rev = dir === 'right' || dir === 'down';
        const pps = Math.min(2000, Math.max(10, Number(sc.pps) || 120));
        const n = list.length, W = design.width, H = design.height;
        const total = n * (horiz ? W : H);

        const view = document.createElement('div');
        view.className = 'bb-view';
        view.style.width = W + 'px';
        view.style.height = H + 'px';
        const strip = document.createElement('div');
        strip.className = 'bb-strip';
        if (horiz) { strip.style.display = 'flex'; strip.style.width = total * 2 + 'px'; }
        for (let k = 0; k < n * 2; k++) {
            const s = stageFor(design, list[k % n]);
            s.style.flex = 'none';
            strip.appendChild(s);
        }
        view.appendChild(strip);
        root.appendChild(view);
        marquees(view);

        const tick = () => {
            const off = (Date.now() / 1000 * pps) % total;
            const p = rev ? off - total : -off;
            strip.style.transform = horiz ? `translateX(${p}px)` : `translateY(${p}px)`;
            raf = requestAnimationFrame(tick);
        };
        tick();
        return view;
    }

    function renderBoard(root, design) {
        const list = pages(design);
        if (design.lod) return render(root, design, 0, true);
        if (typeof design.pin === 'number') return render(root, design, design.pin);
        if (design.scroll && design.scroll.mode === 'continuous') return renderLoop(root, design, list);
        if (list.length < 2) return render(root, design, 0);

        stop();
        loadFonts();
        root.innerHTML = '';

        const sc = design.scroll || {};
        const dir = sc.direction || 'up';
        const hold = Math.max(1, Number(sc.seconds) || 8) * 1000;
        const move = Math.max(0.2, Number(sc.speed) || 1.2) * 1000;
        const n = list.length, W = design.width, H = design.height;
        const fade = dir === 'fade';
        const horiz = dir === 'left' || dir === 'right';
        const rev = dir === 'down' || dir === 'right';

        const view = document.createElement('div');
        view.className = 'bb-view';
        view.style.width = W + 'px';
        view.style.height = H + 'px';
        const strip = document.createElement('div');
        strip.className = 'bb-strip';

        const order = [];
        if (fade) for (let i = 0; i < n; i++) order.push(i);
        else for (let k = 0; k <= n; k++) order.push(rev ? (n - k) % n : k % n);

        const nodes = order.map(i => {
            const s = stageFor(design, list[i]);
            s.style.flex = 'none';
            if (fade) { s.style.position = 'absolute'; s.style.left = 0; s.style.top = 0; }
            strip.appendChild(s);
            return s;
        });
        if (horiz) { strip.style.display = 'flex'; strip.style.width = W * (n + 1) + 'px'; }

        view.appendChild(strip);
        root.appendChild(view);
        marquees(view);

        // Wall-clock based so every player sees the same slide at the same time
        const cycle = hold + move;
        const tick = () => {
            const t = Date.now() % (n * cycle);
            const idx = Math.floor(t / cycle), within = t - idx * cycle;
            let e = within <= hold ? 0 : Math.min(1, (within - hold) / move);
            e = e * e * (3 - 2 * e);
            if (fade) {
                const next = (idx + 1) % n;
                nodes.forEach((s, j) => {
                    s.style.opacity = j === idx ? 1 : (j === next ? e : 0);
                    s.style.zIndex = j === next ? 2 : (j === idx ? 1 : 0);
                });
            } else {
                const p = idx + e;
                const off = rev ? -(n - p) : -p;
                strip.style.transform = horiz ? `translateX(${off * W}px)` : `translateY(${off * H}px)`;
            }
            if (within < hold) timer = setTimeout(tick, hold - within + 5);
            else raf = requestAnimationFrame(tick);
        };
        tick();
        return view;
    }

    return { render, renderBoard, place, safeUrl };
})();
