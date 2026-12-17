import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Rectangle {
    id: rowRoot

    property string title: ""
    property string subtitle: ""
    property var iconSource: ""
    property string badgeText: ""
    property color accentColor: "#45d0db"
    property bool active: false

    signal triggered()

    implicitHeight: 50
    radius: 12
    color: active
        ? Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.18)
        : (rowMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent")
    border.width: active ? 1 : 0
    border.color: Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.6)

    Behavior on color { ColorAnimation { duration: 110 } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 12

        Kirigami.Icon {
            Layout.preferredWidth: 28
            Layout.preferredHeight: 28
            source: rowRoot.iconSource
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
                Layout.fillWidth: true
                text: rowRoot.title
                color: "#ffffff"
                font.pixelSize: 13
                font.weight: Font.Medium
                elide: Text.ElideRight
            }

            Text {
                visible: rowRoot.subtitle.length > 0
                Layout.fillWidth: true
                text: rowRoot.subtitle
                color: "#9db3bc"
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }

        Text {
            visible: rowRoot.badgeText.length > 0
            text: rowRoot.badgeText
            color: rowRoot.accentColor
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
    }

    MouseArea {
        id: rowMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: rowRoot.triggered()
    }
}
