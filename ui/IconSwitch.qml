import QtQuick
import QtQuick.Controls

AbstractButton {
    id: control
    property string tooltipText
    property url imageSource
    checkable: true
    hoverEnabled: true
    implicitWidth: 46
    implicitHeight: 27
    opacity: enabled ? 1 : 0.45

    background: Rectangle {
        radius: height / 2
        color: control.checked
               ? (control.hovered ? "#34a800" : "#3bbc00")
               : (control.hovered ? "#9aa79c" : "#b3beb2")
        border.width: control.visualFocus ? 2 : 0
        border.color: "#1d6600"
        Behavior on color { ColorAnimation { duration: 140 } }

        Rectangle {
            id: knob
            width: 21
            height: 21
            radius: width / 2
            y: (parent.height - height) / 2
            x: control.checked ? parent.width - width - 3 : 3
            color: "white"
            border.width: 1
            border.color: Qt.rgba(0, 0, 0, 0.08)
            Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            Image {
                anchors.centerIn: parent
                source: control.imageSource
                width: 13
                height: 13
                opacity: control.checked ? 1 : 0.45
            }
        }
    }

    ToolTip.visible: hovered && tooltipText.length > 0
    ToolTip.text: tooltipText
    ToolTip.delay: 450
}
