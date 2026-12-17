import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: pinnedRoot

    property var favoritesModel: null
    property int maxItems: 8
    property int iconSize: 42
    property color accentColor: "#45d0db"

    signal itemTriggered(int index)
    signal itemInspected(int index, var modelData)

    visible: favoritesModel !== null && favList.count > 0
    spacing: 8

    Text {
        text: qsTr("Essentiels")
        color: "#9db3bc"
        font.pixelSize: 11
        font.weight: Font.DemiBold
        Layout.leftMargin: 4
    }

    ListView {
        id: favList
        Layout.fillWidth: true
        Layout.preferredHeight: pinnedRoot.iconSize + 36
        orientation: ListView.Horizontal
        spacing: 8
        clip: true
        model: pinnedRoot.favoritesModel

        delegate: Item {
            required property int index
            required property var model

            visible: index < pinnedRoot.maxItems
            width: visible ? 84 : 0
            height: favList.height

            Rectangle {
                anchors.fill: parent
                radius: 12
                color: favMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(1, 1, 1, 0.03)
                Behavior on color { ColorAnimation { duration: 120 } }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 6
                spacing: 5

                Kirigami.Icon {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: pinnedRoot.iconSize
                    Layout.preferredHeight: pinnedRoot.iconSize
                    source: model.decoration
                    scale: favMouse.pressed ? 0.92 : (favMouse.containsMouse ? 1.05 : 1.0)
                    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                }

                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: model.display
                    color: "#eef5f7"
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
            }

            MouseArea {
                id: favMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: function(mouse) {
                    if (mouse.button === Qt.RightButton) {
                        pinnedRoot.itemInspected(index, model);
                    } else {
                        pinnedRoot.itemTriggered(index);
                    }
                }
            }
        }
    }
}
