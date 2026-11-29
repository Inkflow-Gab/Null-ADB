import assert from 'node:assert/strict';
import test from 'node:test';
import { spawnSync } from 'node:child_process';
import { getBridge, runDiagnostic } from '../src/bridge.js';
import { diagnostics } from '../src/catalog.js';

function mockBridge(response) {
  const calls = [];
  const host = { Axeron: { exec(command, options, callback) {
    calls.push([command, options, callback]);
    if (response) queueMicrotask(() => host[callback](...response));
  } } };
  return { host, calls };
}

test('each built-in tool calls only a fixed asynchronous AxManager command', async () => {
  const { host, calls } = mockBridge([0, ' device info\n', '']);
  const reads = await Promise.all(diagnostics.map(diag => runDiagnostic(diag.id, host)));
  assert.deepEqual(reads, diagnostics.map(() => 'device info'));
  assert.deepEqual(calls.map(([command]) => command), diagnostics.map(diag => `nulladb-diagnose ${diag.id}`));
  assert.equal(new Set(calls.map(call => call[2])).size, diagnostics.length);
  for (const [, options, callback] of calls) {
    assert.equal(options, '{}');
    assert.equal(Object.hasOwn(host, callback), false);
  }
});

test('unknown commands, absent host, bridge errors and timeouts are handled', async () => {
  const { host, calls } = mockBridge();
  await assert.rejects(runDiagnostic('device; ls', host), /Unknown diagnostic/);
  assert.equal(calls.length, 0);
  await assert.rejects(runDiagnostic('device', { location: { protocol: 'https:' } }), /AxManager/);
  await assert.rejects(runDiagnostic('device', mockBridge([1, '', 'Permission denied']).host), /Permission denied/);
  await assert.rejects(runDiagnostic('device', mockBridge([0, '', '']).host), /No output/);
  await assert.rejects(runDiagnostic('device', host, 5), /did not respond/);
  assert.equal(Object.hasOwn(host, calls[0][2]), false);
  assert.equal(getBridge({ location: { protocol: 'https:' }, ksu: host.Axeron }), null);
  assert.equal(getBridge({ location: { protocol: 'ax:' }, ksu: host.Axeron }), host.Axeron);
});

test('shell dispatcher rejects arguments it does not recognize', () => {
  const script = new URL('../plugin/system/bin/nulladb-diagnose', import.meta.url);
  const result = spawnSync('sh', [decodeURIComponent(script.pathname), 'unsupported'], { encoding: 'utf8' });
  assert.equal(result.status, 64);
  assert.match(result.stderr, /Unknown Null-ADB diagnostic/);
});
