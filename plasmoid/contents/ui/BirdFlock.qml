import QtQuick

Item {
    id: flockRoot
    anchors.fill: parent

    property bool birdsEnabled: true
    property int intervalSec: 90
    property string season: "autumn"

    // Flock state
    property bool inFlight: false
    property int flockSize: 5
    property real flightDuration: 16000
    property real startY: 150
    property real endY: 130
    property bool flyLeftToRight: true

    // Individual bird positions relative to the leader
    property var followerOffsets: [
        { x: 0, y: 0, scale: 1.0 },
        { x: -35, y: -20, scale: 0.9 },
        { x: -38, y: 22, scale: 0.9 },
        { x: -70, y: -40, scale: 0.8 },
        { x: -72, y: 44, scale: 0.8 }
    ]

    function triggerFlight() {
        if (inFlight || !birdsEnabled) return;

        // Randomize flight characteristics
        flyLeftToRight = Math.random() > 0.4;
        startY = flockRoot.height * (0.08 + Math.random() * 0.22);
        endY = startY + (Math.random() - 0.5) * (flockRoot.height * 0.10);
        flightDuration = 14000 + Math.random() * 6000;
        
        // Seasonal flock sizes:
        // Autumn: 5 (migrating geese)
        // Winter: 1-2 (solitary raven/crow)
        // Spring/Summer: 3-4 (songbirds/swallows)
        if (season === "winter") {
            flockSize = Math.random() > 0.5 ? 1 : 2;
        } else if (season === "autumn") {
            flockSize = 5;
        } else {
            flockSize = 3 + Math.floor(Math.random() * 2);
        }

        inFlight = true;
        flightAnimation.restart();
    }

    Item {
        id: flockContainer
        width: 100
        height: 100
        visible: flockRoot.inFlight
        x: flockRoot.flyLeftToRight ? -150 : flockRoot.width + 150
        y: flockRoot.startY

        // Flocking group
        Repeater {
            model: flockRoot.flockSize

            Item {
                id: birdItem
                property var offset: flockRoot.followerOffsets[index]
                x: flockRoot.flyLeftToRight ? (offset ? offset.x : 0) : -(offset ? offset.x : 0)
                y: offset ? offset.y : 0
                scale: (offset ? offset.scale : 1.0) * (flockRoot.flyLeftToRight ? 1.0 : -1.0)
                transformOrigin: Item.Center

                // Single stylized low-poly bird
                Item {
                    width: 32
                    height: 20
                    anchors.centerIn: parent

                    // Bird body
                    Rectangle {
                        width: 8
                        height: 3
                        radius: 1
                        color: flockRoot.season === "winter" ? "#1e2229" : "#2d3436"
                        anchors.centerIn: parent
                    }

                    // Left wing
                    Rectangle {
                        id: leftWing
                        width: 14
                        height: 2.5
                        radius: 1
                        color: flockRoot.season === "winter" ? "#15181e" : "#22272a"
                        x: 2
                        y: 8
                        transformOrigin: Item.Right

                        SequentialAnimation on rotation {
                            loops: Animation.Infinite
                            running: flockRoot.inFlight
                            // Flapping cycle
                            NumberAnimation { from: -28; to: 35; duration: 220; easing.type: Easing.InOutQuad }
                            NumberAnimation { from: 35; to: -28; duration: 200; easing.type: Easing.InOutQuad }
                            NumberAnimation { from: -28; to: 35; duration: 220; easing.type: Easing.InOutQuad }
                            NumberAnimation { from: 35; to: -28; duration: 200; easing.type: Easing.InOutQuad }
                            NumberAnimation { from: -28; to: 35; duration: 220; easing.type: Easing.InOutQuad }
                            NumberAnimation { from: 35; to: 0; duration: 180; easing.type: Easing.InOutQuad }
                            // Gliding pause
                            PauseAnimation { duration: 900 + (index * 120) }
                        }
                    }

                    // Right wing
                    Rectangle {
                        id: rightWing
                        width: 14
                        height: 2.5
                        radius: 1
                        color: flockRoot.season === "winter" ? "#15181e" : "#22272a"
                        x: 16
                        y: 8
                        transformOrigin: Item.Left

                        SequentialAnimation on rotation {
                            loops: Animation.Infinite
                            running: flockRoot.inFlight
                            // Flapping cycle synchronously mirrored
                            NumberAnimation { from: 28; to: -35; duration: 220; easing.type: Easing.InOutQuad }
                            NumberAnimation { from: -35; to: 28; duration: 200; easing.type: Easing.InOutQuad }
                            NumberAnimation { from: 28; to: -35; duration: 220; easing.type: Easing.InOutQuad }
                            NumberAnimation { from: -35; to: 28; duration: 200; easing.type: Easing.InOutQuad }
                            NumberAnimation { from: 28; to: -35; duration: 220; easing.type: Easing.InOutQuad }
                            NumberAnimation { from: -35; to: 0; duration: 180; easing.type: Easing.InOutQuad }
                            // Gliding pause
                            PauseAnimation { duration: 900 + (index * 120) }
                        }
                    }
                }
            }
        }

        ParallelAnimation {
            id: flightAnimation

            NumberAnimation {
                target: flockContainer
                property: "x"
                from: flockRoot.flyLeftToRight ? -150 : flockRoot.width + 150
                to: flockRoot.flyLeftToRight ? flockRoot.width + 150 : -150
                duration: flockRoot.flightDuration
                easing.type: Easing.Linear
            }

            SequentialAnimation {
                NumberAnimation {
                    target: flockContainer
                    property: "y"
                    from: flockRoot.startY
                    to: (flockRoot.startY + flockRoot.endY) / 2 + 15
                    duration: flockRoot.flightDuration * 0.5
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    target: flockContainer
                    property: "y"
                    from: (flockRoot.startY + flockRoot.endY) / 2 + 15
                    to: flockRoot.endY
                    duration: flockRoot.flightDuration * 0.5
                    easing.type: Easing.InOutSine
                }
            }

            onFinished: {
                flockRoot.inFlight = false;
                scheduleNextFlight();
            }
        }
    }

    function scheduleNextFlight() {
        var base = flockRoot.intervalSec * 1000;
        var jitter = (Math.random() - 0.5) * (base * 0.4);
        spawnTimer.interval = Math.max(15000, base + jitter);
        spawnTimer.restart();
    }

    Timer {
        id: spawnTimer
        interval: 3500 // Start first flight 3.5s after wallpaper loads
        running: flockRoot.birdsEnabled
        repeat: false
        onTriggered: flockRoot.triggerFlight()
    }
}
