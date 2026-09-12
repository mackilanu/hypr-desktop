pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "Calculator.js" as Calculator

PanelWindow {
    id: launcher
    visible: false
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "#99090a10"
    WlrLayershell.namespace: "tokyo-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    property string mode: "apps"
    property int selection: 0
    property string error: ""
    readonly property bool calculatorMode: mode === "apps" && Calculator.isMath(search.text)
    readonly property var calculation: calculatorMode ? Calculator.calculate(search.text.trim().replace(/^=/, "")) : ({ok: false, text: "", error: ""})
    function activateSelection() {
        if (!visible) return;
        if (calculatorMode) {
            if (calculation.ok) { Quickshell.clipboardText = calculation.text; visible = false; }
        } else launchApp(apps[selection]);
    }
    readonly property var actions: [
        {label: "Log out", icon: "󰍃", command: "logout", color: Theme.accent},
        {label: "Restart", icon: "󰜉", command: "restart", color: Theme.violet},
        {label: "Shut down", icon: "󰐥", command: "shutdown", color: Theme.warning}
    ]
    readonly property var apps: {
        if (calculatorMode) return [];
        let query = search.text.trim().toLowerCase();
        if (!query) return [];
        let favorites = ["foot", "firefox", "org.gnome.Nautilus", "steam"];
        return DesktopEntries.applications.values.filter(app => !app.noDisplay &&
            (!query || (app.name + " " + app.genericName + " " + app.keywords.join(" ")).toLowerCase().includes(query)))
            .sort((a,b) => {
                if (query) {
                    let aa = a.name.toLowerCase().startsWith(query), bb = b.name.toLowerCase().startsWith(query);
                    if (aa !== bb) return aa ? -1 : 1;
                } else {
                    let aa = favorites.indexOf(a.id.replace(/\.desktop$/, "")), bb = favorites.indexOf(b.id.replace(/\.desktop$/, ""));
                    if (aa !== bb) return (aa < 0 ? 999 : aa) - (bb < 0 ? 999 : bb);
                }
                return a.name.localeCompare(b.name);
            });
    }
    function show(which) {
        if (visible && mode === which) { visible = false; return; }
        screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) || Quickshell.screens[0];
        mode = which; error = ""; selection = 0; search.text = ""; visible = true;
        Qt.callLater(() => { if (mode === "apps") search.forceActiveFocus(); else card.forceActiveFocus(); });
    }
    function moveSelection(delta) {
        if (calculatorMode) return;
        let count = mode === "apps" ? apps.length : actions.length;
        if (!count) return;
        selection = (selection + delta + count) % count;
        if (mode === "apps") list.positionViewAtIndex(selection, ListView.Contain);
    }
    function launchApp(app) {
        if (!app || !visible) return;
        visible = false;
        if (app.runInTerminal) {
            let command = ["foot"];
            if (app.workingDirectory) command.push("--working-directory=" + app.workingDirectory);
            Quickshell.execDetached(command.concat(["-e"], app.command));
        } else app.execute();
    }
    function runAction(action) {
        if (!action || !visible || actionProcess.running) return;
        error = "";
        actionProcess.command = [Quickshell.env("HOME") + "/.config/hypr/scripts/session-action", action.command];
        actionProcess.running = true;
    }
    Process {
        id: actionProcess
        stderr: StdioCollector { onStreamFinished: launcher.error = text.trim() }
        onExited: code => { if (code === 0) launcher.visible = false; else if (!launcher.error) launcher.error = "Could not complete this action."; }
    }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onClicked: launcher.visible = false }
    Rectangle {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        // Reserve the full results height when positioning the search field.
        // Only the card's bottom edge moves as results appear or disappear.
        y: launcher.mode === "apps"
            ? Math.max(24, (launcher.height - Math.min(430, launcher.height - 48)) / 2)
            : (launcher.height - height) / 2
        width: Math.min(640, launcher.width - 40)
        height: Math.min(launcher.mode === "apps" ? (search.text.trim() === "" ? 104 : launcher.calculatorMode ? 250 : 430) : launcher.error ? 240 : 190, launcher.height - 48)
        color: Theme.panel
        border.color: Theme.border
        radius: 16
        focus: true
        Keys.onEscapePressed: launcher.visible = false
        Keys.onDownPressed: launcher.moveSelection(1)
        Keys.onUpPressed: launcher.moveSelection(-1)
        Keys.onLeftPressed: if (launcher.mode === "session") launcher.moveSelection(-1)
        Keys.onRightPressed: if (launcher.mode === "session") launcher.moveSelection(1)
        Keys.onReturnPressed: event => { if (event.isAutoRepeat) return; if (launcher.mode === "apps") launcher.activateSelection(); else launcher.runAction(launcher.actions[launcher.selection]); }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onClicked: card.forceActiveFocus() }
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 26
            spacing: 18
            Rectangle {
                visible: launcher.mode === "apps"
                Layout.fillWidth: true
                implicitHeight: 52
                radius: 10
                color: Theme.surface
                border.color: search.activeFocus ? Theme.accent : Theme.border
                Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; x: 16; anchors.verticalCenter: parent.verticalCenter; text: "󰍉"; color: Theme.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 20 }
                TextField {
                    renderType: TextInput.QtRendering
                    font.hintingPreference: Font.PreferNoHinting
                    id: search
                    anchors { fill: parent; leftMargin: 48; rightMargin: 12 }
                    color: Theme.text
                    font.family: Theme.font; font.pixelSize: 16
                    placeholderText: "Search apps or calculate…"
                    placeholderTextColor: Theme.muted
                    background: Item {}
                    selectionColor: Theme.selection
                    onTextChanged: launcher.selection = 0
                    Keys.onDownPressed: launcher.moveSelection(1)
                    Keys.onUpPressed: launcher.moveSelection(-1)
                    Keys.onReturnPressed: event => { event.accepted = true; if (!event.isAutoRepeat) launcher.activateSelection(); }
                    Keys.onEnterPressed: event => { event.accepted = true; if (!event.isAutoRepeat) launcher.activateSelection(); }
                    Keys.onEscapePressed: launcher.visible = false
                }
            }
            Rectangle {
                visible: launcher.calculatorMode
                Layout.fillWidth: true; Layout.fillHeight: true
                color: resultMouse.containsMouse && launcher.calculation.ok ? Theme.selection : Theme.surface
                radius: 10
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 18; spacing: 8
                    Text {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        text: launcher.calculation.ok ? launcher.calculation.text : launcher.calculation.error || "(24 + 8) / 2"
                        color: launcher.calculation.ok ? Theme.accent : Theme.muted
                        font.family: Theme.font; font.pixelSize: launcher.calculation.ok ? 32 : 16
                        minimumPixelSize: 16; fontSizeMode: Text.Fit; elide: Text.ElideRight
                        verticalAlignment: Text.AlignVCenter
                        renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
                    }
                    Text {
                        text: launcher.calculation.ok ? "Enter to copy" : "+  −  ×  ÷  ^  %  ·  sqrt()"
                        color: Theme.muted; font.family: Theme.font; font.pixelSize: 11
                        renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
                    }
                }
                MouseArea {
                    id: resultMouse; anchors.fill: parent; hoverEnabled: true
                    cursorShape: launcher.calculation.ok ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: launcher.activateSelection()
                }
            }
            ListView {
                id: list
                visible: launcher.mode === "apps" && !launcher.calculatorMode && search.text.trim() !== ""
                Layout.fillWidth: true; Layout.fillHeight: true
                model: launcher.apps
                spacing: 5
                clip: true
                ScrollBar.vertical: ScrollBar {}
                delegate: Rectangle {
                    id: appRow
                    required property var modelData
                    required property int index
                    width: list.width; height: 48; radius: 9
                    color: launcher.selection === index ? Theme.selection : appMouse.containsMouse ? Theme.surface : "transparent"
                    Rectangle { visible: launcher.selection === appRow.index; x: 0; y: 12; width: 3; height: 24; radius: 2; color: Theme.accent }
                    Image { id: appIcon; x: 15; anchors.verticalCenter: parent.verticalCenter; width: 32; height: 32; source: appRow.modelData.icon ? Quickshell.iconPath(appRow.modelData.icon, true) : ""; sourceSize: Qt.size(32,32) }
                    Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; visible: appIcon.status !== Image.Ready; x: 19; anchors.verticalCenter: parent.verticalCenter; text: "󰀻"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 23; color: Theme.muted }
                    Column {
                        x: 62; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 108; spacing: 3
                        Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; width: parent.width; text: appRow.modelData.name; color: Theme.text; font.family: Theme.font; font.pixelSize: 14; font.weight: Font.Medium; elide: Text.ElideRight }
                    }
                    Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; visible: launcher.selection === appRow.index; anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } text: "↵"; color: Theme.accent; font.pixelSize: 17 }
                    MouseArea { id: appMouse; anchors.fill: parent; hoverEnabled: true; onClicked: launcher.launchApp(appRow.modelData) }
                }
                Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; anchors.centerIn: parent; visible: launcher.apps.length === 0; text: "No matching applications"; color: Theme.muted; font.family: Theme.font; font.pixelSize: 14 }
            }
            RowLayout {
                visible: launcher.mode === "session"
                Layout.fillWidth: true; Layout.fillHeight: true
                spacing: 12
                Repeater {
                    model: launcher.actions
                    Rectangle {
                        id: actionCard
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true; Layout.fillHeight: true
                        radius: 12
                        color: launcher.selection === index || actionMouse.containsMouse ? Theme.selection : Theme.surface
                        border.color: launcher.selection === index ? modelData.color : Theme.border
                        Column {
                            anchors.centerIn: parent; spacing: 12
                            Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; anchors.horizontalCenter: parent.horizontalCenter; text: actionCard.modelData.icon; color: actionCard.modelData.color; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 30 }
                            Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; anchors.horizontalCenter: parent.horizontalCenter; text: actionCard.modelData.label; color: Theme.text; font.family: Theme.font; font.pixelSize: 16; font.weight: Font.DemiBold }
                        }
                        MouseArea { id: actionMouse; anchors.fill: parent; hoverEnabled: true; enabled: !actionProcess.running; onClicked: launcher.runAction(actionCard.modelData) }
                    }
                }
            }
            Text {
                visible: launcher.mode === "session" && launcher.error !== ""
                text: launcher.error; color: Theme.warning
                font.family: Theme.font; font.pixelSize: 12
                wrapMode: Text.Wrap; Layout.fillWidth: true
                renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
            }
        }
    }
}
