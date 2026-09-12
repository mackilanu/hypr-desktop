import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pipewire

PanelWindow {
    id: osd
    visible: false
    property bool suppressed: false
    property bool ready: false
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink?.audio?.volume || 0
    readonly property bool muted: sink?.audio?.muted || false
    anchors.bottom: true
    margins.bottom: 72
    implicitWidth: 252
    implicitHeight: 56
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "volume-osd"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}

    function show() {
        if (suppressed || !sink?.audio) return;
        screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) || Quickshell.screens[0];
        visible = true;
        hideTimer.restart();
    }
    onSuppressedChanged: if (suppressed) visible = false
    // Avoid showing a phantom volume change during login or config reload.
    onSinkChanged: { ready = false; settle.restart(); }
    onVolumeChanged: if (ready) show()
    onMutedChanged: if (ready) show()
    Timer { id: settle; interval: 500; running: true; onTriggered: osd.ready = true }
    Timer { id: hideTimer; interval: 1600; onTriggered: osd.visible = false }
    PwObjectTracker { objects: osd.sink ? [osd.sink] : [] }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: Theme.panel
        border.color: Theme.border
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 18; anchors.rightMargin: 18
            spacing: 14
            Text {
                text: osd.muted ? "󰝟" : "󰕾"
                color: osd.muted ? Theme.muted : Theme.accent
                font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 19
                renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
                Layout.preferredWidth: 22
                horizontalAlignment: Text.AlignHCenter
            }
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 5; radius: 3; color: Theme.surface
                Rectangle {
                    height: parent.height
                    width: Math.min(1, Math.max(0, osd.volume)) * parent.width
                    radius: 3; color: osd.muted ? Theme.dim : Theme.accent
                }
            }
            Text {
                text: osd.muted ? "Muted" : Math.round(osd.volume * 100) + "%"
                Layout.preferredWidth: 42
                horizontalAlignment: Text.AlignRight
                color: Theme.text; font.family: Theme.font; font.pixelSize: 12
                renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
            }
        }
    }
}
