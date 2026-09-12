//@ pragma UseQApplication
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Polkit

ShellRoot {
    id: root
    PolkitAgent {
        id: agent
        onAuthenticationRequestStarted: {
            password.clear(); dialog.details = false;
            dialog.screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) || Quickshell.screens[0];
            Qt.callLater(() => password.forceActiveFocus());
        }
        onFlowChanged: password.clear()
    }
    IpcHandler {
        target: "auth"
        function status(): string { return JSON.stringify({registered: agent.isRegistered, active: agent.isActive}); }
        function cancel(): void { dialog.cancel(); }
    }
    Connections {
        target: agent.flow
        function onIsResponseRequiredChanged() { if (agent.flow?.isResponseRequired) Qt.callLater(() => password.forceActiveFocus()); }
        function onAuthenticationFailed() { password.clear(); Qt.callLater(() => password.forceActiveFocus()); }
    }
    PanelWindow {
        id: dialog
        visible: agent.isActive
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "desktop-authentication"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        color: "#a0000000"
        property bool details: false
        function cancel() { password.clear(); agent.flow?.cancelAuthenticationRequest(); }
        function submit() {
            if (!agent.flow?.isResponseRequired) return;
            agent.flow.submit(password.text);
            password.clear();
        }
        onVisibleChanged: { password.clear(); if (visible) Qt.callLater(() => password.forceActiveFocus()); }
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(500, dialog.width - 48)
            height: Math.min(body.implicitHeight + 52, dialog.height - 48)
            color: Theme.panel; radius: 16; border.color: Theme.border
            Keys.onEscapePressed: dialog.cancel()
            ScrollView {
                anchors.fill: parent; anchors.margins: 26
                contentWidth: availableWidth
                ColumnLayout {
                    id: body
                    width: parent.width; spacing: 18
                    RowLayout {
                        spacing: 14; Layout.fillWidth: true
                        Rectangle {
                            implicitWidth: 44; implicitHeight: 44; radius: 12; color: Theme.selection
                            Text { anchors.centerIn: parent; text: "󰌾"; color: Theme.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 23; renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality }
                        }
                        Text {
                            Layout.fillWidth: true; text: "Authentication required"
                            color: Theme.text; font.family: Theme.font; font.pixelSize: 22; font.weight: Font.DemiBold
                            renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
                        }
                    }
                    Text {
                        Layout.fillWidth: true; wrapMode: Text.Wrap; textFormat: Text.PlainText
                        text: agent.flow?.message || ""
                        color: Theme.text; font.family: Theme.font; font.pixelSize: 13
                        renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality; font.hintingPreference: Font.PreferNoHinting
                    }
                    RowLayout {
                        visible: (agent.flow?.identities.length || 0) > 1
                        Repeater {
                            model: agent.flow?.identities || []
                            AuthButton {
                                required property var modelData
                                required property int index
                                text: modelData.name || modelData.userName || ("Account " + (index + 1))
                                accented: agent.flow?.selectedIdentity === modelData
                                onClicked: { password.clear(); agent.flow.selectedIdentity = modelData; }
                            }
                        }
                    }
                    TextField {
                        id: password
                        Layout.fillWidth: true; implicitHeight: 46
                        enabled: agent.flow?.isResponseRequired || false
                        echoMode: agent.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                        placeholderText: agent.flow?.inputPrompt || "Password"
                        color: Theme.text; placeholderTextColor: Theme.muted
                        selectionColor: Theme.selection; selectedTextColor: Theme.text
                        font.family: Theme.font; font.pixelSize: 14
                        renderType: TextInput.QtRendering; font.hintingPreference: Font.PreferNoHinting
                        leftPadding: 14; rightPadding: 14
                        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                        background: Rectangle { color: Theme.surface; radius: 8; border.color: password.activeFocus ? Theme.accent : Theme.border }
                        onAccepted: dialog.submit()
                        Keys.onEscapePressed: dialog.cancel()
                    }
                    Text {
                        Layout.fillWidth: true; visible: text !== ""; wrapMode: Text.Wrap; textFormat: Text.PlainText
                        text: agent.flow?.supplementaryMessage || (agent.flow?.failed ? "Authentication failed. Try again." : "")
                        color: agent.flow?.supplementaryIsError || agent.flow?.failed ? Theme.warning : Theme.muted
                        font.family: Theme.font; font.pixelSize: 12; renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality
                    }
                    Text {
                        Layout.fillWidth: true; visible: dialog.details; wrapMode: Text.Wrap; textFormat: Text.PlainText
                        text: agent.flow?.actionId || ""
                        color: Theme.muted; font.family: Theme.font; font.pixelSize: 11; renderType: Text.QtRendering; renderTypeQuality: Text.VeryHighRenderTypeQuality
                    }
                    RowLayout {
                        Layout.fillWidth: true; spacing: 10
                        AuthButton { text: "Details"; onClicked: dialog.details = !dialog.details }
                        Item { Layout.fillWidth: true }
                        AuthButton { text: "Cancel"; implicitHeight: 36; onClicked: dialog.cancel() }
                        AuthButton { text: agent.flow?.isResponseRequired ? "Authenticate" : "Checking…"; implicitHeight: 36; accented: true; enabled: agent.flow?.isResponseRequired || false; onClicked: dialog.submit() }
                    }
                }
            }
        }
    }
}
