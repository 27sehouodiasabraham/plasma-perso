import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    readonly property var cfg: Plasmoid.configuration

    // Actions KWin (composant « kwin » des raccourcis globaux), vérifiées dans le code de KWin.
    readonly property var actionInfo: ({
        "ExposeAll":   { icon: "window-duplicate", label: "Fenêtres",  tip: "Toutes les fenêtres (tous les bureaux)" },
        "Grid View":   { icon: "virtual-desktops", label: "Bureaux",   tip: "Grille des bureaux et de leurs fenêtres" },
        "Overview":    { icon: "view-grid",        label: "Aperçu",    tip: "Vue d'ensemble" },
        "Expose":      { icon: "window-duplicate", label: "Fenêtres",  tip: "Fenêtres du bureau actuel" },
        "ExposeClass": { icon: "window-duplicate", label: "Appli",     tip: "Fenêtres de l'application active" },
        "Show Desktop": { icon: "user-desktop",    label: "Bureau",    tip: "Afficher le bureau" }
    })

    // Description d'un bouton à partir des réglages (n = 1 ou 2).
    function buttonInfo(n) {
        var c = cfg;
        var kind = n === 1 ? c.b1Kind : c.b2Kind;
        var action = n === 1 ? c.b1Action : c.b2Action;
        var info = actionInfo[action] || { icon: "window-duplicate", label: "", tip: "" };
        var custom = kind === 1;
        var icon = n === 1 ? c.b1Icon : c.b2Icon;
        var tip = n === 1 ? c.b1Tooltip : c.b2Tooltip;
        var label = n === 1 ? c.b1Label : c.b2Label;
        return {
            enabled: n === 1 ? c.b1Enabled : c.b2Enabled,
            custom: custom,
            action: action,
            command: n === 1 ? c.b1Command : c.b2Command,
            icon: icon.length > 0 ? icon : (custom ? "system-run" : info.icon),
            tip: tip.length > 0 ? tip : (custom ? (n === 1 ? c.b1Command : c.b2Command) : info.tip),
            label: label.length > 0 ? label : (custom ? "" : info.label),
            colorCustom: n === 1 ? c.b1IconColorCustom : c.b2IconColorCustom,
            color: n === 1 ? c.b1IconColor : c.b2IconColor
        };
    }

    // Les boutons sont affichés directement dans le panneau (pas de popup).
    preferredRepresentation: fullRepresentation

    toolTipMainText: "Fenêtres et bureaux"

    // ================= Exécution =================
    property int _seq: 0

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            disconnectSource(source);
        }
    }

    function shq(s) {
        return "'" + String(s).replace(/'/g, "'\\''") + "'";
    }

    function trigger(info) {
        var cmd;
        if (info.custom) {
            if (info.command.length === 0) return;
            cmd = info.command;
        } else {
            var m = "busctl --user call org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component invokeShortcut ";
            // Selon la version de KGlobalAccel, la méthode prend 1 ou 2 arguments (jeton d'activation).
            cmd = m + "s " + shq(info.action) + " || " + m + "ss " + shq(info.action) + " ''";
        }
        exec.connectSource(cmd + "\n# " + (++_seq));
    }

    // =====================================================================
    fullRepresentation: GridLayout {
        id: row

        readonly property bool vertical: cfg.orientation === 0 ? Plasmoid.formFactor === PlasmaCore.Types.Vertical
                                                                : cfg.orientation === 2
        readonly property int thickness: Math.round(vertical ? root.width : root.height)
        readonly property int autoIcon: Math.max(16, Math.min(48, Math.round(thickness * 0.55)))
        readonly property var first: root.buttonInfo(cfg.swapOrder ? 2 : 1)
        readonly property var second: root.buttonInfo(cfg.swapOrder ? 1 : 2)

        flow: vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
        rowSpacing: cfg.buttonSpacing
        columnSpacing: cfg.buttonSpacing
        opacity: cfg.widgetOpacity / 100

        Layout.minimumWidth: implicitWidth
        Layout.minimumHeight: implicitHeight

        PanelButton {
            visible: row.first.enabled
            vertical: row.vertical
            autoIconSize: row.autoIcon
            iconName: row.first.icon
            label: row.first.label
            tip: row.first.tip
            iconColorCustom: row.first.colorCustom
            iconColor: row.first.color
            onActivated: root.trigger(row.first)
        }
        PanelButton {
            visible: row.second.enabled
            vertical: row.vertical
            autoIconSize: row.autoIcon
            iconName: row.second.icon
            label: row.second.label
            tip: row.second.tip
            iconColorCustom: row.second.colorCustom
            iconColor: row.second.color
            onActivated: root.trigger(row.second)
        }
    }
}
