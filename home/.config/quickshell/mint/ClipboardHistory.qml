pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

PanelWindow {
    id: picker
    visible: false
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "#99090a10"
    WlrLayershell.namespace: "mint-clipboard"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    readonly property string helper: Quickshell.env("HOME") + "/.local/bin/clipboard-history"
    property var entries: []
    property int selection: 0
    property string error: ""
    readonly property var results: entries.filter(e => e.preview.toLowerCase().includes(search.text.toLowerCase()))
    function show() {
        if (visible) { visible = false; return; }
        screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) || Quickshell.screens[0];
        search.text = ""; selection = 0; error = ""; visible = true; refresh();
        Qt.callLater(() => search.forceActiveFocus());
    }
    function refresh() { if (!reader.running) reader.running = true; }
    function move(delta) {
        if (!results.length) return;
        selection = (selection + delta + results.length) % results.length;
        list.positionViewAtIndex(selection, ListView.Contain);
    }
    function act(action, id) {
        if (operation.running) return;
        error = ""; operation.copying = action === "copy";
        operation.command = id ? [helper, action, id] : [helper, action];
        operation.running = true;
    }
    Process {
        id: reader
        command: [picker.helper, "list"]
        stdout: StdioCollector { onStreamFinished: {
            try { picker.entries = JSON.parse(text); picker.selection = Math.max(0, Math.min(picker.selection, picker.results.length - 1)); }
            catch (e) { picker.error = "Could not read clipboard history."; }
        } }
    }
    Process {
        id: operation
        property bool copying: false
        stderr: StdioCollector { onStreamFinished: if (text.trim()) picker.error = text.trim() }
        onExited: code => {
            if (code === 0 && copying) picker.visible = false;
            else { if (code !== 0 && !picker.error) picker.error = "Clipboard action failed."; picker.refresh(); }
        }
    }
    Timer { interval: 1200; running: picker.visible && !operation.running; repeat: true; onTriggered: picker.refresh() }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onClicked: picker.visible = false }
    Rectangle {
        id: card
        width: Math.min(620, picker.width - 48)
        height: Math.min(500, picker.height - 48)
        anchors.centerIn: parent
        color: Theme.panel; radius: 16; border.color: Theme.border
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 20; spacing: 14
            RowLayout {
                Layout.fillWidth: true
                Text { text: "Clipboard"; color: Theme.text; font.family: Theme.font; font.pixelSize: 18; font.weight: Font.DemiBold; renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality }
                Item { Layout.fillWidth: true }
                Rectangle {
                    implicitWidth: 90; implicitHeight: 30; radius: 6; color: clearMouse.containsMouse ? Theme.surface : "transparent"
                    Text { anchors.centerIn: parent; text: "Clear history"; color: Theme.muted; font.family: Theme.font; font.pixelSize: 12 }
                    MouseArea { id: clearMouse; anchors.fill: parent; hoverEnabled: true; onClicked: picker.act("clear", "") }
                }
            }
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 44; radius: 9; color: Theme.surface
                Text { anchors.left: parent.left; anchors.leftMargin: 14; anchors.verticalCenter: parent.verticalCenter; text: "Search clipboard history…"; visible: !search.text; color: Theme.dim; font.family: Theme.font; font.pixelSize: 14 }
                TextInput {
                    id: search; anchors.fill: parent; anchors.margins: 14
                    color: Theme.text; selectionColor: Theme.selection; selectedTextColor: Theme.text
                    font.family: Theme.font; font.pixelSize: 14; renderType: TextInput.QtRendering
                    clip: true; selectByMouse: true; verticalAlignment: TextInput.AlignVCenter
                    onTextChanged: { picker.selection = 0; list.positionViewAtBeginning(); }
                    Keys.onEscapePressed: picker.visible = false
                    Keys.onDownPressed: picker.move(1)
                    Keys.onUpPressed: picker.move(-1)
                    Keys.onReturnPressed: event => { event.accepted = true; if (!event.isAutoRepeat && picker.results.length) picker.act("copy", picker.results[picker.selection].id); }
                    Keys.onEnterPressed: event => { event.accepted = true; if (!event.isAutoRepeat && picker.results.length) picker.act("copy", picker.results[picker.selection].id); }
                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_Delete && event.modifiers & Qt.ControlModifier && picker.results.length) {
                            picker.act("delete", picker.results[picker.selection].id); event.accepted = true;
                        }
                    }
                }
            }
            ListView {
                id: list; Layout.fillWidth: true; Layout.fillHeight: true
                clip: true; spacing: 4; model: picker.results
                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    width: list.width; height: 58; radius: 8
                    color: index === picker.selection ? Theme.selection : entryMouse.containsMouse ? Theme.surface : "transparent"
                    MouseArea { id: entryMouse; anchors.fill: parent; hoverEnabled: true; onClicked: picker.act("copy", row.modelData.id) }
                    Text {
                        anchors { left: parent.left; leftMargin: 12; right: remove.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                        text: row.modelData.preview.replace(/\s+/g, " "); textFormat: Text.PlainText
                        maximumLineCount: 2; wrapMode: Text.WrapAnywhere; elide: Text.ElideRight
                        color: Theme.text; font.family: Theme.font; font.pixelSize: 13
                        renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
                    }
                    Rectangle {
                        id: remove; anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                        width: 28; height: 28; radius: 6; color: removeMouse.containsMouse ? Theme.surface : "transparent"
                        Text { anchors.centerIn: parent; text: "×"; font.pixelSize: 18; color: Theme.muted }
                        MouseArea { id: removeMouse; anchors.fill: parent; hoverEnabled: true; onClicked: picker.act("delete", row.modelData.id) }
                    }
                }
                Text {
                    anchors.centerIn: parent; visible: !picker.results.length
                    text: search.text ? "No matching entries" : "Copy something to start your history"
                    color: Theme.muted; font.family: Theme.font; font.pixelSize: 13
                }
            }
            Text {
                Layout.fillWidth: true; text: picker.error || "↑ ↓ Browse    Enter Copy    Ctrl+Delete Remove    Esc Close"
                color: picker.error ? Theme.warning : Theme.muted; font.family: Theme.font; font.pixelSize: 11
                wrapMode: Text.Wrap
            }
        }
    }
}
