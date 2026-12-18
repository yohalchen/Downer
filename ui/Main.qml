import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: win
    width: 950; height: 618; minimumWidth: 900; minimumHeight: 570
    visible: true; title: "Downer"; color: "#f4f6f3"
    property bool library: false
    property bool expanded: false

    QtObject {
        id: smart; property bool enabled: api.options.smart
        onEnabledChanged: if (enabled !== api.options.smart) api.setOption("smart", enabled)
    }
    QtObject {
        id: vm; property var smartModeViewModel: smart; property var settingsViewModel: api; property var limitsViewModel: null
        property var itemListViewModel: ({ itemsCount: api.jobs.length })
    }
    function paste(s) {
        input.text = s
        if (smart.enabled && s.length && api.add(s)) { library = true; return }
        dialog.open()
    }
    function stateColor(state) {
        if (state === "已完成") return "#278200"
        if (state === "下载中") return "#2f7fc4"
        if (state === "失败") return "#c0392b"
        if (state === "等待中") return "#b7791f"
        return "#7d8a7f"
    }
    function stateSoftColor(state) {
        if (state === "已完成") return "#e7f4dc"
        if (state === "下载中") return "#e3eef8"
        if (state === "失败") return "#f9e6e2"
        if (state === "等待中") return "#f7ecd4"
        return "#eef1ec"
    }

    Shortcut { sequence: "Ctrl+Shift+V"; onActivated: win.paste(api.clipboard()) }
    Shortcut { sequence: "Ctrl+J"; onActivated: library = !library }
    Shortcut { sequence: "Ctrl+,"; onActivated: settings.open() }

    component PrimaryButton: Button {
        id: btn
        implicitHeight: 40
        leftPadding: 20; rightPadding: 20
        font.pixelSize: 14
        font.weight: Font.DemiBold
        palette.buttonText: "white"
        hoverEnabled: true
        opacity: enabled ? 1 : 0.45
        background: Rectangle {
            radius: 10
            color: btn.down ? "#278200" : btn.hovered ? "#34a800" : "#3bbc00"
            border.width: btn.visualFocus ? 2 : 1
            border.color: btn.visualFocus ? "#1d6600" : "#33a300"
            Behavior on color { ColorAnimation { duration: 120 } }
        }
    }
    component SecondaryButton: Button {
        id: btn
        implicitHeight: 38
        leftPadding: 16; rightPadding: 16
        font.pixelSize: 14
        font.weight: Font.Medium
        hoverEnabled: true
        opacity: enabled ? 1 : 0.45
        contentItem: Text {
            text: btn.text
            font: btn.font
            color: btn.down ? "#1d6600" : "#26302a"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        background: Rectangle {
            radius: 10
            color: btn.down ? "#e4f2da" : btn.hovered ? "#f2f7ee" : "#ffffff"
            border.width: btn.visualFocus ? 2 : 1
            border.color: btn.visualFocus ? "#3bbc00" : btn.hovered ? "#bcd8ae" : "#dde3da"
            Behavior on color { ColorAnimation { duration: 120 } }
        }
    }
    component SmallButton: Button {
        id: btn
        property bool danger: false
        property bool primary: false
        implicitHeight: 34
        leftPadding: 14; rightPadding: 14
        font.pixelSize: 13
        font.weight: Font.Medium
        hoverEnabled: true
        opacity: enabled ? 1 : 0.4
        contentItem: Text {
            text: btn.text
            font: btn.font
            color: btn.primary ? "white"
                   : btn.danger && btn.hovered ? "#c0392b"
                   : btn.down ? "#1d6600" : "#3a463e"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: 8
            color: btn.primary ? (btn.down ? "#278200" : btn.hovered ? "#34a800" : "#3bbc00")
                   : btn.danger && btn.hovered ? "#f9e6e2"
                   : btn.down ? "#e4f2da" : btn.hovered ? "#f2f7ee" : "#ffffff"
            border.width: btn.visualFocus ? 2 : 1
            border.color: btn.visualFocus ? "#3bbc00"
                          : btn.primary ? "#33a300"
                          : btn.danger && btn.hovered ? "#eec5bd" : "#dde3da"
            Behavior on color { ColorAnimation { duration: 120 } }
        }
    }
    component StyledCombo: ComboBox {
        id: combo
        implicitHeight: 38
        implicitWidth: 168
        leftPadding: 12; rightPadding: 30
        font.pixelSize: 14
        hoverEnabled: true
        background: Rectangle {
            radius: 9
            color: combo.hovered || combo.popup.visible ? "#f2f7ee" : "#f7f9f6"
            border.width: combo.visualFocus || combo.popup.visible ? 2 : 1
            border.color: combo.visualFocus || combo.popup.visible ? "#3bbc00" : "#dde3da"
            Behavior on color { ColorAnimation { duration: 120 } }
        }
        contentItem: Text {
            text: combo.displayText
            font: combo.font
            color: "#1c2620"
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        indicator: Text {
            text: "⌄"; color: "#7d8a7f"; font.pixelSize: 16
            x: combo.width - width - 10
            y: (combo.height - height) / 2 - 2
        }
        delegate: ItemDelegate {
            id: delegateItem
            required property var modelData
            required property int index
            width: ListView.view ? ListView.view.width : implicitWidth
            height: 36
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
                    color: "#3bbc00"; font.pixelSize: 13; font.weight: Font.Bold
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            background: Rectangle {
                radius: 7
                color: delegateItem.highlighted ? "#eaf5e1" : "transparent"
            }
        }
        popup: Popup {
            y: combo.height + 6
            width: combo.width
            padding: 6
            background: Rectangle {
                radius: 11; color: "white"
                border.width: 1; border.color: "#e0e6dd"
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
    component StyledCheck: CheckBox {
        id: check
        font.pixelSize: 14
        spacing: 10
        hoverEnabled: true
        indicator: Rectangle {
            implicitWidth: 21; implicitHeight: 21
            x: check.leftPadding
            y: (check.height - height) / 2
            radius: 6
            color: check.checked ? "#3bbc00" : check.hovered ? "#f2f7ee" : "#ffffff"
            border.width: check.visualFocus ? 2 : 1
            border.color: check.checked || check.visualFocus ? "#2e9600" : "#c9d4c6"
            Behavior on color { ColorAnimation { duration: 120 } }
            Text {
                anchors.centerIn: parent
                text: "✓"; color: "white"
                font.pixelSize: 13; font.weight: Font.Bold
                visible: check.checked
            }
        }
        contentItem: Text {
            text: check.text
            font: check.font
            color: "#26302a"
            leftPadding: check.indicator.width + check.spacing
            verticalAlignment: Text.AlignVCenter
        }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#f8faf7" }
            GradientStop { position: 1.0; color: "#eef2ea" }
        }
    }

    AppToolBar {
        id: bar; width: parent.width; viewModel: vm
        onPasteRequested: win.paste(api.clipboard())
        onPreferencesRequested: settings.open()
        onControlPanelRequested: library = !library
    }

    Column {
        visible: !expanded && !library
        anchors.horizontalCenter: parent.horizontalCenter
        y: bar.height + (browser.y - bar.height - height) / 2
        spacing: 10
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "单击下面的服务图标并开始搜索"
            font.pixelSize: 30
            font.weight: Font.DemiBold
            color: "#1c2620"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "在应用程序中查找要下载的视频"
            font.pixelSize: 14
            color: "#7d8a7f"
        }
    }

    Browser {
        id: browser; objectName: "browser"
        visible: !library && !settings.visible && !dialog.visible
        anchors.bottom: parent.bottom; anchors.bottomMargin: 18
        x: 18; width: parent.width - 36
        height: expanded ? parent.height - bar.height - 18 : 332
        mode: expanded ? Browser.Mode.Default : Browser.Mode.MinimizedWithHome
        itemListViewModel: vm.itemListViewModel
        onOpenRequested: expanded = true
        onCloseRequested: { goHome(); expanded = false; bar.forceActiveFocus() }
        onDownloadRequested: (url) => win.paste(url)
    }

    Dialog {
        id: dialog
        anchors.centerIn: parent; modal: true
        title: "粘贴链接"; width: 660; height: 344
        padding: 24
        Overlay.modal: Rectangle { color: Qt.rgba(0.07, 0.12, 0.08, 0.36) }
        background: Rectangle {
            radius: 16; color: "white"
            border.width: 1; border.color: "#e0e6dd"
        }
        header: Item {
            implicitHeight: 52
            Text {
                x: 24; anchors.verticalCenter: parent.verticalCenter
                text: dialog.title
                font.pixelSize: 18; font.weight: Font.DemiBold; color: "#1c2620"
            }
            IconButton {
                anchors.right: parent.right; anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: "✕"
                font.pixelSize: 14
                tooltipText: "关闭"
                onClicked: dialog.close()
            }
        }
        ColumnLayout {
            width: parent.width
            spacing: 14
            TextArea {
                id: input
                Layout.fillWidth: true; Layout.preferredHeight: 104
                placeholderText: "输入一个或多个链接，换行分隔"
                placeholderTextColor: "#9aa79d"
                wrapMode: TextEdit.Wrap
                font.pixelSize: 14
                color: "#1c2620"
                selectionColor: "#cdeabd"
                selectedTextColor: "#1c2620"
                leftPadding: 14; rightPadding: 14; topPadding: 12; bottomPadding: 12
                background: Rectangle {
                    radius: 11
                    color: input.activeFocus ? "#ffffff" : "#f7f9f6"
                    border.width: input.activeFocus ? 2 : 1
                    border.color: input.activeFocus ? "#3bbc00" : "#dde3da"
                    Behavior on color { ColorAnimation { duration: 120 } }
                }
            }
            SmartModeSettings { viewModel: smart; settingsViewModel: api; limitsViewModel: null }
            Rectangle {
                visible: api.error.length > 0
                Layout.fillWidth: true
                implicitHeight: errorText.implicitHeight + 18
                radius: 9; color: "#f9e6e2"
                border.width: 1; border.color: "#eec5bd"
                Text {
                    id: errorText
                    anchors.fill: parent; anchors.margins: 9
                    text: api.error; color: "#a93226"; font.pixelSize: 13
                    wrapMode: Text.Wrap; verticalAlignment: Text.AlignVCenter
                }
            }
            RowLayout {
                spacing: 10
                Item { Layout.fillWidth: true }
                SecondaryButton { text: "取消"; onClicked: dialog.close() }
                PrimaryButton {
                    text: "下载"
                    enabled: input.text.trim().length > 0
                    onClicked: if (api.add(input.text)) { dialog.close(); library = true }
                }
            }
        }
    }

    Dialog {
        id: settings
        anchors.centerIn: parent; modal: true
        title: "偏好设置"; width: 500; height: 492
        padding: 24
        Overlay.modal: Rectangle { color: Qt.rgba(0.07, 0.12, 0.08, 0.36) }
        background: Rectangle {
            radius: 16; color: "white"
            border.width: 1; border.color: "#e0e6dd"
        }
        header: Item {
            implicitHeight: 52
            Text {
                x: 24; anchors.verticalCenter: parent.verticalCenter
                text: settings.title
                font.pixelSize: 18; font.weight: Font.DemiBold; color: "#1c2620"
            }
            IconButton {
                anchors.right: parent.right; anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: "✕"
                font.pixelSize: 14
                tooltipText: "关闭"
                onClicked: settings.close()
            }
        }
        ColumnLayout {
            width: parent.width
            spacing: 6

            StyledCheck {
                text: "智能模式"
                checked: smart.enabled
                onClicked: smart.enabled = checked
                Layout.fillWidth: true
            }
            StyledCheck {
                text: "下载整个播放列表"
                checked: api.options.playlist
                onClicked: api.setOption("playlist", checked)
                Layout.fillWidth: true
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: "#e7ece4"; Layout.topMargin: 8; Layout.bottomMargin: 8 }

            RowLayout {
                Layout.fillWidth: true
                Label { text: "视频字幕"; font.pixelSize: 14; color: "#26302a"; Layout.fillWidth: true }
                StyledCombo {
                    model: ["关闭", "中文", "英文", "中英双语"]
                    currentIndex: model.indexOf(api.options.sub)
                    onActivated: api.setOption("sub", currentText)
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Label { text: "限速"; font.pixelSize: 14; color: "#26302a"; Layout.fillWidth: true }
                StyledCombo {
                    model: ["不限", "512K", "1M", "2M", "5M", "10M"]
                    currentIndex: model.indexOf(api.options.speed)
                    onActivated: api.setOption("speed", currentText)
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: "#e7ece4"; Layout.topMargin: 8; Layout.bottomMargin: 8 }

            Label { text: "保存目录"; font.pixelSize: 12; font.weight: Font.Medium; color: "#7d8a7f" }
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 40
                radius: 9; color: "#f7f9f6"
                border.width: 1; border.color: "#e0e6dd"
                Text {
                    anchors.fill: parent
                    anchors.leftMargin: 12; anchors.rightMargin: 12
                    text: api.options.folder
                    elide: Text.ElideMiddle
                    font.pixelSize: 13; color: "#3a463e"
                    verticalAlignment: Text.AlignVCenter
                }
            }
            RowLayout {
                spacing: 10
                Layout.topMargin: 6
                SecondaryButton { text: "更改目录"; onClicked: api.choose() }
                SecondaryButton { text: "打开目录"; onClicked: api.openFolder() }
                Item { Layout.fillWidth: true }
                PrimaryButton { text: "完成"; onClicked: settings.close() }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: "#e7ece4"; Layout.topMargin: 10; Layout.bottomMargin: 4 }

            RowLayout {
                Layout.fillWidth: true
                Label { text: "Downer 1.0.1"; font.pixelSize: 12; color: "#7d8a7f" }
                Item { Layout.fillWidth: true }
                Label {
                    text: "<a href=\"mailto:7796050@gmail.com\">联系客服</a>"
                    font.pixelSize: 12
                    linkColor: "#278200"
                    onLinkActivated: (link) => Qt.openUrlExternally(link)
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.NoButton
                        cursorShape: parent.hoveredLink ? Qt.PointingHandCursor : Qt.ArrowCursor
                    }
                }
            }
        }
    }

    Item {
        visible: library
        anchors.fill: parent
        anchors.topMargin: bar.height + 16
        anchors.leftMargin: 18; anchors.rightMargin: 18; anchors.bottomMargin: 18

        ColumnLayout {
            anchors.fill: parent
            spacing: 14

            RowLayout {
                spacing: 10
                Label {
                    text: "下载列表"
                    font.pixelSize: 22; font.weight: Font.DemiBold; color: "#1c2620"
                }
                Rectangle {
                    implicitWidth: countText.implicitWidth + 16
                    implicitHeight: 24
                    radius: 12; color: "#e7f4dc"
                    Text {
                        id: countText
                        anchors.centerIn: parent
                        text: api.jobs.length
                        font.pixelSize: 13; font.weight: Font.DemiBold; color: "#278200"
                    }
                }
                Item { Layout.fillWidth: true }
                SearchBox {
                    id: filter
                    Layout.preferredWidth: 220
                    Layout.preferredHeight: 38
                    placeholderText: "搜索任务"
                }
                SecondaryButton { text: "清除已完成记录"; onClicked: api.action("", "clear") }
                SecondaryButton { text: "返回浏览器"; onClicked: library = false }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ListView {
                    id: jobList
                    anchors.fill: parent
                    clip: true
                    spacing: 10
                    model: api.jobs
                    ScrollBar.vertical: ScrollBar {
                        policy: ScrollBar.AsNeeded
                        contentItem: Rectangle {
                            implicitWidth: 6; radius: 3
                            color: parent.pressed ? "#9db89a" : "#c9d4c6"
                        }
                        background: Rectangle { color: "transparent" }
                    }
                    delegate: Item {
                        id: delegateRoot
                        required property var modelData
                        width: ListView.view.width
                        height: visible ? 92 : 0
                        visible: (modelData.name + modelData.url).toLowerCase().includes(filter.text.toLowerCase())

                        readonly property real percent: {
                            const m = String(modelData.info).match(/(\d+(?:\.\d+)?)%/)
                            return m ? Math.min(100, parseFloat(m[1])) : -1
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: 13
                            color: cardHover.hovered ? "#fdfefd" : "#ffffff"
                            border.width: 1
                            border.color: cardHover.hovered ? "#c4dcb6" : "#e2e8df"
                            Behavior on border.color { ColorAnimation { duration: 120 } }

                            HoverHandler { id: cardHover }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 16; anchors.rightMargin: 14
                                anchors.topMargin: 12; anchors.bottomMargin: 12
                                spacing: 14

                                Rectangle {
                                    Layout.preferredWidth: 52
                                    Layout.preferredHeight: 52
                                    radius: 12
                                    color: win.stateSoftColor(delegateRoot.modelData.state)
                                    Text {
                                        anchors.centerIn: parent
                                        text: delegateRoot.modelData.mode
                                        font.pixelSize: 12
                                        font.weight: Font.Bold
                                        color: win.stateColor(delegateRoot.modelData.state)
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 5
                                    Label {
                                        text: delegateRoot.modelData.name
                                        elide: Text.ElideMiddle
                                        Layout.fillWidth: true
                                        font.pixelSize: 15
                                        font.weight: Font.Medium
                                        color: "#1c2620"
                                    }
                                    RowLayout {
                                        spacing: 8
                                        Rectangle {
                                            implicitWidth: stateText.implicitWidth + 14
                                            implicitHeight: 21
                                            radius: 10
                                            color: win.stateSoftColor(delegateRoot.modelData.state)
                                            Text {
                                                id: stateText
                                                anchors.centerIn: parent
                                                text: delegateRoot.modelData.state
                                                font.pixelSize: 12
                                                font.weight: Font.DemiBold
                                                color: win.stateColor(delegateRoot.modelData.state)
                                            }
                                        }
                                        Label {
                                            text: delegateRoot.modelData.info
                                            Layout.fillWidth: true
                                            elide: Text.ElideRight
                                            font.pixelSize: 13
                                            color: delegateRoot.modelData.state === "失败" ? "#a93226" : "#7d8a7f"
                                        }
                                    }
                                    Rectangle {
                                        visible: delegateRoot.modelData.state === "下载中" && delegateRoot.percent >= 0
                                        Layout.fillWidth: true
                                        height: 5; radius: 3
                                        color: "#e7ece4"
                                        Rectangle {
                                            width: parent.width * delegateRoot.percent / 100
                                            height: parent.height; radius: 3
                                            color: "#3bbc00"
                                            Behavior on width { NumberAnimation { duration: 250 } }
                                        }
                                    }
                                }

                                SmallButton {
                                    primary: delegateRoot.modelData.state === "已完成"
                                    text: delegateRoot.modelData.state === "已完成" ? "播放"
                                          : delegateRoot.modelData.state === "下载中" ? "暂停"
                                          : delegateRoot.modelData.state === "等待中" ? "取消" : "继续"
                                    onClicked: api.action(delegateRoot.modelData.id, "toggle")
                                }
                                SmallButton {
                                    visible: delegateRoot.modelData.state === "已完成"
                                    text: "显示文件"
                                    onClicked: api.action(delegateRoot.modelData.id, "show")
                                }
                                SmallButton {
                                    danger: true
                                    text: "移除记录"
                                    enabled: delegateRoot.modelData.state !== "下载中"
                                    onClicked: api.action(delegateRoot.modelData.id, "remove")
                                }
                            }
                        }
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 12
                    visible: api ? !api.jobs.length : false
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 72; height: 72; radius: 36
                        color: "#e7f4dc"
                        Text {
                            anchors.centerIn: parent
                            text: "↓"; font.pixelSize: 32; font.weight: Font.Bold; color: "#3bbc00"
                        }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "暂无下载任务"
                        font.pixelSize: 16; font.weight: Font.DemiBold; color: "#3a463e"
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "粘贴链接后，任务会出现在这里"
                        font.pixelSize: 13; color: "#98a59a"
                    }
                }
            }
        }
    }
}
