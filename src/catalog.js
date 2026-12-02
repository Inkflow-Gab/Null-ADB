import { directoryRows, snapshotDate } from './directory-snapshot.js';
export { snapshotDate };

export const DIRECTORY = 'https://www.magiskmodule.com/category/axmanager-plugin';
export const AXMANAGER = 'https://github.com/fahrez182/AxManager';
export const REPOSITORY = 'https://github.com/Inkflow-Gab/Null-ADB';
const ADAPTATION = 'https://github.com/abysssnare/Axmanager-modle/tree/bf66485c8a3aae99a1c0487b2c9d5e4e3b2dbf2c/plugins';

export const categories = {
  Performance: { icon: 'gauge', tone: 'mint' },
  Battery: { icon: 'battery', tone: 'amber' },
  Thermal: { icon: 'snowflake', tone: 'blue' },
  Network: { icon: 'wifi', tone: 'blue' },
  System: { icon: 'cpu', tone: 'purple' },
  Display: { icon: 'monitor', tone: 'purple' },
  Audio: { icon: 'audio', tone: 'amber' },
};

// Community listings are references, not approved builds or redistributed ZIPs.
const listings = [
  ['heinkel-optimizer-ii', 'Heinkel Optimizer II', 'henryguese555code', '1.0.2', 'Performance', 'Device diagnostics, Vulkan capability checks, and shell-based system utilities.'],
  ['void-gpu', 'VOID GPU Engine', 'VOID_ADB', '2.3.3', 'Performance', 'Per-game graphics profiles, driver selection, and FPS controls for rootless Android gaming.', 'chip'],
  ['void-battery', 'VOID Battery', 'VOID_ADB', '2.3.0', 'Battery', 'Monitor battery health, charging, and temperature with advanced power-management tools.'],
  ['frost-guard', 'Frost Guard', 'VOID_ADB', '3.3.1', 'Thermal', 'Monitor temperatures and set per-game cooling profiles with thermal graphs and alerts.'],
  ['vortex-flux-1', 'Vortex Flux', 'matheushenrimerchomaker', '1.0.6', 'Performance'],
  ['sysreset-cleaner-pro', 'SysReset Cleaner Pro', 'genjialatif12', '1.1.0', 'System'],
  ['netpulse-pinglock', 'Netpulse PingLock', 'genjialatif12', '1.0.0', 'Network'],
  ['frameboost-zerolag', 'Frameboost Zerolag', 'genjialatif12', '1.2.0', 'Performance'],
  ['blob-network', 'Blob Network', 'moolockax', '1.2.9', 'Network'],
  ['universal-angle-driver-non-root-root', 'Universal ANGLE Driver', 'TosikV02', '2.0', 'Performance'],
  ['cpu-gpu-opt', 'CPU GPU OPT', 'zhoufan', '6.7', 'Performance'],
  ['touchmax-universal', 'TouchMax Universal', 'genjialatif12', '1.2.0', 'Display'],
  ['touch-opt', 'TOUCH OPT', 'zhoufan', '1.0.0', 'Display'],
  ['hyper-sound', 'Hyper Sound', 'LIMITGAMING', '2.0', 'Audio'],
  ['sonicpulse-audio', 'SonicPulse Audio', 'genjialatif12', '1.0.0', 'Audio'],
  ['light-performance', 'Light Performance', 'genjialatif12', '1.0.0', 'Performance'],
  ['dexaot-full-speed', 'Dexaot Optimizer', 'LIMITGAMINGRILL', '11', 'Performance'],
  ['shell-ai', 'Shell AI', 'manegermb', '2.1.1', 'System'],
  ['gamescale', 'GameScale', 'manegermb', '3.0.0', 'Display'],
  ['ram-manege', 'Ram Manege', 'manegermb', '1.4.1', 'System'],
  ['framegen-engine-universal', 'FrameGen Engine (Universal)', 'manz0archivelgtm', '1.0', 'Performance'],
  ['90hz-opt', '90Hz OPT', 'zhoufan', '1.0.4', 'Display'],
  ['pixel-axeron', 'Pixel Axeron', 'zhoufan', '1.0.4', 'System'],
  ['boost-rendering-android', 'Boost Rendering Android', 'muhammadrafie711ctrl7616', '1.0', 'Performance'],
  ['qiunix-apollo', 'Qiunix: Apollo', 'ReiiEja', '10140', 'Performance'],
  ...directoryRows,
];

export const community = listings.map(([id, name, author, version, category, description, icon]) => ({
  id, name, author, version, category, description: description ?? 'Listed in the Magisk Module AxManager directory. Check the upstream listing for features, requirements, and release notes.',
  icon, url: `https://www.magiskmodule.com/${id}`,
}));

export const diagnostics = [
  { id: 'device', name: 'Device Overview', category: 'System', icon: 'phone', description: 'Identify your device, Android version, security patch, and hardware platform.', upstream: 'device_info_ax', sample: 'Device: Example Pixel\nAndroid: 16 (API 36)\nSecurity patch: 2026-10-05\nPlatform: example-arm64' },
  { id: 'memory', name: 'Memory Snapshot', category: 'Performance', icon: 'memory', description: 'Inspect available RAM and swap from Android’s kernel memory counters.', upstream: 'device_info_ax', sample: 'MemTotal:        7983808 kB\nMemAvailable:    4169276 kB\nSwapTotal:       2097148 kB\nSwapFree:        1924104 kB' },
  { id: 'battery', name: 'Battery Status', category: 'Battery', description: 'Read your battery level, charging source, and health from the system service.', upstream: 'device_info_ax', sample: 'AC powered: false\nUSB powered: true\nlevel: 76\nscale: 100\nhealth: 2\ntemperature: 296' },
  { id: 'thermal', name: 'Thermal Monitor', category: 'Thermal', description: 'Inspect Android’s thermal service without overriding cooling or throttling.', upstream: 'thermal_monitor_ax', sample: 'Thermal Status: 0\nTemperature{mValue=29.6, mType=2, mName=battery, mStatus=0}' },
  { id: 'network', name: 'Network Interfaces', category: 'Network', description: 'Read local interface names and cumulative network traffic counters.', upstream: 'traffic_stats_ax', sample: 'Interface           Received (bytes)       Sent (bytes)\nwlan0                       12740384            476596' },
  { id: 'storage', name: 'Storage Lens', category: 'System', icon: 'drive', description: 'Check the used and available space on Android’s data partition.', upstream: 'device_info_ax', sample: 'Filesystem            Size  Used Avail Use% Mounted on\n/dev/block/dm-15      112G   39G   73G  35% /data' },
].map(({ upstream, ...entry }) => ({ ...entry, author: 'Null-ADB', version: '0.1.0', bundled: true, url: `${ADAPTATION}/${upstream}` }));

export const entries = [...community, ...diagnostics];
export const featured = ['void-gpu', 'void-battery', 'frost-guard'].map(id => entries.find(entry => entry.id === id));

export function selectEntries(collection, { category = 'All', query = '', sort = 'default' } = {}) {
  const terms = query.toLowerCase().trim().split(/\s+/).map(term => term.replace(/^@/, '')).filter(Boolean);
  const visible = collection.filter(item => (category === 'All' || item.category === category) &&
    terms.every(term => `${item.name} ${item.author} ${item.category} ${item.description}`.toLowerCase().includes(term)));
  if (sort === 'name') visible.sort((a, b) => a.name.localeCompare(b.name));
  if (sort === 'category') visible.sort((a, b) => a.category.localeCompare(b.category) || a.name.localeCompare(b.name));
  return visible;
}
