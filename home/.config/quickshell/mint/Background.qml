import QtQuick
import Quickshell
import Quickshell.Wayland
PanelWindow {
    required property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "desktop-background"
    color: Theme.desktop
    mask: Region {}
    Image { anchors.fill: parent; source: Theme.wallpaper; fillMode: Image.PreserveAspectCrop; asynchronous: true; visible: status === Image.Ready }
}
