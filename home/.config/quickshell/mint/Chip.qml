import QtQuick
import QtQuick.Controls
Rectangle {
    id: chip
    property string text: ""
    property string icon: ""
    property string hint: ""
    property real labelWidth: 0
    property color foreground: Theme.text
    property bool accented: false
    signal clicked()
    signal secondaryClicked()
    signal scrolled(real delta)
    implicitWidth: Math.max(28, content.implicitWidth + (chip.text ? 16 : 12))
    implicitHeight: 24
    radius: 6
    color: accented ? Theme.selection : mouse.containsMouse ? Theme.surface : "transparent"
    opacity: enabled ? 1 : 0.4
    Behavior on color { ColorAnimation { duration: 120 } }
    Row {
        id: content
        anchors.centerIn: parent
        height: parent.height
        spacing: 6
        Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting;
            visible: chip.icon !== ""
            width: 16; height: content.height
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: chip.icon; color: chip.foreground
            font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 13
        }
        Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting;
            visible: chip.text !== ""
            width: Math.max(implicitWidth, chip.labelWidth)
            height: content.height
            horizontalAlignment: chip.labelWidth > 0 ? Text.AlignRight : Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: chip.text; color: chip.foreground
            font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Medium
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => { if (event.button === Qt.RightButton) chip.secondaryClicked(); else chip.clicked(); }
        onWheel: event => { if (event.angleDelta.y !== 0) chip.scrolled(event.angleDelta.y); }
    }
    HoverTip { target: chip; hovered: mouse.containsMouse && !mouse.pressed; text: chip.hint }
}
