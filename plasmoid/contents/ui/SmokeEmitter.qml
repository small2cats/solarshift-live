import QtQuick
import QtQuick.Particles

Item {
    id: smokeRoot
    anchors.fill: parent

    property bool smokeEnabled: true

    ParticleSystem {
        id: smokeSystem
        running: smokeRoot.smokeEnabled
    }

    ImageParticle {
        system: smokeSystem
        source: "../assets/sprites/smoke_particle.svg"
        opacity: 0.35
        colorVariation: 0.05
    }

    // Chimney 1: Front Left Cottage
    Emitter {
        system: smokeSystem
        x: smokeRoot.width * 0.2984
        y: smokeRoot.height * 0.5288
        width: 1
        height: 1
        enabled: smokeRoot.smokeEnabled
        emitRate: 2
        lifeSpan: 3600
        lifeSpanVariation: 500
        size: 14
        endSize: 45
        sizeVariation: 4
        velocity: AngleDirection {
            angle: 270
            angleVariation: 12
            magnitude: 14
            magnitudeVariation: 4
        }
        acceleration: AngleDirection {
            angle: 15
            magnitude: 4
        }
    }

    // Chimney 2: Back Left Cottage
    Emitter {
        system: smokeSystem
        x: smokeRoot.width * 0.3120
        y: smokeRoot.height * 0.4773
        width: 1
        height: 1
        enabled: smokeRoot.smokeEnabled
        emitRate: 2
        lifeSpan: 3400
        lifeSpanVariation: 400
        size: 10
        endSize: 35
        sizeVariation: 3
        velocity: AngleDirection {
            angle: 270
            angleVariation: 10
            magnitude: 12
            magnitudeVariation: 3
        }
        acceleration: AngleDirection {
            angle: 15
            magnitude: 3
        }
    }

    // Chimney 3: Right Cottage
    Emitter {
        system: smokeSystem
        x: smokeRoot.width * 0.5232
        y: smokeRoot.height * 0.5379
        width: 1
        height: 1
        enabled: smokeRoot.smokeEnabled
        emitRate: 2
        lifeSpan: 3800
        lifeSpanVariation: 500
        size: 13
        endSize: 42
        sizeVariation: 4
        velocity: AngleDirection {
            angle: 270
            angleVariation: 12
            magnitude: 14
            magnitudeVariation: 4
        }
        acceleration: AngleDirection {
            angle: 15
            magnitude: 4
        }
    }
}
