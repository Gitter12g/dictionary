import QtQuick
import QtQuick.Controls
import QtQuick.Window
import QtQuick.Layouts

Window {
    id: widgetWindow
    width: 260
    height: 220
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool
    color: "transparent"

    property bool isDark: false

    readonly property color colBg: isDark ? "#000000" : "#F5F5F5"
    readonly property color colSurface: isDark ? "#0D0D0D" : "#FFFFFF"
    readonly property color colPrimary: isDark ? "#00BCD4" : "#1976D2"
    readonly property color colTextPrimary: isDark ? "#FFFFFF" : "#212121"
    readonly property color colTextSecondary: isDark ? "#AAAAAA" : "#757575"
    readonly property color colBorder: isDark ? "#2A2A2A" : "#E0E0E0"

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: colBg
        border.color: colBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 13
            color: colSurface
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 0
            spacing: 0

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 40

                MouseArea {
                    anchors.fill: parent
                    property real lastX: 0
                    property real lastY: 0
                    onPressed: {
                        lastX = mouseX
                        lastY = mouseY
                    }
                    onPositionChanged: {
                        widgetWindow.x += mouseX - lastX
                        widgetWindow.y += mouseY - lastY
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14

                    Text {
                        text: "Dictionary"
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: colTextPrimary
                        Layout.fillWidth: true
                    }
                    Text {
                        text: "✕"
                        font.pixelSize: 16
                        color: colTextSecondary
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -6
                            onClicked: {
                                widgetWindow.close()
                                if (typeof desktopPanel !== "undefined" && desktopPanel) {
                                    desktopPanel.hidePanel()
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: colBorder
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 90
                Layout.margins: 12
                radius: 10
                color: isDark ? "#1A1A1A" : "#FAFAFA"
                border.color: colBorder

                TextArea {
                    id: widgetInput
                    anchors.fill: parent
                    anchors.margins: 10
                    placeholderText: "Quick translate..."
                    placeholderTextColor: colTextSecondary
                    color: colTextPrimary
                    font.pixelSize: 13
                    wrapMode: TextEdit.Wrap
                    background: Rectangle { color: "transparent" }
                    selectionColor: colPrimary
                    selectedTextColor: "#FFFFFF"

                    Keys.onPressed: function(event) {
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                            if (event.modifiers & Qt.ControlModifier) {
                                return
                            }
                            event.accepted = true
                            if (text.trim().length > 0 && typeof translator !== "undefined" && translator) {
                                translator.translate(text.trim())
                            }
                        }
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 50

                ModernButton {
                    anchors.centerIn: parent
                    width: 200
                    height: 34
                    text: "Translate"
                    bgColor: colPrimary
                    textColor: "#FFFFFF"
                    fontSize: 12
                    busy: typeof translator !== "undefined" && translator && translator.busy
                    enabled: widgetInput.text.trim().length > 0 && !busy
                    onClicked: {
                        if (typeof translator !== "undefined" && translator) {
                            translator.translate(widgetInput.text.trim())
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        x = Screen.width - width - 20
        y = Screen.height - height - 80
    }

    Connections {
        target: typeof translator !== "undefined" ? translator : null
        enabled: translator !== null
        function onTranslationResult(original, translated, success, error) {
            if (success) {
                widgetInput.text = translated
            } else {
                widgetInput.text = "Error: " + error
            }
        }
    }
}
