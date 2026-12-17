import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "../code/dock.js" as DockUtil

Item {
    id: itemRoot

    required property int rowIndex
    required property var taskModel
    required property var tasksBackend

    property int iconSize: 42
    property color accentColor: "#45d0db"
    property bool hoverZoomEnabled: true
    property bool showTooltips: true
    property bool isVertical: false

    signal primaryClicked()
    signal middleClicked()
    signal contextRequested(real mouseX, real mouseY)

    readonly property bool isLauncher: taskModel.IsLauncher === true
    readonly property bool isWindow: taskModel.IsWindow === true
    readonly property bool isActive: taskModel.IsActive === true
    readonly property bool isMinimized: taskModel.IsMinimized === true
    readonly property bool isAttention: taskModel.IsDemandingAttention === true
    readonly property bool isGroupParent: taskModel.IsGroupParent === true
    readonly property int childCount: taskModel.ChildCount !== undefined ? Number(taskModel.ChildCount) : 0
    readonly property string appLabel: DockUtil.cleanAppLabel(taskModel.display, taskModel.AppName)

    implicitWidth: iconSize + 14
    implicitHeight: iconSize + 14

    // Halo vitré au survol / fenêtre active
    Rectangle {
        anchors.fill: parent
        radius: 13
        color: itemRoot.isActive
            ? Qt.rgba(itemRoot.accentColor.r, itemRoot.accentColor.g, itemRoot.accentColor.b, 0.16)
            : (itemMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : "transparent")
        border.width: itemRoot.isActive ? 1 : 0
        border.color: Qt.rgba(itemRoot.accentColor.r, itemRoot.accentColor.g, itemRoot.accentColor.b, 0.45)

        Behavior on color { ColorAnimation { duration: 130 } }
    }

    // Icône de l'application avec zoom doux
    Kirigami.Icon {
        id: appIcon
        anchors.centerIn: parent
        anchors.verticalCenterOffset: itemRoot.isVertical ? 0 : -2
        width: itemRoot.iconSize
        height: itemRoot.iconSize
        source: itemRoot.taskModel.decoration
        opacity: itemRoot.isMinimized ? 0.65 : 1.0
        scale: itemMouse.pressed
            ? 0.90
            : ((itemRoot.hoverZoomEnabled && itemMouse.containsMouse) ? 1.12 : 1.0)

        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 140 } }
    }

    // Badge multi-fenêtres (si plusieurs fenêtres groupées)
    Rectangle {
        visible: itemRoot.isGroupParent && itemRoot.childCount > 1
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 2
        width: 16
        height: 16
        radius: 8
        color: itemRoot.accentColor
        border.width: 1
        border.color: "#0b161c"

        Text {
            anchors.centerIn: parent
            text: String(itemRoot.childCount)
            color: "#061216"
            font.pixelSize: 9
            font.bold: true
        }
    }

    // Barre d'état sous l'icône (actif / ouvert / attention)
    Rectangle {
        visible: itemRoot.isWindow || itemRoot.isGroupParent
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 2
        anchors.horizontalCenter: parent.horizontalCenter
        width: itemRoot.isActive ? 16 : 6
        height: 3
        radius: 1.5
        color: itemRoot.isAttention
            ? "#fbbf24"
            : (itemRoot.isActive ? itemRoot.accentColor : Qt.rgba(1, 1, 1, 0.58))

        Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 150 } }
    }

    QQC2.ToolTip.visible: itemRoot.showTooltips && itemMouse.containsMouse
    QQC2.ToolTip.delay: 250
    QQC2.ToolTip.text: itemRoot.appLabel

    MouseArea {
        id: itemMouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: function(mouse) {
            if (mouse.button === Qt.RightButton) {
                itemRoot.contextRequested(mouse.x, mouse.y);
            } else if (mouse.button === Qt.MiddleButton) {
                itemRoot.middleClicked();
            } else {
                itemRoot.primaryClicked();
            }
        }
    }
}
