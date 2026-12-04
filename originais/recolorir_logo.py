import sys, colorsys
from PIL import Image
src, dst = sys.argv[1], sys.argv[2]
alvo = {"verde": (0xa9,0xd0,0xa6), "vermelho": (0xee,0xb3,0xa6), "azul": (0xa9,0xbf,0xe0), "amarelo": (0xec,0xd7,0x8a)}
def classe(h):
    d = h*360
    if d < 25 or d > 330: return "vermelho"
    if 40 <= d < 75: return "amarelo"
    if 75 <= d < 170: return "verde"
    if 190 <= d < 280: return "azul"
    return None
im = Image.open(src).convert("RGBA"); px = im.load()
for y in range(im.height):
    for x in range(im.width):
        r,g,b,a = px[x,y]
        if a == 0: continue
        h,s,v = colorsys.rgb_to_hsv(r/255,g/255,b/255)
        if s < 0.3 or v < 0.2: continue
        c = classe(h)
        if not c: continue
        t = alvo[c]; k = min(1.0, v/0.6)
        # mistura: quanto mais saturado o pixel original, mais da cor-alvo
        w = min(1.0, (s-0.3)/0.4)
        nr,ng,nb = [int(tc*k) for tc in t]
        px[x,y] = (int(r*(1-w)+nr*w), int(g*(1-w)+ng*w), int(b*(1-w)+nb*w), a)
im.save(dst)
