"""Icônes Apnea : Store 500×500, on-device 128×128 (couleur + MIP 64 couleurs), launcher."""
import math
import os
from PIL import Image, ImageDraw

P = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(P, "store", "icons")
os.makedirs(OUT, exist_ok=True)

NAVY = (3, 20, 35)
CYAN = (63, 211, 230)
ORANGE = (255, 154, 77)
WHITE = (234, 244, 250)
TICK = (111, 157, 189)
TICK_DIM = (30, 69, 96)


def draw_icon(size, ticks=True, square=True, palette=None):
    pal = palette or {}
    navy, cyan, orange, white = pal.get("navy", NAVY), pal.get("cyan", CYAN), pal.get("orange", ORANGE), pal.get("white", WHITE)
    tick, tick_dim = pal.get("tick", TICK), pal.get("tick_dim", TICK_DIM)
    S = 2000  # sur-échantillonnage pour l'anticrénelage
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = S / 2
    if square:
        d.rounded_rectangle((0, 0, S - 1, S - 1), radius=int(S * 0.18), fill=navy)
    else:
        d.ellipse((0, 0, S - 1, S - 1), fill=navy)
    R = S * 0.43
    # lunette graduée
    if ticks:
        for i in range(60):
            a = math.radians(i * 6)
            major = i % 5 == 0
            r1 = R * (0.86 if major else 0.92)
            w = int(S * (0.016 if major else 0.007))
            col = tick if major else tick_dim
            d.line((c + r1 * math.sin(a), c - r1 * math.cos(a), c + R * math.sin(a), c - R * math.cos(a)), fill=col, width=w)
    # jauges : Body Battery (gauche) et récupération (droite)
    ra = R * 0.74
    wa = int(S * 0.075)
    box = (c - ra, c - ra, c + ra, c + ra)
    # PIL : angles en degrés, 0 = 3 h, sens horaire
    d.arc(box, 135, 225, fill=(*navy[:3],), width=wa)
    d.arc(box, 140, 222, fill=cyan, width=wa)
    d.arc(box, -42, 20, fill=orange, width=wa)
    # repère de lunette (triangle) pointant vers le bas = la descente
    tw = S * 0.30
    ty = c - S * 0.13
    d.polygon([(c - tw / 2, ty), (c + tw / 2, ty), (c, ty + tw * 0.86)], fill=white)
    # bulles qui remontent
    for (dx, dy, r) in [(0.0, -0.215, 0.032), (0.05, -0.285, 0.022), (-0.025, -0.335, 0.015)]:
        d.ellipse((c + dx * S - r * S, c + dy * S - r * S, c + dx * S + r * S, c + dy * S + r * S), outline=white, width=int(S * 0.011))
    return im.resize((size, size), Image.LANCZOS)


# Store 500×500 (fond plein, ~10 px de marge gérée par la forme arrondie)
store = draw_icon(500)
bg = Image.new("RGB", (500, 500), NAVY)
bg.paste(store, (0, 0), store)
bg.save(os.path.join(OUT, "store_icon_500.png"))
draw_icon(1024).save(os.path.join(OUT, "store_icon_1024.png"))

# On-device store 128×128, couleur (AMOLED)
draw_icon(128, ticks=False).save(os.path.join(OUT, "device_icon_128_color.png"))

# On-device store 128×128, MIP : palette 64 couleurs (composantes 00/55/AA/FF), sans dégradé
mip_pal = {"navy": (0, 0, 85), "cyan": (0, 255, 255), "orange": (255, 170, 0), "white": (255, 255, 255),
           "tick": (170, 170, 170), "tick_dim": (0, 85, 170)}
m = draw_icon(512, ticks=False, palette=mip_pal).resize((128, 128), Image.NEAREST)
levels = [0, 85, 170, 255]


def q(v):
    return min(levels, key=lambda L: abs(L - v))


px = m.load()
for y in range(128):
    for x in range(128):
        r, g, b, a = px[x, y]
        px[x, y] = (q(r), q(g), q(b), 255 if a > 127 else 0)
m.save(os.path.join(OUT, "device_icon_128_mip.png"))

# Icône de lancement (le compilateur la redimensionne par montre)
draw_icon(65, ticks=False, square=False).save(os.path.join(P, "resources", "drawables", "launcher_icon.png"))
print("icons ok")
