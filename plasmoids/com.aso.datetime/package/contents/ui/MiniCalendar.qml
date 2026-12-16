import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "../code/util.js" as Util

// Calendrier mensuel configurable (sans API privée).
ColumnLayout {
    id: cal

    readonly property var cfg: Plasmoid.configuration

    property date today: new Date()
    property date selected: new Date()
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth()
    readonly property int firstDow: cfg.firstDayOfWeek > 0 ? cfg.firstDayOfWeek : Qt.locale().firstDayOfWeek   // 1 = lundi … 7 = dimanche
    readonly property var cells: Util.buildMonth(viewYear, viewMonth, firstDow, today)
    readonly property real weekColWidth: cfg.showWeekNumbers ? Kirigami.Units.gridUnit * 1.8 : 0

    spacing: Kirigami.Units.smallSpacing

    function goToday() {
        viewYear = today.getFullYear();
        viewMonth = today.getMonth();
        selected = today;
    }

    function shiftMonth(delta) {
        var d = new Date(viewYear, viewMonth + delta, 1);
        viewYear = d.getFullYear();
        viewMonth = d.getMonth();
    }

    function monthTitle() {
        var loc = Qt.locale();
        switch (cfg.monthFormat) {
        case 1: return loc.monthName(viewMonth, Locale.LongFormat);
        case 2: return loc.monthName(viewMonth, Locale.ShortFormat) + " " + viewYear;
        default: return loc.monthName(viewMonth, Locale.LongFormat) + " " + viewYear;
        }
    }

    // ---- Navigation du mois ----
    RowLayout {
        Layout.fillWidth: true

        PlasmaComponents.ToolButton {
            icon.name: "go-previous"
            onClicked: cal.shiftMonth(-1)
        }
        QsLabel {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            font.bold: true
            text: cal.monthTitle()

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: cal.goToday()
            }
        }
        PlasmaComponents.ToolButton {
            icon.name: "go-next"
            onClicked: cal.shiftMonth(1)
        }
    }

    // ---- Noms des jours ----
    RowLayout {
        Layout.fillWidth: true
        spacing: 0

        Item {
            visible: cal.cfg.showWeekNumbers
            Layout.preferredWidth: cal.weekColWidth
        }
        Repeater {
            model: 7
            QsLabel {
                required property int index
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                horizontalAlignment: Text.AlignHCenter
                opacity: 0.6
                small: true
                text: {
                    var jsDay = ((cal.firstDow - 1 + index) % 7 + 1) % 7;   // 0 = dimanche
                    return cal.cfg.weekdayLetters === 1
                        ? Qt.locale().dayName(jsDay, Locale.ShortFormat)
                        : Qt.locale().dayName(jsDay, Locale.NarrowFormat).toUpperCase();
                }
            }
        }
    }

    // ---- Semaines ----
    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 2

        Repeater {
            model: 6

            RowLayout {
                id: weekRow

                required property int index
                readonly property var weekCells: cal.cells.slice(index * 7, index * 7 + 7)

                Layout.fillWidth: true
                spacing: 0

                QsLabel {
                    visible: cal.cfg.showWeekNumbers
                    Layout.preferredWidth: cal.weekColWidth
                    horizontalAlignment: Text.AlignHCenter
                    small: true
                    opacity: 0.5
                    text: Util.isoWeek(weekRow.weekCells[3].date)
                }

                Repeater {
                    model: weekRow.weekCells

                    Item {
                        id: cell

                        required property var modelData
                        readonly property bool isSelected: Util.sameDay(modelData.date, cal.selected)
                        readonly property color accent: cal.cfg.todayColorCustom ? cal.cfg.todayColor : Kirigami.Theme.highlightColor
                        readonly property bool accentIsLight: (0.299 * accent.r + 0.587 * accent.g + 0.114 * accent.b) > 0.6

                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: cal.cfg.cellSize

                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.min(parent.width, parent.height)
                            height: width
                            radius: cal.cfg.todayShape === 1 ? Math.round(width * 0.25) : width / 2
                            color: cell.modelData.isToday ? cell.accent
                                 : (dayMouse.containsMouse ? Qt.alpha(Kirigami.Theme.textColor, 0.12) : "transparent")
                            border.width: (cell.isSelected && !cell.modelData.isToday) ? 1 : 0
                            border.color: cell.accent

                            Behavior on color {
                                ColorAnimation { duration: Kirigami.Units.shortDuration }
                            }
                        }

                        QsLabel {
                            anchors.centerIn: parent
                            visible: cell.modelData.inMonth || cal.cfg.showOtherMonthDays
                            text: cell.modelData.day
                            color: cell.modelData.isToday
                                   ? (cell.accentIsLight ? "#000000" : "#ffffff")
                                   : Kirigami.Theme.textColor
                            opacity: cell.modelData.inMonth ? 1 : 0.4
                            font.bold: cell.modelData.isToday
                        }

                        MouseArea {
                            id: dayMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                cal.selected = cell.modelData.date;
                                if (!cell.modelData.inMonth) {
                                    cal.viewYear = cell.modelData.date.getFullYear();
                                    cal.viewMonth = cell.modelData.date.getMonth();
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
