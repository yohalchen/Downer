import QtQuick
import QtQuick.Controls

Button {
    id: control
    implicitWidth: 104
    implicitHeight: 40
    leftPadding: 16
    rightPadding: 16
    font.pixelSize: 14
    font.weight: Font.Medium
    hoverEnabled: true
    opacity: enabled ? 1 : 0.45

    contentItem: Text {
        text: control.text
        font: control.font
        color: control.down ? "#1d6600" : "#26302a"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        radius: 10
        color: control.down ? "#e4f2da"
               : control.hovered ? "#f2f7ee"
               : "#ffffff"
        border.width: control.visualFocus ? 2 : 1
        border.color: control.visualFocus ? "#3bbc00"
                      : control.hovered ? "#bcd8ae"
                      : "#dde3da"
        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on border.color { ColorAnimation { duration: 120 } }
    }
}
