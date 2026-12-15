import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// Tuile d'action rapide. Active = fond d'accent ; les couleurs (texte + icône) suivent le thème.
Rectangle {
    id: tile

    property string iconName
    property string title
    property string subtitle
    property bool active: false
    property bool hasDetails: false

    signal toggled()
    signal detailsRequested()

    readonly property color fg: active ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor

    implicitHeight: Kirigami.Units.gridUnit * 3
    radius: 8
    color: active ? Kirigami.Theme.highlightColor : Qt.alpha(Kirigami.Theme.textColor, 0.08)

    Behavior on color {
        ColorAnimation { duration: Kirigami.Units.shortDuration }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // Zone principale : bascule
        MouseArea {
            id: mainArea
            Layout.fillWidth: true
            Layout.fillHeight: true
            hoverEnabled: true
            activeFocusOnTab: true
            onClicked: tile.toggled()
            Keys.onSpacePressed: tile.toggled()

            Rectangle {
                anchors.fill: parent
                radius: tile.radius
                color: tile.fg
                opacity: mainArea.pressed ? 0.18 : (mainArea.containsMouse ? 0.08 : 0)
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Kirigami.Units.largeSpacing
                anchors.rightMargin: Kirigami.Units.smallSpacing
                spacing: Kirigami.Units.largeSpacing

                QsIcon {
                    source: tile.iconName
                    tint: tile.fg
                    implicitWidth: Kirigami.Units.iconSizes.medium
                    implicitHeight: Kirigami.Units.iconSizes.medium
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        text: tile.title
                        color: tile.fg
                        font.bold: true
                        elide: Text.ElideRight
                    }
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: tile.subtitle
                        color: tile.fg
                        opacity: 0.8
                        font: Kirigami.Theme.smallFont
                        elide: Text.ElideRight
                    }
                }
            }
        }

        // Zone détails (flèche) pour Wi-Fi / Bluetooth
        MouseArea {
            id: detailsArea
            visible: tile.hasDetails
            Layout.fillHeight: true
            Layout.preferredWidth: Kirigami.Units.gridUnit * 2
            hoverEnabled: true
            onClicked: tile.detailsRequested()

            Rectangle {
                anchors.fill: parent
                radius: tile.radius
                color: tile.fg
                opacity: detailsArea.pressed ? 0.18 : (detailsArea.containsMouse ? 0.08 : 0)
            }
            Rectangle {
                width: 1
                height: parent.height * 0.5
                anchors.verticalCenter: parent.verticalCenter
                color: tile.fg
                opacity: 0.3
            }
            QsIcon {
                anchors.centerIn: parent
                source: "go-next"
                tint: tile.fg
            }
        }
    }
}
