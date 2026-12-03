<div align="center">

# SolarShift Live

**Living 4-season × 8-solar-slot KDE Plasma 6 wallpaper plugin with a custom GLSL flowing-water shader, flying bird flocks, weather-reactive Open-Meteo clouds, and automatic Plasma Light/Dark theme synchronization.**

[![Syntax & Manifest CI](https://github.com/small2cats/solarshift-live/actions/workflows/ci.yml/badge.svg)](https://github.com/small2cats/solarshift-live/actions/workflows/ci.yml)
[![License: GPL v3+](https://img.shields.io/badge/License-GPLv3%2B-blue.svg)](LICENSE)
[![KDE Plasma 6](https://img.shields.io/badge/KDE%20Plasma-6%20%2F%20QML%20%2B%20GLSL-1D99F3.svg)](plasmoid/metadata.json)
[![Release](https://img.shields.io/github/v/release/small2cats/solarshift-live?label=Download%20Wallpaper%20Pack&color=2EA44F)](https://github.com/small2cats/solarshift-live/releases/latest)

[**Download Plugin & 1080p Wallpaper Pack**](https://github.com/small2cats/solarshift-live/releases/latest) · [**Architecture**](docs/ARCHITECTURE.md)

</div>

---

## Visual Preview (4 Seasons × 8 Solar Time Slots)

<p align="center">
  <img src="docs/assets/seasons-preview.jpg" alt="SolarShift Spring, Summer, Autumn, and Winter Preview" width="100%" />
</p>

---

## Why This Exists

Static wallpapers look dead, and stock slideshow plugins ignore the time of day, local weather, and desktop light/dark themes. **SolarShift Live** brings a handcrafted landscape to life inside **KDE Plasma 6** without eating CPU:

- **32 Time-of-Day & Season States:** Transitions smoothly with a 2.5-second cross-fade across `dawn`, `morning`, `midday`, `afternoon`, `golden_hour`, `dusk`, `twilight`, and `night` for Spring, Summer, Autumn, and Winter.
- **Custom GLSL Water Flow Shader (`water.frag` / `.qsb`):** Animates river currents strictly inside a custom alpha water mask (`water_mask.png`) layered beneath particles.
- **Live Weather & Ambient Layers:** Polls Open-Meteo (zero API key required) every 20 minutes to modulate cloud cover, wind speed, rain streaks, and winter snowfall, alongside flying bird flocks and rising cottage chimney smoke.
- **Automatic Light/Dark Plasma Sync (`seasonal-dynamic-wallpaper`):** Switches color scheme, Plasma theme, KWin aurorae decorations, and icon packs automatically between daytime (`morning`/`midday`/`afternoon`) and evening/night slots.

---

## Architecture

```mermaid
flowchart TB
    TMR["systemd solarshift.timer (10m)"] --> BIN["seasonal-dynamic-wallpaper CLI"]
    BIN -- "qdbus6 / kwriteconfig6" --> THEME["Plasma Color Scheme, Icons & KWin"]
    BIN -- "mode=live" --> QML["solarshift-live WallpaperItem (QML)"]

    subgraph Layers["6-Layer Real-Time Scene Graph"]
        L0["Layer 0: Cross-Fading Base Scenery<br/>(Spring/Summer/Autumn/Winter × 8 Slots)"]
        L1["Layer 1: WaterEffect (GLSL water.frag.qsb + water_mask.png)"]
        L2["Layer 2: SmokeEmitter (Chimney Plumes)"]
        L3["Layer 3: CloudLayer (Driven by Open-Meteo Wind & Cover)"]
        L4["Layer 4: BirdFlock (Seasonal Sprite Paths)"]
        L5["Layer 5: SeasonalParticles (Rain / Snow / Leaves)"]
    end

    QML --> L0 --> L1 --> L2 --> L3 --> L4 --> L5
```

---

## Quick Start

1. Download `solarshift-live-v1.0.0.tar.gz` and `solarshift-wallpapers-1080p.tar.gz` from [**Releases**](https://github.com/small2cats/solarshift-live/releases/latest).
2. Extract both into a directory and run:
   ```bash
   tar -xzf solarshift-live-v1.0.0.tar.gz
   ./scripts/install.sh
   seasonal-dynamic-wallpaper mode live
   ```
3. Customize toggles, bird frequency, or season/time overrides from **Desktop & Wallpaper → SolarShift Live**, or via CLI (`set-season`, `set-slot`, `rice-status`).

---

## License

Released under **GNU GPLv3+** — see [`LICENSE`](LICENSE) and [`plasmoid/metadata.json`](plasmoid/metadata.json).
