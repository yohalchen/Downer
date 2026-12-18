import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
    required property var viewModel
    required property var settingsViewModel
    required property var limitsViewModel
    signal showLicenseRequested(string source, int reason)
    spacing: 8

    component SmartModeSetting: Rectangle {
        id: pill
        property string title
        property string key
        property var choices
        implicitHeight: 36
        implicitWidth: pillRow.implicitWidth + 20
        radius: 9
        color: combo.hovered || combo.popup.visible ? "#eef4ea" : "#f4f7f2"
        border.width: combo.visualFocus || combo.popup.visible ? 2 : 1
        border.color: combo.visualFocus || combo.popup.visible ? "#3bbc00" : "#e0e6dd"
        Behavior on color { ColorAnimation { duration: 120 } }

        Row {
            id: pillRow
            anchors.centerIn: parent
            spacing: 6

            Text {
                text: pill.title
                color: "#7d8a7f"
                font.pixelSize: 12
                font.weight: Font.Medium
                anchors.verticalCenter: parent.verticalCenter
            }

            ComboBox {
                id: combo
                model: pill.choices
                currentIndex: model.indexOf(api.options[pill.key])
                onActivated: api.setOption(pill.key, currentText)
                implicitHeight: 34
                implicitWidth: Math.max(44, contentItem.implicitWidth + 20)
                leftPadding: 0
                rightPadding: 18
                font.pixelSize: 14
                font.weight: Font.Medium
                hoverEnabled: true
                background: Rectangle { color: "transparent" }

                contentItem: Text {
                    text: combo.displayText
                    font: combo.font
                    color: "#1c2620"
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
                indicator: Text {
                    text: "⌄"
                    color: "#7d8a7f"
                    font.pixelSize: 15
                    x: combo.width - width - 2
                    y: (combo.height - height) / 2 - 2
                }

                delegate: ItemDelegate {
                    id: delegateItem
                    required property var modelData
                    required property int index
                    width: ListView.view ? ListView.view.width : implicitWidth
                    height: 34
                    highlighted: combo.highlightedIndex === index
                    contentItem: Row {
                        spacing: 6
                        Text {
                            text: delegateItem.modelData
                            font.pixelSize: 14
                            font.weight: combo.currentIndex === delegateItem.index ? Font.DemiBold : Font.Normal
                            color: combo.currentIndex === delegateItem.index ? "#278200" : "#26302a"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: "✓"
                            visible: combo.currentIndex === delegateItem.index
                            color: "#3bbc00"
                            font.pixelSize: 13
                            font.weight: Font.Bold
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    background: Rectangle {
                        radius: 7
                        color: delegateItem.highlighted ? "#eaf5e1" : "transparent"
                    }
                }

                popup: Popup {
                    y: combo.height + 8
                    width: Math.max(128, combo.width + 36)
                    padding: 6
                    background: Item {
                        Rectangle {
                            anchors.fill: parent; anchors.topMargin: 5
                            radius: 11; color: Qt.rgba(0.08, 0.14, 0.08, 0.16)
                        }
                        Rectangle {
                            anchors.fill: parent
                            radius: 11; color: "white"
                            border.width: 1; border.color: "#e0e6dd"
                        }
                    }
                    contentItem: ListView {
                        clip: true
                        implicitHeight: contentHeight
                        model: combo.delegateModel
                        currentIndex: combo.highlightedIndex
                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                    }
                }
            }
        }
    }

    SmartModeSetting { title: "下载"; key: "type"; choices: ["视频", "音频"] }
    SmartModeSetting {
        title: "质量"
        key: api.options.type === "视频" ? "height" : "rate"
        choices: api.options.type === "视频"
                 ? ["最佳", "4320p", "2160p", "1440p", "1080p", "720p", "480p", "360p"]
                 : ["64kbps", "96kbps", "128kbps", "192kbps", "256kbps", "320kbps"]
    }
    SmartModeSetting {
        title: "格式"
        key: api.options.type === "视频" ? "video" : "audio"
        choices: api.options.type === "视频"
                 ? ["MP4", "MKV", "自动"]
                 : ["M4A", "MP3", "OPUS", "FLAC", "WAV"]
    }

    Button {
        id: folderButton
        implicitHeight: 36
        Layout.maximumWidth: 190
        leftPadding: 12
        rightPadding: 12
        font.pixelSize: 14
        hoverEnabled: true
        onClicked: api.choose()
        ToolTip.visible: hovered
        ToolTip.text: api.options.folder
        ToolTip.delay: 450

        contentItem: Row {
            spacing: 6
            Text {
                text: "保存到"
                color: "#7d8a7f"
                font.pixelSize: 12
                font.weight: Font.Medium
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: api.options.folder.replace(/\/+$/, "").split("/").pop() || api.options.folder
                color: "#1c2620"
                font.pixelSize: 14
                font.weight: Font.Medium
                elide: Text.ElideMiddle
                width: Math.min(implicitWidth, 104)
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: "⌄"
                color: "#7d8a7f"
                font.pixelSize: 15
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        background: Rectangle {
            radius: 9
            color: folderButton.down ? "#e4f2da"
                   : folderButton.hovered ? "#eef4ea"
                   : "#f4f7f2"
            border.width: folderButton.visualFocus ? 2 : 1
            border.color: folderButton.visualFocus ? "#3bbc00" : "#e0e6dd"
            Behavior on color { ColorAnimation { duration: 120 } }
        }
    }

    Item { Layout.fillWidth: true }
}
