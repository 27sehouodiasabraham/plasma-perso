import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Carte interactive d'un layout Snap (zone cliquable individuellement + bouton Disposer auto).
Rectangle {
    id: card

    property var layoutData
    property color accentColor: "#45d0db"
    property int cardRadius: 12
    property bool showTooltips: true

    signal zoneSelected(int zoneIndex)
    signal autoArrangeRequested()

    readonly property var zones: layoutData && layoutData.zones ? layoutData.zones : []
    readonly property string layoutName: layoutData && layoutData.name ? String(layoutData.name) : ""
    readonly property int zoneCount: layoutData && layoutData.count ? Number(layoutData.count) : zones.length

    implicitWidth: 146
    implicitHeight: 96
    radius: cardRadius
    clip: true
    color: cardHover.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(1, 1, 1, 0.04)
    border.width: 1
    border.color: cardHover.containsMouse ? Qt.alpha(accentColor, 0.45) : Qt.rgba(1, 1, 1, 0.12)

    Behavior on color {
        ColorAnimation { duration: Kirigami.Units.shortDuration }
    }
    Behavior on border.color {
        ColorAnimation { duration: Kirigami.Units.shortDuration }
    }

    MouseArea {
        id: cardHover
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 8
        spacing: 6

        // Aperçu miniature des zones cliquables
        Item {
            id: previewArea
            Layout.fillWidth: true
            Layout.fillHeight: true

            Repeater {
                model: card.zones

                delegate: Rectangle {
                    required property int index
                    required property var modelData

                    readonly property real gapPx: 3

                    x: Math.round(previewArea.width * Number(modelData.x)) + (Number(modelData.x) > 0.01 ? gapPx / 2 : 0)
                    y: Math.round(previewArea.height * Number(modelData.y)) + (Number(modelData.y) > 0.01 ? gapPx / 2 : 0)
                    width: Math.max(10, Math.round(previewArea.width * Number(modelData.w))
                        - (Number(modelData.x) > 0.01 ? gapPx / 2 : 0)
                        - (Number(modelData.x) + Number(modelData.w) < 0.99 ? gapPx / 2 : 0))
                    height: Math.max(10, Math.round(previewArea.height * Number(modelData.h))
                        - (Number(modelData.y) > 0.01 ? gapPx / 2 : 0)
                        - (Number(modelData.y) + Number(modelData.h) < 0.99 ? gapPx / 2 : 0))

                    radius: 5
                    color: zoneMouse.pressed
                        ? Qt.alpha(card.accentColor, 0.72)
                        : (zoneMouse.containsMouse ? Qt.alpha(card.accentColor, 0.42) : Qt.rgba(1, 1, 1, 0.14))
                    border.width: 1
                    border.color: zoneMouse.containsMouse ? card.accentColor : Qt.rgba(1, 1, 1, 0.22)

                    Behavior on color {
                        ColorAnimation { duration: 120 }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: String(index + 1)
                        visible: zoneMouse.containsMouse
                        font.pixelSize: 10
                        font.bold: true
                        color: "#ffffff"
                    }

                    MouseArea {
                        id: zoneMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.zoneSelected(index)
                    }

                    QQC2.ToolTip.text: qsTr("Zone %1").arg(index + 1)
                    QQC2.ToolTip.visible: card.showTooltips && zoneMouse.containsMouse
                    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                }
            }
        }

        // Légende + bouton rapide pour disposer toutes les apps ouvertes côte à côte
        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: card.layoutName
                color: "#d9e8ee"
                font.pixelSize: 10
                elide: Text.ElideRight
            }

            Rectangle {
                implicitWidth: autoLabel.implicitWidth + 10
                implicitHeight: 16
                radius: 8
                color: autoMouse.containsMouse ? card.accentColor : Qt.alpha(card.accentColor, 0.22)
                border.width: 1
                border.color: Qt.alpha(card.accentColor, 0.55)

                Text {
                    id: autoLabel
                    anchors.centerIn: parent
                    text: qsTr("×%1").arg(card.zoneCount)
                    color: autoMouse.containsMouse ? "#041216" : card.accentColor
                    font.pixelSize: 9
                    font.bold: true
                }

                MouseArea {
                    id: autoMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: card.autoArrangeRequested()
                }

                QQC2.ToolTip.text: qsTr("Auto ×%1").arg(card.zoneCount)
                QQC2.ToolTip.visible: card.showTooltips && autoMouse.containsMouse
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
            }
        }
    }
}
