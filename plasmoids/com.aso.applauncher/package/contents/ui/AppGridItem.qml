import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: tileRoot

    property string appName: ""
    property var appIcon: ""
    property string appDescription: ""
    property int iconSize: 48
    property color accentColor: "#45d0db"
    property bool selected: false
    property bool isPinned: false

    signal launched()
    signal inspected()

    implicitWidth: 112
    implicitHeight: iconSize + 44

    Rectangle {
        id: hoverBg
        anchors.fill: parent
        anchors.margins: 3
        radius: 14
        color: tileRoot.selected
            ? Qt.rgba(tileRoot.accentColor.r, tileRoot.accentColor.g, tileRoot.accentColor.b, 0.18)
            : (tileMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.09) : "transparent")
        border.width: tileRoot.selected ? 1 : 0
        border.color: Qt.rgba(tileRoot.accentColor.r, tileRoot.accentColor.g, tileRoot.accentColor.b, 0.6)

        Behavior on color { ColorAnimation { duration: 120 } }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 8
        spacing: 7

        Kirigami.Icon {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: tileRoot.iconSize
            Layout.preferredHeight: tileRoot.iconSize
            source: tileRoot.appIcon
            scale: tileMouse.pressed ? 0.92 : (tileMouse.containsMouse ? 1.05 : 1.0)
            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }

        Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: tileRoot.appName
            color: "#f2f8f9"
            font.pixelSize: 12
            font.weight: Font.Medium
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    // Bouton discret "actions" au survol en haut à droite
    Rectangle {
        visible: tileMouse.containsMouse || tileRoot.selected
        width: 22
        height: 22
        radius: 11
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 6
        color: actionBtnMouse.containsMouse ? tileRoot.accentColor : Qt.rgba(0, 0, 0, 0.45)

        Text {
            anchors.centerIn: parent
            text: "⋯"
            color: actionBtnMouse.containsMouse ? "#061216" : "#ffffff"
            font.pixelSize: 12
            font.bold: true
        }

        MouseArea {
            id: actionBtnMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: function(mouse) {
                mouse.accepted = true;
                tileRoot.inspected();
            }
        }
    }

    MouseArea {
        id: tileMouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: function(mouse) {
            if (mouse.button === Qt.RightButton) {
                tileRoot.inspected();
            } else {
                tileRoot.launched();
            }
        }
    }
}
