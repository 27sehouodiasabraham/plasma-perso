import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

// Bouton du panneau, entièrement configurable (icône, texte, couleurs, arrondi, survol…).
Rectangle {
    id: btn

    readonly property var cfg: Plasmoid.configuration

    property string iconName
    property string label
    property string tip
    property bool vertical: false
    property int autoIconSize: Kirigami.Units.iconSizes.smallMedium
    property bool iconColorCustom: false
    property color iconColor: Kirigami.Theme.textColor
    signal activated()

    readonly property int iconPx: cfg.iconSize > 0 ? cfg.iconSize : autoIconSize
    readonly property bool labelBelow: cfg.labelPosition === 1
    readonly property bool hasLabel: cfg.showLabels && label.length > 0
    readonly property color hoverBase: cfg.hoverColorCustom ? cfg.hoverColor : Kirigami.Theme.textColor
    readonly property color restBase: cfg.buttonBgColorCustom ? cfg.buttonBgColor : Kirigami.Theme.textColor

    implicitWidth: content.implicitWidth + cfg.buttonPadding * 2
    implicitHeight: content.implicitHeight + cfg.buttonPadding * 2

    Layout.fillHeight: !vertical
    Layout.fillWidth: vertical
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Layout.preferredWidth: implicitWidth
    Layout.preferredHeight: implicitHeight

    radius: cfg.buttonRadius
    color: mouse.pressed ? Qt.alpha(hoverBase, cfg.pressedOpacity / 100)
         : (mouse.containsMouse ? Qt.alpha(hoverBase, cfg.hoverOpacity / 100)
                                : Qt.alpha(restBase, cfg.buttonBgOpacity / 100))

    Behavior on color {
        ColorAnimation { duration: Kirigami.Units.shortDuration }
    }

    GridLayout {
        id: content
        anchors.centerIn: parent
        flow: btn.labelBelow ? GridLayout.TopToBottom : GridLayout.LeftToRight
        rowSpacing: 2
        columnSpacing: Kirigami.Units.smallSpacing

        QsIcon {
            masked: btn.cfg.tintIcons
            tint: btn.iconColorCustom ? btn.iconColor : Kirigami.Theme.textColor
            source: btn.iconName
            Layout.preferredWidth: btn.iconPx
            Layout.preferredHeight: btn.iconPx
            Layout.alignment: Qt.AlignCenter
        }
        QsLabel {
            visible: btn.hasLabel
            text: btn.label
            Layout.alignment: Qt.AlignCenter
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: btn.activated()
    }

    QQC2.ToolTip.text: btn.tip
    QQC2.ToolTip.visible: btn.cfg.showTooltips && btn.tip.length > 0 && mouse.containsMouse
    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
}
