import QtQuick
import QtQuick.Controls
import QtQuick.Window
import QtQuick.Layouts

Window {
    id: settingsWindow
    width: 460
    height: 500
    flags: Qt.Dialog | Qt.WindowCloseButtonHint
    color: "transparent"
    title: "Settings"
    modality: Qt.ApplicationModal

    property bool isDark: false

    readonly property color colBg: isDark ? "#000000" : "#F5F5F5"
    readonly property color colSurface: isDark ? "#0D0D0D" : "#FFFFFF"
    readonly property color colPrimary: isDark ? "#00BCD4" : "#1976D2"
    readonly property color colTextPrimary: isDark ? "#FFFFFF" : "#212121"
    readonly property color colTextSecondary: isDark ? "#AAAAAA" : "#757575"
    readonly property color colBorder: isDark ? "#2A2A2A" : "#E0E0E0"
    readonly property color colInputBg: isDark ? "#1A1A1A" : "#FAFAFA"
    readonly property color colDanger: "#EF5350"

    property string pendingApiKey: typeof settingsManager !== "undefined" && settingsManager ? settingsManager.apiKey : ""
    property string pendingModelName: typeof settingsManager !== "undefined" && settingsManager ? settingsManager.modelName : "deepseek-chat"
    property int pendingHotkeyModifiers: typeof settingsManager !== "undefined" && settingsManager ? settingsManager.hotkeyModifiers : 2
    property int pendingHotkeyKey: typeof settingsManager !== "undefined" && settingsManager ? settingsManager.hotkeyKey : 0x46
    property int pendingThemeMode: typeof settingsManager !== "undefined" && settingsManager ? settingsManager.themeMode : 0
    property bool pendingAutoStart: typeof settingsManager !== "undefined" && settingsManager ? settingsManager.autoStart : false
    property bool capturingHotkey: false

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: colBg
        border.color: colBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 14
            color: colSurface
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 0

            Text {
                text: "Settings"
                font.pixelSize: 20
                font.weight: Font.DemiBold
                color: colTextPrimary
                Layout.bottomMargin: 20
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.bottomMargin: 4
                spacing: 0

                TabButton {
                    id: tabGeneral
                    text: "General"
                    Layout.fillWidth: true
                    font.pixelSize: 13
                    checked: true
                    onClicked: stack.currentIndex = 0
                    background: Rectangle {
                        color: tabGeneral.checked ? colPrimary : "transparent"
                        radius: 8
                    }
                    contentItem: Text {
                        text: tabGeneral.text
                        font: tabGeneral.font
                        color: tabGeneral.checked ? "#FFFFFF" : colTextSecondary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                TabButton {
                    id: tabApi
                    text: "API"
                    Layout.fillWidth: true
                    font.pixelSize: 13
                    onClicked: stack.currentIndex = 1
                    background: Rectangle {
                        color: tabApi.checked ? colPrimary : "transparent"
                        radius: 8
                    }
                    contentItem: Text {
                        text: tabApi.text
                        font: tabApi.font
                        color: tabApi.checked ? "#FFFFFF" : colTextSecondary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                TabButton {
                    id: tabAppearance
                    text: "Appearance"
                    Layout.fillWidth: true
                    font.pixelSize: 13
                    onClicked: stack.currentIndex = 2
                    background: Rectangle {
                        color: tabAppearance.checked ? colPrimary : "transparent"
                        radius: 8
                    }
                    contentItem: Text {
                        text: tabAppearance.text
                        font: tabAppearance.font
                        color: tabAppearance.checked ? "#FFFFFF" : colTextSecondary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: colBorder
                Layout.bottomMargin: 16
            }

            StackLayout {
                id: stack
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: 0

                Item {
                    id: generalTab
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 14

                        Text {
                            text: "Global Shortcut"
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: colTextPrimary
                        }

                        Text {
                            text: "Press the key button below and type your desired shortcut combination."
                            font.pixelSize: 12
                            color: colTextSecondary
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }

                        ModernButton {
                            id: hotkeyBtn
                            Layout.fillWidth: true
                            Layout.preferredHeight: 46
                            text: capturingHotkey ? "Press keys..." : hotkeyDisplayText()
                            bgColor: capturingHotkey ? colDanger : colInputBg
                            textColor: capturingHotkey ? "#FFFFFF" : colTextPrimary
                            fontSize: 14
                            flat: !capturingHotkey
                            enabled: true

                            focusPolicy: Qt.StrongFocus

                            Keys.onPressed: function(event) {
                                if (capturingHotkey) {
                                    event.accepted = true
                                    if (event.key === Qt.Key_Escape) {
                                        capturingHotkey = false
                                        return
                                    }
                                    if (event.key !== Qt.Key_Control && event.key !== Qt.Key_Shift &&
                                        event.key !== Qt.Key_Alt && event.key !== Qt.Key_Meta) {
                                        pendingHotkeyModifiers = event.modifiers
                                        pendingHotkeyKey = event.key
                                        capturingHotkey = false
                                    }
                                }
                            }

                            onClicked: {
                                capturingHotkey = !capturingHotkey
                                if (capturingHotkey) {
                                    hotkeyBtn.forceActiveFocus()
                                }
                            }

                            function hotkeyDisplayText() {
                                var parts = []
                                if (pendingHotkeyModifiers & Qt.ControlModifier) parts.push("Ctrl")
                                if (pendingHotkeyModifiers & Qt.ShiftModifier) parts.push("Shift")
                                if (pendingHotkeyModifiers & Qt.AltModifier) parts.push("Alt")
                                if (pendingHotkeyModifiers & Qt.MetaModifier) parts.push("Win")
                                var keyName = ""
                                if (pendingHotkeyKey >= Qt.Key_F1 && pendingHotkeyKey <= Qt.Key_F35) {
                                    keyName = "F" + (pendingHotkeyKey - Qt.Key_F1 + 1)
                                } else if (pendingHotkeyKey >= Qt.Key_A && pendingHotkeyKey <= Qt.Key_Z) {
                                    keyName = String.fromCharCode(pendingHotkeyKey)
                                } else {
                                    keyName = "Key(" + pendingHotkeyKey + ")"
                                }
                                parts.push(keyName)
                                return parts.join("+")
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 1
                            color: colBorder
                            Layout.topMargin: 6
                            Layout.bottomMargin: 10
                        }

                        Text {
                            text: "Startup"
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: colTextPrimary
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 44
                            radius: 10
                            color: colInputBg
                            border.color: colBorder

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 14

                                Text {
                                    text: "Launch on system startup"
                                    font.pixelSize: 13
                                    color: colTextPrimary
                                    Layout.fillWidth: true
                                }

                                Switch {
                                    id: autoStartSwitch
                                    checked: pendingAutoStart
                                    onCheckedChanged: pendingAutoStart = checked
                                    palette.button: "#FFFFFF"
                                    palette.highlight: colPrimary
                                    Layout.alignment: Qt.AlignRight
                                }
                            }
                        }

                        Rectangle { Layout.fillHeight: true; color: "transparent" }
                    }
                }

                Item {
                    id: apiTab

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 14

                        Text {
                            text: "DeepSeek API"
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: colTextPrimary
                        }

                        Text {
                            text: "Enter your DeepSeek API key. Get one at platform.deepseek.com"
                            font.pixelSize: 12
                            color: colTextSecondary
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }

                        Text {
                            text: "API Key"
                            font.pixelSize: 13
                            color: colTextSecondary
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 44
                            radius: 10
                            color: colInputBg
                            border.color: colBorder

                            TextInput {
                                id: apiKeyInput
                                anchors.fill: parent
                                anchors.margins: 12
                                font.pixelSize: 13
                                color: colTextPrimary
                                text: pendingApiKey
                                echoMode: TextInput.Password
                                clip: true
                                selectionColor: colPrimary
                                selectedTextColor: "#FFFFFF"
                                onTextChanged: pendingApiKey = text
                            }
                        }

                        Text {
                            text: "Model Name"
                            font.pixelSize: 13
                            color: colTextSecondary
                            Layout.topMargin: 4
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 44
                            radius: 10
                            color: colInputBg
                            border.color: colBorder

                            TextInput {
                                id: modelNameInput
                                anchors.fill: parent
                                anchors.margins: 12
                                font.pixelSize: 13
                                color: colTextPrimary
                                text: pendingModelName
                                clip: true
                                selectionColor: colPrimary
                                selectedTextColor: "#FFFFFF"
                                onTextChanged: pendingModelName = text
                            }
                        }

                        Text {
                            text: "Default: deepseek-chat. Also supports other OpenAI-compatible endpoints."
                            font.pixelSize: 11
                            color: colTextSecondary
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }

                        Rectangle { Layout.fillHeight: true; color: "transparent" }
                    }
                }

                Item {
                    id: appearanceTab

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 14

                        Text {
                            text: "Appearance"
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: colTextPrimary
                        }

                        ColumnLayout {
                            spacing: 8

                            Repeater {
                                model: [
                                    { name: "Light", value: 0 },
                                    { name: "AMOLED Black", value: 1 },
                                    { name: "Follow System", value: 2 }
                                ]

                                delegate: Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 44
                                    radius: 10
                                    color: pendingThemeMode === modelData.value ? colPrimary : colInputBg
                                    border.color: pendingThemeMode === modelData.value ? colPrimary : colBorder

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.margins: 14

                                        Text {
                                            text: modelData.name
                                            font.pixelSize: 13
                                            color: pendingThemeMode === modelData.value ? "#FFFFFF" : colTextPrimary
                                            Layout.fillWidth: true
                                        }

                                        Rectangle {
                                            width: 20
                                            height: 20
                                            radius: 10
                                            color: "transparent"
                                            border.color: pendingThemeMode === modelData.value ? "#FFFFFF" : colBorder
                                            border.width: 2

                                            Rectangle {
                                                anchors.centerIn: parent
                                                width: 10
                                                height: 10
                                                radius: 5
                                                color: "#FFFFFF"
                                                visible: pendingThemeMode === modelData.value
                                            }
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: pendingThemeMode = modelData.value
                                    }
                                }
                            }
                        }

                        Rectangle { Layout.fillHeight: true; color: "transparent" }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: colBorder
                Layout.topMargin: 12
                Layout.bottomMargin: 12
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Rectangle { Layout.fillWidth: true; color: "transparent" }

                ModernButton {
                    text: "Cancel"
                    bgColor: colInputBg
                    textColor: colTextPrimary
                    flat: true
                    Layout.preferredWidth: 100
                    Layout.preferredHeight: 38
                    onClicked: settingsWindow.close()
                }

                ModernButton {
                    text: "Save"
                    bgColor: colPrimary
                    textColor: "#FFFFFF"
                    Layout.preferredWidth: 120
                    Layout.preferredHeight: 38
                    onClicked: {
                        if (typeof settingsManager !== "undefined" && settingsManager) {
                            settingsManager.apiKey = pendingApiKey
                            settingsManager.modelName = pendingModelName
                            settingsManager.hotkeyModifiers = pendingHotkeyModifiers
                            settingsManager.hotkeyKey = pendingHotkeyKey
                            settingsManager.themeMode = pendingThemeMode
                            settingsManager.autoStart = pendingAutoStart
                            settingsManager.save()
                        }
                        settingsWindow.close()
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        x = Screen.width / 2 - width / 2
        y = Screen.height / 2 - height / 2
    }
}
