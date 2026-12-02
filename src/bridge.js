const COMMANDS = Object.freeze({
  device: 'nulladb-diagnose device', memory: 'nulladb-diagnose memory', battery: 'nulladb-diagnose battery',
  thermal: 'nulladb-diagnose thermal', network: 'nulladb-diagnose network', storage: 'nulladb-diagnose storage',
});
let sequence = 0;

export function getBridge(host = globalThis) {
  // Prefer the documented Axeron API and accept ksu only on the AxManager origin.
  if (typeof host.Axeron?.exec === 'function') return host.Axeron;
  if (host.location?.protocol === 'ax:' && typeof host.ksu?.exec === 'function') return host.ksu;
  return null;
}

export function runDiagnostic(id, host = globalThis, timeoutMs = 12000) {
  if (!Object.hasOwn(COMMANDS, id)) return Promise.reject(new Error('Unknown diagnostic.'));
  const bridge = getBridge(host);
  if (!bridge) return Promise.reject(new Error('Open the Null-ADB WebUI in AxManager to read your device.'));
  return new Promise((resolve, reject) => {
    const callback = `__nulladb_diag_${++sequence}`;
    const timer = setTimeout(() => finish(new Error('The host did not respond. Check your AxManager connection and retry.')), timeoutMs);
    function finish(error, result) {
      clearTimeout(timer);
      delete host[callback];
      if (error) reject(error); else resolve(result);
    }
    host[callback] = (code, stdout, stderr) => {
      if (Number(code) !== 0) return finish(new Error(String(stderr || stdout || `Android command failed (${code}).`).trim()));
      const result = String(stdout ?? '').trim();
      if (!result) return finish(new Error('No output was returned by this Android device.'));
      finish(null, result);
    };
    try { bridge.exec(COMMANDS[id], '{}', callback); }
    catch { finish(new Error('The AxManager bridge could not start the diagnostic.')); }
  });
}
