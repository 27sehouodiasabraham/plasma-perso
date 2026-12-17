import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

QQC2.Popup {
    id: groupPopup

    property var tasksModel: null
    property int parentRow: -1
    property int childCount: 0
    property color accentColor: "#45d0db"

    padding: 8
    modal: false
    focus: true
    closePolicy: QQC2.Popup.CloseOnEscape | QQC2.Popup.CloseOnPressOutside

    background: Rectangle {
        radius: 14
        color: Qt.rgba(0.05, 0.10, 0.13, 0.90)
        border.width: 1
        border.color: Qt.rgba(groupPopup.accentColor.r, groupPopup.accentColor.g, groupPopup.accentColor.b, 0.45)
    }

    contentItem: ColumnLayout {
        spacing: 4
        implicitWidth: 250

        Repeater {
            model: groupPopup.parentRow >= 0 ? groupPopup.childCount : 0

            delegate: Rectangle {
                required property int index
                readonly property var childIdx: groupPopup.tasksModel
                    ? groupPopup.tasksModel.makeModelIndex(groupPopup.parentRow, index)
                    : null
                readonly property string winTitle: (groupPopup.tasksModel && childIdx)
                    ? String(groupPopup.tasksModel.data(childIdx, Qt.DisplayRole) || qsTr("Fenêtre"))
                    : ""

                Layout.fillWidth: true
                height: 36
                radius: 9
                color: winMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 6
                    spacing: 8

                    Text {
                        Layout.fillWidth: true
                        text: winTitle
                        color: "#f2f8f9"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }

                    Rectangle {
                        Layout.preferredWidth: 22
                        Layout.preferredHeight: 22
                        radius: 11
                        color: closeWinMouse.containsMouse ? Qt.rgba(0.95, 0.35, 0.35, 0.28) : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "×"
                            color: "#e2eef2"
                            font.pixelSize: 14
                        }

                        MouseArea {
                            id: closeWinMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: function(mouse) {
                                mouse.accepted = true;
                                if (groupPopup.tasksModel && childIdx) {
                                    groupPopup.tasksModel.requestClose(childIdx);
                                }
                                groupPopup.close();
                            }
                        }
                    }
                }

                MouseArea {
                    id: winMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (groupPopup.tasksModel && childIdx) {
                            groupPopup.tasksModel.requestActivate(childIdx);
                        }
                        groupPopup.close();
                    }
                }
            }
        }
    }
}
