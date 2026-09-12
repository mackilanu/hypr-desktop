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
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "theme-picker"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    color: "#99090a10"
    property var themes: []
    property string selected: ""
    property string wallpaper: ""
    property string message: ""
    readonly property var chosen: themes.find(t => t.id === selected) || null
    readonly property var backgrounds: [{name: "Solid color", path: "", url: ""}].concat(chosen?.wallpapers || [])
    function show() {
        if (visible) { visible = false; return; }
        screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) || Quickshell.screens[0];
        message = ""; scan.running = true; visible = true; Qt.callLater(() => card.forceActiveFocus());
    }
    Process {
        id: scan
        command: [Quickshell.env("HOME") + "/.local/bin/desktop-theme", "catalog"]
        stdout: StdioCollector { onStreamFinished: { try { let data = JSON.parse(text); picker.themes = data.themes; picker.selected = data.current.theme || data.themes[0]?.id || ""; picker.wallpaper = data.current.wallpaper || ""; } catch(e) { picker.message = "Could not read theme directory."; } } }
    }
    Process {
        id: apply
        stdout: StdioCollector { onStreamFinished: picker.message = text.trim() }
        stderr: StdioCollector { onStreamFinished: { if (text.trim()) picker.message = text.trim(); } }
    }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onClicked: picker.visible = false }
    Rectangle {
        id: card
        width: Math.min(760, picker.width - 40); height: Math.min(580, picker.height - 48)
        anchors.centerIn: parent
        color: Theme.panel; radius: 16; border.color: Theme.border
        focus: true
        Keys.onEscapePressed: picker.visible = false
        MouseArea { anchors.fill: parent; onClicked: card.forceActiveFocus() }
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 26; spacing: 18
            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 6
                    Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; text: "MAKE IT YOURS"; color: Theme.violet; font.family: Theme.font; font.pixelSize: 10; font.letterSpacing: 2 }
                    Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; text: "Appearance"; color: Theme.text; font.family: Theme.font; font.pixelSize: 26; font.weight: Font.DemiBold }
                }
                Item { Layout.fillWidth: true }
                Chip { icon: "󰅖"; hint: "Close"; onClicked: picker.visible = false }
            }
            Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; text: "COLOR SCHEME"; color: Theme.muted; font.family: Theme.font; font.pixelSize: 10; font.letterSpacing: 1.4 }
            ListView {
                Layout.fillWidth: true; Layout.preferredHeight: 64
                orientation: ListView.Horizontal; spacing: 10; clip: true
                model: picker.themes
                delegate: Rectangle {
                    id: themeCard
                    required property var modelData
                    width: 180; height: 60; radius: 9
                    color: modelData.colors.panel
                    border.color: picker.selected === modelData.id ? Theme.accent : Theme.border
                    Column {
                        anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } spacing: 8
                        Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; text: themeCard.modelData.name; color: themeCard.modelData.colors.text; font.family: Theme.font; font.pixelSize: 13 }
                        Row { spacing: 5; Repeater { model: [themeCard.modelData.colors.accent,themeCard.modelData.colors.violet,themeCard.modelData.colors.warning]; Rectangle { required property string modelData; width: 18; height: 4; radius: 2; color: modelData } } }
                    }
                    MouseArea { anchors.fill: parent; onClicked: { picker.selected = themeCard.modelData.id; picker.wallpaper = ""; } }
                }
            }
            Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; text: "BACKGROUND"; color: Theme.muted; font.family: Theme.font; font.pixelSize: 10; font.letterSpacing: 1.4 }
            GridView {
                id: grid
                Layout.fillWidth: true; Layout.fillHeight: true
                cellWidth: width / 3; cellHeight: 138; clip: true
                model: picker.backgrounds
                ScrollBar.vertical: ScrollBar {}
                delegate: Item {
                    id: tile
                    required property var modelData
                    width: grid.cellWidth; height: grid.cellHeight
                    Rectangle {
                        anchors { fill: parent; rightMargin: 10; bottomMargin: 12 }
                        color: picker.chosen?.colors.desktop || Theme.desktop
                        radius: 8; clip: true
                        Image { anchors.fill: parent; source: tile.modelData.url; fillMode: Image.PreserveAspectCrop; asynchronous: true }
                        Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 30; color: Qt.rgba(Theme.panel.r, Theme.panel.g, Theme.panel.b, 0.9); Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; anchors { fill: parent; leftMargin: 10; rightMargin: 10 } verticalAlignment: Text.AlignVCenter; text: tile.modelData.name; elide: Text.ElideRight; color: Theme.text; font.family: Theme.font; font.pixelSize: 11 } }
                        Rectangle { anchors.fill: parent; color: "transparent"; radius: 8; border.width: picker.wallpaper === tile.modelData.path ? 2 : 1; border.color: picker.wallpaper === tile.modelData.path ? Theme.accent : Theme.border }
                        MouseArea { anchors.fill: parent; onClicked: picker.wallpaper = tile.modelData.path }
                    }
                }
            }
            Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; visible: picker.message !== ""; text: picker.message; color: Theme.muted; font.family: Theme.font; font.pixelSize: 12; Layout.fillWidth: true; wrapMode: Text.Wrap }
            RowLayout {
                Layout.fillWidth: true
                Chip { text: "Open theme folder"; onClicked: Quickshell.execDetached(["nautilus", Quickshell.env("HOME") + "/.config/desktop-themes"]) }
                Item { Layout.fillWidth: true }
                Chip { text: apply.running ? "Applying…" : "Apply appearance"; implicitHeight: 40; accented: true; enabled: !!picker.chosen && !apply.running; onClicked: { apply.command = [Quickshell.env("HOME") + "/.local/bin/desktop-theme", "apply", picker.selected, "--wallpaper", picker.wallpaper]; apply.running = true; } }
            }
        }
    }
}
