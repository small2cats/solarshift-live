import QtQuick

Item {
    id: waterRoot
    anchors.fill: parent

    property variant sourceItem
    property bool waterEnabled: true
    property real rippleStrength: 1.0

    Image {
        id: maskImage
        source: "../assets/water_mask.png"
        anchors.fill: parent
        fillMode: Image.Stretch
        visible: false
    }

    ShaderEffect {
        id: waterShader
        anchors.fill: parent
        visible: waterRoot.waterEnabled

        property variant source: waterRoot.sourceItem
        property variant waterMask: maskImage
        property real u_time: 0.0
        property real u_waterEnabled: waterRoot.waterEnabled ? 1.0 : 0.0
        property real u_rippleStrength: waterRoot.rippleStrength

        fragmentShader: "../assets/shaders/water.frag.qsb"

        NumberAnimation on u_time {
            from: 0.0
            to: 10000.0
            duration: 10000000
            loops: Animation.Infinite
            running: waterRoot.waterEnabled
        }
    }
}
