import QtQuick
import QtQuick.Particles

Item {
    id: seasonalRoot
    anchors.fill: parent

    property string season: "autumn"
    property string timeSlot: "midday"
    property bool isRaining: false
    property bool isSnowing: false

    ParticleSystem {
        id: particleSys
    }

    // 1. SNOW PARTICLES (Winter or snowy weather)
    Item {
        id: snowContainer
        anchors.fill: parent
        visible: seasonalRoot.season === "winter" || seasonalRoot.isSnowing

        ImageParticle {
            system: particleSys
            groups: ["snow"]
            source: "../assets/sprites/smoke_particle.svg"
            opacity: 0.7
            colorVariation: 0.1
        }

        Emitter {
            system: particleSys
            group: "snow"
            anchors.left: parent.left
            anchors.right: parent.right
            y: -20
            height: 1
            enabled: snowContainer.visible
            emitRate: 20
            lifeSpan: 9000
            lifeSpanVariation: 2000
            size: 5
            endSize: 10
            sizeVariation: 3
            velocity: AngleDirection {
                angle: 90
                angleVariation: 25
                magnitude: 40
                magnitudeVariation: 15
            }
            acceleration: AngleDirection {
                angle: 10
                magnitude: 5
            }
        }
    }

    // 2. RAIN PARTICLES (Rainy weather)
    Item {
        id: rainContainer
        anchors.fill: parent
        visible: seasonalRoot.isRaining

        ItemParticle {
            system: particleSys
            groups: ["rain"]
            delegate: Rectangle {
                width: 1.5
                height: 14
                color: "#cce0ff"
                opacity: 0.45
                rotation: -12
            }
        }

        Emitter {
            system: particleSys
            group: "rain"
            anchors.left: parent.left
            anchors.right: parent.right
            y: -30
            height: 1
            enabled: rainContainer.visible
            emitRate: 60
            lifeSpan: 1800
            velocity: AngleDirection {
                angle: 102
                angleVariation: 3
                magnitude: 450
            }
        }
    }

    // 3. AUTUMN FALLING LEAVES (Autumn season)
    Item {
        id: leafContainer
        anchors.fill: parent
        visible: seasonalRoot.season === "autumn"

        ItemParticle {
            system: particleSys
            groups: ["leaves"]
            delegate: Rectangle {
                id: leafRect
                width: 6
                height: 4
                radius: 2
                color: ["#e67e22", "#d35400", "#f39c12", "#c0392b"][Math.floor(Math.random() * 4)]
                opacity: 0.8
                transformOrigin: Item.Center

                SequentialAnimation on rotation {
                    loops: Animation.Infinite
                    NumberAnimation { from: -40; to: 50; duration: 1200; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 50; to: -40; duration: 1400; easing.type: Easing.InOutSine }
                }
            }
        }

        Emitter {
            system: particleSys
            group: "leaves"
            // Spawn around the birch tree on the left
            x: 0
            width: seasonalRoot.width * 0.25
            y: seasonalRoot.height * 0.05
            height: seasonalRoot.height * 0.3
            enabled: leafContainer.visible
            emitRate: 0.8 // Rare, serene drifting leaves
            lifeSpan: 11000
            lifeSpanVariation: 3000
            velocity: AngleDirection {
                angle: 85
                angleVariation: 30
                magnitude: 35
                magnitudeVariation: 12
            }
            acceleration: AngleDirection {
                angle: 20
                magnitude: 8
            }
        }
    }

    // 4. SUMMER NIGHT FIREFLIES (Summer twilight/night)
    Item {
        id: fireflyContainer
        anchors.fill: parent
        visible: seasonalRoot.season === "summer" && (seasonalRoot.timeSlot === "night" || seasonalRoot.timeSlot === "twilight" || seasonalRoot.timeSlot === "dusk")

        ItemParticle {
            system: particleSys
            groups: ["fireflies"]
            delegate: Rectangle {
                id: fireflyRect
                width: 4
                height: 4
                radius: 2
                color: "#e8ff6c"
                opacity: 0.8

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { from: 0.1; to: 0.9; duration: 800 + Math.random() * 600; easing.type: Easing.InOutQuad }
                    NumberAnimation { from: 0.9; to: 0.1; duration: 800 + Math.random() * 600; easing.type: Easing.InOutQuad }
                    PauseAnimation { duration: 300 + Math.random() * 500 }
                }
            }
        }

        Emitter {
            system: particleSys
            group: "fireflies"
            x: seasonalRoot.width * 0.3
            width: seasonalRoot.width * 0.6
            y: seasonalRoot.height * 0.65
            height: seasonalRoot.height * 0.3
            enabled: fireflyContainer.visible
            emitRate: 2
            lifeSpan: 6000
            lifeSpanVariation: 2000
            velocity: AngleDirection {
                angleVariation: 360
                magnitude: 6
                magnitudeVariation: 4
            }
        }
    }
}
