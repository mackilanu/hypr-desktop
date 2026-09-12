pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import ".."

Rectangle {
    id: module
    property int currentWorkspace: 1
    implicitWidth: buttons.implicitWidth + 4
    implicitHeight: 24
    radius: 7
    color: Theme.panel
    Row {
        id: buttons
        anchors.centerIn: parent
        spacing: 2
        Repeater {
            model: {
                let ids = [1, 2, 3, 4, 5];
                for (let ws of Hyprland.workspaces.values)
                    if (ws.id > 5 && !ids.includes(ws.id)) ids.push(ws.id);
                return ids.sort((a, b) => a - b);
            }
            Chip {
                required property var modelData
                readonly property bool active: module.currentWorkspace === modelData
                readonly property bool occupied: Hyprland.workspaces.values.some(w => w.id === modelData)
                implicitWidth: 24; implicitHeight: 20; radius: 5
                text: String(modelData)
                accented: active
                foreground: active ? Theme.accent : occupied ? Theme.text : Theme.dim
                hint: "Workspace " + modelData + " · Super + " + (modelData % 10)
                onClicked: Quickshell.execDetached(["hyprctl", "eval", "hl.dispatch(hl.dsp.focus({ workspace = " + Number(modelData) + " }))"])
            }
        }
    }
}
