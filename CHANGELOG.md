# Changelog

All notable changes to Apnea are listed here.
Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), versions: [SemVer](https://semver.org/).

## [Unreleased]

### Changed
- Strict type checking (`monkeyc -l 3`) now passes: type annotations added, no change in behaviour.
- Python tools cleaned up (Ruff).

### Added
- Apache 2.0 license, `NOTICE.md`, `THIRD-PARTY-LICENSES.md` and this changelog.
- CI: lint and strict build for every watch on each push; signed store package attached to each GitHub release.

## [1.0.0] - 2026-11-13

First release of **Apnea**, a watch face for freedivers, spearfishers and divers who also run.

- Four styles: Abyss, Dive Computer, Bathymetry and Prestige, chosen on the watch or in Garmin Connect.
- Time, date, Body Battery, recovery time, battery life, steps, heart rate, VO2 max, altitude, weather, temperature and wind.
- Descent Mk3 / Mk3i, fēnix and epix watches.
- English, French and Italian.
