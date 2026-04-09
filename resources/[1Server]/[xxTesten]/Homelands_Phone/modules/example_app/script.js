/* ══════════════════════════════════════════════════════════════════════════
   HOMELANDS PHONE — Beispiel-Modul
   Aktivieren: Config.Modules = { 'example_app' } in config.lua
══════════════════════════════════════════════════════════════════════════ */

window.registerApp({
    id:   'example_app',
    name: 'Beispiel',

    background: 'linear-gradient(145deg, #0D1A1A, #071212)',

    icon: `<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#5AE0D4"
                stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
        <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/>
    </svg>`,

    render() {
        return `
            <div style="padding: 24px 18px; display: flex; flex-direction: column; gap: 16px; height: 100%; background: var(--bg-0);">
                <p style="color: var(--gold); font-size: 11px; font-weight: 700; letter-spacing: 0.12em; text-transform: uppercase;">
                    Modul-Beispiel
                </p>
                <h2 style="color: var(--text-1); font-size: 20px; font-weight: 700;">
                    Willkommen im Modul-System!
                </h2>
                <p style="color: var(--text-2); font-size: 13px; line-height: 1.6;">
                    Diese App ist ein Beispiel-Modul. Du kannst eigene Module in
                    <code style="color:var(--gold); background:var(--bg-3); padding:2px 6px; border-radius:4px;">/modules/</code>
                    erstellen und sie in der <code style="color:var(--gold); background:var(--bg-3); padding:2px 6px; border-radius:4px;">config.lua</code>
                    aktivieren.
                </p>
                <button id="example-btn" style="
                    margin-top: auto;
                    height: 48px;
                    background: var(--gold);
                    color: #000;
                    border-radius: 14px;
                    font-weight: 700;
                    font-size: 14px;
                    letter-spacing: 0.05em;
                    text-transform: uppercase;
                    cursor: pointer;
                    border: none;
                    transition: opacity 0.15s;
                " onmouseover="this.style.opacity='0.85'" onmouseout="this.style.opacity='1'">
                    Klick mich!
                </button>
                <p id="example-output" style="color: var(--text-3); font-size: 12px; text-align: center; min-height: 18px;"></p>
            </div>`;
    },

    onOpen(container) {
        let count = 0;
        container.querySelector('#example-btn').addEventListener('click', () => {
            count++;
            container.querySelector('#example-output').textContent = `Du hast ${count}× geklickt!`;
        });
    },

    onClose() {},
});
