# Architecture — SolarShift Live

## QML Scene Graph (`plasmoid/contents/ui/`)
1. **`main.qml`:** Hosts dual `Image` layers (`bgImageA` / `bgImageB`) cross-fading over `2500 ms` across season/slot changes, dynamically resolving `$XDG_DATA_HOME/wallpapers/SolarShift/images/<season>/<slot>.webp` (with `.png` fallback).
2. **`WaterEffect.qml` + `assets/shaders/water.frag.qsb`:** Qt 6 `ShaderEffect` sampling `sceneryContainer` offscreen and distorting pixels selectively where `water_mask.png` carries channel intensity.
3. **`WeatherManager.qml`:** Polls `https://api.open-meteo.com/v1/forecast` (configurable `weatherLatitude`/`weatherLongitude`) for `cloud_cover`, `wind_speed_10m`, and WMO `weather_code` (`rain`/`snow`).
4. **`SmokeEmitter.qml`, `CloudLayer.qml`, `BirdFlock.qml`, `SeasonalParticles.qml`:** Layered ambient SVG/particle emitters bound to live season & time state.

## Theme Synchronization (`bin/seasonal-dynamic-wallpaper`)
- Supports **meteorological** and **astronomical** season calculation.
- Maps `morning`, `midday`, and `afternoon` to daytime themes and `dawn`, `golden_hour`, `dusk`, `twilight`, and `night` to dark themes via `plasma-apply-colorscheme`, `plasma-apply-desktoptheme`, `kwriteconfig6`, and `qdbus6`.
