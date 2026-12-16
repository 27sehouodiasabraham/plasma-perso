import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    id: page

    property bool cfg_showBackground
    property color cfg_bgColor
    property bool cfg_bgColorCustom
    property int cfg_bgOpacity
    property int cfg_bgRadius
    property int cfg_paddingH
    property int cfg_paddingV
    property bool cfg_hoverHighlight
    property int cfg_widgetOpacity

    Kirigami.FormLayout {
        QQC2.CheckBox {
            text: "Afficher un fond (pilule)"
            checked: page.cfg_showBackground
            onToggled: page.cfg_showBackground = checked
        }
        RowLayout {
            Kirigami.FormData.label: "Couleur du fond"
            enabled: page.cfg_showBackground
            QQC2.CheckBox {
                text: "Personnalisée"
                checked: page.cfg_bgColorCustom
                onToggled: page.cfg_bgColorCustom = checked
            }
            KQuickControls.ColorButton {
                enabled: page.cfg_bgColorCustom
                showAlphaChannel: false
                color: page.cfg_bgColor
                onAccepted: c => page.cfg_bgColor = c
            }
        }
        RowLayout {
            Kirigami.FormData.label: "Opacité du fond"
            enabled: page.cfg_showBackground
            QQC2.Slider {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                from: 0
                to: 100
                stepSize: 1
                value: page.cfg_bgOpacity
                onMoved: page.cfg_bgOpacity = Math.round(value)
            }
            QQC2.Label {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3
                text: page.cfg_bgOpacity + " %"
            }
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Arrondi (px)"
            enabled: page.cfg_showBackground
            from: 0
            to: 50
            stepSize: 1
            editable: true
            value: page.cfg_bgRadius
            onValueModified: page.cfg_bgRadius = value
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Marge horizontale (px)"
            from: 0
            to: 60
            stepSize: 1
            editable: true
            value: page.cfg_paddingH
            onValueModified: page.cfg_paddingH = value
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Marge verticale (px)"
            from: 0
            to: 30
            stepSize: 1
            editable: true
            value: page.cfg_paddingV
            onValueModified: page.cfg_paddingV = value
        }
        QQC2.CheckBox {
            text: "Surbrillance au survol"
            checked: page.cfg_hoverHighlight
            onToggled: page.cfg_hoverHighlight = checked
        }
        RowLayout {
            Kirigami.FormData.label: "Opacité globale du widget"
            QQC2.Slider {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                from: 0
                to: 100
                stepSize: 1
                value: page.cfg_widgetOpacity
                onMoved: page.cfg_widgetOpacity = Math.round(value)
            }
            QQC2.Label {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3
                text: page.cfg_widgetOpacity + " %"
            }
        }
    }
}
