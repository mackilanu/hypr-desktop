import QtQuick
import Quickshell
PopupWindow {
    id: popup
    grabFocus: true
    onClosed: popup.dismissed()
    required property var barWindow
    property int panelHeight: 320
    property bool centered: false
    signal dismissed()
    default property alias contents: body.data
    anchor.window: barWindow
    anchor.rect.x: centered ? (barWindow.width - width) / 2 : Math.max(8, barWindow.width - width - 8)
    anchor.rect.y: barWindow.height + 6
    implicitWidth: Math.min(380, barWindow.width - 16)
    implicitHeight: panelHeight
    color: "transparent"
    onVisibleChanged: if (visible) body.forceActiveFocus()
    Rectangle {
        anchors.fill: parent
        color: Theme.panel
        border.color: Theme.border
        radius: 14
        FocusScope {
            id: body
            anchors.fill: parent
            anchors.margins: 20
            focus: true
            Keys.onEscapePressed: popup.dismissed()
        }
    }
}
