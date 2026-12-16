import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "../code/util.js" as Util

// Historique des notifications (modèle officiel libnotificationmanager), configurable.
ColumnLayout {
    id: panel

    readonly property var cfg: Plasmoid.configuration

    property var notifModel
    property date now: new Date()
    property bool dndOn: false

    signal dndToggled()
    signal clearRequested()

    spacing: Kirigami.Units.smallSpacing

    // ---- En-tête ----
    RowLayout {
        Layout.fillWidth: true

        QsLabel {
            Layout.fillWidth: true
            text: "Notifications"
            font.bold: true
        }
        PlasmaComponents.ToolButton {
            visible: panel.cfg.showDndButton
            icon.name: panel.dndOn ? "notifications-disabled" : "notifications"
            checkable: true
            checked: panel.dndOn
            QQC2.ToolTip.text: panel.dndOn ? "Ne pas déranger : activé" : "Activer « Ne pas déranger »"
            QQC2.ToolTip.visible: hovered
            onClicked: panel.dndToggled()
        }
        PlasmaComponents.ToolButton {
            visible: panel.cfg.showClearButton
            icon.name: "edit-clear-history"
            enabled: list.count > 0
            text: "Effacer"
            QQC2.ToolTip.text: "Effacer toutes les notifications"
            QQC2.ToolTip.visible: hovered
            onClicked: panel.clearRequested()
        }
    }

    // ---- État vide ----
    QsLabel {
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: list.count === 0
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: panel.dndOn ? "Ne pas déranger est activé" : "Aucune notification"
        opacity: 0.6
    }

    // ---- Liste ----
    ListView {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: count > 0
        clip: true
        spacing: Kirigami.Units.smallSpacing
        model: panel.notifModel

        QQC2.ScrollBar.vertical: QQC2.ScrollBar {}

        delegate: Rectangle {
            id: card

            required property int index
            required property string summary
            required property string body
            required property string applicationName
            required property string applicationIconName
            required property string iconName
            required property date created
            required property date updated
            required property bool hasDefaultAction

            readonly property real baseAlpha: panel.cfg.cardOpacity / 100

            width: ListView.view.width
            implicitHeight: content.implicitHeight + Kirigami.Units.largeSpacing * 2
            radius: panel.cfg.cardRadius
            color: Qt.alpha(Kirigami.Theme.textColor, cardMouse.containsMouse ? Math.min(1, baseAlpha + 0.06) : baseAlpha)

            Behavior on color {
                ColorAnimation { duration: Kirigami.Units.shortDuration }
            }

            MouseArea {
                id: cardMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: card.hasDefaultAction ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    if (card.hasDefaultAction) {
                        panel.notifModel.invokeDefaultAction(panel.notifModel.index(card.index, 0));
                    }
                }
            }

            RowLayout {
                id: content
                anchors.fill: parent
                anchors.margins: Kirigami.Units.largeSpacing
                spacing: Kirigami.Units.largeSpacing

                // Icône de l'application : colorée, donc pas de masque.
                Kirigami.Icon {
                    visible: panel.cfg.showAppIcons
                    Layout.alignment: Qt.AlignTop
                    Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                    source: card.applicationIconName.length > 0 ? card.applicationIconName
                          : (card.iconName.length > 0 ? card.iconName : "notifications")
                    fallback: "notifications"
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    QsLabel {
                        Layout.fillWidth: true
                        visible: panel.cfg.showAppName || panel.cfg.showNotifTime
                        small: true
                        opacity: 0.7
                        elide: Text.ElideRight
                        text: {
                            var parts = [];
                            if (panel.cfg.showAppName) parts.push(card.applicationName);
                            if (panel.cfg.showNotifTime) parts.push(Util.ago(isNaN(card.updated) ? card.created : card.updated, panel.now));
                            return parts.join(" · ");
                        }
                    }
                    QsLabel {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: card.summary
                        font.bold: true
                        elide: Text.ElideRight
                    }
                    QsLabel {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: card.body
                        textFormat: Text.StyledText
                        wrapMode: Text.Wrap
                        maximumLineCount: panel.cfg.maxBodyLines
                        elide: Text.ElideRight
                        opacity: 0.85
                    }
                }

                PlasmaComponents.ToolButton {
                    visible: panel.cfg.showDismissButton
                    Layout.alignment: Qt.AlignTop
                    icon.name: "window-close"
                    QQC2.ToolTip.text: "Fermer"
                    QQC2.ToolTip.visible: hovered
                    onClicked: panel.notifModel.close(panel.notifModel.index(card.index, 0))
                }
            }
        }
    }
}
