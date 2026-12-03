import QtQuick
import QtCore
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    // Configuration access
    readonly property var cfg: typeof wallpaper !== "undefined" ? wallpaper.configuration : (typeof root.configuration !== "undefined" ? root.configuration : null)

    readonly property bool optWater: cfg && cfg.enableWater !== undefined ? cfg.enableWater : true
    readonly property bool optBirds: cfg && cfg.enableBirds !== undefined ? cfg.enableBirds : true
    readonly property bool optClouds: cfg && cfg.enableClouds !== undefined ? cfg.enableClouds : true
    readonly property bool optSmoke: cfg && cfg.enableSmoke !== undefined ? cfg.enableSmoke : true
    readonly property bool optWeather: cfg && cfg.enableWeatherSync !== undefined ? cfg.enableWeatherSync : true
    readonly property int optBirdFreq: cfg && cfg.birdFrequency !== undefined ? cfg.birdFrequency : 90

    // Seasonal & Time-of-Day State
    property string currentSeason: "autumn"
    property string currentSlot: "morning"
    property string activeImagePath: ""
    property string incomingImagePath: ""

    readonly property string basePath: "file://" + StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/wallpapers/SolarShift/images/"
    property string fallbackExtension: ".png"

    // Time slots definition (matches seasonal-dynamic-wallpaper daemon)
    readonly property var timeSlots: [
        { name: "dawn",        time: "05:30" },
        { name: "morning",     time: "07:30" },
        { name: "midday",      time: "11:30" },
        { name: "afternoon",   time: "14:00" },
        { name: "golden_hour", time: "17:00" },
        { name: "dusk",        time: "18:30" },
        { name: "twilight",    time: "19:45" },
        { name: "night",       time: "21:00" }
    ]

    function calculateSeason() {
        if (cfg && cfg.seasonOverride && cfg.seasonOverride !== "auto") {
            return cfg.seasonOverride.toLowerCase();
        }
        var now = new Date();
        var m = now.getMonth() + 1; // 1-12
        if (m >= 3 && m <= 5) return "spring";
        if (m >= 6 && m <= 8) return "summer";
        if (m >= 9 && m <= 11) return "autumn";
        return "winter";
    }

    function calculateSlot() {
        if (cfg && cfg.timeOverride && cfg.timeOverride !== "auto") {
            return cfg.timeOverride.toLowerCase();
        }
        var now = new Date();
        var h = now.getHours();
        var min = now.getMinutes();
        var curTime = (h < 10 ? "0" + h : h) + ":" + (min < 10 ? "0" + min : min);

        var active = "night";
        for (var i = 0; i < timeSlots.length; i++) {
            if (curTime >= timeSlots[i].time) {
                active = timeSlots[i].name;
            } else {
                break;
            }
        }
        return active;
    }

    function updateWallpaperPath() {
        currentSeason = calculateSeason();
        currentSlot = calculateSlot();

        var stem = basePath + currentSeason + "/" + currentSlot;
        var newPath = stem + ".webp";
        if (newPath === activeImagePath) return;

        if (activeImagePath === "") {
            activeImagePath = newPath;
            bgImageA.source = newPath;
            bgImageA.opacity = 1.0;
            bgImageB.opacity = 0.0;
        } else {
            if (bgImageA.opacity >= 0.9) {
                bgImageB.source = newPath;
                crossFadeToB.restart();
            } else {
                bgImageA.source = newPath;
                crossFadeToA.restart();
            }
            activeImagePath = newPath;
        }
    }

    Connections {
        target: typeof wallpaper !== "undefined" ? wallpaper.configuration : (typeof root.configuration !== "undefined" ? root.configuration : null)
        ignoreUnknownSignals: true
        function onConfigurationChanged() {
            root.updateWallpaperPath();
        }
    }

    // Periodic time check timer
    Timer {
        id: clockTimer
        interval: 30000 // Check every 30 seconds
        repeat: true
        running: true
        onTriggered: root.updateWallpaperPath()
    }

    // Cross-fade animations
    ParallelAnimation {
        id: crossFadeToB
        NumberAnimation { target: bgImageB; property: "opacity"; to: 1.0; duration: 2500; easing.type: Easing.InOutQuad }
        NumberAnimation { target: bgImageA; property: "opacity"; to: 0.0; duration: 2500; easing.type: Easing.InOutQuad }
    }

    ParallelAnimation {
        id: crossFadeToA
        NumberAnimation { target: bgImageA; property: "opacity"; to: 1.0; duration: 2500; easing.type: Easing.InOutQuad }
        NumberAnimation { target: bgImageB; property: "opacity"; to: 0.0; duration: 2500; easing.type: Easing.InOutQuad }
    }

    // Weather manager (Open-Meteo)
    WeatherManager {
        id: weather
        weatherEnabled: root.optWeather
        latitude: cfg && cfg.weatherLatitude !== undefined ? cfg.weatherLatitude : 51.51
        longitude: cfg && cfg.weatherLongitude !== undefined ? cfg.weatherLongitude : -0.13
    }

    // ==========================================
    // LAYER 0: BASE SCENERY (Offscreen for Shader)
    // ==========================================
    Item {
        id: sceneryContainer
        anchors.fill: parent
        visible: !root.optWater // Only visible directly when water shader is disabled
        layer.enabled: root.optWater

        Image {
            id: bgImageA
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            opacity: 1.0
            onStatusChanged: {
                if (status === Image.Error && source.toString().endsWith(".webp")) {
                    source = source.toString().replace(/\.webp$/, root.fallbackExtension);
                }
            }
        }

        Image {
            id: bgImageB
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            opacity: 0.0
            onStatusChanged: {
                if (status === Image.Error && source.toString().endsWith(".webp")) {
                    source = source.toString().replace(/\.webp$/, root.fallbackExtension);
                }
            }
        }
    }

    // ==========================================
    // LAYER 1: WATER FLOW SHADER EFFECT
    // ==========================================
    WaterEffect {
        id: waterLayer
        anchors.fill: parent
        sourceItem: sceneryContainer
        waterEnabled: root.optWater
    }

    // ==========================================
    // LAYER 2: CHIMNEY SMOKE PARTICLES
    // ==========================================
    SmokeEmitter {
        id: smokeLayer
        anchors.fill: parent
        smokeEnabled: root.optSmoke
    }

    // ==========================================
    // LAYER 3: LIVE WEATHER CLOUDS
    // ==========================================
    CloudLayer {
        id: cloudLayer
        anchors.fill: parent
        cloudsEnabled: root.optClouds
        cloudCover: root.optWeather ? weather.cloudCover : 35
        windSpeed: root.optWeather ? weather.windSpeed : 8.0
        timeSlot: root.currentSlot
    }

    // ==========================================
    // LAYER 4: BIRDS FLYING ACROSS THE SKY
    // ==========================================
    BirdFlock {
        id: birdLayer
        anchors.fill: parent
        birdsEnabled: root.optBirds
        intervalSec: root.optBirdFreq
        season: root.currentSeason
    }

    // ==========================================
    // LAYER 5: SEASONAL PARTICLES (Snow/Leaves/Rain)
    // ==========================================
    SeasonalParticles {
        id: seasonalLayer
        anchors.fill: parent
        season: root.currentSeason
        timeSlot: root.currentSlot
        isRaining: weather.isRaining
        isSnowing: weather.isSnowing
    }

    Component.onCompleted: {
        updateWallpaperPath();
    }
}
