pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import ".."
import Quickshell.Services.SystemTray
RowLayout {
 id: module
 required property var barWindow
 readonly property int itemCount: SystemTray.items.values.length
 spacing: 2
                    Repeater {
                        model: SystemTray.items
                        delegate: Rectangle {
                            id: trayItem
                            required property var modelData
                            implicitWidth: 28; implicitHeight: 24; radius: 6
                            color: trayMouse.containsMouse ? Theme.surface : "transparent"
                            Image { anchors.centerIn: parent; width: 16; height: 16; source: trayItem.modelData.icon }
                            MouseArea {
                                id: trayMouse
                                anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                                onClicked: event => {
                                    if (event.button === Qt.MiddleButton) trayItem.modelData.secondaryActivate();
                                    else if (event.button === Qt.RightButton || trayItem.modelData.onlyMenu) {
                                        if (trayItem.modelData.hasMenu) menu.open(trayItem.modelData.menu);
                                    } else trayItem.modelData.activate();
                                }
                                onWheel: event => trayItem.modelData.scroll(event.angleDelta.y, false)
                            }
                            TrayMenu { id: menu; target: trayItem }
                            HoverTip { target: trayItem; hovered: trayMouse.containsMouse && !trayMouse.pressed && !menu.visible; text: trayItem.modelData.tooltipTitle || trayItem.modelData.title }
                        }
                    }

}
