import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.iconthemes as KIconThemes

// Sélecteur d'icône pour les pages de réglages (iconName vide = icône par défaut).
RowLayout {
    id: chooser

    property string iconName: ""
    property string defaultIcon: ""

    signal picked(string name)

    QQC2.Button {
        icon.name: chooser.iconName.length > 0 ? chooser.iconName : chooser.defaultIcon
        icon.width: Kirigami.Units.iconSizes.medium
        icon.height: Kirigami.Units.iconSizes.medium
        QQC2.ToolTip.text: qsTr("Choisir une icône")
        QQC2.ToolTip.visible: hovered
        onClicked: dialog.open()
    }

    QQC2.Label {
        Layout.maximumWidth: Kirigami.Units.gridUnit * 10
        elide: Text.ElideMiddle
        opacity: 0.72
        text: chooser.iconName.length > 0
            ? chooser.iconName
            : (chooser.defaultIcon.length > 0 ? chooser.defaultIcon + qsTr(" (par défaut)") : qsTr("automatique"))
    }

    QQC2.Button {
        icon.name: "edit-undo"
        text: qsTr("Par défaut")
        enabled: chooser.iconName.length > 0
        onClicked: chooser.picked("")
    }

    KIconThemes.IconDialog {
        id: dialog
        onIconNameChanged: {
            if (iconName.length > 0) {
                chooser.picked(iconName);
            }
        }
    }
}
