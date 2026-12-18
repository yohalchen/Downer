import QtQuick
import QtQuick.Controls

TextField {
    id: control
    property color backgroundColor: "#f6f8f5"

    implicitHeight: 40
    font.pixelSize: 14
    color: "#1c2620"
    placeholderTextColor: "#9aa79d"
    selectionColor: "#cdeabd"
    selectedTextColor: "#1c2620"
    leftPadding: 38
    rightPadding: 12
    verticalAlignment: TextInput.AlignVCenter

    Image {
        source: "image/search.png"
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        width: 16
        height: 16
        opacity: control.activeFocus ? 0.85 : 0.5
    }

    background: Rectangle {
        radius: 10
        color: control.activeFocus ? "#ffffff" : control.backgroundColor
        border.width: control.activeFocus ? 2 : 1
        border.color: control.activeFocus ? "#3bbc00"
                      : control.hovered ? "#c9d4c6"
                      : "#e0e6dd"
        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on border.color { ColorAnimation { duration: 120 } }
    }
}
