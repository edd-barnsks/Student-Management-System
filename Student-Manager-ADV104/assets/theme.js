// Apply preference before CSS paints; no inline script needed under CSP.
try { const t=localStorage.getItem('sm-theme'); document.documentElement.dataset.theme=t==='light'?'light':'dark'; } catch(e) {}
