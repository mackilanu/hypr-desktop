pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: dock
    required property var modelData
    screen: modelData
    anchors.bottom: true
    implicitWidth: Math.min(screen.width - 24, appRow.width + 28)
    implicitHeight: 112
    color: "transparent"
    exclusiveZone: Settings.dockAutoHide ? 0 : 82
    WlrLayershell.namespace: "mint-dock"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    visible: Settings.showDock && !fullscreenHere
    readonly property bool fullscreenHere: ToplevelManager.toplevels.values.some(w => w.activated && w.fullscreen && w.screens.includes(dock.screen))
    property int hoverIndex: -1
    property bool revealed: !Settings.dockAutoHide
    readonly property bool expanded: !Settings.dockAutoHide || revealed || menu.visible
    readonly property int slot: Math.max(38, Math.min(64, (screen.width - 64) / Math.max(1, apps.length)))
    mask: Region { item: hitArea }
    IpcHandler {
        target: "dock-" + dock.screen.name
        function status(): string { return JSON.stringify(dock.apps.map(a => ({id:a.id, pinned:a.pinned, windows:a.windows.length, active:a.windows.some(w => w.activated)}))); }
        function focusApp(id: string): void { let app = dock.apps.find(a => a.id === id); if (app && app.windows.length) dock.activate(app, false); }
    }
    FileView { id: pinsFile; path: Qt.resolvedUrl("dock/pins.json"); watchChanges: true; blockLoading: true; onFileChanged: reload() }
    readonly property var pins: { try { return JSON.parse(pinsFile.text()); } catch(e) { return []; } }
    function entryFor(id) { return DesktopEntries.byId(id) || DesktopEntries.heuristicLookup(id); }
    readonly property var apps: {
        let result = pins.map(id => ({id: id, entry: entryFor(id), windows: [], pinned: true}));
        for (let w of ToplevelManager.toplevels.values) {
            if (w.parent) continue;
            let entry = entryFor(w.appId);
            let id = entry ? entry.id.replace(/\.desktop$/, "") : w.appId;
            let item = result.find(a => a.id.replace(/\.desktop$/, "").toLowerCase() === id.toLowerCase());
            if (!item) { item = {id: id, entry: entry, windows: [], pinned: false}; result.push(item); }
            item.windows.push(w);
        }
        return result;
    }
    function launch(app) {
        if (!app.entry) return;
        if (app.entry.runInTerminal) Quickshell.execDetached(["foot", "-e"].concat(app.entry.command));
        else app.entry.execute();
    }
    function activate(app, newWindow) {
        if (newWindow || !app.windows.length) launch(app);
        else {
            let current = app.windows.findIndex(w => w.activated);
            app.windows[(current + 1) % app.windows.length].activate();
        }
    }
    Timer { id: hideDelay; interval: 650; onTriggered: if (dock.hoverIndex < 0 && !menu.visible) dock.revealed = false }
    Item {
        id: hitArea
        width: parent.width; height: dock.expanded ? 100 : 5
        anchors.bottom: parent.bottom
        HoverHandler { onHoveredChanged: { if (hovered) { hideDelay.stop(); dock.revealed = true; } else hideDelay.restart(); } }
    }
    Rectangle {
        id: glass
        anchors.horizontalCenter: parent.horizontalCenter
        y: dock.expanded ? dock.height - height - 10 : dock.height + 4
        width: parent.width; height: 72; radius: 20
        color: Qt.alpha(Theme.panel, 0.90)
        border.color: Qt.alpha(Theme.text, 0.19); border.width: 1
        Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Rectangle { anchors { left: parent.left; right: parent.right; top: parent.top; margins: 1 } height: 30; radius: 19; color: Qt.alpha(Theme.text, 0.025) }
    }
    Row {
        id: appRow
        anchors.horizontalCenter: glass.horizontalCenter
        y: glass.y - 16
        height: 86
        Repeater {
            model: dock.apps
            delegate: Item {
                id: tile
                required property var modelData
                required property int index
                readonly property bool divider: !modelData.pinned && index > 0 && dock.apps[index - 1].pinned
                width: dock.slot + (divider ? 14 : 0); height: 86
                readonly property string label: modelData.entry?.name || modelData.windows[0]?.title || modelData.id
                readonly property bool active: modelData.windows.some(w => w.activated)
                readonly property real magnify: dock.hoverIndex < 0 ? 1 : Math.abs(index - dock.hoverIndex) === 0 ? 1.30 : Math.abs(index - dock.hoverIndex) === 1 ? 1.12 : 1
                Rectangle { visible: tile.divider; x: 5; y: 32; width: 1; height: 36; color: Qt.alpha(Theme.text, 0.16) }
                Item {
                    id: button
                    x: tile.divider ? 14 : 0; width: dock.slot; height: parent.height
                    Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 29; width: dock.slot - 8; height: 48; radius: 12; color: Qt.alpha(Theme.text, tile.active ? 0.08 : 0) }
                    Image {
                        id: appIcon
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 72 - height - bounce
                        property real bounce: 0
                        width: Math.min(48, dock.slot - 10) * tile.magnify; height: width
                        source: tile.modelData.id === "quickshell-system-settings" ? Qt.resolvedUrl("dock/settings.svg") : (Quickshell.iconPath(tile.modelData.entry?.icon || tile.modelData.id, true) || "file:///usr/share/icons/Adwaita/scalable/mimetypes/application-x-executable.svg")
                        sourceSize.width: 128; sourceSize.height: 128
                        fillMode: Image.PreserveAspectFit
                        Behavior on width { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                        SequentialAnimation { id: bounceAnimation; NumberAnimation { target: appIcon; property: "bounce"; to: 12; duration: 130; easing.type: Easing.OutQuad } NumberAnimation { target: appIcon; property: "bounce"; to: 0; duration: 200; easing.type: Easing.OutBounce } }
                    }
                    Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 79; width: 4; height: 4; radius: 2; visible: tile.modelData.windows.length > 0; color: tile.active ? Theme.accent : Theme.text }
                    MouseArea {
                        id: mouse
                        anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        onEntered: { dock.hoverIndex = tile.index; dock.revealed = true; hideDelay.stop(); }
                        onExited: { if (dock.hoverIndex === tile.index) dock.hoverIndex = -1; hideDelay.restart(); }
                        onClicked: event => {
                            if (event.button === Qt.RightButton) { menu.app = tile.modelData; menu.target = button; menu.visible = true; }
                            else { dock.activate(tile.modelData, event.button === Qt.MiddleButton || !!(event.modifiers & Qt.ShiftModifier)); bounceAnimation.restart(); }
                        }
                        onWheel: event => { if (tile.modelData.windows.length) dock.activate(tile.modelData, false); event.accepted = true; }
                    }
                    PopupWindow {
                        visible: mouse.containsMouse && !menu.visible
                        anchor.item: button; anchor.rect.y: -10; anchor.rect.x: button.width / 2
                        anchor.edges: Edges.Top; anchor.gravity: Edges.Top
                        anchor.adjustment: PopupAdjustment.SlideX
                        implicitWidth: Math.min(300, tipText.implicitWidth + 24); implicitHeight: 32; color: "transparent"
                        Rectangle { anchors.fill: parent; radius: 8; color: Theme.surface; border.color: Theme.border }
                        Text { id: tipText; anchors.centerIn: parent; width: Math.min(276, implicitWidth); text: tile.label; textFormat: Text.PlainText; elide: Text.ElideRight; color: Theme.text; font.family: Theme.font; font.pixelSize: 12; renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality }
                    }
                }
            }
        }
    }
    PopupWindow {
        id: menu
        property var app: null
        property Item target: glass
        visible: false; grabFocus: true
        anchor.item: target; anchor.rect.y: -10; anchor.rect.x: target.width / 2
        anchor.edges: Edges.Top; anchor.gravity: Edges.Top
        anchor.adjustment: PopupAdjustment.SlideX | PopupAdjustment.FlipY
        implicitWidth: 270; implicitHeight: Math.min(460, menuList.contentHeight + 16); color: "transparent"
        onVisibleChanged: { if (visible) { menuList.currentIndex = 0; menuList.forceActiveFocus(); } else { app = null; hideDelay.restart(); } }
        readonly property var actions: {
            if (!app) return [];
            let a = app.windows.map(w => ({label: w.title || app.id, run: () => w.activate()}));
            if (app.entry) {
                a.push({label: app.windows.length ? "Open new window" : "Open", run: () => dock.launch(app)});
                a.push({label: app.pinned ? "Remove from Dock" : "Keep in Dock", run: () => Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/dock-pin", app.pinned ? "remove" : "add", app.id])});
            }
            if (app.pinned) {
                for (let direction of ["left", "right"]) a.push({label: "Move " + direction, run: () => Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/dock-pin", direction, app.id])});
            }
            if (app.windows.length) a.push({label: "Close " + (app.windows.length > 1 ? "all windows" : "window"), run: () => app.windows.forEach(w => w.close())});
            return a;
        }
        function invoke(i) { let a = actions[i]; if (a) a.run(); visible = false; }
        Rectangle { anchors.fill: parent; radius: 12; color: Theme.panel; border.color: Theme.border }
        ListView {
            id: menuList; anchors.fill: parent; anchors.margins: 8; clip: true; model: menu.actions
            Keys.onEscapePressed: menu.visible = false
            Keys.onReturnPressed: menu.invoke(currentIndex)
            delegate: Rectangle {
                id: menuRow
                required property var modelData
                required property int index
                width: menuList.width; height: 36; radius: 6
                color: menuMouse.containsMouse || menuList.currentIndex === index ? Theme.selection : "transparent"
                Text { anchors { left: parent.left; right: parent.right; margins: 10; verticalCenter: parent.verticalCenter } text: menuRow.modelData.label; textFormat: Text.PlainText; elide: Text.ElideRight; color: Theme.text; font.family: Theme.font; font.pixelSize: 12; renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality }
                MouseArea { id: menuMouse; anchors.fill: parent; hoverEnabled: true; onClicked: menu.invoke(menuRow.index) }
            }
        }
    }
}
