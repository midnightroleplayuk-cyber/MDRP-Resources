// rpxcluckinjob — Payment Handler v2.8
// The server does all work and sends 'orderPlaced' NUI message back.
// nuiFetch returns {ok:true, pending:true} immediately — we wait for orderPlaced.

let selectedMethod = null;
let _payPending    = false;

function resetPayment() {
    selectedMethod = null;
    _payPending    = false;
    ['m-cash','m-bank'].forEach(id => {
        const el = document.getElementById(id);
        if (el) el.classList.remove('selected');
    });
    const btn = document.getElementById('confirm-btn');
    if (btn) { btn.disabled = true; btn.textContent = 'Confirm Payment'; }
}

function pickMethod(m) {
    selectedMethod = m;
    ['m-cash','m-bank'].forEach(id => {
        const el = document.getElementById(id);
        if (el) el.classList.toggle('selected', id === 'm-' + m);
    });
    const btn = document.getElementById('confirm-btn');
    if (btn) {
        btn.disabled    = false;
        btn.textContent = `Pay ${Cart.fmt(Cart.tot())} with ${m === 'cash' ? 'Cash' : 'Bank'}`;
    }
}

async function confirmPayment() {
    if (!selectedMethod || _payPending) return;
    _payPending = true;

    const btn = document.getElementById('confirm-btn');
    if (btn) { btn.disabled = true; btn.textContent = 'Processing…'; }

    try {
        // This returns {ok:true, pending:true} immediately
        // The actual result comes back as an 'orderPlaced' NUI message
        const res = await nuiFetch('placeOrder', {
            items:   Cart.getItems().map(c => ({ key: c.key, qty: c.qty })),
            payment: selectedMethod,
            source:  'kiosk',
        });

        if (!res || (!res.ok && !res.pending)) {
            // Immediate failure (guard: already pending, etc.)
            _payPending = false;
            if (btn) {
                btn.disabled    = false;
                btn.textContent = `Pay ${Cart.fmt(Cart.tot())} with ${selectedMethod === 'cash' ? 'Cash' : 'Bank'}`;
            }
            const msg = (res && res.reason) || 'Failed to place order';
            window.parent.postMessage({ action:'notify', title:"Manny's Chicken", message:msg, type:'error', duration:5000 }, '*');
        }
        // If ok:true + pending:true → wait for 'orderPlaced' NUI message (handled in app.js)
        // If ok:false → payment was rejected immediately
        else if (res.ok === false || res.ok === 0) {
            _payPending = false;
            if (btn) {
                btn.disabled    = false;
                btn.textContent = `Pay ${Cart.fmt(Cart.tot())} with ${selectedMethod === 'cash' ? 'Cash' : 'Bank'}`;
            }
            const msg = (res && res.reason) || 'Payment failed';
            window.parent.postMessage({ action:'notify', title:"Manny's Chicken", message:msg, type:'error', duration:5000 }, '*');
        }
        // else: pending = true, waiting for orderPlaced NUI message

    } catch(err) {
        _payPending = false;
        console.error('[rpxbs] payment error:', err);
        if (btn) { btn.disabled = false; btn.textContent = 'Confirm Payment'; }
    }
}

// Called from app.js when 'orderPlaced' NUI message arrives
function onOrderPlaced(order) {
    _payPending = false;
    showStatus(order);
}

// Called from app.js when 'paymentFailed' NUI message arrives
function onPaymentFailed(reason) {
    _payPending = false;
    const btn   = document.getElementById('confirm-btn');
    if (btn) {
        btn.disabled    = false;
        btn.textContent = selectedMethod
            ? `Pay ${Cart.fmt(Cart.tot())} with ${selectedMethod === 'cash' ? 'Cash' : 'Bank'}`
            : 'Confirm Payment';
    }
}
