import QtQuick
import QtQuick.Controls

Button {
    id: control

    property string tooltip: ""
    property color bgColor: "#1976D2"
    property color textColor: "#FFFFFF"
    property color hoverColor: Qt.darker(bgColor, 1.15)
    property bool busy: false
    property int fontSize: 13
    contentItem: Text {
        text: control.text
        font.pixelSize: control.fontSize
        font.weight: Font.Medium
        color: control.textColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        opacity: enabled ? 1.0 : 0.5
    }

    background: Rectangle {
        radius: control.flat ? 6 : 12
        color: control.flat ? (hovered ? Qt.rgba(1,1,1,0.08) : "transparent")
                            : (hovered ? hoverColor : bgColor)
        border.color: control.flat ? "transparent"
                                   : (hovered ? Qt.darker(bgColor, 1.3) : Qt.darker(bgColor, 1.1))
        border.width: control.flat ? 0 : 1
    }

    BusyIndicator {
        anchors.centerIn: parent
        running: control.busy && control.visible
        width: 22
        height: 22
    }

    ToolTip {
        visible: control.tooltip.length > 0 && hovered
        text: control.tooltip
        delay: 500
    }
}
