import QtQuick
import QtQuick.Layouts
import "../code/util.js" as Util

Item {
    id: catBar

    property var categoriesModel: null
    property int currentIndex: 0
    property color accentColor: "#45d0db"

    signal categorySelected(int index)

    implicitHeight: 36

    ListView {
        id: listView
        anchors.fill: parent
        orientation: ListView.Horizontal
        spacing: 6
        clip: true
        model: catBar.categoriesModel

        delegate: Rectangle {
            required property int index
            required property var model

            readonly property bool selected: index === catBar.currentIndex
            readonly property string labelText: index === 0
                ? qsTr("Tout")
                : Util.categoryBucketLabel(model.display)

            width: pillText.implicitWidth + 24
            height: 32
            anchors.verticalCenter: parent ? parent.verticalCenter : undefined
            radius: 16
            color: selected
                ? catBar.accentColor
                : (pillMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(1, 1, 1, 0.04))

            Behavior on color { ColorAnimation { duration: 120 } }

            Text {
                id: pillText
                anchors.centerIn: parent
                text: labelText
                color: selected ? "#061216" : "#d8e6ea"
                font.pixelSize: 12
                font.weight: selected ? Font.DemiBold : Font.Medium
            }

            MouseArea {
                id: pillMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: catBar.categorySelected(index)
            }
        }
    }
}
