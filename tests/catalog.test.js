import assert from 'node:assert/strict';
import test from 'node:test';
import { AXMANAGER, categories, community, diagnostics, entries, featured, selectEntries } from '../src/catalog.js';

test('snapshot includes 307 unique, attributable directory entries', () => {
  assert.equal(community.length, 307);
  assert.equal(new Set(entries.map(entry => entry.id)).size, entries.length);
  assert.equal(new Set(community.map(entry => entry.url)).size, community.length);
  for (const entry of community) {
    assert.match(entry.id, /^(?:[a-z0-9-]|%[a-f0-9]{2})+$/u);
    assert.equal(new URL(entry.url).origin, 'https://www.magiskmodule.com');
    assert.ok(entry.name && entry.author && entry.version);
    assert.ok(Object.hasOwn(categories, entry.category));
    assert.equal(entry.bundled, undefined);
  }
  assert.ok(community.some(entry => entry.id === 'auto-game-resolution'));
  assert.ok(community.some(entry => entry.id === 'touch-opt'));
  assert.equal(featured.length, 3);
  assert.ok(featured.every(entry => community.includes(entry)));
  assert.match(AXMANAGER, /^https:\/\/github\.com\//);
});

test('search, category, and sorting compose without mutating the listing order', () => {
  assert.deepEqual(selectEntries(community, { query: ' VOID @VOID_ADB ', category: 'Battery' }).map(x => x.id), ['void-battery', 'smart-doze']);
  assert.deepEqual(selectEntries(diagnostics, { category: 'System', sort: 'name' }).map(x => x.id), ['device', 'storage']);
  assert.deepEqual(selectEntries(community, { query: '<script>' }), []);
  const first = community[0];
  selectEntries(community, { sort: 'name' });
  assert.equal(community[0], first);
});
