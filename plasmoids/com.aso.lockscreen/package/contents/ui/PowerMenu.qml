import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

Item {
    id: powerMenuRoot
    visible: opened
    anchors.fill: parent
    z: 20

    property bool opened: false
    property color accentColor: "#45d0db"
    property bool canSuspend: true
    property bool canReboot: true
    property bool canShutdown: true

    signal suspendRequested()
    signal rebootRequested()
    signal shutdownRequested()
    signal closed()

    MouseArea {
        anchors.fill: parent
        onClicked: {
            powerMenuRoot.opened = false;
            powerMenuRoot.closed();
        }
    }

    Rectangle {
        id: menuPanel
        width: 220
        height: menuCol.implicitHeight + 16
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 24
        anchors.bottomMargin: 80
        radius: 14
        color: Qt.rgba(0.06, 0.11, 0.14, 0.86)
        border.color: Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.45)
        border.width: 1

        opacity: powerMenuRoot.opened ? 1.0 : 0.0
        scale: powerMenuRoot.opened ? 1.0 : 0.94
        transformOrigin: Item.BottomRight

        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

        ColumnLayout {
            id: menuCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 8
            spacing: 4

            Repeater {
                model: [
                    { label: qsTr("Mettre en veille"), action: "suspend", enabled: powerMenuRoot.canSuspend, glyph: "☾" },
                    { label: qsTr("Redémarrer"), action: "reboot", enabled: powerMenuRoot.canReboot, glyph: "↻" },
                    { label: qsTr("Éteindre"), action: "shutdown", enabled: powerMenuRoot.canShutdown, glyph: "⏻" }
                ]

                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    height: 38
                    radius: 9
                    visible: modelData.enabled
                    color: itemArea.containsMouse ? Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.22) : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 10

                        Text {
                            text: modelData.glyph
                            color: modelData.action === "shutdown" ? accentColor : "#e6f2f4"
                            font.pixelSize: 15
                            font.bold: true
                        }
                        Text {
                            text: modelData.label
                            color: "#f2f8f9"
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            Layout.fillWidth: true
                        }
                    }

                    MouseArea {
                        id: itemArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            powerMenuRoot.opened = false;
                            if (modelData.action === "suspend") powerMenuRoot.suspendRequested();
                            else if (modelData.action === "reboot") powerMenuRoot.rebootRequested();
                            else if (modelData.action === "shutdown") powerMenuRoot.shutdownRequested();
                        }
                    }
                }
            }
        }
    }
}
