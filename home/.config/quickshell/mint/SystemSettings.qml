pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

PanelWindow {
    id: settings
    visible: false
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "system-settings"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    color: "#99090a10"
    property var browsers: []
    property string currentBrowser: ""
    property string message: ""
    signal appearanceRequested()
    function show() {
        if (visible) { visible = false; return; }
        screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) || Quickshell.screens[0];
        message = ""; scan.running = true; visible = true;
        Qt.callLater(() => card.forceActiveFocus());
    }
    Process {
        id: scan
        command: [Quickshell.env("HOME") + "/.local/bin/desktop-browser", "catalog"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { const data = JSON.parse(text); settings.browsers = data.browsers; settings.currentBrowser = data.current; }
                catch(e) { settings.message = "Could not load web browsers."; }
            }
        }
    }
    Process {
        id: save
        property string failure: ""
        stderr: StdioCollector { onStreamFinished: save.failure = text.trim() }
        onExited: code => {
            settings.message = code === 0 ? "Default browser updated" : save.failure || "Could not change the default browser.";
            scan.running = true;
        }
    }
    Process {
        id: dockSave
        command: [Quickshell.env("HOME") + "/.local/bin/desktop-dock", "toggle"]
        onExited: code => { if (code !== 0) settings.message = "Could not change dock visibility."; }
    }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onClicked: settings.visible = false }
    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(560, settings.width - 40)
        height: Math.min(500, settings.height - 48)
        radius: 16; color: Theme.panel; border.color: Theme.border
        focus: true
        Keys.onEscapePressed: settings.visible = false
        MouseArea { anchors.fill: parent; onClicked: card.forceActiveFocus() }
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 26; spacing: 18
            PanelHeader { title: "System Settings"; icon: "󰒓"; onClosed: settings.visible = false }
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Default browser"; color: Theme.text
                    font.family: Theme.font; font.pixelSize: 16; font.weight: Font.Medium
                    renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "Super + Shift + B"; color: Theme.muted
                    font.family: Theme.font; font.pixelSize: 11
                    renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
                }
            }
            ListView {
                id: browserList
                Layout.fillWidth: true; Layout.fillHeight: true
                clip: true; spacing: 8
                model: settings.browsers
                ScrollBar.vertical: ScrollBar {}
                delegate: Rectangle {
                    id: browserRow
                    required property var modelData
                    width: browserList.width; height: 56; radius: 10
                    readonly property bool selected: settings.currentBrowser === modelData.id
                    color: selected || browserMouse.containsMouse ? Theme.selection : Theme.surface
                    border.color: selected ? Theme.accent : "transparent"
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 14; spacing: 12
                        Image { source: Quickshell.iconPath(browserRow.modelData.icon, true); Layout.preferredWidth: 26; Layout.preferredHeight: 26; sourceSize: Qt.size(32,32) }
                        Text {
                            text: browserRow.modelData.name; Layout.fillWidth: true; elide: Text.ElideRight
                            color: Theme.text; font.family: Theme.font; font.pixelSize: 14
                            renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
                        }
                        Text {
                            text: browserRow.selected ? "✓" : ""; color: Theme.accent
                            font.family: Theme.font; font.pixelSize: 16
                            renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
                        }
                    }
                    MouseArea {
                        id: browserMouse; anchors.fill: parent; hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor; enabled: !save.running
                        onClicked: {
                            if (browserRow.selected) return;
                            save.failure = ""; settings.message = "";
                            save.command = [Quickshell.env("HOME") + "/.local/bin/desktop-browser", "set", browserRow.modelData.id];
                            save.running = true;
                        }
                    }
                }
                Text { anchors.centerIn: parent; visible: settings.browsers.length === 0; text: scan.running ? "Loading…" : "No web browsers found"; color: Theme.muted; font.family: Theme.font; font.pixelSize: 13; renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting }
            }
            Text {
                visible: settings.message !== "" || save.running
                text: save.running ? "Saving…" : settings.message
                Layout.fillWidth: true; wrapMode: Text.Wrap
                color: Theme.muted; font.family: Theme.font; font.pixelSize: 12
                renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
            }
            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.border }
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Show dock"; color: Theme.text; font.family: Theme.font; font.pixelSize: 14
                    renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality
                }
                Item { Layout.fillWidth: true }
                Switch {
                    id: dockSwitch
                    checked: Settings.showDock
                    enabled: !dockSave.running
                    onClicked: dockSave.running = true
                    implicitWidth: 44; implicitHeight: 28
                    indicator: Rectangle {
                        implicitWidth: 44; implicitHeight: 24; y: 2; radius: 12
                        color: Settings.showDock ? Theme.accent : Theme.surface
                        border.color: Settings.showDock ? Theme.accent : Theme.border
                        Rectangle {
                            x: Settings.showDock ? 23 : 3; y: 3; width: 18; height: 18; radius: 9
                            color: Settings.showDock ? Theme.panel : Theme.muted
                            Behavior on x { NumberAnimation { duration: 120 } }
                        }
                    }
                    contentItem: Item {}
                }
            }
            Chip { icon: "󰏘"; text: "Appearance"; hint: "Themes and wallpapers"; implicitHeight: 36; onClicked: { settings.visible = false; settings.appearanceRequested(); } }
        }
    }
}
