import QtQuick
Rectangle {
    id: button
    property string text: ""
    property bool accented: false
    signal clicked()
    implicitWidth: label.implicitWidth + 28
    implicitHeight: 32
    radius: 8
    color: accented ? Theme.selection : mouse.containsMouse ? Theme.surface : "transparent"
    opacity: enabled ? 1 : 0.5
    Text {
        id: label; anchors.centerIn: parent; text: button.text
        font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Medium
        color: button.accented ? Theme.accent : Theme.text
        renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
    }
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: button.clicked() }
}
