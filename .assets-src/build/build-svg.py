"""Compose banner.svg: the anime key visual as base64, vector wordmark, animation."""
import json, base64, io, subprocess

paths = json.load(open('.assets-src/work/paths_all.json'))

# ---- the artwork, darkened on the left for the wordmark, encoded inline ----
subprocess.run(["convert", ".assets-src/anime-art.png", "-resize", "x320", "/tmp/svgart.png"], check=True)
subprocess.run(["convert", "/tmp/svgart.png", "-alpha", "set", "-channel", "RGBA", "-depth", "8", "/tmp/svgart2.png"], check=True)
raw = open('/tmp/svgart2.png','rb').read()
art_b64 = base64.b64encode(raw).decode()
print("art base64:", len(art_b64), "chars")

def g(name, x, y, scale, cls=""):
    """potrace already emits SVG-oriented Y-down coordinates (numpy raster order)."""
    e = paths[name]
    return (f'<g transform="translate({x} {y}) scale({scale})"{cls}>'
            f'<path d="{e["d"]}"/></g>')

WM_S = 0.76      # 989 * .76 = 752px wide
WM_X, WM_Y = 64, 96
TAG_S = 0.78
JP_S  = 0.80
BY_S  = 0.85

svg = f'''<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink"
     width="1200" height="320" viewBox="0 0 1200 320" role="img" aria-labelledby="ttl dsc">
  <title id="ttl">Null-ADB — Android Performance Suite by Gab</title>
  <desc id="dsc">Anime banner: a girl in a flowing summer dress watches an enormous glowing sunset.
    Sakura petals drift through the frame while a light sweep crosses the NULL·ADB wordmark.</desc>

  <defs>
    <linearGradient id="wmFill" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#ffa6e2"/><stop offset=".45" stop-color="#ffffff"/>
      <stop offset="1" stop-color="#5fe3ff"/>
    </linearGradient>
    <linearGradient id="sweepGrad" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#ffffff" stop-opacity="0"/>
      <stop offset=".5" stop-color="#ffffff" stop-opacity=".9"/>
      <stop offset="1" stop-color="#ffffff" stop-opacity="0"/>
    </linearGradient>
    <linearGradient id="scrim" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#05070f" stop-opacity=".93"/>
      <stop offset=".34" stop-color="#05070f" stop-opacity=".72"/>
      <stop offset=".52" stop-color="#05070f" stop-opacity=".28"/>
      <stop offset=".66" stop-color="#05070f" stop-opacity="0"/>
    </linearGradient>
    <linearGradient id="scrimBottom" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#03050c" stop-opacity="0"/>
      <stop offset="1" stop-color="#03050c" stop-opacity=".55"/>
    </linearGradient>
    <radialGradient id="sunBloom" cx=".5" cy=".5" r=".5">
      <stop offset="0" stop-color="#fff4c4" stop-opacity=".9"/>
      <stop offset=".4" stop-color="#ffc98d" stop-opacity=".45"/>
      <stop offset="1" stop-color="#ff8fa8" stop-opacity="0"/>
    </radialGradient>

    <filter id="wmGlow" x="-25%" y="-45%" width="150%" height="190%">
      <feGaussianBlur stdDeviation="7" result="b"/>
      <feMerge><feMergeNode in="b"/><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge>
    </filter>
    <filter id="bloom" x="-40%" y="-40%" width="180%" height="180%">
      <feGaussianBlur stdDeviation="26"/>
    </filter>

    <clipPath id="wmClip">{g('p_dg', WM_X, WM_Y, WM_S)}</clipPath>

    <style>
      .petal {{ animation: fall linear infinite; }}
      .twinkle {{ animation: twinkle 4.2s ease-in-out infinite; }}
      .sweep {{ animation: sweep 7s ease-in-out infinite; }}
      .bloomPulse {{ animation: bloomPulse 7.5s ease-in-out infinite; transform-origin: 905px 200px; }}
      .ray {{ animation: ray 9s ease-in-out infinite; transform-origin: 905px 196px; }}
      .glowPulse {{ animation: glowPulse 5.5s ease-in-out infinite; }}
      @keyframes twinkle {{ 0%,100% {{ opacity:.2 }} 50% {{ opacity:.95 }} }}
      @keyframes bloomPulse {{ 0%,100% {{ opacity:.72; transform:scale(1) }} 50% {{ opacity:1; transform:scale(1.08) }} }}
      @keyframes ray {{ 0%,100% {{ opacity:.16 }} 50% {{ opacity:.34 }} }}
      @keyframes glowPulse {{ 0%,100% {{ opacity:.5 }} 50% {{ opacity:.85 }} }}
      @keyframes sweep {{ 0%,34% {{ transform:translateX(-760px); opacity:0 }}
                          44% {{ opacity:.85 }}
                          70%,100% {{ transform:translateX(900px); opacity:0 }} }}
      /* one shared fall: each petal differs only in duration + delay */
      @keyframes fall {{ 0% {{ transform:translate(0,-30px) rotate(0deg); opacity:0 }}
                         8% {{ opacity:.95 }}
                         88% {{ opacity:.8 }}
                         100% {{ transform:translate(90px,350px) rotate(200deg); opacity:0 }} }}
      @media (prefers-reduced-motion:reduce) {{
        .petal,.twinkle,.sweep,.bloomPulse,.ray,.glowPulse {{ animation:none!important }}
      }}
    </style>
  </defs>

  <!-- ══════════ the key visual ══════════ -->
  <image x="0" y="0" width="1200" height="320" preserveAspectRatio="xMidYMid slice"
         xlink:href="data:image/png;base64,{art_b64}"/>

  <!-- sun bloom: the "god light" that makes an anime sunset feel alive -->
  <g class="bloomPulse">
    <ellipse cx="905" cy="196" rx="250" ry="150" fill="url(#sunBloom)" filter="url(#bloom)"/>
  </g>
  <g class="ray" stroke="#ffe6b4" stroke-linecap="round" fill="none">
    <path d="M905 196 L664 52" stroke-width="14" opacity=".30"/>
    <path d="M905 196 L806 8" stroke-width="20" opacity=".22"/>
    <path d="M905 196 L1024 6" stroke-width="17" opacity=".26"/>
    <path d="M905 196 L1146 74" stroke-width="13" opacity=".20"/>
  </g>

  <!-- twinkles in the night half -->
  <g fill="#eaf3ff">
    <circle class="twinkle" cx="52" cy="38" r="1.6" style="animation-delay:-.2s"/>
    <circle class="twinkle" cx="140" cy="22" r="1.1" style="animation-delay:-1.4s"/>
    <circle class="twinkle" cx="236" cy="54" r="1.3" style="animation-delay:-2.6s"/>
    <circle class="twinkle" cx="330" cy="30" r="1" style="animation-delay:-.8s"/>
    <circle class="twinkle" cx="96" cy="104" r="1" style="animation-delay:-3.1s"/>
    <circle class="twinkle" cx="402" cy="70" r="1.2" style="animation-delay:-1.9s"/>
  </g>

  <!-- ══════════ scrim + wordmark ══════════ -->
  <rect width="1200" height="320" fill="url(#scrim)"/>
  <rect y="200" width="1200" height="120" fill="url(#scrimBottom)" opacity=".7"/>

  <g opacity=".9" fill="#bfe9ff">{g('p_jp', 68, 56, JP_S)}</g>

  <g class="glowPulse" filter="url(#wmGlow)">
    <g fill="#ff56db" opacity=".62">{g('p_dg', WM_X, WM_Y, WM_S)}</g>
  </g>
  <g fill="url(#wmFill)">{g('p_dg', WM_X, WM_Y, WM_S)}</g>
  <g clip-path="url(#wmClip)">
    <rect class="sweep" x="{WM_X}" y="{WM_Y - 10}" width="120" height="{110*WM_S + 20}" fill="url(#sweepGrad)"/>
  </g>

  <g opacity=".9" fill="#a8c9ea">{g('p_tag', 70, 196, TAG_S)}</g>
  <g opacity=".95" fill="#ffffff">{g('p_by', 70, 220, BY_S)}</g>

  <!-- ══════════ drifting sakura ══════════ -->
  <g fill="#ffd6e6" style="opacity:.95">
    <g class="petal" style="animation-duration:17s; animation-delay:-7.7s"><ellipse cx="450" cy="-40" rx="5" ry="8"/></g>
    <g class="petal" style="animation-duration:21s; animation-delay:-9.5s"><ellipse cx="630" cy="-40" rx="4" ry="7"/></g>
    <g class="petal" style="animation-duration:19s; animation-delay:-8.6s"><ellipse cx="805" cy="-40" rx="6" ry="9"/></g>
    <g class="petal" style="animation-duration:25s; animation-delay:-11.2s"><ellipse cx="990" cy="-40" rx="4" ry="6"/></g>
    <g class="petal" style="animation-duration:16s; animation-delay:-7.2s"><ellipse cx="305" cy="-40" rx="5" ry="8"/></g>
    <g class="petal" style="animation-duration:23s; animation-delay:-10.3s"><ellipse cx="460" cy="-40" rx="4" ry="7"/></g>
    <g class="petal" style="animation-duration:18s; animation-delay:-8.1s"><ellipse cx="595" cy="-40" rx="6" ry="9"/></g>
    <g class="petal" style="animation-duration:29s; animation-delay:-13.1s"><ellipse cx="540" cy="-40" rx="3" ry="5"/></g>
    <g class="petal" style="animation-duration:27s; animation-delay:-12.2s"><ellipse cx="890" cy="-40" rx="3.5" ry="5.5"/></g>
    <g class="petal" style="animation-duration:31s; animation-delay:-14.0s"><ellipse cx="380" cy="-40" rx="3" ry="5"/></g>
    <g class="petal" style="animation-duration:22s; animation-delay:-9.9s; fill:#ffb8d4"><ellipse cx="360" cy="-40" rx="4" ry="6"/></g>
    <g class="petal" style="animation-duration:26s; animation-delay:-11.7s; fill:#ffffff; opacity:.7"><ellipse cx="1060" cy="-40" rx="3" ry="4"/></g>
  </g>

  <!-- frame -->
  <rect x=".5" y=".5" width="1199" height="319" rx="16" fill="none" stroke="#9fc0ee" stroke-opacity=".14"/>
</svg>
'''
open('banner.svg','w').write(svg)
print("banner.svg:", len(svg), "bytes")
