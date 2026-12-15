import QtQuick
import org.kde.kirigami as Kirigami

// Indicateur de niveau de signal à 4 barres (Wi-Fi ou RSSI Bluetooth), coloré selon le thème.
Row {
    id: bars

    property int level: 0                       // 0 à 4
    property color tint: Kirigami.Theme.textColor

    spacing: 2
    height: 14

    Repeater {
        model: 4
        Rectangle {
            required property int index
            width: 3
            height: 4 + index * 3
            anchors.bottom: parent.bottom
            radius: 1
            color: index < bars.level ? bars.tint : Qt.alpha(bars.tint, 0.25)
        }
    }
}
