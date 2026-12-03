import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

Kirigami.FormLayout {
    id: root

    property alias cfg_enableWater: enableWaterBox.checked
    property alias cfg_enableBirds: enableBirdsBox.checked
    property alias cfg_enableClouds: enableCloudsBox.checked
    property alias cfg_enableSmoke: enableSmokeBox.checked
    property alias cfg_enableWeatherSync: enableWeatherSyncBox.checked
    property alias cfg_birdFrequency: birdFreqSpinBox.value

    QQC2.CheckBox {
        id: enableWaterBox
        Kirigami.FormData.label: "Living Effects:"
        text: "Flowing Water (River & Stream Shader)"
    }

    QQC2.CheckBox {
        id: enableBirdsBox
        text: "Flying Bird Flocks"
    }

    QQC2.CheckBox {
        id: enableCloudsBox
        text: "Wafting Sky Clouds"
    }

    QQC2.CheckBox {
        id: enableSmokeBox
        text: "Cottage Chimney Smoke"
    }

    Item {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Weather & Behavior"
    }

    QQC2.CheckBox {
        id: enableWeatherSyncBox
        Kirigami.FormData.label: "Weather:"
        text: "Sync Clouds with Live Local Weather (Open-Meteo)"
    }

    QQC2.SpinBox {
        id: birdFreqSpinBox
        Kirigami.FormData.label: "Bird Frequency (sec):"
        from: 30
        to: 600
        stepSize: 15
    }
}
