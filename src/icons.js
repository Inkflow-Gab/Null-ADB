import { Activity, ArrowDownToLine, ArrowLeft, ArrowRight, ArrowUpRight, AudioLines, BatteryCharging, Blocks, Bookmark, Check, ChevronDown, ChevronRight, CircleHelp, Code2, Command, Cpu, ExternalLink, Gauge, Globe2, HardDrive, LayoutGrid, ListFilter, MemoryStick, Menu, Monitor, Package, Plug, Search, ShieldCheck, Smartphone, Snowflake, SquareTerminal, Terminal, Wifi, X, Zap } from 'lucide';

const icons = {
  activity: Activity, download: ArrowDownToLine, back: ArrowLeft, arrow: ArrowRight, diagonal: ArrowUpRight,
  audio: AudioLines, battery: BatteryCharging, blocks: Blocks, bookmark: Bookmark, check: Check, down: ChevronDown,
  chevron: ChevronRight, help: CircleHelp, code: Code2, command: Command, chip: Cpu, cpu: Cpu, external: ExternalLink,
  gauge: Gauge, globe: Globe2, drive: HardDrive, grid: LayoutGrid, filter: ListFilter, memory: MemoryStick,
  menu: Menu, monitor: Monitor, package: Package, plug: Plug, search: Search, shield: ShieldCheck,
  phone: Smartphone, snowflake: Snowflake, terminal: Terminal, console: SquareTerminal, wifi: Wifi, x: X, zap: Zap,
};

export function icon(name, size = 20) {
  const paths = icons[name] ?? icons.blocks;
  return `<svg aria-hidden="true" width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">${paths.map(([tag, attrs]) => `<${tag} ${Object.entries(attrs).map(([key, value]) => `${key}="${value}"`).join(' ')}/>`).join('')}</svg>`;
}
