//@ pragma UseQApplication
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.UPower
import "modules" as Modules

ShellRoot {
    id: root
    property string openPanel: ""
    property string panelScreen: ""
    function toggle(panel, screenName) {
        if (openPanel === panel && panelScreen === screenName) openPanel = "";
        else { panelScreen = screenName; openPanel = panel; }
    }
    Osd { id: volumeOsd; suppressed: root.openPanel === "volume" }
    ClipboardHistory { id: clipboardPicker }
    Process {
        command: ["wl-paste", "--type", "text", "--watch", Quickshell.env("HOME") + "/.local/bin/clipboard-history", "store", "text/plain;charset=utf-8"]
        running: true
    }
    Process {
        command: ["wl-paste", "--type", "image/png", "--watch", Quickshell.env("HOME") + "/.local/bin/clipboard-history", "store", "image/png"]
        running: true
    }
    Launcher { id: launcher }
    ThemePicker { id: appearance }
    SystemSettings { id: systemSettings; onAppearanceRequested: { root.openPanel = ""; launcher.visible = false; appearance.show(); } }
    Variants { model: Quickshell.screens; Background {} }
    Variants { model: Quickshell.screens; Dock {} }
    IpcHandler {
        target: "bar"
        function clipboard(): void { root.openPanel = ""; launcher.visible = false; appearance.visible = false; systemSettings.visible = false; clipboardPicker.show(); }
        function settings(): void { clipboardPicker.visible = false; root.openPanel = ""; launcher.visible = false; appearance.visible = false; systemSettings.show(); }
        function osd(): void { volumeOsd.show(); }
        function palette(): string { return JSON.stringify({background: Theme.background.toString(), accent: Theme.accent.toString(), panel: Theme.panel.toString()}); }
        function themes(): void { clipboardPicker.visible = false; systemSettings.visible = false; root.openPanel = ""; launcher.visible = false; appearance.show(); }
        function apps(): void { clipboardPicker.visible = false; systemSettings.visible = false; root.openPanel = ""; appearance.visible = false; launcher.show("apps"); }
        function session(): void { clipboardPicker.visible = false; systemSettings.visible = false; root.openPanel = ""; appearance.visible = false; launcher.show("session"); }
        function volume(): void { root.toggle("volume", Hyprland.focusedMonitor?.name || Quickshell.screens[0].name); }
        function calendar(): void { root.toggle("calendar", Hyprland.focusedMonitor?.name || Quickshell.screens[0].name); }
        function network(): void { root.toggle("network", Hyprland.focusedMonitor?.name || Quickshell.screens[0].name); }
        function close(): void { clipboardPicker.visible = false; systemSettings.visible = false; root.openPanel = ""; launcher.visible = false; appearance.visible = false; }
    }
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: bar
            required property var modelData
            screen: modelData
            anchors { top: true; left: true; right: true }
            implicitHeight: Settings.barHeight
            color: Theme.background
            WlrLayershell.namespace: "mint-bar"
            property var monitor: Hyprland.monitorFor(screen)
            RowLayout {
                id: left
                anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                spacing: 10
                Chip { icon: "󰣇"; foreground: Theme.accent; hint: "Applications · Super + Space"; onClicked: { root.openPanel = ""; systemSettings.visible = false; launcher.show("apps"); } onSecondaryClicked: { root.openPanel = ""; launcher.visible = false; appearance.visible = false; systemSettings.show(); } }
                Modules.Workspaces { visible: Settings.showWorkspaces; currentWorkspace: bar.monitor?.activeWorkspace?.id ?? 1 }
                Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting;
                    visible: Settings.showWindowTitle && bar.width > 1200
                    Layout.preferredWidth: Math.max(0, Math.min(260, bar.width / 2 - 440))
                    elide: Text.ElideRight
                    text: Hyprland.activeToplevel?.title || "Desktop"
                    color: Theme.muted; font.family: Theme.font; font.pixelSize: 11
                }
            }
            Modules.Clock {
                anchors.centerIn: parent
                visible: Settings.showClock && bar.width > 700
                barWindow: bar
                expanded: root.openPanel === "calendar" && root.panelScreen === bar.screen.name
                onToggleRequested: root.toggle("calendar", bar.screen.name)
                onCloseRequested: if (root.panelScreen === bar.screen.name) root.openPanel = ""
            }
            RowLayout {
                anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                spacing: 2
                Modules.Tray { id: statusTray; visible: Settings.showTray && itemCount > 0; barWindow: bar }
                Item {
                    visible: statusTray.visible
                    Layout.preferredWidth: 12; Layout.preferredHeight: 24
                    Rectangle { anchors.centerIn: parent; width: 1; height: 12; color: Theme.border }
                }
                Modules.Network {
                    visible: Settings.showNetwork && bar.width > 800
                    barWindow: bar
                    expanded: root.openPanel === "network" && root.panelScreen === bar.screen.name
                    onToggleRequested: root.toggle("network", bar.screen.name)
                    onCloseRequested: if (root.panelScreen === bar.screen.name) root.openPanel = ""
                }
                Modules.Volume {
                    visible: Settings.showVolume
                    barWindow: bar
                    expanded: root.openPanel === "volume" && root.panelScreen === bar.screen.name
                    onToggleRequested: root.toggle("volume", bar.screen.name)
                    onCloseRequested: if (root.panelScreen === bar.screen.name) root.openPanel = ""
                }
                Modules.Notifications { visible: Settings.showNotifications }
                Chip {
                    visible: Settings.showBattery && UPower.displayDevice.isLaptopBattery && UPower.displayDevice.isPresent
                    icon: "󰁹"
                    text: Math.round(UPower.displayDevice.percentage * 100) + "%"
                    foreground: UPower.displayDevice.percentage < .2 ? Theme.warning : Theme.text
                    hint: "Battery"
                }
                Chip { visible: Settings.showPower; icon: "󰐥"; hint: "Session · Super + Esc"; onClicked: { root.openPanel = ""; systemSettings.visible = false; launcher.show("session"); } }
            }
        }
    }
}
