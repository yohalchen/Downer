import QtQuick
import QtQuick.Controls

Button {
    id: control
    property bool minimized
    function closeOptions() {}

    implicitWidth: minimized ? 52 : 168
    implicitHeight: 40
    text: minimized ? "" : "粘贴链接"
    icon.source: "image/paste-link.png"
    icon.color: "white"
    icon.width: 18
    icon.height: 18
    spacing: 8
    font.pixelSize: 15
    font.weight: Font.DemiBold
    palette.buttonText: "white"
    hoverEnabled: true

    background: Rectangle {
        radius: 10
        color: !control.enabled ? "#b9c4b4"
               : control.down ? "#278200"
               : control.hovered ? "#34a800"
               : "#3bbc00"
        border.width: control.visualFocus ? 2 : 1
        border.color: control.visualFocus ? "#1d6600" : "#33a300"

        Behavior on color { ColorAnimation { duration: 120 } }

        // 顶部高光，让主按钮有一点立体感
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 1
            height: parent.height / 2
            radius: parent.radius
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.16) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.0) }
            }
        }
    }
}
