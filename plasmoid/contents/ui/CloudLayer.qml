import QtQuick

Item {
    id: cloudRoot
    anchors.fill: parent

    property bool cloudsEnabled: true
    property int cloudCover: 30       // 0 - 100%
    property double windSpeed: 8.0    // km/h
    property string timeSlot: "midday" // dawn, morning, midday, afternoon, golden_hour, dusk, twilight, night

    // Calculate effective opacity based on weather cloud cover and time slot
    readonly property real baseOpacity: {
        if (!cloudsEnabled || cloudCover < 5) return 0.0;
        // Map 5%-100% to 0.15 - 0.90
        var val = 0.15 + (cloudCover - 5) / 95.0 * 0.75;
        // Dim slightly at night
        if (timeSlot === "night" || timeSlot === "twilight") {
            return val * 0.45;
        } else if (timeSlot === "dawn" || timeSlot === "dusk" || timeSlot === "golden_hour") {
            return val * 0.85;
        }
        return val;
    }

    // Color tinting for clouds matching solar time of day
    readonly property color cloudTint: {
        switch (timeSlot) {
            case "night": return "#3a4a58";
            case "twilight": return "#4a4563";
            case "dusk": return "#ffd1ba";
            case "golden_hour": return "#ffe2b8";
            case "dawn": return "#ffd9cc";
            default: return "#ffffff";
        }
    }

    // Speed multiplier from wind speed (default 8 km/h = 1.0)
    readonly property real speedFactor: {
        var clamped = Math.max(2.0, Math.min(50.0, windSpeed));
        return 10.0 / clamped; // Higher wind = shorter duration (faster)
    }

    opacity: baseOpacity
    Behavior on opacity {
        NumberAnimation { duration: 3000; easing.type: Easing.InOutQuad }
    }

    // Cloud 1 - Billowy cumulus (High layer)
    Image {
        id: c1
        source: "../assets/sprites/cloud1.svg"
        width: parent.width * 0.28
        height: width * 0.5
        y: parent.height * 0.02
        visible: cloudRoot.opacity > 0.01

        NumberAnimation on x {
            from: -c1.width
            to: cloudRoot.width + 50
            duration: 110000 * cloudRoot.speedFactor
            loops: Animation.Infinite
            running: cloudRoot.cloudsEnabled
        }
    }

    // Cloud 2 - Fluffy layered cloud (Mid-sky)
    Image {
        id: c2
        source: "../assets/sprites/cloud2.svg"
        width: parent.width * 0.35
        height: width * 0.44
        y: parent.height * 0.08
        visible: cloudRoot.opacity > 0.01

        NumberAnimation on x {
            from: -c2.width - 200
            to: cloudRoot.width + 50
            duration: 85000 * cloudRoot.speedFactor
            loops: Animation.Infinite
            running: cloudRoot.cloudsEnabled
        }
    }

    // Cloud 3 - Soft elongated wisp (Low horizon drift)
    Image {
        id: c3
        source: "../assets/sprites/cloud3.svg"
        width: parent.width * 0.32
        height: width * 0.33
        y: parent.height * 0.16
        visible: cloudRoot.opacity > 0.01

        NumberAnimation on x {
            from: -c3.width - 400
            to: cloudRoot.width + 50
            duration: 95000 * cloudRoot.speedFactor
            loops: Animation.Infinite
            running: cloudRoot.cloudsEnabled
        }
    }

    // Cloud 4 - Secondary cumulus puff
    Image {
        id: c4
        source: "../assets/sprites/cloud1.svg"
        width: parent.width * 0.22
        height: width * 0.5
        y: parent.height * 0.05
        visible: cloudRoot.opacity > 0.01

        NumberAnimation on x {
            from: -c4.width - 700
            to: cloudRoot.width + 50
            duration: 125000 * cloudRoot.speedFactor
            loops: Animation.Infinite
            running: cloudRoot.cloudsEnabled
        }
    }
}
