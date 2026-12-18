import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQml.Models 2.15









Item {
    id: view

    implicitHeight: 68

    required property var viewModel

    readonly property var smartModeViewModel: viewModel ? viewModel.smartModeViewModel : null
    readonly property var settingsViewModel: viewModel ? viewModel.settingsViewModel : null
    readonly property var limitsViewModel: viewModel ? viewModel.limitsViewModel : null
    readonly property alias pasteButton: __pasteButton

    readonly property alias controlPanelTitle: controlPanelOpenerButton.tooltipText
    readonly property alias settingsTitle: settingsButton.tooltipText

    signal listActionTriggered
    signal preferencesRequested
    signal controlPanelRequested
    signal pasteRequested(string source)
    signal showLicenseRequested(string source, int reason)

    function closePostPasteOptions() {
        pasteButton.closeOptions()
    }

    Rectangle {
        id: background
        anchors.fill: parent
        color: "white"
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: "#e3e8e0"
        }
    }

    MouseArea {
        id: focusArea
        anchors.fill: parent
        onClicked: view.forceActiveFocus()
    }

    RowLayout {
        anchors {
            fill: parent
            rightMargin: 18
            leftMargin: 18
        }
        spacing: 0

        PasteButton {
            id: __pasteButton
            Layout.preferredHeight: 40
            Layout.alignment: Qt.AlignVCenter
            minimized: view.width < 800
            onClicked: view.pasteRequested("button")
        }

        IconSwitch {
            id: smartModeSwitch
            objectName: "smartModeSwitch"
            Accessible.name: smartModeLabel.text
            Layout.preferredHeight: 27
            Layout.preferredWidth: 46
            Layout.leftMargin: 14
            Layout.alignment: Qt.AlignVCenter
            tooltipText: checked ?
                //: Switch text for enabled Smart Mode
                qsTr("Disable Smart Mode to customize the download parameters for each individual download.")
                //: Switch text for disabled Smart Mode
                : qsTr("Enable Smart Mode to apply the same settings to all downloads. If the selected parameters are not available, the closest ones will be used instead.")

            imageSource: "image/smart-mode.png"

            checked: smartModeViewModel && smartModeViewModel.enabled

            onCheckedChanged: {
                if (smartModeViewModel && smartModeViewModel.enabled !== checked)
                    smartModeViewModel.enabled = checked
            }
        }

        SmartModeSettings {
            Layout.leftMargin: 14
            Layout.fillWidth: true
            viewModel: view.smartModeViewModel
            settingsViewModel: view.settingsViewModel
            limitsViewModel: view.limitsViewModel
            opacity: visible
            visible: smartModeViewModel && smartModeViewModel.enabled
            Behavior on opacity { NumberAnimation {}}
            onShowLicenseRequested: (source, reason) => view.showLicenseRequested(source, reason)
        }

        Label {
            id: smartModeLabel
            Layout.leftMargin: 16
            Layout.fillWidth: true
            //: ToolBar text for disabled Smart Mode
            text: qsTr("开启智能模式后，粘贴链接即可下载")
            font.pixelSize: 14
            color: "#7d8a7f"
            wrapMode: Text.Wrap
            opacity: visible
            visible: smartModeViewModel && !smartModeViewModel.enabled
            Behavior on opacity { NumberAnimation {}}
        }

        Item { Layout.fillWidth: true }

        IconButton {
            id: settingsButton
            objectName: "preferencesButton"
            Accessible.name: tooltipText
            Layout.alignment: Qt.AlignVCenter
            //: Open app preferences
            tooltipText: qsTr("偏好设置")
            tooltipAlign: Qt.AlignRight
            iconSource: "image/settings.png"
            normalColor: "#26302a"
            onClicked: view.preferencesRequested()
        }

        IconButton {
            iconSource: "image/control-panel.png"
            tooltipText: "下载列表"
            id: controlPanelOpenerButton
            objectName: "controlPanelOpenerButton"
            Accessible.name: tooltipText
            Layout.leftMargin: 6
            Layout.alignment: Qt.AlignVCenter
            onClicked: controlPanelRequested()
        }
    }
}
