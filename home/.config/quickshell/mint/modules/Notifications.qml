import QtQuick
import Quickshell
import Quickshell.Io
import ".."
Chip {
    id: module
    property bool paused: false
    icon: paused ? "󰂛" : "󰂚"
    foreground: paused ? Theme.muted : Theme.text
    hint: paused ? "Do Not Disturb on · Click to resume · Right click: history" : "Click: Do Not Disturb · Right click: history"
    onClicked: toggle.running = true
    onSecondaryClicked: Quickshell.execDetached(["dunstctl", "history-pop"])
    Process {
        id: status
        command: ["dunstctl", "is-paused"]
        running: true
        stdout: StdioCollector { onStreamFinished: module.paused = text.trim() === "true" }
    }
    Process { id: toggle; command: ["dunstctl", "set-paused", "toggle"]; onExited: status.running = true }
    Timer { interval: 3000; repeat: true; running: true; onTriggered: status.running = true }
}
