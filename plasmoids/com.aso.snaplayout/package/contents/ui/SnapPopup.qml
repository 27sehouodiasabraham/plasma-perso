import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import "../code/layouts.js" as Layouts

// Panneau flottant vitré pour choisir une disposition de 2, 3 ou 4 fenêtres.
Rectangle {
    id: popup

    readonly property var cfg: Plasmoid.configuration

    signal snapSingleRequested(var layoutData, int zoneIndex)
    signal snapAutoRequested(var layoutData)
    signal applyWindowStyleRequested()

    readonly property color bgColor: cfg && cfg.bgColor ? cfg.bgColor : "#0b161c"
    readonly property real bgOpacity: cfg && cfg.bgOpacity !== undefined ? Number(cfg.bgOpacity) / 100.0 : 0.86
    readonly property color accentColor: cfg && cfg.accentColor ? cfg.accentColor : "#45d0db"
    readonly property int cardRadius: cfg && cfg.cardRadius !== undefined ? Number(cfg.cardRadius) : 12
    readonly property bool showTooltips: cfg && cfg.showTooltips !== undefined ? Boolean(cfg.showTooltips) : true
    readonly property var enabledLayouts: Layouts.getEnabledLayouts(cfg)

    clip: true
    radius: Math.max(12, cardRadius + 4)
    color: Qt.rgba(bgColor.r, bgColor.g, bgColor.b, bgOpacity)
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, 0.16)

    readonly property int naturalWidth: Math.min(480, Math.max(320, grid.implicitWidth + 24))
    readonly property int naturalHeight: contentCol.implicitHeight + 24

    implicitWidth: naturalWidth
    implicitHeight: naturalHeight

    ColumnLayout {
        id: contentCol
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        // En-tête compact
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Kirigami.Icon {
                source: "view-grid-symbolic"
                isMask: true
                color: popup.accentColor
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16
            }

            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: qsTr("Snap")
                color: "#f0f7fa"
                font.pixelSize: 12
                font.bold: true
                elide: Text.ElideRight
            }
        }

        // Grille adaptative des layouts Windows 11
        GridLayout {
            id: grid
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 8
            rowSpacing: 8

            Repeater {
                model: popup.enabledLayouts

                delegate: LayoutCard {
                    required property int index
                    required property var modelData

                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    Layout.columnSpan: (index === popup.enabledLayouts.length - 1 && popup.enabledLayouts.length % 2 === 1) ? 2 : 1

                    layoutData: modelData
                    accentColor: popup.accentColor
                    cardRadius: popup.cardRadius
                    showTooltips: popup.showTooltips

                    onZoneSelected: function(zoneIndex) {
                        popup.snapSingleRequested(modelData, zoneIndex);
                    }
                    onAutoArrangeRequested: {
                        popup.snapAutoRequested(modelData);
                    }
                }
            }
        }

        // Action rapide : appliquer le style compact Floating Glass aux bordures KWin
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 30
            radius: Math.max(8, popup.cardRadius - 2)
            color: styleMouse.containsMouse ? Qt.alpha(popup.accentColor, 0.22) : Qt.rgba(1, 1, 1, 0.05)
            border.width: 1
            border.color: styleMouse.containsMouse ? Qt.alpha(popup.accentColor, 0.55) : Qt.rgba(1, 1, 1, 0.12)

            RowLayout {
                anchors.centerIn: parent
                spacing: 6

                Kirigami.Icon {
                    source: "preferences-system-windows"
                    isMask: true
                    color: popup.accentColor
                    Layout.preferredWidth: 14
                    Layout.preferredHeight: 14
                }
                Text {
                    text: qsTr("Style compact")
                    color: "#e6f2f6"
                    font.pixelSize: 10
                    font.bold: true
                }
            }

            MouseArea {
                id: styleMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: popup.applyWindowStyleRequested()
            }
        }
    }
}
