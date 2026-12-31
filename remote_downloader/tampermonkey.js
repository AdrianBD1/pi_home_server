// ==UserScript==
// @name         Pi Downloader (Clipboard)
// @namespace    http://tampermonkey.net/
// @version      2.2
// @match        *://*/*
// @grant        GM_xmlhttpRequest
// @connect      192.168.1.245
// @connect      piserver.local
// ==/UserScript==

(function() {
    'use strict';

    const PI_URL = 'http://192.168.1.245:8888'; // Or 'http://piserver.local:8888'
    const DEST = 'admin'; // Must match a key in downloader.py ('admin' or 'public')

    document.addEventListener('keydown', async function(e) {
        if (e.ctrlKey && e.altKey && e.key.toLowerCase() === 's') {
            e.preventDefault();

            let url = '';
            try {
                url = await navigator.clipboard.readText();
            } catch (err) {
                url = prompt("Could not read clipboard. Paste the URL here:");
            }

            if (!url || !url.startsWith('http')) {
                showNotification("Clipboard does not contain a valid URL ⚠️", true);
                return;
            }

            GM_xmlhttpRequest({
                method: 'POST',
                url: PI_URL,
                headers: { 'Content-Type': 'application/json' },
                data: JSON.stringify({ url: url.trim(), dest: DEST }),
                onload: function(response) {
                    if (response.status === 200) {
                        showNotification(`Sent to /${DEST}/Pending_downloads! 🚀`);
                    } else {
                        showNotification("Raspberry Pi rejected the URL ❌", true);
                    }
                },
                onerror: function() {
                    showNotification("Failed to connect to Raspberry Pi ❌", true);
                }
            });
        }
    });

    function showNotification(text, isError = false) {
        let box = document.createElement('div');
        box.style.cssText = `
            position: fixed; bottom: 20px; right: 20px; z-index: 999999;
            background: ${isError ? '#e74c3c' : '#2ecc71'}; color: white;
            padding: 12px 20px; border-radius: 8px; font-family: sans-serif;
            box-shadow: 0 4px 12px rgba(0,0,0,0.3); display: flex; align-items: center; gap: 15px;
        `;

        let span = document.createElement('span');
        span.textContent = text;

        let btn = document.createElement('button');
        btn.textContent = '×';
        btn.style.cssText = 'background:none; border:none; color:white; font-size:16px; cursor:pointer;';
        btn.onclick = () => box.remove();

        box.appendChild(span);
        box.appendChild(btn);
        document.body.appendChild(box);
        setTimeout(() => box.remove(), 4000);
    }
})();
