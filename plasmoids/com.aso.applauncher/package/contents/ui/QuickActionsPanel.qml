import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Rectangle {
    id: panelRoot

    property var inspectedItem: null
    property color accentColor: "#45d0db"

    signal launchRequested()
    signal toggleFavoriteRequested()
    signal desktopActionRequested(string actionId, var actionArg)
    signal closed()

    visible: inspectedItem !== null
    implicitWidth: 232
    radius: 14
    color: Qt.rgba(0.05, 0.10, 0.13, 0.78)
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, 0.14)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Kirigami.Icon {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                source: panelRoot.inspectedItem ? panelRoot.inspectedItem.icon : ""
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    Layout.fillWidth: true
                    text: panelRoot.inspectedItem ? panelRoot.inspectedItem.name : ""
                    color: "#ffffff"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }

                Text {
                    visible: text.length > 0
                    Layout.fillWidth: true
                    text: panelRoot.inspectedItem && panelRoot.inspectedItem.description ? panelRoot.inspectedItem.description : ""
                    color: "#9db3bc"
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                radius: 12
                color: closeMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "×"
                    color: "#d8e6ea"
                    font.pixelSize: 14
                }

                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: panelRoot.closed()
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Qt.rgba(1, 1, 1, 0.10)
        }

        // Bouton principal : Lancer
        Rectangle {
            Layout.fillWidth: true
            height: 34
            radius: 9
            color: launchMouse.containsMouse
                ? Qt.lighter(panelRoot.accentColor, 1.08)
                : panelRoot.accentColor

            Text {
                anchors.centerIn: parent
                text: qsTr("Ouvrir")
                color: "#061216"
                font.pixelSize: 12
                font.weight: Font.Bold
            }

            MouseArea {
                id: launchMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: panelRoot.launchRequested()
            }
        }

        // Bouton Épingler / Retirer
        Rectangle {
            visible: panelRoot.inspectedItem && panelRoot.inspectedItem.favoriteId && panelRoot.inspectedItem.favoriteId.length > 0
            Layout.fillWidth: true
            height: 34
            radius: 9
            color: favBtnMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(1, 1, 1, 0.06)

            Text {
                anchors.centerIn: parent
                text: (panelRoot.inspectedItem && panelRoot.inspectedItem.isFavorite)
                    ? qsTr("Retirer des essentiels")
                    : qsTr("Épingler aux essentiels")
                color: "#eef5f7"
                font.pixelSize: 12
                font.weight: Font.Medium
            }

            MouseArea {
                id: favBtnMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: panelRoot.toggleFavoriteRequested()
            }
        }

        // Actions .desktop supplémentaires
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            visible: actionRepeater.count > 0

            Text {
                text: qsTr("Actions rapides")
                color: "#9db3bc"
                font.pixelSize: 11
                font.weight: Font.DemiBold
                Layout.topMargin: 2
            }

            Repeater {
                id: actionRepeater
                model: (panelRoot.inspectedItem && panelRoot.inspectedItem.actionList)
                    ? panelRoot.inspectedItem.actionList
                    : []

                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    height: 32
                    radius: 8
                    visible: modelData && modelData.type !== "separator" && modelData.text
                    color: actMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : "transparent"

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        text: modelData.text || ""
                        color: "#e2eef2"
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }

                    MouseArea {
                        id: actMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: panelRoot.desktopActionRequested(modelData.actionId, modelData.actionArgument)
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }
    }
}
