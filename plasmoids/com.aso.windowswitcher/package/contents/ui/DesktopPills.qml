import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Pilules interactives des bureaux virtuels (clic pour basculer directement).
Rectangle {
    id: pillsRoot

    property var desktopInfo
    property bool vertical: false
    property color accentColor: "#45d0db"
    property bool showTooltips: true

    readonly property var ids: desktopInfo ? desktopInfo.desktopIds : []
    readonly property var names: desktopInfo ? desktopInfo.desktopNames : []
    readonly property var currentId: desktopInfo ? desktopInfo.currentDesktop : null

    visible: ids && ids.length > 1

    implicitWidth: pillsLayout.implicitWidth + 10
    implicitHeight: pillsLayout.implicitHeight + 8

    Layout.alignment: Qt.AlignCenter
    radius: 11
    color: Qt.rgba(1, 1, 1, 0.05)
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, 0.09)

    GridLayout {
        id: pillsLayout
        anchors.centerIn: parent
        flow: pillsRoot.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
        columnSpacing: 4
        rowSpacing: 4

        Repeater {
            model: pillsRoot.ids

            delegate: Rectangle {
                required property int index
                required property var modelData

                readonly property bool isCurrent: modelData === pillsRoot.currentId
                readonly property string desktopLabel: {
                    if (pillsRoot.names && index < pillsRoot.names.length && String(pillsRoot.names[index]).length > 0) {
                        return String(pillsRoot.names[index]);
                    }
                    return qsTr("Bureau %1").arg(index + 1);
                }

                width: isCurrent && !pillsRoot.vertical ? 18 : 8
                height: isCurrent && pillsRoot.vertical ? 18 : 8
                radius: 4

                color: isCurrent
                    ? pillsRoot.accentColor
                    : (pillMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.52) : Qt.rgba(1, 1, 1, 0.24))

                Behavior on width {
                    NumberAnimation {
                        duration: 140
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on height {
                    NumberAnimation {
                        duration: 140
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on color {
                    ColorAnimation {
                        duration: Kirigami.Units.shortDuration
                    }
                }

                MouseArea {
                    id: pillMouse
                    anchors.fill: parent
                    anchors.margins: -3
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (pillsRoot.desktopInfo) {
                            pillsRoot.desktopInfo.currentDesktop = modelData;
                        }
                    }
                }

                QQC2.ToolTip.text: desktopLabel
                QQC2.ToolTip.visible: pillsRoot.showTooltips && pillMouse.containsMouse
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
            }
        }
    }
}
