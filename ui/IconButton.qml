import QtQuick
import QtQuick.Controls

ToolButton {
    id: control
    property string tooltipText
    property int tooltipAlign
    property url iconSource
    property color normalColor: "#26302a"
    property int widthMargin: 3

    implicitWidth: 36
    implicitHeight: 36
    hoverEnabled: true
    opacity: enabled ? 1 : 0.35
    icon.source: iconSource
    icon.color: normalColor
    icon.width: 20
    icon.height: 20

    background: Rectangle {
        radius: 9
        color: control.down ? "#e0ecda"
               : control.hovered ? "#eef3ea"
               : "transparent"
        border.width: control.visualFocus ? 2 : 0
        border.color: "#3bbc00"
        Behavior on color { ColorAnimation { duration: 120 } }
    }

    ToolTip.visible: hovered && tooltipText.length > 0
    ToolTip.text: tooltipText
    ToolTip.delay: 450
}
