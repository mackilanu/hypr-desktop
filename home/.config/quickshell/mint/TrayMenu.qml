pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
PopupWindow {
    id: popup
    grabFocus: true
    required property Item target
    property var menuHandle: null
    property var path: []
    function open(handle) { path = []; menuHandle = handle; visible = true; }
    function activate(entry) {
        if (!entry || entry.isSeparator || !entry.enabled) return;
        if (entry.hasChildren) { path = path.concat([entry]); entries.currentIndex = -1; }
        else { entry.triggered(); visible = false; }
    }
    function back() { if (path.length) path = path.slice(0, -1); else visible = false; }
    function step(direction) {
        let items = opener.children.values;
        for (let i = 1; i <= items.length; i++) {
            let index = (entries.currentIndex + direction * i + items.length * 2) % items.length;
            if (!items[index].isSeparator && items[index].enabled) { entries.currentIndex = index; entries.positionViewAtIndex(index, ListView.Contain); return; }
        }
    }
    anchor.item: target
    anchor.rect.y: target.height + 8
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.adjustment: PopupAdjustment.SlideX | PopupAdjustment.FlipY
    implicitWidth: 300
    implicitHeight: Math.min(520, Math.max(48, entries.contentHeight + 16 + (path.length ? 32 : 0)))
    color: "transparent"
    onVisibleChanged: {
        if (visible) { content.forceActiveFocus(); entries.currentIndex = -1; }
        else { path = []; menuHandle = null; }
    }
    // Retain ancestors so dynamic submenu handles remain alive.
    QsMenuOpener { menu: popup.menuHandle }
    Instantiator { model: popup.path; QsMenuOpener { required property var modelData; menu: modelData } }
    QsMenuOpener { id: opener; menu: popup.path.length ? popup.path[popup.path.length - 1] : popup.menuHandle }
    Rectangle {
        anchors.fill: parent
        color: Theme.panel; border.color: Theme.border; radius: 12
        FocusScope {
            id: content
            anchors.fill: parent; anchors.margins: 10
            focus: true
            Keys.onEscapePressed: popup.visible = false
            Keys.onUpPressed: popup.step(-1)
            Keys.onDownPressed: popup.step(1)
            Keys.onLeftPressed: popup.back()
            Keys.onRightPressed: { let e = opener.children.values[entries.currentIndex]; if (e?.hasChildren) popup.activate(e); }
            Keys.onReturnPressed: popup.activate(opener.children.values[entries.currentIndex])
            Chip { id: back; visible: popup.path.length > 0; icon: "󰅁"; text: "Back"; onClicked: popup.back() }
            ListView {
                id: entries
                anchors { top: parent.top; topMargin: popup.path.length ? 32 : 0; left: parent.left; right: parent.right; bottom: parent.bottom }
                clip: true
                model: opener.children
                spacing: 0
                ScrollBar.vertical: ScrollBar {}
                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    width: entries.width
                    height: modelData.isSeparator ? 13 : 36
                    radius: 5
                    color: entries.currentIndex === index && modelData.enabled && !modelData.isSeparator ? Theme.selection : "transparent"
                    Rectangle { visible: row.modelData.isSeparator; anchors.centerIn: parent; width: parent.width - 16; height: 1; color: Theme.border }
                    Row {
                        visible: !row.modelData.isSeparator
                        anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                        spacing: 8
                        Item {
                            width: 16; height: parent.height
                            Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; anchors.centerIn: parent; text: row.modelData.checkState === Qt.Checked ? "✓" : row.modelData.checkState === Qt.PartiallyChecked ? "−" : ""; color: Theme.accent; font.pixelSize: 13 }
                            Image { visible: row.modelData.checkState === Qt.Unchecked && row.modelData.icon !== ""; anchors.centerIn: parent; width: 16; height: 16; source: row.modelData.icon }
                        }
                        Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting;
                            width: parent.width - 48; height: parent.height
                            verticalAlignment: Text.AlignVCenter
                            text: row.modelData.text.replace(/&&/g, "\u0001").replace(/&/g, "").replace(/\u0001/g, "&")
                            elide: Text.ElideRight
                            font.family: Theme.font; font.pixelSize: 12
                            color: !row.modelData.enabled ? Theme.dim : entries.currentIndex === row.index ? Theme.accent : Theme.text
                        }
                        Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; visible: row.modelData.hasChildren; text: "›"; height: parent.height; verticalAlignment: Text.AlignVCenter; color: Theme.muted }
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: !row.modelData.isSeparator && row.modelData.enabled
                        hoverEnabled: true
                        onEntered: entries.currentIndex = row.index
                        onClicked: popup.activate(row.modelData)
                    }
                }
                Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; anchors.centerIn: parent; visible: entries.count === 0; text: "No actions available"; color: Theme.muted; font.family: Theme.font; font.pixelSize: 12 }
            }
        }
    }
}
