pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import ".."
Chip {
    id: module
    required property var barWindow
    property bool expanded: false
    signal toggleRequested()
    signal closeRequested()
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var outputs: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) || Mpris.players.values[0] || null
    readonly property string volumeText: sink?.audio ? Math.round(sink.audio.volume * 100) + "%" : "—"
    readonly property bool muted: !sink?.audio || sink.audio.muted
    implicitWidth: 28
    foreground: expanded ? Theme.accent : muted ? Theme.dim : Theme.text
    // A balanced vector speaker replaces the wide glyph/percentage pair.
    Canvas {
        id: speaker
        anchors.centerIn: parent
        width: 18; height: 18
        property color ink: module.foreground
        property bool muted: module.muted
        property real level: module.sink?.audio?.volume || 0
        onInkChanged: requestPaint()
        onMutedChanged: requestPaint()
        onLevelChanged: requestPaint()
        onPaint: {
            const c = getContext("2d"); c.reset();
            c.strokeStyle = ink; c.lineWidth = 1.5; c.lineCap = "round"; c.lineJoin = "round";
            c.beginPath(); c.moveTo(2,7); c.lineTo(5,7); c.lineTo(9,3.5);
            c.lineTo(9,14.5); c.lineTo(5,11); c.lineTo(2,11); c.closePath(); c.stroke();
            c.beginPath();
            if (muted) { c.moveTo(12,7); c.lineTo(16,11); c.moveTo(16,7); c.lineTo(12,11); }
            else {
                c.moveTo(12,6.5); c.quadraticCurveTo(14,9,12,11.5);
                if (level > .5) { c.moveTo(14.5,4.5); c.quadraticCurveTo(18,9,14.5,13.5); }
            }
            c.stroke();
        }
    }
    accented: expanded
    hint: (muted ? "Muted" : "Volume " + volumeText) + " · Scroll to adjust · Right click to mute"
    onClicked: toggleRequested()
    onSecondaryClicked: if (sink?.audio) sink.audio.muted = !sink.audio.muted
    onScrolled: delta => { if (sink?.audio) sink.audio.volume = Math.max(0, Math.min(1, sink.audio.volume + (delta > 0 ? .05 : -.05))); }
    PwObjectTracker { objects: [module.sink, module.source].filter(n => n !== null) }
    PanelPopup {
        barWindow: module.barWindow
        visible: module.expanded
        panelHeight: 600
        onDismissed: module.closeRequested()
        ColumnLayout {
            anchors.fill: parent
            spacing: 12
            PanelHeader { Layout.fillWidth: true; title: "Sound"; subtitle: "Your audio, in one place"; icon: "󰕾"; onClosed: module.closeRequested() }
            Rectangle {
                Layout.fillWidth: true; implicitHeight: 116; radius: 12; color: Theme.surface
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 16; spacing: 7
                    RowLayout {
                        SectionLabel { text: "OUTPUT VOLUME"; Layout.fillWidth: true }
                        Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; text: module.volumeText; color: Theme.accent; font.family: Theme.font; font.pixelSize: 24; font.weight: Font.Medium }
                    }
                    Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; text: module.sink?.nickname || module.sink?.description || "No output connected"; Layout.fillWidth: true; elide: Text.ElideRight; color: Theme.text; font.family: Theme.font; font.pixelSize: 12 }
                    RowLayout {
                        Chip { icon: module.sink?.audio?.muted ? "󰝟" : "󰕾"; hint: "Mute output"; enabled: !!module.sink?.audio; onClicked: module.sink.audio.muted = !module.sink.audio.muted }
                        VolumeSlider { Layout.fillWidth: true; enabled: !!module.sink?.audio; value: module.sink?.audio?.volume ?? 0; onMoved: if (module.sink?.audio) module.sink.audio.volume = value }
                    }
                }
            }
            SectionLabel { text: "PLAY SOUND THROUGH" }
            ListView {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(112, Math.max(40, count * 38))
                model: module.outputs; spacing: 4; clip: true
                ScrollBar.vertical: ScrollBar {}
                delegate: Rectangle {
                    id: output
                    required property var modelData
                    width: ListView.view.width; height: 34; radius: 7
                    color: module.sink === modelData ? Theme.selection : deviceMouse.containsMouse ? Theme.surface : "transparent"
                    Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; x: 12; anchors.verticalCenter: parent.verticalCenter; text: module.sink === output.modelData ? "✓" : "○"; color: module.sink === output.modelData ? Theme.accent : Theme.dim; font.pixelSize: 14 }
                    Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; anchors { left: parent.left; leftMargin: 36; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter } text: output.modelData.description; elide: Text.ElideRight; color: Theme.text; font.family: Theme.font; font.pixelSize: 12 }
                    MouseArea { id: deviceMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Pipewire.preferredDefaultAudioSink = output.modelData }
                    HoverTip { target: output; text: output.modelData.description; hovered: deviceMouse.containsMouse }
                }
            }
            Rectangle {
                Layout.fillWidth: true; implicitHeight: 78; radius: 12; color: Theme.surface
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 14; spacing: 5
                    SectionLabel { text: module.source?.audio?.muted ? "MICROPHONE · MUTED" : "MICROPHONE" }
                    RowLayout {
                        Chip { icon: module.source?.audio?.muted ? "󰍭" : "󰍬"; enabled: !!module.source?.audio; hint: "Mute microphone"; onClicked: module.source.audio.muted = !module.source.audio.muted }
                        VolumeSlider { Layout.fillWidth: true; enabled: !!module.source?.audio; value: module.source?.audio?.volume ?? 0; onMoved: if (module.source?.audio) module.source.audio.volume = value }
                    }
                }
            }
            Rectangle {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumHeight: 108; radius: 12; color: Theme.surface
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 14; spacing: 5
                    SectionLabel { text: "NOW PLAYING" }
                    Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; text: module.player?.trackTitle || "Nothing playing"; Layout.fillWidth: true; elide: Text.ElideRight; color: Theme.text; font.family: Theme.font; font.pixelSize: 14; font.weight: Font.Medium }
                    Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; text: module.player?.trackArtist || "Start music in your favorite player"; Layout.fillWidth: true; elide: Text.ElideRight; color: Theme.muted; font.family: Theme.font; font.pixelSize: 11 }
                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        Chip { icon: "󰒮"; hint: "Previous"; enabled: module.player?.canGoPrevious ?? false; onClicked: module.player.previous() }
                        Chip { icon: module.player?.isPlaying ? "󰏤" : "󰐊"; implicitWidth: 54; implicitHeight: 30; hint: "Play / pause"; accented: true; enabled: module.player?.canTogglePlaying ?? false; onClicked: module.player.togglePlaying() }
                        Chip { icon: "󰒭"; hint: "Next"; enabled: module.player?.canGoNext ?? false; onClicked: module.player.next() }
                    }
                }
            }
        }
    }
}
