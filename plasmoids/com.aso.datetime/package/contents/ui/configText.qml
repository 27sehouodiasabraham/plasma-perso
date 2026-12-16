import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    id: page

    property string cfg_fontFamily
    property int cfg_fontSize
    property bool cfg_fontBold
    property bool cfg_fontItalic
    property color cfg_textColor
    property bool cfg_textColorCustom
    property int cfg_textOpacity

    Kirigami.FormLayout {
        QQC2.ComboBox {
            Kirigami.FormData.label: "Police"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            model: ["Police du thème"].concat(Qt.fontFamilies())
            currentIndex: page.cfg_fontFamily === "" ? 0 : Math.max(0, find(page.cfg_fontFamily))
            onActivated: page.cfg_fontFamily = currentIndex === 0 ? "" : currentText
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Taille (pt, 0 = automatique)"
            from: 0
            to: 72
            stepSize: 1
            editable: true
            value: page.cfg_fontSize
            onValueModified: page.cfg_fontSize = value
        }
        QQC2.CheckBox {
            text: "Gras"
            checked: page.cfg_fontBold
            onToggled: page.cfg_fontBold = checked
        }
        QQC2.CheckBox {
            text: "Italique"
            checked: page.cfg_fontItalic
            onToggled: page.cfg_fontItalic = checked
        }
        RowLayout {
            Kirigami.FormData.label: "Couleur du texte"
            QQC2.CheckBox {
                text: "Personnalisée"
                checked: page.cfg_textColorCustom
                onToggled: page.cfg_textColorCustom = checked
            }
            KQuickControls.ColorButton {
                enabled: page.cfg_textColorCustom
                showAlphaChannel: false
                color: page.cfg_textColor
                onAccepted: c => page.cfg_textColor = c
            }
        }
        RowLayout {
            Kirigami.FormData.label: "Opacité du texte"
            QQC2.Slider {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                from: 0
                to: 100
                stepSize: 1
                value: page.cfg_textOpacity
                onMoved: page.cfg_textOpacity = Math.round(value)
            }
            QQC2.Label {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3
                text: page.cfg_textOpacity + " %"
            }
        }
    }
}
