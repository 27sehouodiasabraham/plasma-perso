import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_userNameOverride: userNameField.text
    property alias cfg_avatarOverride: avatarPathField.text
    property alias cfg_avatarSize: avatarSizeSpin.value

    FileDialog {
        id: avatarFileDialog
        title: qsTr("Choisir un avatar personnalisé (optionnel)")
        nameFilters: [qsTr("Images (*.png *.jpg *.jpeg *.webp)")]
        onAccepted: {
            avatarPathField.text = selectedFile.toString();
        }
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Profil et photo utilisateur")
    }

    QQC2.TextField {
        id: userNameField
        Kirigami.FormData.label: qsTr("Nom affiché (vide = système) :")
        placeholderText: qsTr("Automatique (utilisateur système)")
    }

    RowLayout {
        Kirigami.FormData.label: qsTr("Avatar (vide = photo utilisateur) :")
        QQC2.TextField {
            id: avatarPathField
            Layout.fillWidth: true
            placeholderText: qsTr("Automatique (~/.face.icon sinon défaut)")
        }
        QQC2.Button {
            text: qsTr("Parcourir…")
            icon.name: "document-open"
            onClicked: avatarFileDialog.open()
        }
        QQC2.Button {
            text: qsTr("Auto")
            onClicked: avatarPathField.text = ""
        }
    }

    QQC2.SpinBox {
        id: avatarSizeSpin
        Kirigami.FormData.label: qsTr("Taille de l'avatar (px) :")
        from: 60
        to: 160
    }
}
