pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
QtObject {
    id: theme
    readonly property FileView paletteFile: FileView {
        path: Quickshell.env("HOME") + "/.config/quickshell/mint/palette.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
    }
    readonly property var palette: JSON.parse(paletteFile.text())
    readonly property color background: palette.background
    readonly property color panel: palette.panel
    readonly property color surface: palette.surface
    readonly property color border: palette.border
    readonly property color text: palette.text
    readonly property color muted: palette.muted
    readonly property color accent: palette.accent
    readonly property color violet: palette.violet
    readonly property color selection: palette.selection
    readonly property color dim: palette.dim
    readonly property color warning: palette.warning
    readonly property color desktop: palette.desktop
    readonly property color terminal: palette.terminal
    readonly property string font: palette.font
    readonly property string wallpaper: palette.wallpaper
}
