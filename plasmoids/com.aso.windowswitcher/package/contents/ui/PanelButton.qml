import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

// Bouton vitré configurable avec badge de fenêtres et clic milieu.
Rectangle {
    id: btn

    readonly property var cfg: Plasmoid.configuration

    property string iconName: "window-duplicate"
    property string label: ""
    property string tip: ""
    property bool vertical: false
    property int autoIconSize: Kirigami.Units.iconSizes.smallMedium
    property bool iconColorCustom: false
    property color iconColor: "#e8f4f8"
    property color accentColor: "#45d0db"
    property int badgeCount: 0
    property bool showBadge: false

    signal activated()
    signal middleClicked()

    function numCfg(key, fallback) {
        return cfg && cfg[key] !== undefined && cfg[key] !== null ? Number(cfg[key]) : fallback;
    }

    function boolCfg(key, fallback) {
        return cfg && cfg[key] !== undefined && cfg[key] !== null ? Boolean(cfg[key]) : fallback;
    }

    function colorCfg(key, fallback) {
        return cfg && cfg[key] !== undefined && cfg[key] !== null ? cfg[key] : fallback;
    }

    readonly property int iconPx: numCfg("iconSize", 18) > 0 ? numCfg("iconSize", 18) : autoIconSize
    readonly property bool labelBelow: numCfg("labelPosition", 0) === 1
    readonly property bool hasLabel: boolCfg("showLabels", false) && label.length > 0
    readonly property color hoverBase: boolCfg("hoverColorCustom", true)
        ? colorCfg("hoverColor", accentColor)
        : Kirigami.Theme.textColor
    readonly property color restBase: boolCfg("buttonBgColorCustom", false)
        ? colorCfg("buttonBgColor", "#ffffff")
        : "#ffffff"
    readonly property color resolvedIconTint: iconColorCustom
        ? iconColor
        : (boolCfg("glassContainerEnabled", true) ? "#e8f4f8" : Kirigami.Theme.textColor)

    readonly property int padPx: numCfg("buttonPadding", 6)

    implicitWidth: Math.max(iconPx + padPx * 2, content.implicitWidth + padPx * 2)
    implicitHeight: Math.max(iconPx + padPx * 2, content.implicitHeight + padPx * 2)

    Layout.fillHeight: !vertical
    Layout.fillWidth: vertical
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Layout.preferredWidth: implicitWidth
    Layout.preferredHeight: implicitHeight

    radius: numCfg("buttonRadius", 11)
    color: mouse.pressed
        ? Qt.alpha(hoverBase, numCfg("pressedOpacity", 28) / 100.0)
        : (mouse.containsMouse
            ? Qt.alpha(hoverBase, numCfg("hoverOpacity", 16) / 100.0)
            : Qt.alpha(restBase, numCfg("buttonBgOpacity", 4) / 100.0))

    border.width: mouse.containsMouse ? 1 : 0
    border.color: Qt.alpha(accentColor, 0.48)

    Behavior on color {
        ColorAnimation {
            duration: Kirigami.Units.shortDuration
        }
    }

    GridLayout {
        id: content
        anchors.centerIn: parent
        flow: btn.labelBelow ? GridLayout.TopToBottom : GridLayout.LeftToRight
        rowSpacing: 2
        columnSpacing: 6

        QsIcon {
            masked: btn.boolCfg("tintIcons", true)
            tint: mouse.containsMouse ? btn.accentColor : btn.resolvedIconTint
            source: btn.iconName
            Layout.preferredWidth: btn.iconPx
            Layout.preferredHeight: btn.iconPx
            Layout.alignment: Qt.AlignCenter
            scale: mouse.pressed ? 0.92 : (mouse.containsMouse ? 1.07 : 1.0)

            Behavior on scale {
                NumberAnimation {
                    duration: 120
                    easing.type: Easing.OutCubic
                }
            }
        }

        QsLabel {
            visible: btn.hasLabel
            text: btn.label
            color: mouse.containsMouse ? "#ffffff" : "#d9e6eb"
            Layout.alignment: Qt.AlignCenter
        }
    }

    // Badge en direct du nombre de fenêtres ouvertes
    Rectangle {
        visible: btn.showBadge && btn.badgeCount > 0
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: -3
        anchors.rightMargin: -3
        height: 15
        width: Math.max(15, badgeText.implicitWidth + 7)
        radius: 8
        color: btn.accentColor
        border.width: 1
        border.color: "#0b161c"

        Text {
            id: badgeText
            anchors.centerIn: parent
            text: btn.badgeCount > 99 ? "99+" : String(btn.badgeCount)
            color: "#041216"
            font.pixelSize: 9
            font.bold: true
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: function(ev) {
            if (ev.button === Qt.MiddleButton) {
                btn.middleClicked();
            } else {
                btn.activated();
            }
        }
    }

    QQC2.ToolTip.text: btn.tip
    QQC2.ToolTip.visible: btn.boolCfg("showTooltips", true) && btn.tip.length > 0 && mouse.containsMouse
    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
}
