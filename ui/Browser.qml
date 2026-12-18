import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15
import QtWebView




FocusScope {
    id: root
    required property var itemListViewModel

    property string urlString : ""
    property int mode: Browser.Mode.Default

    readonly property alias atHomePage: homePage.visible
    readonly property alias pasteButton: downloadButton
    readonly property alias webEngineView: webView.item
    readonly property alias url: webView.url
    readonly property alias searchBox: urlTextField

    property bool isCurrentUrlDownloadable: false

    implicitHeight: content.implicitHeight

    enum Mode {
        Default,
        Minimized,
        MinimizedWithHome

    }
    signal closeRequested()
    signal openRequested()
    signal downloadRequested(string url)
    signal checkUrlRequested(string url)
    signal forceFocusOnPrevItem()
    signal javaScriptConsoleMessage(var level, string message, int lineNumber, string sourceID)

    Keys.enabled: true
    Keys.onEscapePressed: {
        if (activeFocus)
            closeRequested()
    }

    function closePostPasteOptions() {
        
    }

    Rectangle {
        id: background
        anchors.fill: parent
        anchors.topMargin: root.mode === Browser.Mode.Default ? 12 : 0
        color: "white"
        radius: 16
        border.width: 1
        border.color: "#dfe6db"

        Rectangle {
            anchors.fill: parent
            anchors.topMargin: 7
            radius: 16
            color: Qt.rgba(0.10, 0.16, 0.10, 0.10)
            z: -1
        }
    }

    Rectangle {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: 44
        height: 18
        radius: 9
        color: "white"
        border.width: 1
        border.color: "#e2e8df"
        visible: root.mode === Browser.Mode.Default

        IconButton {
            anchors.fill: parent
            iconSource: "image/arrow-down.png"
            normalColor: "#999999"
            onClicked: closeRequested()
        }
    }

    MouseArea {
        anchors.fill: background
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => {
            forceActiveFocus()
            mouse.accepted = true
        }
    }

    function goTo(url) {
        openRequested()
        urlString = url
    }

    function goHome() {
        urlTextField.clear()
        urlString = ""
    }

    function isStringUrl(text) {
        return text.indexOf(" ") < 0 && text.indexOf(".") >= 0
    }

    ColumnLayout {
        id: content
        anchors.fill: background
        spacing: 0

        RowLayout {
            id: header
            Layout.fillWidth: true
            Layout.leftMargin: 14
            Layout.rightMargin: 14
            Layout.topMargin: 12
            Layout.bottomMargin: 12
            Layout.maximumHeight: 64
            spacing: 4

            IconButton {
                id: home
                Accessible.name: tooltipText
                iconSource: "image/home.png"
                enabled: !homePage.visible
                //: Button tooltip: show home page in browser
                tooltipText: qsTr("Show Home Page")
                tooltipAlign: Qt.AlignLeft
                normalColor: "#26302a"
                onClicked: {
                    openRequested()
                    goHome()
                }
                Keys.onBacktabPressed: forceFocusOnPrevItem()
            }

            IconButton {
                id: back
                Accessible.name: tooltipText
                Layout.leftMargin: 4
                iconSource: "image/normal-left-arrow.png"
                enabled: webView.canGoBack
                normalColor: "#26302a"
                //: Button tooltip: go to previous page in browser
                tooltipText: qsTr("Go Back")
                onClicked: {
                    openRequested()
                    webView.goBack()
                }
            }

            IconButton {
                id: forward
                Accessible.name: tooltipText
                Layout.leftMargin: 4
                iconSource: "image/normal-right-arrow.png"
                enabled: webView.canGoForward
                normalColor: "#26302a"
                //: Button tooltip: go to next page in browser
                tooltipText: qsTr("Go Forward")
                onClicked: {
                    openRequested()
                    webView.goForward()
                }
            }

            SearchBox {
                id: urlTextField
                Layout.leftMargin: 12
                Layout.fillWidth: true
                Layout.fillHeight: true
                backgroundColor: "#f6f8f5"
                placeholderText: root.mode === Browser.Mode.Default ?
                                     //: Placeholder text for search box
                                     "输入关键词或网址"
                                     //: Placeholder text for search box
                                   : "单击以显示浏览器"
                text: webView.url
                onActiveFocusChanged: {
                    if (activeFocus) {
                        selectAll()
                        openRequested()
                    }
                }
                onAccepted: goTo(urlTextField.text)
            }

            ShadowButton {
                Layout.leftMargin: 8
                Layout.preferredHeight: 40
                Layout.alignment: Qt.AlignVCenter
                enabled: urlTextField.text.length > 0
                text: isStringUrl(urlTextField.text.trim()) ?
                          //: Browser button: go to url
                          "前往"
                          //: Browser button: search in youtube
                        : "搜索"
                horizontalPadding: 24
                onClicked: {
                    openRequested()
                    urlString = urlTextField.text
                }
            }
        }

        Rectangle {
            id: delimeter
            Layout.fillWidth: true
            height: 1
            color: "#e7ece4"
            visible: root.mode !== Browser.Mode.Minimized

            Rectangle {
                anchors {
                    left: parent.left
                    bottom: parent.bottom
                }
                height: 3
                radius: 2
                color: "#3bbc00"
                visible: webView.loading && webView.loadProgress < 100
                width: parent.width * webView.loadProgress / 100
            }
        }

        Item {
            id: homePage
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitHeight: homePageContent.implicitHeight
            visible: urlString.length === 0 && root.mode !== Browser.Mode.Minimized

            Column {
                id: homePageContent
                anchors.centerIn: parent
                spacing: 20

                Label {
                    id: homeTitle
                    activeFocusOnTab: true
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 554
                    text: "选择下方站点，或输入关键词搜索"
                    horizontalAlignment: Text.AlignHCenter
                    font.pixelSize: 24
                    font.weight: Font.DemiBold
                    color: "#1c2620"
                    wrapMode: Text.Wrap
                    visible: root.mode === Browser.Mode.Default
                }

                GridLayout {
                    id: homeButtons
                    anchors.horizontalCenter: parent.horizontalCenter
                    rows: 2
                    columns: 5
                    rowSpacing: Math.ceil(12 * scaleFactor)
                    columnSpacing: rowSpacing
                    property real scaleFactor: {
                        const screenArea = Screen.desktopAvailableWidth * Screen.desktopAvailableHeight
                        const minArea = 570 * 900
                        const area = root.height * root.width
                        return Math.min(2, Math.max(1, (area - minArea) / (screenArea - minArea) + 1))
                    }

                    component LinkButton: MouseArea {
                        id: linkButtonRoot
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: tooltipText
                        Layout.preferredWidth: Math.ceil(92 * homeButtons.scaleFactor)
                        Layout.preferredHeight: Math.ceil(92 * homeButtons.scaleFactor)
                        property alias iconSource: icon.source
                        property string targetUrl: ""
                        property int tooltipAlign: Qt.AlignHCenter
                        property string tooltipText: ""

                        Rectangle {
                            anchors.fill: parent
                            radius: 16
                            color: linkButtonRoot.containsPress ? "#e4f2da"
                                   : (linkButtonRoot.containsMouse || linkButtonRoot.activeFocus) ? "#f2f8ee"
                                   : "#fafcfa"
                            border.width: linkButtonRoot.activeFocus ? 2 : 1
                            border.color: linkButtonRoot.activeFocus ? "#3bbc00"
                                          : linkButtonRoot.containsMouse ? "#c4dcb6"
                                          : "#e7ece4"
                            Behavior on color { ColorAnimation { duration: 120 } }
                            Behavior on border.color { ColorAnimation { duration: 120 } }
                        }

                        hoverEnabled: enabled
                        cursorShape: enabled ? Qt.PointingHandCursor : undefined
                        acceptedButtons: Qt.LeftButton

                        onEntered: {
                            if (typeof windowTooltip !== "undefined" && windowTooltip && tooltipText.length > 0)
                                windowTooltip.showTooltip(tooltipText, icon, tooltipAlign)
                        }
                        onExited: {
                            if (typeof windowTooltip !== "undefined" && windowTooltip)
                                windowTooltip.hideTooltip()
                        }
                        onCanceled: {
                            if (typeof windowTooltip !== "undefined" && windowTooltip)
                                windowTooltip.hideTooltip()
                        }
                        onPressed: {
                            if (typeof windowTooltip !== "undefined" && windowTooltip)
                                windowTooltip.hideTooltip()
                        }
                        onClicked: {
                            goTo(targetUrl)
                            
                        }
                        Keys.onSpacePressed: (event) => {
                            clicked(event)
                        }

                        property real originalSizeWidth: 0
                        property real originalSizeHeight: 0

                        Image {
                            id: icon
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.top
                            anchors.topMargin: Math.ceil(14 * homeButtons.scaleFactor)
                            width: Math.ceil(44 * homeButtons.scaleFactor)
                            height: width
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            scale: linkButtonRoot.containsPress ? 0.94 : 1
                            Behavior on scale { NumberAnimation { duration: 100 } }
                            onStatusChanged: {
                                if (status === Image.Ready && originalSizeWidth === 0) {
                                    originalSizeWidth = width
                                    originalSizeHeight = height
                                    sourceSize.width = Qt.binding(() => Math.ceil(homeButtons.scaleFactor * originalSizeWidth))
                                    sourceSize.height = Qt.binding(() => Math.ceil(homeButtons.scaleFactor * originalSizeHeight))
                                }
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: Math.ceil(10 * homeButtons.scaleFactor)
                            text: linkButtonRoot.tooltipText
                            font.pixelSize: 12
                            font.weight: linkButtonRoot.containsMouse ? Font.DemiBold : Font.Medium
                            color: linkButtonRoot.containsMouse ? "#278200" : "#5c6a5f"
                        }
                    }

                    LinkButton {
                        iconSource: "image/youtube-icon.svg"
                        targetUrl: "https://www.youtube.com"
                        tooltipText: "YouTube"
                    }
                    LinkButton {
                        iconSource: "image/soundcloud-icon.svg"
                        targetUrl: "https://www.soundcloud.com"
                        tooltipText: "Soundcloud"
                    }
                    LinkButton {
                        iconSource: "image/facebook-icon.svg"
                        targetUrl: "https://www.facebook.com"
                        tooltipText: "Facebook"
                    }
                    LinkButton {
                        iconSource: "image/vimeo-icon.svg"
                        targetUrl: "https://www.vimeo.com"
                        tooltipText: "Vimeo"
                    }
                    LinkButton {
                        iconSource: "image/tik-tok-icon.svg"
                        targetUrl: "https://www.tiktok.com"
                        tooltipText: "TikTok"
                    }
                    LinkButton {
                        iconSource: "image/naver-icon.svg"
                        targetUrl: "https://tv.naver.com"
                        tooltipText: "Naver.tv"
                    }
                    LinkButton {
                        iconSource: "image/twitch-icon.svg"
                        targetUrl: "https://www.twitch.tv"
                        tooltipText: "Twitch"
                    }
                    LinkButton {
                        iconSource: "image/dailymotion-icon.svg"
                        targetUrl: "https://www.dailymotion.com"
                        tooltipText: "Dailymotion"
                    }
                    LinkButton {
                        iconSource: "image/bilibili-icon.svg"
                        targetUrl: "https://www.bilibili.com"
                        tooltipText: "BiliBili"
                    }
                    LinkButton {
                        iconSource: "image/rumble-icon.svg"
                        targetUrl: "https://www.rumble.com"
                        tooltipText: "Rumble"
                    }
                }
            }
        }

        Loader {
            id: webView
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            active: root.visible && !homePage.visible
            visible: active && root.mode !== Browser.Mode.Minimized


            readonly property string url: item ? item.url.toString() : ""
            readonly property bool loading: item ? item.loading : false
            readonly property int loadProgress: item ? item.loadProgress : 0
            readonly property bool canGoBack: item ? item.canGoBack : false
            readonly property bool canGoForward: item ? item.canGoForward : false
            function goBack(){ if(item) item.goBack() }
            function goForward(){ if(item) item.goForward() }
            sourceComponent: WebView {
                // 内置浏览器为 WKWebView（系统 WebKit 内核），默认 UA 会被 Bilibili 判定版本过低；
                // 设为现代 Chrome macOS UA（与 curl_cffi chrome-142 指纹目标一致）。
                httpUserAgent: "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"
                url: {
                    let s = root.urlString.trim()
                    if (!s) return ""
                    if (/^https?:\/\//i.test(s)) return s
                    return isStringUrl(s) ? "https://"+s : "https://www.youtube.com/results?search_query="+encodeURIComponent(s)
                }
                onUrlChanged: root.checkUrlRequested(url.toString())
            }
        }
        Button {
            id: downloadButton
            visible: root.visible && !homePage.visible
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 210
            Layout.preferredHeight: 40
            Layout.topMargin: 10
            Layout.bottomMargin: 12
            enabled: webView.url.startsWith("http")
            text: "下载此页"
            font.pixelSize: 15
            font.weight: Font.DemiBold
            palette.buttonText: "white"
            hoverEnabled: true
            opacity: enabled ? 1 : 0.45
            background: Rectangle {
                radius: 10
                color: downloadButton.down ? "#278200"
                       : downloadButton.hovered ? "#34a800"
                       : "#3bbc00"
                border.width: downloadButton.visualFocus ? 2 : 1
                border.color: downloadButton.visualFocus ? "#1d6600" : "#33a300"
                Behavior on color { ColorAnimation { duration: 120 } }
            }
            onClicked: root.downloadRequested(webView.url)
        }
    }
}