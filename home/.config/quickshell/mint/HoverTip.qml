import QtQuick
import Quickshell
PopupWindow {
    id: tip
    required property Item target
    property string text: ""
    property bool hovered: false
    property bool ready: false
    visible: hovered && ready && text.length > 0 && target.visible
    onHoveredChanged: {
        ready = false;
        if (hovered) delay.restart(); else delay.stop();
    }
    Timer { id: delay; interval: 500; onTriggered: tip.ready = true }
    anchor.item: target
    anchor.rect.x: target.width / 2
    anchor.rect.y: target.height + 8
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.adjustment: PopupAdjustment.SlideX | PopupAdjustment.FlipY
    implicitWidth: Math.min(320, Math.max(60, measure.implicitWidth + 24))
    implicitHeight: label.implicitHeight + 18
    color: "transparent"
    Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; id: measure; visible: false; text: tip.text; font.family: Theme.font; font.pixelSize: 12; textFormat: Text.PlainText }
    Rectangle {
        anchors.fill: parent
        color: Theme.surface
        border.color: Theme.border
        radius: 6
        Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting;
            id: label
            x: 12; y: 9
            width: tip.width - 24
            text: tip.text
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: 12
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
        }
    }
}
