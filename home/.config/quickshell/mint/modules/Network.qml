pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import ".."
Chip {
    id: module
    required property var barWindow
    property bool expanded: false
    signal toggleRequested()
    signal closeRequested()
    property var devices: []
    property string selectedName: ""
    property string connectivity: "unknown"
    property string error: ""
    property string actionError: ""
    property bool confirmDisconnect: false
    readonly property var device: devices.find(d => d.name === selectedName) || devices.find(d => d.connected) || devices[0] || null
    icon: device?.connected ? "󰈀" : "󰌙"
    foreground: expanded ? Theme.accent : device?.connected ? Theme.text : Theme.dim
    accented: expanded
    hint: "Ethernet · " + (device ? device.state : "No wired adapter")
    onClicked: toggleRequested()
    onExpandedChanged: { confirmDisconnect = false; if (expanded) refresh(); }
    onSelectedNameChanged: confirmDisconnect = false
    function refresh() { if (!check.running) check.running = true; }
    function changeConnection() {
        if (!device || action.running) return;
        if (device.connected && !confirmDisconnect) { confirmDisconnect = true; return; }
        actionError = "";
        action.command = ["env", "LC_ALL=C", "nmcli", "--wait", "15", "device", device.connected ? "disconnect" : "connect", device.name];
        confirmDisconnect = false;
        action.running = true;
    }
    Process {
        id: check
        command: ["python3", Quickshell.env("HOME") + "/.config/quickshell/mint/scripts/ethernet-status.py"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try { let data = JSON.parse(text); module.devices = data.devices; module.connectivity = data.connectivity; module.error = data.error; }
                catch (e) { module.devices = []; module.error = "Could not read network status"; }
            }
        }
    }
    Process {
        id: action
        stderr: StdioCollector { onStreamFinished: module.actionError = text.trim() }
        onExited: code => { if (code !== 0 && !module.actionError) module.actionError = "Network change failed. Check connection settings."; module.refresh(); }
    }
    Timer { interval: module.expanded ? 3000 : 15000; repeat: true; running: true; onTriggered: module.refresh() }
    PanelPopup {
        barWindow: module.barWindow
        visible: module.expanded
        panelHeight: 560
        onDismissed: module.closeRequested()
        ColumnLayout {
            anchors.fill: parent
            spacing: 16
            PanelHeader { Layout.fillWidth: true; title: "Ethernet"; subtitle: "Connection & network details"; icon: "󰈀"; onClosed: module.closeRequested() }
            Rectangle {
                Layout.fillWidth: true; implicitHeight: 78; radius: 12; color: Theme.surface
                RowLayout {
                    anchors.fill: parent; anchors.margins: 16
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 6
                        SectionLabel { text: module.device?.name.toUpperCase() || "WIRED NETWORK" }
                        Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; text: module.device ? module.device.state.charAt(0).toUpperCase() + module.device.state.slice(1) : "No wired adapter"; color: Theme.accent; font.family: Theme.font; font.pixelSize: 20; font.weight: Font.Medium }
                    }
                    Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; text: module.device?.connected ? module.device.speed : "—"; color: Theme.text; font.family: Theme.font; font.pixelSize: 17 }
                }
            }
            Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; text: module.device?.connection && module.device.connection !== "--" ? module.device.connection : "Connect an Ethernet cable to get started"; color: Theme.muted; font.family: Theme.font; font.pixelSize: 12; elide: Text.ElideRight; Layout.fillWidth: true }
            RowLayout {
                visible: module.devices.length > 1
                Repeater {
                    model: module.devices
                    Chip { required property var modelData; text: modelData.name; accented: module.device?.name === modelData.name; onClicked: module.selectedName = modelData.name }
                }
            }
            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.border }
            Flickable {
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentHeight: details.implicitHeight
                clip: true
                Grid {
                    columns: 2
                    id: details
                    width: parent.width
                    spacing: 12
                    Repeater {
                        model: [
                            ["INTERFACE", module.device?.name || "—"],
                            ["IP ADDRESS", module.device?.ipv4 || "—"],
                            ["GATEWAY", module.device?.gateway || "—"],
                            ["DNS", module.device?.dns || "—"],
                            ["MAC ADDRESS", module.device?.mac || "—"],
                            ["IPv6", module.device?.ipv6 || "—"],
                            ["CABLE", module.device ? (module.device.carrier ? "Connected" : "Unplugged") : "—"],
                            ["INTERNET STATUS", module.connectivity === "full" ? "Online" : module.connectivity === "limited" ? "Limited connectivity" : module.connectivity === "portal" ? "Sign-in required" : module.connectivity === "none" ? "Offline" : "Unknown"]
                        ]
                        Rectangle {
                            id: detailTile
                            required property var modelData
                            width: (details.width - details.spacing) / 2
                            height: modelData[0] === "IPv6" ? 118 : 86
                            radius: 9; color: Theme.surface
                            Column {
                                anchors.fill: parent; anchors.margins: 12; spacing: 7
                                SectionLabel { text: detailTile.modelData[0]; font.letterSpacing: 0.7 }
                                TextEdit { renderType: TextEdit.QtRendering; font.hintingPreference: Font.PreferNoHinting; text: detailTile.modelData[1]; width: parent.width; height: parent.height - 22; clip: true; readOnly: true; selectByMouse: true; wrapMode: TextEdit.Wrap; color: Theme.text; selectionColor: Theme.selection; selectedTextColor: Theme.accent; font.family: Theme.font; font.pixelSize: 12 }
                            }
                        }
                    }
                }
                ScrollBar.vertical: ScrollBar {}
            }
            Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; visible: text !== ""; text: module.error || module.actionError; color: Theme.warning; font.family: Theme.font; font.pixelSize: 12; wrapMode: Text.Wrap; Layout.fillWidth: true }
            RowLayout {
                Chip {
                    text: action.running ? "Working…" : module.confirmDisconnect ? "Confirm disconnect" : module.device?.connected ? "Disconnect" : "Connect"
                    accented: true
                    implicitHeight: 36
                    enabled: !!module.device && !action.running && (module.device.connected || module.device.carrier)
                    onClicked: module.changeConnection()
                }
                Chip { visible: module.confirmDisconnect; text: "Cancel"; onClicked: module.confirmDisconnect = false }
                Item { Layout.fillWidth: true }
                Chip { icon: "󰑐"; hint: "Refresh status"; enabled: !check.running; onClicked: module.refresh() }
                Chip { icon: "󰒓"; hint: "Edit connection profiles"; onClicked: { module.closeRequested(); Quickshell.execDetached(["nm-connection-editor"]); } }
            }
        }
    }
}
