import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support
import org.kde.notificationmanager as NotificationManager
import "../code/util.js" as Util

// Moteur du plasmoid : lit l'état réel du système et exécute les actions.
// Toutes les commandes passent par le moteur "executable" de Plasma5Support.
Item {
    id: be

    // ================= Réglages (lus depuis la configuration du widget) =================
    readonly property var cfg: Plasmoid.configuration
    readonly property string darkScheme: cfg.darkScheme.length > 0 ? cfg.darkScheme : "BreezeDark"
    readonly property string lightScheme: cfg.lightScheme.length > 0 ? cfg.lightScheme : "BreezeLight"
    readonly property int nightTemperature: cfg.nightTemperature
    readonly property int volumeMax: cfg.volumeBoost ? 150 : 100

    // ================= État : batterie =================
    property bool hasBattery: false
    property int batteryLevel: 0
    property bool batteryCharging: false
    property string batteryStatus: ""

    // ================= État : audio / écran =================
    property int volume: 0
    property bool muted: false
    property bool hasBrightness: false
    property int brightness: 100
    property string backlightDev: ""
    property int backlightMax: 0

    // ================= État : réseau =================
    property bool wifiEnabled: false
    property bool wifiConnected: false
    property string wifiSsid: ""
    property int wifiSignal: 0
    property bool ethernetConnected: false
    property bool wifiScanning: false
    property string wifiBusySsid: ""
    property string wifiMessage: ""
    property alias wifiModel: wifiModelObj

    // ================= État : Bluetooth =================
    property bool btPresent: false
    property bool btPowered: false
    property int btConnectedCount: 0
    property bool btScanning: false
    property string btBusyMac: ""
    property string btMessage: ""
    property alias btModel: btModelObj

    // ================= État : divers =================
    property string powerProfile: ""
    property var powerProfiles: []
    property bool nightOn: false
    property string colorScheme: ""
    property string statusMessage: ""

    // Sombre ou clair, déduit de la couleur de fond réellement affichée par le thème.
    readonly property bool isDark: {
        var c = Kirigami.Theme.backgroundColor;
        return (0.299 * c.r + 0.587 * c.g + 0.114 * c.b) < 0.5;
    }

    // "Ne pas déranger" : API officielle du gestionnaire de notifications de Plasma.
    readonly property bool dndOn: {
        var until = notificationSettings.notificationsInhibitedUntil;
        return until !== undefined && !isNaN(until.getTime()) && Date.now() < until.getTime();
    }

    readonly property bool airplane: !wifiEnabled && (!btPresent || !btPowered)

    NotificationManager.Settings {
        id: notificationSettings
    }

    ListModel { id: wifiModelObj }
    ListModel { id: btModelObj }

    // ================= Exécution de commandes =================
    property var _callbacks: ({})
    property int _seq: 0

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            disconnectSource(source);
            var cb = be._callbacks[source];
            delete be._callbacks[source];
            if (cb) cb((data["stdout"] || ""), (data["stderr"] || ""), data["exit code"]);
        }
    }

    function run(cmd, cb) {
        // Le commentaire final rend chaque commande unique (plusieurs exécutions identiques possibles).
        var src = "export LC_ALL=C\n" + cmd + "\n# " + (++_seq);
        if (cb) _callbacks[src] = cb;
        exec.connectSource(src);
    }

    function scriptPath(name) {
        return decodeURIComponent(Qt.resolvedUrl("../scripts/" + name).toString().replace(/^file:\/\//, ""));
    }

    function runScript(name, args, cb) {
        run("sh " + Util.shq(scriptPath(name)) + (args ? " " + args : ""), cb);
    }

    function flash(msg) {
        statusMessage = msg;
        flashTimer.restart();
    }

    Timer {
        id: flashTimer
        interval: 6000
        onTriggered: be.statusMessage = ""
    }

    // ================= Rafraîchissement global =================
    property bool active: false          // true quand le popup est ouvert
    onActiveChanged: if (active) refresh()
    property real _volTouched: 0
    property real _briTouched: 0

    Timer {
        id: pollTimer
        interval: (be.active ? be.cfg.refreshOpenSec : be.cfg.refreshClosedSec) * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: be.refresh()
    }

    function refresh() {
        runScript("status.sh", "", parseStatus);
    }

    function parseStatus(out) {
        var kv = Util.parseKeyValues(out);

        hasBattery = kv.bat_cap !== undefined && kv.bat_cap !== "";
        if (hasBattery) {
            batteryLevel = parseInt(kv.bat_cap) || 0;
            batteryStatus = kv.bat_status || "";
            batteryCharging = batteryStatus === "Charging";
        }

        if (kv.vol !== undefined && Date.now() - _volTouched > 1500) {
            volume = Math.max(0, Math.min(150, parseInt(kv.vol) || 0));
            muted = kv.muted === "1";
        }

        hasBrightness = kv.bl_dev !== undefined && kv.bl_dev !== "" && parseInt(kv.bl_max) > 0;
        if (hasBrightness) {
            backlightDev = kv.bl_dev;
            backlightMax = parseInt(kv.bl_max);
            if (Date.now() - _briTouched > 1500) {
                brightness = Math.max(1, Math.min(100, Math.round(100 * parseInt(kv.bl_cur) / backlightMax)));
            }
        }

        wifiEnabled = kv.wifi_radio === "enabled";
        ethernetConnected = kv.eth !== undefined && parseInt(kv.eth) > 0;
        if (kv.wifi_active) {
            var f = Util.splitTerse(kv.wifi_active);   // ACTIVE, SSID, SIGNAL
            wifiConnected = true;
            wifiSsid = f[1] || "";
            wifiSignal = parseInt(f[2]) || 0;
        } else {
            wifiConnected = false;
            wifiSsid = "";
            wifiSignal = 0;
        }

        btPresent = kv.bt_present === "1";
        btPowered = kv.bt_powered === "1";
        btConnectedCount = parseInt(kv.bt_connected) || 0;

        powerProfile = kv.pp || "";
        powerProfiles = (kv.pp_list || "").split(",").filter(function (s) { return s.length > 0; });

        nightOn = kv.night === "true";
        colorScheme = kv.scheme || "";
    }

    // ================= Volume =================
    function setVolume(pct) {
        pct = Math.max(0, Math.min(volumeMax, Math.round(pct)));
        volume = pct;
        _volTouched = Date.now();
        volTimer.pending = pct;
        volTimer.restart();
    }

    Timer {
        id: volTimer
        property int pending: 0
        interval: 120
        onTriggered: be.run("if command -v wpctl >/dev/null 2>&1; then wpctl set-volume @DEFAULT_AUDIO_SINK@ "
                            + pending + "%; else pactl set-sink-volume @DEFAULT_SINK@ " + pending + "%; fi")
    }

    function toggleMute() {
        muted = !muted;
        _volTouched = Date.now();
        run("if command -v wpctl >/dev/null 2>&1; then wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle; else pactl set-sink-mute @DEFAULT_SINK@ toggle; fi");
    }

    // ================= Luminosité =================
    function setBrightness(pct) {
        if (!hasBrightness) return;
        pct = Math.max(1, Math.min(100, Math.round(pct)));
        brightness = pct;
        _briTouched = Date.now();
        briTimer.pending = pct;
        briTimer.restart();
    }

    Timer {
        id: briTimer
        property int pending: 100
        interval: 150
        onTriggered: {
            var raw = Math.max(1, Math.round(pending * be.backlightMax / 100));
            // logind permet de régler le rétroéclairage sans droits root ; brightnessctl en secours.
            be.run("busctl call org.freedesktop.login1 /org/freedesktop/login1/session/auto "
                   + "org.freedesktop.login1.Session SetBrightness ssu backlight "
                   + Util.shq(be.backlightDev) + " " + raw
                   + " || brightnessctl set " + raw);
        }
    }

    // ================= Style sombre / clair =================
    function setDark(dark) {
        var scheme = dark ? darkScheme : lightScheme;
        run("plasma-apply-colorscheme " + Util.shq(scheme), function (out, err, code) {
            if (code !== 0) {
                flash("Schéma introuvable : " + scheme + ". " + (err || out).trim());
            }
            refresh();
        });
    }

    function toggleDark() {
        setDark(!isDark);
    }

    // ================= Mode nuit (Night Light de KWin) =================
    function setNight(on) {
        var base = "kwriteconfig6 --file kwinrc --group NightColor --key ";
        var cmd = base + "Active " + (on ? "true" : "false");
        if (on) {
            cmd += "; " + base + "Mode Constant; " + base + "NightTemperature " + nightTemperature;
        }
        cmd += "; busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure";
        nightOn = on;
        run(cmd, function () { refresh(); });
    }

    function toggleNight() {
        setNight(!nightOn);
    }

    // ================= Ne pas déranger =================
    function toggleDnd() {
        if (dndOn) {
            notificationSettings.notificationsInhibitedUntil = undefined;
        } else {
            var d = new Date();
            d.setFullYear(d.getFullYear() + 1);   // "un an" = jusqu'à désactivation (comme l'applet officielle)
            notificationSettings.notificationsInhibitedUntil = d;
        }
        notificationSettings.save();
    }

    // ================= Profils d'énergie =================
    function cycleProfile() {
        if (powerProfiles.length === 0) {
            flash("power-profiles-daemon n'est pas disponible.");
            return;
        }
        var i = powerProfiles.indexOf(powerProfile);
        var next = powerProfiles[(i + 1) % powerProfiles.length];
        powerProfile = next;
        run("powerprofilesctl set " + Util.shq(next), function (out, err, code) {
            if (code !== 0) flash("Profil refusé : " + (err || out).trim());
            refresh();
        });
    }

    // ================= Wi-Fi =================
    function setWifiEnabled(on) {
        wifiEnabled = on;
        run("nmcli radio wifi " + (on ? "on" : "off"), function () {
            refresh();
            if (on) refreshWifi(true);
        });
    }

    function toggleWifi() {
        setWifiEnabled(!wifiEnabled);
    }

    function refreshWifi(rescan) {
        if (!wifiEnabled) {
            wifiModelObj.clear();
            return;
        }
        wifiScanning = true;
        runScript("wifi-list.sh", rescan ? "yes" : "no", function (out) {
            wifiScanning = false;
            parseWifi(out);
        });
    }

    function parseWifi(out) {
        var saved = {}, best = {};
        out.split("\n").forEach(function (l) {
            if (l.indexOf("SAVED:") === 0) {
                saved[Util.unescapeTerse(l.slice(6))] = true;
            } else if (l.indexOf("AP:") === 0) {
                var f = Util.splitTerse(l.slice(3));   // IN-USE, SSID, BSSID, SIGNAL, SECURITY, RATE
                var ssid = f[1];
                if (!ssid) return;
                var o = {
                    ssid: ssid,
                    strength: parseInt(f[3]) || 0,
                    security: f[4] || "",
                    rate: f[5] || "",
                    inUse: f[0] === "*"
                };
                var p = best[ssid];
                if (!p || (o.inUse && !p.inUse) || (!p.inUse && !o.inUse && o.strength > p.strength)) {
                    best[ssid] = o;
                }
            }
        });
        var arr = Object.keys(best).map(function (k) {
            var o = best[k];
            o.secure = o.security !== "" && o.security !== "--";
            o.saved = !!saved[o.ssid];
            return o;
        });
        arr.sort(function (a, b) {
            if (a.inUse !== b.inUse) return a.inUse ? -1 : 1;
            return b.strength - a.strength;
        });
        Util.syncModel(wifiModelObj, arr, "ssid");
    }

    function _wifiDone(ssid, out, err, code) {
        wifiBusySsid = "";
        var msg = (err || out).trim();
        wifiMessage = code === 0 ? "" : (msg || "Échec de la connexion à " + ssid);
        refresh();
        refreshWifi(false);
    }

    function connectWifi(ssid, saved, secure, password) {
        wifiBusySsid = ssid;
        wifiMessage = "";
        var cmd;
        if (saved) {
            cmd = "nmcli -w 25 con up id " + Util.shq(ssid);
        } else if (secure && password) {
            cmd = "nmcli -w 25 dev wifi connect " + Util.shq(ssid) + " password " + Util.shq(password);
        } else {
            cmd = "nmcli -w 25 dev wifi connect " + Util.shq(ssid);
        }
        run(cmd, function (out, err, code) { be._wifiDone(ssid, out, err, code); });
    }

    function disconnectWifi() {
        run("nmcli dev disconnect \"$(nmcli -t -f DEVICE,TYPE dev | awk -F: '$2==\"wifi\"{print $1; exit}')\"",
            function () { be.refresh(); be.refreshWifi(false); });
    }

    function forgetWifi(ssid) {
        run("nmcli con delete id " + Util.shq(ssid), function () { be.refresh(); be.refreshWifi(false); });
    }

    // ================= Bluetooth =================
    function setBtPowered(on) {
        btPowered = on;
        var cmd = on ? "rfkill unblock bluetooth; bluetoothctl power on" : "bluetoothctl power off";
        run(cmd, function () {
            refresh();
            if (on) refreshBluetooth(false);
            else btModelObj.clear();
        });
    }

    function toggleBluetooth() {
        setBtPowered(!btPowered);
    }

    function refreshBluetooth(scan) {
        if (!btPowered) {
            btModelObj.clear();
            return;
        }
        btScanning = !!scan;
        runScript("bt-list.sh", scan ? "scan " + cfg.btScanSec : "", function (out) {
            btScanning = false;
            parseBluetooth(out);
        });
    }

    function parseBluetooth(out) {
        var devs = [], cur = null;
        out.split("\n").forEach(function (raw) {
            var l = raw.trim();
            if (l.indexOf("DEVICE ") === 0) {
                cur = { mac: l.slice(7).trim(), name: "", icon: "", paired: false, connected: false,
                        rssi: -999, battery: -1 };
                devs.push(cur);
                return;
            }
            if (!cur) return;
            var i = l.indexOf(": ");
            if (i < 0) return;
            var k = l.slice(0, i), v = l.slice(i + 2), m;
            switch (k) {
            case "Alias": cur.name = v; break;
            case "Name": if (!cur.name) cur.name = v; break;
            case "Icon": cur.icon = v; break;
            case "Paired": cur.paired = v === "yes"; break;
            case "Connected": cur.connected = v === "yes"; break;
            case "RSSI":
                m = v.match(/\((-?\d+)\)/);
                cur.rssi = m ? parseInt(m[1]) : parseInt(v);
                if (isNaN(cur.rssi)) cur.rssi = -999;
                break;
            case "Battery Percentage":
                m = v.match(/\((\d+)\)/);
                cur.battery = m ? parseInt(m[1]) : parseInt(v);
                if (isNaN(cur.battery)) cur.battery = -1;
                break;
            }
        });
        // On ignore les appareils sans nom (adresse MAC seule) qui ne sont pas appairés.
        devs = devs.filter(function (d) {
            var mac = d.mac.replace(/:/g, "-");
            return d.name && d.name !== mac || d.paired || d.connected;
        });
        devs.forEach(function (d) { if (!d.name) d.name = d.mac; });
        devs.sort(function (a, b) {
            if (a.connected !== b.connected) return a.connected ? -1 : 1;
            if (a.paired !== b.paired) return a.paired ? -1 : 1;
            return b.rssi - a.rssi;
        });
        Util.syncModel(btModelObj, devs, "mac");
    }

    function _btDone(msg, code) {
        btBusyMac = "";
        btMessage = code === 0 ? "" : (msg || "Opération Bluetooth impossible");
        refresh();
        refreshBluetooth(false);
    }

    // bluetoothctl renvoie souvent 0 même en cas d'échec : on cherche le message d'erreur dans la sortie.
    function _btResult(out, err, code) {
        var m = /(Failed[^\n]*|org\.bluez\.Error[^\n]*|not available[^\n]*)/.exec(out + "\n" + err);
        _btDone(m ? m[1] : "", m ? 1 : code);
    }

    function connectBt(mac, paired) {
        btBusyMac = mac;
        btMessage = "";
        var cmd = paired
            ? "bluetoothctl --timeout 15 connect " + Util.shq(mac)
            : "bluetoothctl --timeout 25 pair " + Util.shq(mac)
              + " && bluetoothctl trust " + Util.shq(mac)
              + " && bluetoothctl --timeout 15 connect " + Util.shq(mac);
        run(cmd, function (out, err, code) { be._btResult(out, err, code); });
    }

    function disconnectBt(mac) {
        btBusyMac = mac;
        run("bluetoothctl disconnect " + Util.shq(mac), function (out, err, code) { be._btResult(out, err, code); });
    }

    function removeBt(mac) {
        run("bluetoothctl remove " + Util.shq(mac), function () { be.refresh(); be.refreshBluetooth(false); });
    }

    // ================= Mode avion =================
    function setAirplane(on) {
        if (on) {
            wifiEnabled = false;
            btPowered = false;
            run("nmcli radio wifi off; bluetoothctl power off", function () { be.refresh(); });
        } else {
            wifiEnabled = true;
            run("rfkill unblock all; nmcli radio wifi on; bluetoothctl power on", function () { be.refresh(); });
        }
    }

    function toggleAirplane() {
        setAirplane(!airplane);
    }

    // ================= Actions système =================
    function openSettings(module) {
        run(module ? "kcmshell6 " + module : "systemsettings");
    }

    function lockScreen() {
        run("loginctl lock-session");
    }

    function promptShutdown() {
        // Affiche la boîte de dialogue standard de Plasma (confirmation avant extinction).
        run("busctl --user call org.kde.LogoutPrompt /LogoutPrompt org.kde.LogoutPrompt promptShutDown");
    }
}
