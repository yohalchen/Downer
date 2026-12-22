import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Shapes
import QtWebView
import QtCore

ApplicationWindow {
    id: win
    visible: true
    title: " "  // The centered heading replaces the native macOS title.
    topPadding: 0
    readonly property bool compact: height < 690
    width: 1100; height: 704
    minimumWidth: 930; minimumHeight: 610
    flags: Qt.Window | Qt.WindowTitleHint | Qt.WindowSystemMenuHint | Qt.WindowMinMaxButtonsHint | Qt.WindowCloseButtonHint | Qt.ExpandedClientAreaHint | Qt.NoTitleBarBackgroundHint
    color: "#1b104a"
    property bool expanded: false
    property bool library: false
    property int filterIndex: 0
    readonly property var opts: api.options
    readonly property bool video: opts.type === "视频"
    readonly property var jobs: api.jobs
    readonly property int complete: jobs.filter(j => j.state === "已完成").length
    readonly property int active: jobs.filter(j => ["下载中","等待中"].includes(j.state)).length
    readonly property var sites: [
        ["YouTube","youtube","www.youtube.com"],["Bilibili","bilibili","www.bilibili.com"],
        ["TikTok","tik-tok","www.tiktok.com"],["SoundCloud","soundcloud","www.soundcloud.com"],
        ["Vimeo","vimeo","www.vimeo.com"],["Twitch","twitch","www.twitch.tv"],
        ["Facebook","facebook","www.facebook.com"],["Dailymotion","dailymotion","www.dailymotion.com"],
        ["Naver TV","naver","tv.naver.com"],["Rumble","rumble","www.rumble.com"]
    ]
    readonly property var glyphs: ({
        home:"M3 10L12 2L21 10V20Q21 22 19 22H15V14H9V22H5Q3 22 3 20Z",
        queue:"M4 7H6 M10 7H21 M4 12H6 M10 12H21 M4 17H6 M10 17H21",
        globe:"M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0 M2 12H22 M12 2C6 7 6 17 12 22C18 17 18 7 12 2Z",
        folder:"M2 7V5Q2 3 4 3H9L12 6H20Q22 6 22 8V18Q22 21 19 21H5Q2 21 2 18Z M2 10H22",
        settings:"M3 6H7 M13 6H21 M3 17H13 M19 17H21 M7 6a3 3 0 1 0 6 0a3 3 0 1 0 -6 0 M13 17a3 3 0 1 0 6 0a3 3 0 1 0 -6 0",
        menu:"M3 5H21 M3 12H21 M3 19H21",
        link:"M10 14L14 10 M9 8L13 4A5 5 0 0 1 20 11L16 15 M15 16L11 20A5 5 0 0 1 4 13L8 9",
        search:"M3 10a7 7 0 1 0 14 0a7 7 0 1 0 -14 0 M15 15L21 21",
        arrow:"M5 12H19 M13 6L19 12L13 18", back:"M16 5L9 12L16 19", next:"M9 5L16 12L9 19",
        close:"M6 6L18 18M6 18L18 6", down:"M6 9L12 15L18 9",
        audio:"M9 17V6L20 3V15 M9 17a3.5 3 0 1 0 -7 0a3.5 3 0 1 0 7 0 M20 15a3.5 3 0 1 0 -7 0a3.5 3 0 1 0 7 0",
        video:"M2 7Q2 4 5 4H19Q22 4 22 7V17Q22 20 19 20H5Q2 20 2 17Z M10 9L15 12L10 15Z",
        bolt:"M14 2L4 14H11L10 22L20 9H13Z"
    })
    function home() { library = false; expanded = false }
    function queue() { library = true; filterIndex = 0 }
    function paste(s) {
        input.text = s
        if (opts.smart && s.length && api.add(s)) { queue(); return }
        invalid.visible = s.length > 0 && opts.smart
        dialog.open()
    }
    Shortcut { sequence: "Ctrl+Shift+V"; onActivated: win.paste(api.clipboard()) }
    Shortcut { sequence: "Ctrl+J"; onActivated: library = !library }
    Shortcut { sequence: "Ctrl+,"; onActivated: settings.open() }

    component T: Text {
        color: "white"; font.pixelSize: 14
        verticalAlignment: Text.AlignVCenter
        textFormat: Text.PlainText
    }
    component Heading: T { font.pixelSize: 17; font.weight: Font.DemiBold }
    component Glyph: Item {
        id: glyph
        property string name
        property color ink: "white"
        property int size: 20
        implicitWidth: size; implicitHeight: size
        Shape {
            width: 24; height: 24
            scale: glyph.size / 24; transformOrigin: Item.TopLeft
            ShapePath {
                fillColor: "transparent"; strokeColor: glyph.ink; strokeWidth: 2
                joinStyle: ShapePath.RoundJoin; capStyle: ShapePath.RoundCap
                PathSvg { path: win.glyphs[glyph.name] || "" }
            }
        }
    }
    component Glass: Rectangle {
        radius: 21; border.color: "#30ffffff"
        gradient: Gradient {
            GradientStop { position: 0; color: "#24ffffff" }
            GradientStop { position: 1; color: "#10ffffff" }
        }
    }
    component ActionBtn: Button {
        id: b
        property string symbol: ""
        property string hint: ""
        property bool primary: false
        property bool selected: false
        property bool flatStyle: false
        property bool danger: false
        property color ink: danger ? "#ffb8d4" : "white"
        implicitHeight: 40; implicitWidth: Math.max(40, body.implicitWidth + (text ? 30 : 0))
        padding: 0; hoverEnabled: true
        Accessible.name: text || hint
        ToolTip.visible: hovered && hint.length > 0
        ToolTip.text: hint; ToolTip.delay: 450
        opacity: enabled ? 1 : 0.38
        scale: down ? 0.97 : 1
        contentItem: Item {
            Row {
                id: body; anchors.centerIn: parent; spacing: 7
                Glyph { visible: b.symbol !== ""; name: b.symbol; size: b.text ? 17 : 21; ink: b.ink; anchors.verticalCenter: parent.verticalCenter }
                T { visible: b.text !== ""; text: b.text; color: b.ink; font: b.font; anchors.verticalCenter: parent.verticalCenter }
            }
        }
        font.pixelSize: 14; font.weight: Font.Medium
        background: Rectangle {
            radius: Math.min(13, height/2)
            color: b.hovered ? "#35ffffff" : b.selected ? "#30ffffff" : b.flatStyle ? "transparent" : "#18ffffff"
            border.color: b.visualFocus ? "#eebaff" : b.selected || b.primary ? "#55ffffff" : "transparent"
            gradient: b.primary ? accent : null
            Gradient {
                id: accent; orientation: Gradient.Horizontal
                GradientStop { position: 0; color: b.hovered ? "#eb4bd7" : "#ce35c4" }
                GradientStop { position: 1; color: b.hovered ? "#9f5aff" : "#8439ee" }
            }
            Behavior on color { ColorAnimation { duration: 120 } }
        }
    }
    component Select: ComboBox {
        id: c
        objectName: keyName+"Select"
        required property string keyName
        currentIndex: model.indexOf(win.opts[keyName])
        onActivated: api.setOption(keyName, currentText)
        implicitHeight: 41; implicitWidth: 132
        leftPadding: 14; rightPadding: 30
        contentItem: T { text: c.displayText; font.weight: Font.Medium }
        indicator: Glyph { name: "down"; size: 16; x: c.width - 29; anchors.verticalCenter: parent.verticalCenter }
        background: Rectangle { radius: 11; color: "#35160642"; border.color: c.hovered || c.visualFocus ? "#e6b8ff" : "#33ffffff" }
        delegate: ItemDelegate {
            required property string modelData
            required property int index
            width: c.width - 10; height: 32
            contentItem: T { text: modelData; leftPadding: 7 }
            background: Rectangle { radius: 7; color: parent.hovered || parent.index === c.highlightedIndex ? "#7545b3" : "transparent" }
        }
        popup: Popup {
            y: c.height + 4; width: c.width; padding: 5
            background: Rectangle { radius: 12; color: "#382262"; border.color: "#67508b" }
            contentItem: ListView { implicitHeight: contentHeight; model: c.delegateModel; currentIndex: c.highlightedIndex; clip: true }
        }
    }
    component OptionToggle: Switch {
        id: toggle
        required property string keyName
        checked: opts[keyName]
        onClicked: api.setOption(keyName,checked)
        padding: 0; implicitHeight: 32
        contentItem: T { text: toggle.text; rightPadding: 52 }
        indicator: Rectangle {
            x: toggle.width - width; anchors.verticalCenter: parent.verticalCenter
            width: 40; height: 23; radius: 12
            color: toggle.checked ? "#ec68d5" : "#45ffffff"
            Rectangle { width: 17; height: 17; radius: 9; y: 3; x: toggle.checked ? 20 : 3; Behavior on x { NumberAnimation { duration: 130 } } }
        }
    }
    component Output: ColumnLayout {
        spacing: win.compact ? 5 : 10
        RowLayout {
            spacing: 5
            Repeater {
                model: ["音频","视频"]
                ActionBtn {
                    required property string modelData
                    text: modelData; symbol: modelData === "视频" ? "video" : "audio"
                    primary: opts.type === modelData
                    Layout.fillWidth: true; Layout.preferredWidth: 80
                    onClicked: api.setOption("type",modelData)
                }
            }
        }
        T { text: "文件格式"; color: "#e5d5f8"; font.pixelSize: 13; Layout.topMargin: 4 }
        Select {
            Layout.fillWidth: true; keyName: video ? "video" : "audio"
            model: video ? ["MP4","MKV","自动"] : ["M4A","MP3","OPUS","FLAC","WAV"]
        }
        T { text: video ? "分辨率" : "音质"; color: "#e5d5f8"; font.pixelSize: 13; Layout.topMargin: 4 }
        Select {
            Layout.fillWidth: true; keyName: video ? "height" : "rate"
            model: video ? ["最佳","4320p","2160p","1440p","1080p","720p","480p","360p"] : ["64kbps","96kbps","128kbps","192kbps","256kbps","320kbps"]
        }
    }
    background: Canvas {
        onPaint: {
            let ctx = getContext("2d")
            ctx.fillStyle = "#130c3c"; ctx.fillRect(0,0,width,height)
            function glow(x,y,r,c) {
                let g = ctx.createRadialGradient(x,y,0,x,y,r)
                g.addColorStop(0,c); g.addColorStop(1,"transparent")
                ctx.fillStyle=g; ctx.fillRect(0,0,width,height)
            }
            glow(0,height*.38,width*.54,"#8c27b5")
            glow(width*.65,height*1.16,width*.68,"#7021bf")
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }
    Item {
        id: header
        width: parent.width; height: 58
        DragHandler { target: null; onActiveChanged: if (active) win.startSystemMove() }
        Heading { anchors.centerIn: parent; text: "Downer"; font.pixelSize: 16 }
        ActionBtn { anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter
            symbol: "menu"; hint: "偏好设置"; flatStyle: true; onClicked: settings.open() }
    }
    ColumnLayout {
        anchors.top: header.bottom; anchors.bottom: parent.bottom; anchors.bottomMargin: 22
        width: 78; spacing: 12
        Repeater {
            model: [["home","下载首页"],["queue","下载列表"],["globe","内置浏览器"],["folder","打开保存目录"],["settings","偏好设置"]]
            ActionBtn {
                required property int index
                required property var modelData
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 46; Layout.preferredHeight: 46
                symbol: modelData[0]; hint: modelData[1]; flatStyle: true
                selected: index === (library ? 1 : expanded ? 2 : 0)
                ink: selected ? "white" : "#d8c4f6"
                onClicked: {
                    if(index===0) win.home()
                    if(index===1) win.queue()
                    if(index===2) { library=false; expanded=true }
                    if(index===3) api.openFolder()
                    if(index===4) settings.open()
                }
            }
        }
        Item { Layout.fillHeight: true }
        Image { source: "image://brand/downer"; Layout.alignment: Qt.AlignHCenter; Layout.preferredWidth: 43; Layout.preferredHeight: 43; mipmap: true }
    }
    Item {
        id: workspace
        anchors.fill: parent; anchors.topMargin: header.height
        anchors.leftMargin: 78; anchors.rightMargin: 22; anchors.bottomMargin: 22
        ColumnLayout {
            anchors.fill: parent; spacing: 15; visible: !library && !expanded
            RowLayout {
                spacing: 15; Layout.fillHeight: true; Layout.fillWidth: true
                Glass {
                    Layout.preferredWidth: Math.max(213,workspace.width*.234); Layout.fillHeight: true
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: win.compact ? 15 : 20; spacing: win.compact ? 4 : 9
                        Heading { text: "下载设置" }
                        Item { Layout.fillHeight: true }
                        Output { Layout.fillWidth: true }
                        Item { Layout.fillHeight: true }
                        Rectangle { Layout.fillWidth: true; height: 1; color: "#29ffffff" }
                        OptionToggle { text: "智能模式"; keyName: "smart"; Layout.fillWidth: true }
                    }
                }
                Glass {
                    id: hero
                    Layout.fillWidth: true; Layout.fillHeight: true
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#51368b" }
                        GradientStop { position: 0.55; color: "#ad5dc4" }
                        GradientStop { position: 1; color: "#fb79c8" }
                    }
                    Canvas {
                        anchors.fill: parent
                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()
                        onPaint: {
                            let ctx=getContext("2d"), x=width/2, y=height*.38
                            ctx.clearRect(0,0,width,height)
                            let glow=ctx.createRadialGradient(x,y,0,x,y,width*.46)
                            glow.addColorStop(0,"#80ffdcff"); glow.addColorStop(1,"#00ffe0ff")
                            ctx.fillStyle=glow; ctx.fillRect(0,0,width,height)
                            for(let i=0;i<3;i++){
                                ctx.beginPath()
                                ctx.ellipse(x-width*(.26+i*.075),y-height*(.11+i*.038),width*(.52+i*.15),height*(.22+i*.076))
                                ctx.strokeStyle="#32ffffff"; ctx.lineWidth=1; ctx.stroke()
                            }
                        }
                    }
                    Repeater {
                        model: [[.17,.32,6],[.76,.21,9],[.84,.47,5],[.28,.55,8]]
                        Rectangle {
                            required property var modelData
                            x: hero.width*modelData[0]; y: hero.height*modelData[1]
                            width: modelData[2]; height: width; radius: width/2; color: "#eaffedff"
                        }
                    }
                    Image {
                        width: Math.min(hero.height*.49,hero.width*.55); height: width; mipmap: true
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: hero.height*.36-height/2; source: "image://brand/downer"
                    }
                    Column {
                        anchors.horizontalCenter: parent.horizontalCenter; y: parent.height*.635
                        spacing: 12
                        ActionBtn {
                            objectName: "paste"; text: "粘贴链接"; symbol: "link"; font.pixelSize: 17; font.weight: Font.DemiBold
                            width: 178; height: 49; ink: "#5a1b92"; anchors.horizontalCenter: parent.horizontalCenter
                            background: Rectangle { radius: 25; color: parent.hovered ? "white" : "#fff5ff" }
                            onClicked: win.paste(api.clipboard())
                        }
                        ActionBtn {
                            objectName: "manual"; text: "手动输入或批量添加"; flatStyle: true; height: 32
                            anchors.horizontalCenter: parent.horizontalCenter; ink: "#441253"
                            onClicked: win.paste("")
                        }
                    }
                }
                Glass {
                    Layout.preferredWidth: Math.max(199,workspace.width*.224); Layout.fillHeight: true
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: win.compact ? 15 : 20; spacing: win.compact ? 4 : 8
                        Heading { text: "下载概览" }
                        Item { Layout.fillHeight: true }
                        Item {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: Math.min(parent.width*.81,hero.height*.37)
                            Layout.preferredHeight: width
                            Canvas {
                                id: ring
                                anchors.fill: parent
                                property real ratio: jobs.length ? complete/jobs.length : 0
                                onRatioChanged: requestPaint()
                                onWidthChanged: requestPaint()
                                onHeightChanged: requestPaint()
                                onPaint: {
                                    let c=getContext("2d"), r=width/2
                                    c.clearRect(0,0,width,height)
                                    c.lineWidth=11; c.lineCap="round"
                                    c.beginPath(); c.arc(r,r,r-7,0,Math.PI*2)
                                    c.strokeStyle="#26ffffff"; c.stroke()
                                    if(ratio>0){
                                        let g=c.createLinearGradient(0,0,width,height)
                                        g.addColorStop(0,"#75e6ff"); g.addColorStop(.53,"#c596ff"); g.addColorStop(1,"#ff78da")
                                        c.beginPath(); c.arc(r,r,r-7,-Math.PI/2,Math.PI*(2*ratio-.5)); c.strokeStyle=g; c.stroke()
                                    }
                                }
                            }
                            Column {
                                anchors.centerIn: parent; spacing: 1
                                Heading { text: jobs.length; font.pixelSize: 32; anchors.horizontalCenter: parent.horizontalCenter }
                                T { text: "全部任务"; color: "#dac5ef"; font.pixelSize: 12 }
                            }
                        }
                        Item { Layout.fillHeight: true }
                        Repeater {
                            model: [["进行中",active,"#73defb"],["已完成",complete,"#f994dc"]]
                            RowLayout {
                                required property var modelData
                                spacing: 9
                                Rectangle { color: modelData[2]; radius: 5; width: 9; height: 9 }
                                T { text: modelData[0]; Layout.fillWidth: true; color: "#ece2ff" }
                                Heading { text: modelData[1]; font.pixelSize: 15 }
                            }
                        }
                        Item { Layout.fillHeight: true }
                        ActionBtn { text: "查看列表"; symbol: "queue"; Layout.fillWidth: true; onClicked: win.queue() }
                    }
                }
            }
            Glass {
                Layout.fillWidth: true; Layout.preferredHeight: Math.min(193,workspace.height*.30)
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 20; spacing: 12
                    RowLayout {
                        Heading { text: "常用站点"; Layout.fillWidth: true }
                        Search { Layout.preferredWidth: 270; Layout.preferredHeight: 36 }
                    }
                    Sites { Layout.fillWidth: true; Layout.fillHeight: true }
                }
            }
            RowLayout {
                Layout.fillWidth: true; Layout.leftMargin: 8; spacing: 10
                Glyph { name: "folder"; ink: "#d5b8ff"; size: 17 }
                T { text: opts.folder.replace(StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://",""), "~"); color: "#e4cffb"; elide: Text.ElideMiddle; Layout.fillWidth: true; font.pixelSize: 13 }
                ActionBtn { text: "更改目录"; flatStyle: true; font.pixelSize: 13; Layout.preferredHeight: 30; onClicked: api.choose() }
                ActionBtn { text: "打开目录"; flatStyle: true; font.pixelSize: 13; Layout.preferredHeight: 30; onClicked: api.openFolder() }
            }
        }
        Glass {
            id: browser; objectName: "browser"
            anchors.fill: parent
            visible: expanded && !library && !dialog.visible && !settings.visible
            readonly property string url: web.item ? web.item.url.toString() : ""
            function goHome() { web.active=false; address.clear() }
            function goTo(value) {
                let s=value.trim()
                if (!s) return
                expanded=true; library=false
                if(!/^https?:\/\//i.test(s))
                    s = !s.includes(" ") && s.includes(".") ? "https://"+s : "https://www.youtube.com/results?search_query="+encodeURIComponent(s)
                web.active=true
                web.item.url=s
            }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 15; spacing: 12
                RowLayout {
                    ActionBtn { symbol: "back"; hint: "后退"; enabled: !!web.item && web.item.canGoBack; onClicked: web.item.goBack() }
                    ActionBtn { symbol: "next"; hint: "前进"; enabled: !!web.item && web.item.canGoForward; onClicked: web.item.goForward() }
                    Search { id: address; Layout.fillWidth: true; Layout.preferredHeight: 42; text: browser.url }
                    ActionBtn { text: "下载此页"; primary: true; enabled: /^https?:/.test(browser.url); onClicked: win.paste(browser.url) }
                    ActionBtn { symbol: "close"; hint: "关闭网页"; flatStyle: true; onClicked: {browser.goHome(); win.home()} }
                }
                Item {
                    Layout.fillHeight: true; Layout.fillWidth: true
                    Sites { visible: !web.active; anchors.centerIn: parent; width: parent.width; height: 110 }
                    Loader {
                        id: web
                        anchors.fill: parent; active: false; visible: browser.visible
                        sourceComponent: WebView {
                            visible: browser.visible
                            httpUserAgent: "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"
                            onUrlChanged: address.text = url.toString()
                        }
                    }
                }
            }
        }
        Glass {
            id: tasks
            anchors.fill: parent; visible: library
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 24; spacing: 18
                RowLayout {
                    Heading { text: "下载列表"; font.pixelSize: 24; Layout.fillWidth: true }
                    ActionBtn { text: "清除已完成记录"; enabled: complete>0; onClicked: clearDialog.open() }
                    ActionBtn { text: "粘贴链接"; symbol: "link"; primary: true; onClicked: win.paste(api.clipboard()) }
                }
                RowLayout {
                    spacing: 8
                    Repeater {
                        model: ["全部","进行中","已完成","已暂停","失败"]
                        ActionBtn {
                            required property int index
                            required property string modelData
                            selected: filterIndex===index; flatStyle: true
                            text: modelData; height: 34; font.pixelSize: 13
                            onClicked: filterIndex=index
                        }
                    }
                }
                ListView {
                    id: list
                    Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 9
                    model: jobs.filter(j => filterIndex===0 || (filterIndex===1 ? ["下载中","等待中"].includes(j.state) : j.state===["","","已完成","已暂停","失败"][filterIndex]))
                    ScrollBar.vertical: ScrollBar {}
                    delegate: Rectangle {
                        id: card
                        required property var modelData
                        readonly property string phase: modelData.state
                        readonly property bool done: phase==="已完成"
                        readonly property bool working: phase==="下载中"
                        readonly property real pct: parseFloat(modelData.info) || 0
                        width: list.width-10; height: 95; radius: 16; color: "#16ffffff"; border.color: "#1cffffff"
                        RowLayout {
                            anchors.fill: parent; anchors.margins: 16; spacing: 13
                            Rectangle {
                                width: 58; height: 58; radius: 15; color: card.modelData.opts?.type==="视频" ? "#5548a6" : "#963fa1"
                                Column {
                                    anchors.centerIn: parent; spacing: 4
                                    Glyph { name: card.modelData.opts?.type==="视频" ? "video":"audio"; anchors.horizontalCenter: parent.horizontalCenter }
                                    T { text: card.modelData.mode; font.pixelSize: 11; font.weight: Font.Bold; anchors.horizontalCenter: parent.horizontalCenter }
                                }
                            }
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 6
                                RowLayout {
                                    T { text: card.modelData.name; Layout.fillWidth: true; elide: Text.ElideMiddle; font.pixelSize: 16; font.weight: Font.DemiBold }
                                    T { text: card.phase; color: card.done ? "#99f8e4" : card.phase==="失败" ? "#ffacca" : "#dbd4ff"; font.pixelSize: 13 }
                                }
                                T {
                                    Layout.fillWidth: true; text: card.modelData.info || card.modelData.url; elide: Text.ElideMiddle
                                    color: "#d5c4ed"; font.pixelSize: 12
                                    HoverHandler { id: infoHover }
                                    ToolTip.visible: infoHover.hovered && truncated
                                    ToolTip.text: text; ToolTip.delay: 500
                                }
                                Rectangle {
                                    visible: card.working; Layout.fillWidth: true; height: 4; radius: 2; color: "#22ffffff"
                                    Rectangle { width: parent.width*Math.min(100,Math.max(0,card.pct))/100; height: 4; radius: 2; color: "#ff83d9" }
                                }
                            }
                            ActionBtn {
                                primary: true; text: card.done ? "播放" : card.working || card.phase==="等待中" ? "暂停" : card.phase==="失败" ? "重试" : "继续"
                                onClicked: api.action(card.modelData.id,"toggle")
                            }
                            ActionBtn { visible: card.done; symbol: "folder"; hint: "在访达中显示"; onClicked: api.action(card.modelData.id,"show") }
                            ActionBtn { symbol: "close"; hint: "移除记录"; flatStyle: true; enabled: !card.working; onClicked: api.action(card.modelData.id,"remove") }
                        }
                    }
                    Column {
                        visible: list.count===0; anchors.centerIn: parent; spacing: 16
                        Image { source: "image://brand/downer"; width: 136; height: width; mipmap: true; anchors.horizontalCenter: parent.horizontalCenter }
                        Heading { text: filterIndex===0 ? "暂无下载任务" : "此分类暂无任务"; anchors.horizontalCenter: parent.horizontalCenter }
                        ActionBtn { text: "添加链接"; symbol: "link"; primary: true; anchors.horizontalCenter: parent.horizontalCenter; onClicked: win.paste("") }
                    }
                }
            }
        }
    }

    component Search: TextField {
        id: field
        placeholderText: "搜索 YouTube 或输入网址"; color: "white"; placeholderTextColor: "#ccbde5"
        selectionColor: "#994fc8"; leftPadding: 38; rightPadding: 38; font.pixelSize: 13
        verticalAlignment: TextInput.AlignVCenter
        background: Rectangle { color: "#34100032"; radius: 12; border.color: field.activeFocus ? "#e5bdff" : "#2bffffff" }
        Glyph { x: 12; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 17; ink: "#d1bde8" }
        ActionBtn {
            hint: "前往"; symbol: "arrow"; flatStyle: true; enabled: !!field.text.trim()
            width: 36; height: parent.height; anchors.right: parent.right; onClicked: browser.goTo(field.text)
        }
        onAccepted: browser.goTo(text)
    }
    component Sites: RowLayout {
        spacing: 1
        Repeater {
            model: win.sites
            Button {
                id: site
                required property var modelData
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 75
                Accessible.name: modelData[0]
                hoverEnabled: true
                background: Rectangle { color: site.hovered || site.visualFocus ? "#1cffffff" : "transparent"; radius: 14 }
                contentItem: Item {
                    Column {
                        anchors.centerIn: parent; spacing: 9
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: Math.max(30, Math.min(51,site.height-29)); height: width; radius: width*.32; color: "#fffaff"
                            Image {
                                source: "image/"+site.modelData[1]+"-icon.svg"; anchors.centerIn: parent
                                width: parent.width*.64; height: width; fillMode: Image.PreserveAspectFit
                                sourceSize.width: 100; mipmap: true
                            }
                        }
                        T { text: site.modelData[0]; font.pixelSize: 12; anchors.horizontalCenter: parent.horizontalCenter; color: "#f2e9ff" }
                    }
                }
                onClicked: browser.goTo("https://"+modelData[2])
            }
        }
    }
    component Sheet: Popup {
        anchors.centerIn: Overlay.overlay
        modal: true; focus: true; padding: 25; width: 466
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        Overlay.modal: Rectangle { color: "#900c0226" }
        background: Glass {
            gradient: Gradient {
                GradientStop {position: 0; color: "#543688"}
                GradientStop {position: 1; color: "#28174e"}
            }
        }
    }
    Sheet {
        id: dialog; objectName: "addDialog"
        onOpened: input.forceActiveFocus()
        contentItem: ColumnLayout {
            spacing: 14
            Heading { text: "新建下载"; font.pixelSize: 21 }
            ScrollView {
                Layout.fillWidth: true; Layout.preferredHeight: 115
                TextArea {
                    id: input; objectName: "links"
                    color: "white"; font.pixelSize: 14; placeholderTextColor: "#cdb8df"; padding: 13
                    placeholderText: "输入视频或音频链接，每行一个"; wrapMode: TextEdit.WrapAnywhere
                    background: Rectangle { color: "#38150534"; radius: 12; border.color: "#5affffff" }
                    onTextChanged: invalid.visible=false
                }
            }
            T { id: invalid; color: "#ffbddc"; text: api.error; visible: false }
            Output { Layout.fillWidth: true }
            RowLayout {
                Layout.fillWidth: true
                ActionBtn { text: "保存到"; symbol: "folder"; flatStyle: true; onClicked: api.choose() }
                T { text: opts.folder.replace(StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://",""), "~"); elide: Text.ElideMiddle; Layout.fillWidth: true; font.pixelSize: 12 }
            }
            RowLayout {
                Item { Layout.fillWidth: true }
                ActionBtn { text: "取消"; onClicked: dialog.close() }
                ActionBtn {
                    text: "开始下载"; primary: true; enabled: !!input.text.trim(); objectName: "submit"
                    onClicked: {
                        if(api.add(input.text)){ dialog.close(); win.queue() }
                        else invalid.visible=true
                    }
                }
            }
        }
    }
    Sheet {
        id: settings; objectName: "settings"
        contentItem: ColumnLayout {
            spacing: 15
            RowLayout {
                Heading { text: "偏好设置"; font.pixelSize: 22; Layout.fillWidth: true }
                T { text: "Downer "+Qt.application.version; color: "#d7c5f0"; font.pixelSize: 13 }
            }
            OptionToggle { text: "智能模式"; keyName: "smart"; Layout.fillWidth: true }
            T { text: "开启后，粘贴有效链接即按首页设置开始下载。"; font.pixelSize: 13; color: "#e1cff4"; Layout.topMargin: -10 }
            OptionToggle { text: "下载整个播放列表"; keyName: "playlist"; Layout.fillWidth: true }
            RowLayout {
                T { text: "视频字幕"; Layout.fillWidth: true }
                Select { keyName: "sub"; model: ["关闭","中文","英文","中英双语"] }
            }
            RowLayout {
                T { text: "下载限速"; Layout.fillWidth: true }
                Select { keyName: "speed"; model: ["不限","512K","1M","2M","5M","10M"] }
            }
            Rectangle { Layout.fillWidth: true; height: 1; color: "#32ffffff" }
            Heading { text: "保存目录"; font.pixelSize: 15 }
            T { text: opts.folder.replace(StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://",""), "~"); elide: Text.ElideMiddle; Layout.fillWidth: true; color: "#e4d4f7" }
            RowLayout {
                ActionBtn { text: "更改目录"; onClicked: api.choose() }
                ActionBtn { text: "打开目录"; onClicked: api.openFolder() }
                Item { Layout.fillWidth: true }
                ActionBtn { text: "完成"; primary: true; onClicked: settings.close() }
            }
            ActionBtn { text: "联系客服"; flatStyle: true; Layout.alignment: Qt.AlignHCenter; onClicked: Qt.openUrlExternally("mailto:7796050@gmail.com") }
        }
    }
    Sheet {
        id: clearDialog
        contentItem: ColumnLayout {
            spacing: 20
            Heading { text: "清除已完成记录？" }
            T { text: "只清除列表中的记录，已下载文件会保留。" }
            RowLayout {
                Item { Layout.fillWidth: true }
                ActionBtn { text: "取消"; onClicked: clearDialog.close() }
                ActionBtn { text: "清除记录"; primary: true; onClicked: {api.action("","clear");clearDialog.close()} }
            }
        }
    }
}
