import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    id: page

    property bool cfg_barShowWifi
    property string cfg_barWifiIcon
    property bool cfg_barShowBluetooth
    property string cfg_barBluetoothIcon
    property bool cfg_barShowVolume
    property string cfg_barVolumeIcon
    property bool cfg_barShowBattery
    property string cfg_barBatteryIcon
    property bool cfg_barShowBatteryPercent
    property int cfg_barIconSize
    property int cfg_barSpacing
    property color cfg_barIconColor
    property bool cfg_barIconColorCustom
    property int cfg_barOpacity
    property bool cfg_wheelVolume
    property int cfg_wheelStep
    property int cfg_middleClick

    Kirigami.FormLayout {
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Éléments affichés"
        }
        QQC2.CheckBox {
            text: "Wi-Fi / réseau"
            checked: page.cfg_barShowWifi
            onToggled: page.cfg_barShowWifi = checked
        }
        IconChooser {
            Kirigami.FormData.label: "Icône Wi-Fi (vide = selon l'état)"
            enabled: page.cfg_barShowWifi
            iconName: page.cfg_barWifiIcon
            defaultIcon: "network-wireless-signal-excellent"
            onPicked: name => page.cfg_barWifiIcon = name
        }
        QQC2.CheckBox {
            text: "Bluetooth (quand il est activé)"
            checked: page.cfg_barShowBluetooth
            onToggled: page.cfg_barShowBluetooth = checked
        }
        IconChooser {
            Kirigami.FormData.label: "Icône Bluetooth"
            enabled: page.cfg_barShowBluetooth
            iconName: page.cfg_barBluetoothIcon
            defaultIcon: "network-bluetooth-activated"
            onPicked: name => page.cfg_barBluetoothIcon = name
        }
        QQC2.CheckBox {
            text: "Volume"
            checked: page.cfg_barShowVolume
            onToggled: page.cfg_barShowVolume = checked
        }
        IconChooser {
            Kirigami.FormData.label: "Icône volume (vide = selon le niveau)"
            enabled: page.cfg_barShowVolume
            iconName: page.cfg_barVolumeIcon
            defaultIcon: "audio-volume-high"
            onPicked: name => page.cfg_barVolumeIcon = name
        }
        QQC2.CheckBox {
            text: "Batterie"
            checked: page.cfg_barShowBattery
            onToggled: page.cfg_barShowBattery = checked
        }
        IconChooser {
            Kirigami.FormData.label: "Icône batterie (vide = selon le niveau)"
            enabled: page.cfg_barShowBattery
            iconName: page.cfg_barBatteryIcon
            defaultIcon: "battery-100"
            onPicked: name => page.cfg_barBatteryIcon = name
        }
        QQC2.CheckBox {
            enabled: page.cfg_barShowBattery
            text: "Pourcentage de la batterie"
            checked: page.cfg_barShowBatteryPercent
            onToggled: page.cfg_barShowBatteryPercent = checked
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Style"
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Taille des icônes (px, 0 = automatique)"
            from: 0
            to: 48
            stepSize: 1
            editable: true
            value: page.cfg_barIconSize
            onValueModified: page.cfg_barIconSize = value
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Espace entre les éléments (px)"
            from: 0
            to: 30
            stepSize: 1
            editable: true
            value: page.cfg_barSpacing
            onValueModified: page.cfg_barSpacing = value
        }
        RowLayout {
            Kirigami.FormData.label: "Couleur des icônes"
            QQC2.CheckBox {
                text: "Personnalisée"
                checked: page.cfg_barIconColorCustom
                onToggled: page.cfg_barIconColorCustom = checked
            }
            KQuickControls.ColorButton {
                enabled: page.cfg_barIconColorCustom
                showAlphaChannel: false
                color: page.cfg_barIconColor
                onAccepted: c => page.cfg_barIconColor = c
            }
        }
        RowLayout {
            Kirigami.FormData.label: "Opacité dans le panneau"
            QQC2.Slider {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                from: 0
                to: 100
                stepSize: 1
                value: page.cfg_barOpacity
                onMoved: page.cfg_barOpacity = Math.round(value)
            }
            QQC2.Label {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3
                text: page.cfg_barOpacity + " %"
            }
        }
        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Actions"
        }
        QQC2.CheckBox {
            text: "Molette = régler le volume"
            checked: page.cfg_wheelVolume
            onToggled: page.cfg_wheelVolume = checked
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Pas de la molette (%)"
            enabled: page.cfg_wheelVolume
            from: 1
            to: 25
            stepSize: 1
            editable: true
            value: page.cfg_wheelStep
            onValueModified: page.cfg_wheelStep = value
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: "Clic du milieu"
            model: [{"text": "Couper / rétablir le son", "value": 0}, {"text": "Aucune action", "value": 1}]
            textRole: "text"
            valueRole: "value"
            currentIndex: Math.max(0, indexOfValue(page.cfg_middleClick))
            onActivated: page.cfg_middleClick = currentValue
        }
    }
}
