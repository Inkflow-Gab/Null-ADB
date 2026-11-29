import numpy as np, potrace, subprocess, json

def mask(name, thresh=50):
    subprocess.run(["convert", f"{name}_m.png", "-alpha", "copy", "-channel", "A",
                    "-separate", "+channel", "-negate", "-threshold", f"{thresh}%", f"{name}.pgm"], check=True)
    d = open(f"{name}.pgm", "rb").read()
    pos = 0
    def tok():
        nonlocal pos
        while d[pos:pos+1].isspace(): pos += 1
        s = pos
        while not d[pos:pos+1].isspace(): pos += 1
        return d[s:pos]
    tok(); w = int(tok()); h = int(tok()); tok(); pos += 1
    px = np.frombuffer(d[pos:pos+w*h], dtype=np.uint8).reshape(h, w)
    return px < 128

def trace(name, thresh=50, turd=4):
    m = mask(name, thresh)
    # potrace.Bitmap INVERTS internally, so hand it the inverse of the ink
    bmp = potrace.Bitmap(np.invert(m))
    path = bmp.trace(turdsize=turd, alphamax=1.0, opticurve=True, opttolerance=0.3)
    h, w = m.shape
    d = []
    for curve in path:
        s = curve.start_point
        d.append(f"M{s.x:.1f} {s.y:.1f}")
        for seg in curve:
            if seg.is_corner:
                c, e = seg.c, seg.end_point
                d.append(f"L{c.x:.1f} {c.y:.1f}L{e.x:.1f} {e.y:.1f}")
            else:
                c1, c2, e = seg.c1, seg.c2, seg.end_point
                d.append(f"C{c1.x:.1f} {c1.y:.1f} {c2.x:.1f} {c2.y:.1f} {e.x:.1f} {e.y:.1f}")
        d.append("Z")
    return w, h, "".join(d)

out = {}
for n in ("p_dg", "p_jp", "p_tag", "p_by"):
    w, h, d = trace(n)
    out[n] = {"w": w, "h": h, "d": d}
    print(f"{n}: {w}x{h} chars={len(d)}")
json.dump(out, open("paths_all.json", "w"))
