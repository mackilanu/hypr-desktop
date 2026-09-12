pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import ".."
Chip {
    id: module
    required property var barWindow
    property bool expanded: false
    signal toggleRequested()
    signal closeRequested()
    SystemClock { id: clock; precision: SystemClock.Minutes }
    implicitWidth: clockContent.implicitWidth + 20
    hint: Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy") + " · Calendar"
    Row {
        id: clockContent
        anchors.centerIn: parent
        spacing: 10
        height: module.height
        Text {
            height: clockContent.height; verticalAlignment: Text.AlignVCenter
            text: Qt.formatDateTime(clock.date, "ddd d MMM")
            color: Theme.text; font.family: Theme.font; font.pixelSize: 12
            renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
        }
        Text {
            height: clockContent.height; verticalAlignment: Text.AlignVCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: Theme.text; font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold
            renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
        }
    }
    accented: expanded
    onClicked: toggleRequested()
    PanelPopup {
        barWindow: module.barWindow
        centered: true
        visible: module.expanded
        panelHeight: 390
        onDismissed: module.closeRequested()
        property date displayed: new Date(clock.date.getFullYear(), clock.date.getMonth(), 1)
        id: popup
        ColumnLayout {
            anchors.fill: parent
            spacing: 12
            RowLayout {
                Chip { icon: "󰅁"; hint: "Previous month"; onClicked: popup.displayed = new Date(popup.displayed.getFullYear(), popup.displayed.getMonth() - 1, 1) }
                Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: Qt.formatDateTime(popup.displayed, "MMMM yyyy"); font.family: Theme.font; font.pixelSize: 16; font.bold: true; color: Theme.text }
                Chip { icon: "󰅂"; hint: "Next month"; onClicked: popup.displayed = new Date(popup.displayed.getFullYear(), popup.displayed.getMonth() + 1, 1) }
            }
            Row {
                id: dayNames
                Layout.fillWidth: true
                Repeater {
                    model: ["M", "T", "W", "T", "F", "S", "S"]
                    Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; required property string modelData; width: dayNames.width / 7; horizontalAlignment: Text.AlignHCenter; text: modelData; color: Theme.muted; font.family: Theme.font; font.pixelSize: 11 }
                }
            }
            Grid {
                id: calendarGrid
                columns: 7
                Layout.fillWidth: true
                Repeater {
                    model: 42
                    Rectangle {
                        required property int index
                        property date day: new Date(popup.displayed.getFullYear(), popup.displayed.getMonth(), 1 - (popup.displayed.getDay() + 6) % 7 + index)
                        property bool today: day.toDateString() === clock.date.toDateString()
                        width: calendarGrid.width / 7; height: 39; radius: 9
                        color: today ? Theme.selection : "transparent"
                        Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; anchors.centerIn: parent; text: parent.day.getDate(); color: parent.today ? Theme.accent : parent.day.getMonth() === popup.displayed.getMonth() ? Theme.text : Theme.dim; font.family: Theme.font; font.pixelSize: 13 }
                    }
                }
            }
            Chip { text: "Today"; Layout.alignment: Qt.AlignHCenter; onClicked: popup.displayed = new Date(clock.date.getFullYear(), clock.date.getMonth(), 1) }
        }
    }
}
