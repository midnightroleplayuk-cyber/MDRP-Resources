/**
 * rpxcluckinjob — NUI Bridge v1.0
 * 
 * FiveM RegisterNUICallback only fires for fetch() calls from the ui_page
 * document (html/main/index.html), NOT from iframes.
 * 
 * This helper sends a postMessage to the parent router which performs the
 * actual fetch and returns the result back to the iframe.
 * 
 * Usage: await nuiFetch('endpointName', { ...data })
 */

let _nuiReqId = 0;
const _nuiPending = {};

// Listen for responses from the parent router
window.addEventListener('message', e => {
    const d = e.data;
    if (!d || !d.__nuiResponse) return;
    const p = _nuiPending[d.reqId];
    if (!p) return;
    delete _nuiPending[d.reqId];
    if (d.ok) p.resolve(d.data);
    else      p.reject(new Error(d.error || 'NUI request failed'));
});

/**
 * Make a NUI callback request via the parent router.
 * @param {string} endpoint - The NUI callback name (e.g. 'placeOrder', 'closeKiosk')
 * @param {object} body     - Data to send (will be JSON stringified)
 * @returns {Promise<any>}  - Parsed JSON response from Lua cb()
 */
function nuiFetch(endpoint, body) {
    return new Promise((resolve, reject) => {
        const id = ++_nuiReqId;
        _nuiPending[id] = { resolve, reject };
        // Post to parent (main/index.html) which does the actual fetch
        window.parent.postMessage({
            __nuiRequest: true,
            reqId:        id,
            endpoint:     endpoint,
            body:         body || {},
        }, '*');
        // Timeout after 10 seconds
        setTimeout(() => {
            if (_nuiPending[id]) {
                delete _nuiPending[id];
                reject(new Error('NUI timeout: ' + endpoint));
            }
        }, 10000);
    });
}

/**
 * Fire-and-forget NUI call (no response needed, e.g. closeKiosk)
 * @param {string} endpoint
 * @param {object} body
 */
function nuiPost(endpoint, body) {
    window.parent.postMessage({
        __nuiRequest: true,
        reqId:        ++_nuiReqId,
        endpoint:     endpoint,
        body:         body || {},
    }, '*');
    // No pending - don't wait for response
}
