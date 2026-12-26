"""Visuels Store : captures 500×500 encadrées + bannière 1440×720 par langue."""
import os
import glob
from PIL import Image, ImageDraw, ImageFont

P = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "store")
SHOTS = os.path.join(P, "screenshots")
BG = (10, 13, 17)
RING = (58, 68, 79)
ORDER = ["abyss", "dive-computer", "bathymetry", "prestige"]
TAG = {
    "en": ("Apnea", "Freediving & spearfishing watch face · 4 styles"),
    "fr": ("Apnea", "Cadran apnée & chasse sous-marine · 4 styles"),
    "it": ("Apnea", "Quadrante apnea e pesca subacquea · 4 stili"),
}


def font(size, bold=False):
    for f in (["bahnschrift.ttf"] if not bold else []) + ["segoeuib.ttf" if bold else "segoeui.ttf", "arial.ttf"]:
        try:
            return ImageFont.truetype(os.path.join(r"C:\Windows\Fonts", f), size)
        except OSError:
            continue
    return ImageFont.load_default()


def framed(face, size, face_d):
    out = Image.new("RGB", (size, size), BG)
    d = ImageDraw.Draw(out)
    c = size // 2
    r = face_d // 2 + 7
    d.ellipse((c - r, c - r, c + r, c + r), fill=RING)
    d.ellipse((c - r + 3, c - r + 3, c + r - 3, c + r - 3), fill=(28, 35, 43))
    f = face.resize((face_d, face_d), Image.LANCZOS)
    out.paste(f, (c - face_d // 2, c - face_d // 2), f)
    return out


for lang in os.listdir(SHOTS):
    d = os.path.join(SHOTS, lang)
    if not os.path.isdir(d):
        continue
    store_dir = os.path.join(P, "store_images", lang)
    os.makedirs(store_dir, exist_ok=True)
    for f in glob.glob(os.path.join(d, "*.png")):
        face = Image.open(f).convert("RGBA")
        framed(face, 500, 452).save(os.path.join(store_dir, os.path.basename(f)))
    # bannière
    faces = [os.path.join(d, f"descentmk351mm_{n}.png") for n in ORDER]
    if all(os.path.exists(f) for f in faces):
        W, H = 1440, 720
        hero = Image.new("RGB", (W, H), BG)
        dr = ImageDraw.Draw(hero)
        title, tag = TAG.get(lang, TAG["en"])
        dr.text((W // 2, 92), title, font=font(84, True), fill=(234, 244, 250), anchor="mm")
        dr.text((W // 2, 160), tag, font=font(34), fill=(143, 176, 198), anchor="mm")
        fd = 300
        gap = (W - 4 * (fd + 30)) // 5
        x = gap
        for f in faces:
            tile = framed(Image.open(f).convert("RGBA"), fd + 30, fd)
            hero.paste(tile, (x, 260))
            x += fd + 30 + gap
        hero.save(os.path.join(store_dir, "hero_1440x720.png"))
    print("ok", lang)
