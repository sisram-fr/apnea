# Apnea — Freediving & Spearfishing Watch Face

[![CI](https://github.com/sisram-fr/apnea/actions/workflows/ci.yml/badge.svg)](https://github.com/sisram-fr/apnea/actions/workflows/ci.yml)

<p align="center">
  <img src="store/icons/store_icon_500.png" width="128" alt="Apnea icon">
</p>

![Apnea — 4 styles](store/store_images/en/hero_1440x720.png)

**Apnea** is a Garmin Connect IQ watch face for freedivers, spearfishers and divers who also run.
One app, four styles, and everything you check before getting in the water, at a glance.

*🇫🇷 Version française plus bas · 🇮🇹 La scheda Store in italiano è in [`store/listing_it.md`](store/listing_it.md).*

---

## Styles

| Abyss | Dive Computer | Bathymetry | Prestige |
|:---:|:---:|:---:|:---:|
| ![](store/screenshots/en/descentmk351mm_abyss.png) | ![](store/screenshots/en/descentmk351mm_dive-computer.png) | ![](store/screenshots/en/descentmk351mm_bathymetry.png) | ![](store/screenshots/en/descentmk351mm_prestige.png) |
| Depth-gauge bezel, Body Battery and recovery arc gauges | Pure black, high-contrast grid, segmented battery bar | Seabed contours, 24 h Body Battery drawn as a dive profile | Analog dive watch: 60-min bezel, lume markers, two sub-dials, day-date window |

MIP screens (fēnix 7, 260 px):

| | | | |
|:---:|:---:|:---:|:---:|
| ![](store/screenshots/en/fenix7_abyss.png) | ![](store/screenshots/en/fenix7_dive-computer.png) | ![](store/screenshots/en/fenix7_bathymetry.png) | ![](store/screenshots/en/fenix7_prestige.png) |

Pick a style **on the watch** (long press › Customize › Watch face) or **in Garmin Connect** (app settings).

## Data

| Shown | Source |
|---|---|
| Time, date | system clock, localized day/month names |
| Body Battery | `COMPLICATION_TYPE_BODY_BATTERY` (+ 24 h `SensorHistory` for Bathymetry) |
| Recovery time | `COMPLICATION_TYPE_RECOVERY_TIME` |
| Battery (days + hours) | `COMPLICATION_TYPE_BATTERY` + `System.Stats.batteryInDays` |
| Steps (+ goal), heart rate, VO2 max, altitude | complications `STEPS`, `HEART_RATE`, `VO2MAX_RUN`, `ALTITUDE` |
| Weather, temperature, wind | complications `CURRENT_WEATHER`, `CURRENT_TEMPERATURE`; wind from `Weather.getCurrentConditions()` |

Every value is read from Garmin's native complications first, with a fallback to the direct APIs.

> **Training Readiness** is not exposed to third-party watch faces by the Connect IQ API (SDK 9.3), so Apnea shows **Recovery Time** instead.

## Features
- 240 → 466 px, round AMOLED and MIP screens; layouts are drawn in "454 units" and scaled.
- AMOLED always-on mode: few lit pixels, pixel shifting every minute (burn-in protection).
- MIP palette-aware colors (64-color displays).
- English (default), French, Italian.
- No network, no account, no data collected.

## Supported devices
Connect IQ API ≥ 4.2:
Descent Mk3 / Mk3i (43 & 51 mm) · fēnix 7 / 7S / 7X (+ Pro, Pro no Wi-Fi) · epix (Gen 2) / epix Pro 42-47-51 mm ·
fēnix 8 43 / 47 mm, 8 Pro 47 mm, 8 Solar 47 / 51 mm · fēnix E · fēnix 9 series.

## Build

Requirements: [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) 9.x, Java, a developer key.

```sh
# generate a developer key once (keep it safe, never commit it)
openssl genrsa -out developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt

# one device (simulator / sideload)
monkeyc -f monkey.jungle -d descentmk351mm -o bin/Apnea-mk3i51.prg -y developer_key.der -r

# store package, all devices
monkeyc -e -f monkey.jungle -o bin/Apnea.iq -y developer_key.der -r
```

Sideload: plug the watch in over USB, copy the `.prg` to `GARMIN/APPS/`.

### Two build flavors
| Jungle | Sources | Use |
|---|---|---|
| `monkey.jungle` | `source/` + `prod/` | real data — **the one to publish** |
| `demo.jungle` | `source/` + `demo/` | fixed realistic values and 10:09 for store screenshots; style `9` = magenta calibration screen |

## Project structure
```
manifest.xml            app id, devices, permissions, languages
source/
  ApneeApp.mc           app, settings, on-watch style menu entry
  ApneeView.mc          watch face view, refresh/caching, sleep handling
  Snapshot.mc           data layer (complications + fallbacks, formatting)
  Lbl.mc                localized labels
  Geo.mc                scaling, font picking, icons, composite rows
  Abysse.mc  Ordinateur.mc  Bathymetrie.mc  Prestige.mc   one file per style
  Aod.mc                AMOLED always-on rendering
  StyleMenu.mc          on-watch style picker
prod/ demo/             Demo.ON flag per build flavor
resources/              English strings, settings, launcher icon
resources-fre/ resources-ita/   French and Italian strings
store/                  store listings (EN/FR/IT), icons, screenshots, banners — see store/PUBLIER.md
tools/                  scripts that regenerate icons and store images
```

## Regenerating store assets (Windows)
```sh
python tools/icons.py                 # store + device + launcher icons
# start the CIQ simulator in the wanted language, then:
python tools/capture.py descentmk351mm,fenix7 en
python tools/compose.py               # 500×500 framed shots + 1440×720 banner
```
Simulator language = `Language=` in `%APPDATA%/Garmin/ConnectIQ/simulator.ini` (0 = English, 6 = French, 11 = Italian).

---

## 🇫🇷 En français

**Apnea** est un cadran Garmin Connect IQ pour l'apnée, la chasse sous-marine et la plongée, avec 4 styles au choix :
**Abysse**, **Ordinateur de plongée**, **Bathymétrie** et **Prestige**.

Il affiche l'heure, la date, la Body Battery, le temps de récupération, l'autonomie en jours et heures, les pas, la FC, la VO2 max, l'altitude, la météo, la température et le vent.

- **Choisir le style :** appui long sur le cadran › Personnaliser › Cadran, ou dans les paramètres de l'app dans Garmin Connect.
- **Préparation à l'entraînement :** non accessible aux cadrans tiers dans l'API Connect IQ, elle est remplacée par le temps de récupération.
- **Publication sur le Store :** voir [`store/PUBLIER.md`](store/PUBLIER.md) et les fiches [`listing_fr.md`](store/listing_fr.md) / [`listing_en.md`](store/listing_en.md) / [`listing_it.md`](store/listing_it.md).


## License

Apache License 2.0 — see [LICENSE](LICENSE). Copyright 2026 sqidram.
The name Apnea and its logo are not covered by this license (see NOTICE.md).
See also [NOTICE.md](NOTICE.md), [THIRD-PARTY-LICENSES.md](THIRD-PARTY-LICENSES.md) and the [changelog](CHANGELOG.md).

Garmin, Connect IQ, Descent, fēnix, epix, Forerunner and the other watch names are trademarks of Garmin Ltd. or its subsidiaries. This project is independent and is not affiliated with or endorsed by Garmin.
