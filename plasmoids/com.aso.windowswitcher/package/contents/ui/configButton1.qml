import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls

Kirigami.FormLayout {
    id: page

    property bool cfg_b1Enabled
    property int cfg_b1Kind
    property string cfg_b1Action
    property string cfg_b1Command
    property string cfg_b1Icon
    property string cfg_b1Tooltip
    property string cfg_b1Label
    property color cfg_b1IconColor
    property bool cfg_b1IconColorCustom

    QQC2.CheckBox {
        Kirigami.FormData.label: qsTr("Activation :")
        text: qsTr("Afficher le bouton 1")
        checked: page.cfg_b1Enabled
        onToggled: page.cfg_b1Enabled = checked
    }

    QQC2.ComboBox {
        Kirigami.FormData.label: qsTr("Type d'action :")
        enabled: page.cfg_b1Enabled
        model: [
            { text: qsTr("Effet KWin"), value: 0 },
            { text: qsTr("Commande personnalisée"), value: 1 }
        ]
        textRole: "text"
        valueRole: "value"
        currentIndex: Math.max(0, indexOfValue(page.cfg_b1Kind))
        onActivated: page.cfg_b1Kind = currentValue
    }

    QQC2.ComboBox {
        Kirigami.FormData.label: qsTr("Effet KWin :")
        enabled: page.cfg_b1Enabled && page.cfg_b1Kind === 0
        model: [
            { text: qsTr("Toutes les fenêtres (tous les bureaux)"), value: "ExposeAll" },
            { text: qsTr("Grille des bureaux et de leurs fenêtres"), value: "Grid View" },
            { text: qsTr("Vue d'ensemble"), value: "Overview" },
            { text: qsTr("Fenêtres du bureau actuel"), value: "Expose" },
            { text: qsTr("Fenêtres de l'application active"), value: "ExposeClass" },
            { text: qsTr("Afficher le bureau"), value: "Show Desktop" }
        ]
        textRole: "text"
        valueRole: "value"
        currentIndex: Math.max(0, indexOfValue(page.cfg_b1Action))
        onActivated: page.cfg_b1Action = currentValue
    }

    QQC2.TextField {
        Kirigami.FormData.label: qsTr("Commande :")
        enabled: page.cfg_b1Enabled && page.cfg_b1Kind === 1
        Layout.preferredWidth: Kirigami.Units.gridUnit * 16
        placeholderText: qsTr("ex. krunner")
        text: page.cfg_b1Command
        onTextEdited: page.cfg_b1Command = text
    }

    QQC2.Label {
        Layout.maximumWidth: Kirigami.Units.gridUnit * 24
        wrapMode: Text.Wrap
        opacity: 0.7
        font: Kirigami.Theme.smallFont
        text: qsTr("La commande est lancée directement dans un shell (ex. : krunner, kcmshell6 kcm_kwin_virtualdesktops).")
        visible: page.cfg_b1Enabled && page.cfg_b1Kind === 1
    }

    IconChooser {
        Kirigami.FormData.label: qsTr("Icône :")
        enabled: page.cfg_b1Enabled
        iconName: page.cfg_b1Icon
        defaultIcon: "window-duplicate"
        onPicked: function(name) { page.cfg_b1Icon = name; }
    }

    QQC2.TextField {
        Kirigami.FormData.label: qsTr("Infobulle :")
        enabled: page.cfg_b1Enabled
        Layout.preferredWidth: Kirigami.Units.gridUnit * 16
        placeholderText: qsTr("Vide = automatique")
        text: page.cfg_b1Tooltip
        onTextEdited: page.cfg_b1Tooltip = text
    }

    QQC2.TextField {
        Kirigami.FormData.label: qsTr("Texte du bouton :")
        enabled: page.cfg_b1Enabled
        Layout.preferredWidth: Kirigami.Units.gridUnit * 16
        placeholderText: qsTr("Vide = automatique")
        text: page.cfg_b1Label
        onTextEdited: page.cfg_b1Label = text
    }

    RowLayout {
        Kirigami.FormData.label: qsTr("Couleur de l'icône :")
        enabled: page.cfg_b1Enabled

        QQC2.CheckBox {
            text: qsTr("Personnalisée")
            checked: page.cfg_b1IconColorCustom
            onToggled: page.cfg_b1IconColorCustom = checked
        }

        KQuickControls.ColorButton {
            enabled: page.cfg_b1IconColorCustom
            showAlphaChannel: false
            color: page.cfg_b1IconColor
            onAccepted: function(c) { page.cfg_b1IconColor = c; }
        }
    }
}
