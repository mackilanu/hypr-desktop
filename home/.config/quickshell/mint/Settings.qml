pragma Singleton
import QtQuick
import Quickshell.Io
QtObject {
    // Logical pixels. At 125% scaling, 32px uses 40 physical pixels.
    property int barHeight: 32
    property bool showWorkspaces: true
    property bool showWindowTitle: false
    property bool showClock: true
    property bool showTray: true
    property bool showNetwork: true
    property bool showVolume: true
    property bool showNotifications: true
    property bool showBattery: true
    property bool showPower: false
    readonly property FileView dockPreferences: FileView {
        path: Qt.resolvedUrl("dock/preferences.json")
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
    }
    readonly property bool showDock: {
        try { return JSON.parse(dockPreferences.text()).enabled !== false; }
        catch (e) { return true; }
    }
    property bool dockAutoHide: false
}
