import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NotificationManager
import "../code/util.js" as Util

PlasmoidItem {
    id: root

    readonly property var cfg: Plasmoid.configuration

    // ================= Formats (réglages > Heure et date) =================
    readonly property string timeFmt: Util.timeFormat(cfg.timeFormatMode, cfg.showSeconds, cfg.timeCustomFormat)
    readonly property string dateFmt: Util.dateFormat(cfg.dateFormatMode, cfg.dateCustomFormat)
    readonly property bool needSeconds: cfg.showTime && /[sz]/.test(timeFmt)

    // ================= Heure courante =================
    property date now: new Date()

    function reschedule() {
        now = new Date();
        tick.interval = needSeconds
            ? Math.max(100, 1000 - now.getMilliseconds() + 20)
            : Math.max(1000, 60000 - now.getSeconds() * 1000 - now.getMilliseconds() + 50);
        tick.restart();
    }

    Timer {
        id: tick
        repeat: true
        onTriggered: root.reschedule()
    }
    onNeedSecondsChanged: reschedule()
    Component.onCompleted: reschedule()

    // ================= Notifications (modèle officiel de Plasma) =================
    NotificationManager.Notifications {
        id: history
        limit: root.cfg.maxNotifications
        showExpired: true
        showDismissed: true
        showJobs: false
        ignoreBlacklistDuringInhibition: true
        sortMode: NotificationManager.Notifications.SortByDate
        groupMode: NotificationManager.Notifications.GroupDisabled
        urgencies: NotificationManager.Notifications.CriticalUrgency
                 | NotificationManager.Notifications.NormalUrgency
                 | NotificationManager.Notifications.LowUrgency
    }

    NotificationManager.Settings {
        id: notificationSettings
    }

    readonly property bool dndOn: {
        var until = notificationSettings.notificationsInhibitedUntil;
        return until !== undefined && !isNaN(until.getTime()) && Date.now() < until.getTime();
    }

    function toggleDnd() {
        if (dndOn) {
            notificationSettings.notificationsInhibitedUntil = undefined;
        } else {
            var d = new Date();
            d.setFullYear(d.getFullYear() + 1);
            notificationSettings.notificationsInhibitedUntil = d;
        }
        notificationSettings.save();
    }

    function clearAllNotifications() {
        history.clear(NotificationManager.Notifications.ClearExpired);
        for (var i = history.count - 1; i >= 0; i--) {
            history.close(history.index(i, 0));
        }
    }

    function markAllRead() {
        history.lastRead = undefined;   // = « maintenant »
    }

    preferredRepresentation: compactRepresentation

    toolTipMainText: Qt.formatDate(now, "dddd d MMMM yyyy")
    toolTipSubText: (history.unreadNotificationsCount > 0
                     ? history.unreadNotificationsCount + " notification(s) non lue(s)"
                     : "Aucune nouvelle notification") + (dndOn ? "\nNe pas déranger : activé" : "")

    // =====================================================================
    // Barre du panneau
    // =====================================================================
    compactRepresentation: MouseArea {
        id: compact

        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        readonly property bool bellVisible: root.cfg.showBell || (!root.cfg.showTime && !root.cfg.showDate)
        readonly property int bellPx: root.cfg.bellSize > 0 ? root.cfg.bellSize : Kirigami.Units.iconSizes.smallMedium
        readonly property color textTint: root.cfg.textColorCustom ? root.cfg.textColor : Kirigami.Theme.textColor
        readonly property color pillBase: root.cfg.bgColorCustom ? root.cfg.bgColor : Kirigami.Theme.textColor

        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        hoverEnabled: true
        opacity: root.cfg.widgetOpacity / 100

        Layout.minimumWidth: layout.implicitWidth + root.cfg.paddingH * 2
        Layout.minimumHeight: layout.implicitHeight + root.cfg.paddingV * 2
        Layout.preferredWidth: Layout.minimumWidth
        Layout.preferredHeight: Layout.minimumHeight

        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton) {
                if (root.cfg.middleClickAction === 0) root.toggleDnd();
                else if (root.cfg.middleClickAction === 1) root.clearAllNotifications();
            } else {
                root.expanded = !root.expanded;
            }
        }

        // Fond (pilule) et survol
        Rectangle {
            anchors.fill: parent
            visible: root.cfg.showBackground
            radius: root.cfg.bgRadius
            color: Qt.alpha(compact.pillBase, root.cfg.bgOpacity / 100)
        }
        Rectangle {
            anchors.fill: parent
            visible: root.cfg.hoverHighlight && compact.containsMouse
            radius: root.cfg.showBackground ? root.cfg.bgRadius : 6
            color: Qt.alpha(Kirigami.Theme.textColor, 0.12)
        }

        // Cloche (utilisée à gauche ou à droite selon le réglage)
        Component {
            id: bellComponent

            Item {
                QsIcon {
                    anchors.fill: parent
                    source: root.dndOn ? (root.cfg.bellIconDnd || "notifications-disabled")
                          : (history.unreadNotificationsCount > 0 ? (root.cfg.bellIconUnread || root.cfg.bellIcon || "notifications")
                                                                  : (root.cfg.bellIcon || "notifications"))
                    tint: root.cfg.bellColorCustom ? root.cfg.bellColor : Kirigami.Theme.textColor
                }
                // Pastille « non lues »
                Rectangle {
                    readonly property color badgeColor: root.cfg.badgeColorCustom ? root.cfg.badgeColor : Kirigami.Theme.highlightColor
                    readonly property bool asCount: root.cfg.badgeStyle === 1

                    visible: root.cfg.showBadge && history.unreadNotificationsCount > 0 && !root.dndOn
                    width: asCount ? Math.max(height, badgeText.implicitWidth + 6) : 8
                    height: asCount ? 14 : 8
                    radius: height / 2
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.rightMargin: asCount ? -4 : 0
                    anchors.topMargin: asCount ? -4 : 0
                    color: badgeColor
                    border.width: 1
                    border.color: Kirigami.Theme.backgroundColor

                    Text {
                        id: badgeText
                        visible: parent.asCount
                        anchors.centerIn: parent
                        text: history.unreadNotificationsCount > 99 ? "99+" : history.unreadNotificationsCount
                        font.pixelSize: 9
                        font.bold: true
                        color: (0.299 * parent.badgeColor.r + 0.587 * parent.badgeColor.g + 0.114 * parent.badgeColor.b) > 0.6 ? "#000000" : "#ffffff"
                    }
                }
            }
        }

        GridLayout {
            id: layout
            anchors.centerIn: parent
            flow: compact.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
            rowSpacing: 2
            columnSpacing: Kirigami.Units.largeSpacing

            Loader {
                active: compact.bellVisible && root.cfg.bellFirst
                visible: active
                sourceComponent: bellComponent
                Layout.preferredWidth: compact.bellPx
                Layout.preferredHeight: compact.bellPx
                Layout.alignment: Qt.AlignCenter
            }

            GridLayout {
                id: textBlock

                readonly property bool oneLine: root.cfg.layoutMode === 0 && !compact.vertical
                readonly property bool dateFirst: oneLine ? root.cfg.dateBeforeTime : root.cfg.layoutMode !== 2

                columnSpacing: root.cfg.separatorSpacing
                rowSpacing: 0
                visible: root.cfg.showDate || root.cfg.showTime

                QsLabel {
                    visible: root.cfg.showDate
                    custom: true
                    text: Qt.formatDateTime(root.now, root.dateFmt)
                    font.bold: root.cfg.fontBold
                    font.italic: root.cfg.fontItalic
                    color: compact.textTint
                    opacity: root.cfg.textOpacity / 100
                    Layout.row: textBlock.oneLine ? 0 : (textBlock.dateFirst ? 0 : 1)
                    Layout.column: textBlock.oneLine ? (textBlock.dateFirst ? 0 : 1) : 0
                    Layout.alignment: Qt.AlignHCenter
                }
                QsLabel {
                    visible: root.cfg.showTime
                    custom: true
                    text: Qt.formatDateTime(root.now, root.timeFmt)
                    font.bold: root.cfg.fontBold
                    font.italic: root.cfg.fontItalic
                    color: compact.textTint
                    opacity: root.cfg.textOpacity / 100
                    Layout.row: textBlock.oneLine ? 0 : (textBlock.dateFirst ? 1 : 0)
                    Layout.column: textBlock.oneLine ? (textBlock.dateFirst ? 1 : 0) : 0
                    Layout.alignment: Qt.AlignHCenter
                }
            }

            Loader {
                active: compact.bellVisible && !root.cfg.bellFirst
                visible: active
                sourceComponent: bellComponent
                Layout.preferredWidth: compact.bellPx
                Layout.preferredHeight: compact.bellPx
                Layout.alignment: Qt.AlignCenter
            }
        }
    }

    // =====================================================================
    // Popup : notifications + calendrier
    // =====================================================================
    fullRepresentation: Item {
        id: full

        readonly property bool both: root.cfg.showNotificationsPane && root.cfg.showCalendarPane
        readonly property bool notifLeft: root.cfg.paneOrder === 0

        Layout.minimumWidth: Kirigami.Units.gridUnit * Math.min(root.cfg.popupWidth, 20)
        Layout.preferredWidth: Kirigami.Units.gridUnit * (both ? root.cfg.popupWidth : Math.max(18, Math.round(root.cfg.popupWidth / 2)))
        Layout.minimumHeight: Kirigami.Units.gridUnit * Math.min(root.cfg.popupHeight, 14)
        Layout.preferredHeight: Kirigami.Units.gridUnit * root.cfg.popupHeight

        Connections {
            target: root
            function onExpandedChanged() {
                root.now = new Date();
                calendar.today = root.now;
                if (root.expanded) calendar.goToday();
                if (root.cfg.markReadOnOpen) root.markAllRead();
            }
        }

        GridLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            rows: 1
            columnSpacing: Kirigami.Units.largeSpacing
            rowSpacing: 0
            opacity: root.cfg.contentOpacity / 100

            NotificationList {
                visible: root.cfg.showNotificationsPane
                Layout.row: 0
                Layout.column: full.notifLeft ? 0 : 2
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                notifModel: history
                now: root.now
                dndOn: root.dndOn
                onDndToggled: root.toggleDnd()
                onClearRequested: root.clearAllNotifications()
            }

            Rectangle {
                visible: full.both
                Layout.row: 0
                Layout.column: 1
                Layout.fillHeight: true
                implicitWidth: 1
                color: Kirigami.Theme.textColor
                opacity: 0.15
            }

            ColumnLayout {
                visible: root.cfg.showCalendarPane
                Layout.row: 0
                Layout.column: full.notifLeft ? 2 : 0
                Layout.fillHeight: true
                Layout.fillWidth: !root.cfg.showNotificationsPane
                Layout.preferredWidth: Kirigami.Units.gridUnit * 17
                spacing: Kirigami.Units.largeSpacing

                ColumnLayout {
                    visible: root.cfg.showDateHeader
                    Layout.fillWidth: true
                    spacing: 0
                    QsLabel {
                        text: Qt.locale().dayName(calendar.selected.getDay(), Locale.LongFormat)
                        opacity: 0.7
                    }
                    QsLabel {
                        text: Qt.formatDate(calendar.selected, "d MMMM yyyy")
                        sizeScale: 1.5
                        font.bold: true
                    }
                }

                MiniCalendar {
                    id: calendar
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    today: root.now
                }
            }

            QsLabel {
                visible: !root.cfg.showNotificationsPane && !root.cfg.showCalendarPane
                Layout.fillWidth: true
                Layout.fillHeight: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "Rien à afficher : active les notifications ou le calendrier dans les réglages."
                wrapMode: Text.Wrap
            }
        }
    }
}
