import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_showClock: showClockCheck.checked
    property alias cfg_timeFormat: timeFmtField.text
    property alias cfg_dateFormat: dateFmtField.text
    property alias cfg_clockSize: clockSizeSpin.value
    property alias cfg_dateSize: dateSizeSpin.value
    property alias cfg_clockTopRatio: clockTopSpin.value

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: qsTr("Horloge et date")
    }

    QQC2.CheckBox {
        id: showClockCheck
        Kirigami.FormData.label: qsTr("Horloge :")
        text: qsTr("Afficher l'heure et la date")
    }

    QQC2.TextField {
        id: timeFmtField
        Kirigami.FormData.label: qsTr("Format de l'heure :")
        placeholderText: "HH:mm"
        enabled: showClockCheck.checked
    }

    QQC2.TextField {
        id: dateFmtField
        Kirigami.FormData.label: qsTr("Format de la date :")
        placeholderText: "dd.MM.yyyy"
        enabled: showClockCheck.checked
    }

    QQC2.SpinBox {
        id: clockSizeSpin
        Kirigami.FormData.label: qsTr("Taille de l'heure (px) :")
        from: 28
        to: 120
        enabled: showClockCheck.checked
    }

    QQC2.SpinBox {
        id: dateSizeSpin
        Kirigami.FormData.label: qsTr("Taille de la date (px) :")
        from: 11
        to: 36
        enabled: showClockCheck.checked
    }

    QQC2.SpinBox {
        id: clockTopSpin
        Kirigami.FormData.label: qsTr("Position verticale (%) :")
        from: 10
        to: 45
        enabled: showClockCheck.checked
    }
}
