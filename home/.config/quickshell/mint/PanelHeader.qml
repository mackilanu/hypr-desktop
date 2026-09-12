import QtQuick
import QtQuick.Layouts
RowLayout {
    id: header
    property string title: ""
    property string subtitle: ""
    property string icon: ""
    signal closed()
    spacing: 12
    Rectangle {
        implicitWidth: 42; implicitHeight: 42; radius: 12; color: Theme.selection
        Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; anchors.centerIn: parent; text: header.icon; color: Theme.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 22 }
    }
    ColumnLayout {
        Layout.fillWidth: true; spacing: 4
        Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; text: header.title; color: Theme.text; font.family: Theme.font; font.pixelSize: 22; font.weight: Font.DemiBold }
        Text { renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting; text: header.subtitle; color: Theme.muted; font.family: Theme.font; font.pixelSize: 11 }
    }
    Item { Layout.fillWidth: true }
    Chip { icon: "󰅖"; hint: "Close"; onClicked: header.closed() }
}
