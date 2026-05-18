import QtQuick
import QtQuick.Controls
import QtQuick.Window
import QtQuick.Layouts

ApplicationWindow {
    id: mainWindow
    width: 348
    height: 580
    minimumWidth: 268
    minimumHeight: 500
    visible: true
    title: "Dictionary"

    readonly property bool isDark: typeof settingsManager !== "undefined" && settingsManager && settingsManager.themeMode === 1

    readonly property color colBg: isDark ? "#000000" : "#F5F5F5"
    readonly property color colSurface: isDark ? "#0D0D0D" : "#FFFFFF"
    readonly property color colPrimary: isDark ? "#00BCD4" : "#1976D2"
    readonly property color colTextPrimary: isDark ? "#FFFFFF" : "#212121"
    readonly property color colTextSecondary: isDark ? "#AAAAAA" : "#757575"
    readonly property color colBorder: isDark ? "#2A2A2A" : "#E0E0E0"
    readonly property color colInputBg: isDark ? "#1A1A1A" : "#FAFAFA"
    readonly property color colHover: isDark ? "#1E1E1E" : "#EEEEEE"

    color: colBg

    onVisibleChanged: {
        if (visible) focusInputTimer.start()
    }

    Timer {
        id: focusInputTimer
        interval: 50
        onTriggered: inputArea.forceActiveFocus()
    }

    function showSettings() {
        var comp = Qt.createComponent("SettingsWindow.qml")
        if (comp.status === Component.Ready) {
            var win = comp.createObject(mainWindow)
            win.show()
        }
    }

    function showDesktopWidget() {
        if (desktopWidgetInstance && desktopWidgetInstance.visible) return
        var comp = Qt.createComponent("DesktopWidget.qml")
        if (comp.status === Component.Ready) {
            desktopWidgetInstance = comp.createObject(mainWindow)
            desktopWidgetInstance.show()
        }
    }

    function hideDesktopWidget() {
        if (desktopWidgetInstance) {
            desktopWidgetInstance.close()
            desktopWidgetInstance = null
        }
    }

    property var desktopWidgetInstance: null

    onClosing: function(close) {
        close.accepted = false
        mainWindow.hide()
    }

    Connections {
        target: desktopPanel
        enabled: typeof desktopPanel !== "undefined" && desktopPanel !== null
        function onShowRequested() { showDesktopWidget() }
        function onHideRequested() { hideDesktopWidget() }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 16

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Text {
                text: "Dict En-Chn"
                font.pixelSize: 20
                font.weight: Font.DemiBold
                color: colTextPrimary
                Layout.fillWidth: true
            }

            ModernButton {
                text: "\u2699"
                tooltip: "Settings"
                flat: true
                bgColor: "transparent"
                textColor: colTextSecondary
                onClicked: mainWindow.showSettings()
            }

            ModernButton {
                text: "\u229E"
                tooltip: "Desktop Widget"
                flat: true
                bgColor: "transparent"
                textColor: colTextSecondary
                onClicked: {
                    if (typeof desktopPanel !== "undefined" && desktopPanel) {
                        desktopPanel.toggle()
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 70
            color: colSurface
            radius: 16
            border.color: colBorder
            border.width: 1

            TextArea {
                id: inputArea
                anchors.fill: parent
                anchors.margins: 16
                placeholderText: "Enter English text to translate..."
                placeholderTextColor: colTextSecondary
                color: colTextPrimary
                font.pixelSize: 15
                wrapMode: TextEdit.Wrap
                background: Rectangle {
                    color: "transparent"
                }
                selectionColor: colPrimary
                selectedTextColor: "#FFFFFF"

                Keys.onPressed: function(event) {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        if (event.modifiers & Qt.ControlModifier) {
                            return
                        }
                        event.accepted = true
                        if (typeof translator !== "undefined" && translator) {
                            translator.translate(text.trim())
                        }
                    }
                }
            }

            Label {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 12
                text: inputArea.length + " / 2000"
                color: inputArea.length > 1900 ? "#EF5350" : colTextSecondary
                font.pixelSize: 11
            }
        }

        ModernButton {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 200
            Layout.preferredHeight: 48
            text: "Translate"
            bgColor: colPrimary
            textColor: "#FFFFFF"
            fontSize: 22
            font.weight: Font.DemiBold
            busy: typeof translator !== "undefined" && translator && translator.busy
            enabled: inputArea.text.trim().length > 0 && !busy
            onClicked: {
                if (typeof translator !== "undefined" && translator) {
                    translator.translate(inputArea.text.trim())
                }
            }
        }

        Rectangle {
            id: resultCard
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: colSurface
            radius: 16
            border.color: colBorder
            border.width: 1
            clip: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    ModernButton {
                        visible: resultText.text.length > 0
                        text: "Copy"
                        flat: true
                        bgColor: "transparent"
                        textColor: colPrimary
                        onClicked: {
                            resultText.selectAll()
                            resultText.copy()
                            resultText.deselect()
                        }
                    }
                }

                Flickable {
                    id: resultFlick
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    contentWidth: resultText.width
                    contentHeight: resultText.height
                    clip: true

                    TextEdit {
                        id: resultText
                        width: resultFlick.width
                        readOnly: true
                        wrapMode: TextEdit.Wrap
                        color: colTextPrimary
                        font.family: "FZXingHeiS-R-GB, FZXingHei, Microsoft YaHei, Segoe UI, sans-serif"
                        font.pixelSize: 15
                        selectionColor: colPrimary
                        selectedTextColor: "#FFFFFF"
                    }
                }

                BusyIndicator {
                    id: busyIndicator
                    visible: typeof translator !== "undefined" && translator && translator.busy
                    running: visible
                    Layout.alignment: Qt.AlignCenter
                    Layout.topMargin: 30
                    palette.dark: colPrimary
                }
            }
        }

        Text {
            Layout.fillWidth: true
            text: "Enter to translate  |  Ctrl+Enter to newline  |  Ctrl+F to show/hide"
            color: colTextSecondary
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
        }
    }

    Connections {
        target: typeof translator !== "undefined" ? translator : null
        enabled: translator !== null
        function onTranslationResult(original, translated, success, error) {
            if (success) {
                resultText.text = translated
            } else {
                resultText.text = "Error: " + error
            }
        }
    }
}
