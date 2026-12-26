"""Captures Store : build démo par style, simulateur par langue, recadrage de l'écran seul."""
import os
import re
import subprocess
import time
import glob
import sys
from PIL import Image, ImageDraw
import numpy as np

APPDATA = os.environ["APPDATA"]
TEMP = os.environ["TEMP"]
SDK = glob.glob(os.path.join(APPDATA, "Garmin/ConnectIQ/Sdks/connectiq-sdk-win-9.3.0*"))[0]
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
S = os.path.dirname(os.path.abspath(__file__))
KEY = os.path.expanduser("~/.garmin/developer_key.der")
INI = os.path.join(APPDATA, "Garmin/ConnectIQ/simulator.ini")
SETDIR = os.path.join(TEMP, "com.garmin.connectiq/GARMIN/APPS/SETTINGS")
RAW = os.path.join(P, "bin", "raw")
OUT = os.path.join(P, "store", "screenshots")
PROPS = os.path.join(P, "resources/settings/properties.xml")

DEVS = sys.argv[1].split(",") if len(sys.argv) > 1 else ["descentmk351mm", "fenix7"]
LANGS = {"en": 0, "fr": 6, "it": 11}
if len(sys.argv) > 2:
    LANGS = {k: v for k, v in LANGS.items() if k in sys.argv[2].split(",")}
STYLES = [9, 0, 1, 2, 3]
NAMES = {0: "abyss", 1: "dive-computer", 2: "bathymetry", 3: "prestige"}


def set_style(st):
    t = open(PROPS, encoding="utf-8").read()
    t = re.sub(r'(<property id="Style" type="number">)\d+(</property>)', rf"\g<1>{st}\g<2>", t)
    open(PROPS, "w", encoding="utf-8").write(t)


def build_all():
    os.makedirs(os.path.join(P, "bin/demo"), exist_ok=True)
    for dev in DEVS:
        for st in STYLES:
            set_style(st)
            out = os.path.join(P, f"bin/demo/ap_s{st}_{dev}.prg")
            r = subprocess.run([os.path.join(SDK, "bin/monkeyc.bat"), "-f", "demo.jungle", "-d", dev, "-o", out, "-y", KEY],
                               cwd=P, capture_output=True, text=True)
            if "BUILD SUCCESSFUL" not in r.stdout:
                print(r.stdout, r.stderr)
                raise SystemExit("build failed")
    set_style(0)


def restart_sim(lang_idx):
    subprocess.run(["taskkill", "/IM", "simulator.exe", "/F"], capture_output=True)
    time.sleep(2)
    t = open(INI, encoding="utf-8", errors="ignore").read()
    t = re.sub(r"(?m)^Language=.*$", f"Language={lang_idx}", t)
    open(INI, "w", encoding="utf-8").write(t)
    subprocess.run(["cmd", "/c", "start", "", os.path.join(SDK, "bin", "simulator.exe")], cwd=os.path.join(SDK, "bin"))
    for _ in range(30):
        time.sleep(1)
        if "simulator.exe" in subprocess.run(["tasklist"], capture_output=True, text=True).stdout:
            break
    time.sleep(5)


def run_and_shot(dev, st, path):
    for f in glob.glob(os.path.join(SETDIR, "AP_*.SET")) + glob.glob(os.path.join(SETDIR, "APNEE*.SET")):
        os.remove(f)
    prg = os.path.join(P, f"bin/demo/ap_s{st}_{dev}.prg")
    # pas de pipes : monkeydo (java) peut rester en vie, on ne l'attend pas
    subprocess.Popen([os.path.join(SDK, "bin/monkeydo.bat"), prg, dev],
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, stdin=subprocess.DEVNULL)
    time.sleep(12)
    subprocess.run(["pwsh", "-NoProfile", "-File", os.path.join(S, "shot.ps1"), path], capture_output=True)


def magenta_box(path):
    a = np.asarray(Image.open(path).convert("RGB")).astype(int)
    m = (a[:, :, 0] > 230) & (a[:, :, 1] < 40) & (a[:, :, 2] > 230)
    ys, xs = np.nonzero(m)
    w = xs.max() + 1 - xs.min()  # écran rond : zone carrée (le bas peut être masqué)
    return xs.min(), ys.min(), xs.min() + w, ys.min() + w


def circle_crop(path, box, out_path, size):
    im = Image.open(path).convert("RGB").crop(box)
    im = im.resize((size, size), Image.LANCZOS)
    big = 4 * size
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).ellipse((2, 2, big - 2, big - 2), fill=255)
    mask = mask.resize((size, size), Image.LANCZOS)
    im.putalpha(mask)
    im.save(out_path)


def main():
    os.makedirs(RAW, exist_ok=True)
    if os.environ.get('NOBUILD') != '1':
        build_all()
    for lang in LANGS:
        # le simulateur est démarré à part, avec la bonne langue
        for dev in DEVS:
            box = None
            for st in STYLES:
                raw = os.path.join(RAW, f"{lang}_{dev}_s{st}.png")
                run_and_shot(dev, st, raw)
                if st == 9:
                    box = magenta_box(raw)
                    print(lang, dev, "screen box", box, flush=True)
                    continue
                d = os.path.join(OUT, lang)
                os.makedirs(d, exist_ok=True)
                circle_crop(raw, box, os.path.join(d, f"{dev}_{NAMES[st]}.png"), int(box[2] - box[0]))
                print("ok", lang, dev, NAMES[st], flush=True)


if __name__ == "__main__":
    main()
