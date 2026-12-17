import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Rectangle {
    id: searchPill

    property alias text: inputField.text
    property string placeholderText: qsTr("Rechercher une application, un calcul ou une action…")
    property color accentColor: "#45d0db"

    signal accepted()
    signal downPressed()
    signal escapePressed()
    signal tabPressed()

    function focusInput() {
        inputField.forceActiveFocus();
    }

    function clearInput() {
        inputField.text = "";
        inputField.forceActiveFocus();
    }

    implicitHeight: 46
    radius: height / 2
    color: Qt.rgba(0.05, 0.10, 0.13, 0.72)
    border.width: 1.5
    border.color: inputField.activeFocus
        ? accentColor
        : Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.68)

    Behavior on border.color { ColorAnimation { duration: 140 } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 10
        spacing: 10

        Kirigami.Icon {
            Layout.preferredWidth: 18
            Layout.preferredHeight: 18
            source: "search"
            color: searchPill.accentColor
            isMask: true
        }

        TextInput {
            id: inputField
            Layout.fillWidth: true
            Layout.fillHeight: true
            verticalAlignment: TextInput.AlignVCenter
            color: "#ffffff"
            selectionColor: searchPill.accentColor
            font.pixelSize: 15
            clip: true

            Keys.onReturnPressed: searchPill.accepted()
            Keys.onEnterPressed: searchPill.accepted()
            Keys.onDownPressed: searchPill.downPressed()
            Keys.onEscapePressed: {
                if (text.length > 0) {
                    text = "";
                } else {
                    searchPill.escapePressed();
                }
            }
            Keys.onTabPressed: searchPill.tabPressed()

            Text {
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                text: searchPill.placeholderText
                color: "#9db3bc"
                font.pixelSize: 14
                elide: Text.ElideRight
                visible: inputField.text.length === 0
            }
        }

        Rectangle {
            visible: inputField.text.length > 0
            Layout.preferredWidth: 26
            Layout.preferredHeight: 26
            radius: 13
            color: clearMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.08)

            Text {
                anchors.centerIn: parent
                text: "×"
                color: "#e2eef2"
                font.pixelSize: 15
                font.bold: true
            }

            MouseArea {
                id: clearMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: searchPill.clearInput()
            }
        }
    }
}
