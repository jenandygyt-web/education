import QtQuick 2.12
import QtMultimedia 5.12
import QtQuick.Window 2.12
import "../Base"

Rectangle {
    id: videoPage
    anchors.fill: parent
    color: "#1a1a1a"

    property var mainWindow: null
    property string srcVideo

    function setVideoSource(path) {
        srcVideo = path
        mediaPlayer.source = path
        mediaPlayer.play()
    }

    // ===== 新增 Component.onCompleted =====
        Component.onCompleted: {
            console.log("VideoPage 加载完成")
            console.log("VideoOutput 尺寸:", videoOutput.width, videoOutput.height)
        }

    // ---- 播放器 ----
    MediaPlayer {
        id: mediaPlayer
        source: ""
        autoPlay: false
        volume: volumeSliderValue

        property bool isLoaded: false

        onPositionChanged: {
            if (!progressMouse.isDragging && duration > 0) {
                progressSliderValue = position / duration
            }
            if (duration > 0 && position > 0 && !progressMouse.isDragging) {
                saveTimer.restart()
            }
        }

        onDurationChanged: {
            if (duration > 0 && !isLoaded) {
                isLoaded = true
                var pos = mediaPlayerHelper.loadPosition(source.toString())
                if (pos > 0 && pos < duration - 1000) {
                    mediaPlayer.setPosition(pos)
                }
            }
        }
        onError: {
            console.log("播放错误:", error, errorString)
        }
    }

    VideoOutput {
        id: videoOutput
        source: mediaPlayer
        anchors.fill: parent
        anchors.bottomMargin: 85 * Style.scale
        fillMode: VideoOutput.PreserveAspectFit

        implicitWidth: 640
        implicitHeight: 360


        // 临时添加背景
           Rectangle {
               anchors.fill: parent
               color: "black"
               z: -1   // 放在视频后面
           }

    }

    // ---- 弹幕层 ----
    Item {
        id: barrageLayer
        anchors.fill: parent
        anchors.bottomMargin: 85 * Style.scale
        clip: true
        z: 2

        ListModel { id: barrageModel }

        Repeater {
            model: barrageModel
            Rectangle {
                id: barrageItem
                color: "transparent"
                height: 40 * Style.scale
                width: textMetrics.width + 30 * Style.scale
                x: parent.width
                y: Math.random() * (parent.height - 40 * Style.scale)

                property real speed: 2 + Math.random() * 3

                Text {
                    id: textMetrics
                    text: model.text
                    color: model.isTeacher ? "yellow" : "white"
                    font.pixelSize: model.isTeacher ? Style.fontSizeTitle : Style.fontSizeLarge
                    font.bold: model.isTeacher
                    style: Text.Outline
                    styleColor: "black"
                }

                Timer {
                    interval: 20
                    repeat: true
                    running: true
                    onTriggered: {
                        barrageItem.x -= barrageItem.speed
                        if (barrageItem.x + barrageItem.width < -50) {
                            barrageModel.remove(index)
                        }
                    }
                }
            }
        }

        // ---- 弹幕发送输入框 ----
        Rectangle {
            id: barrageInputBox
           // 使用绝对坐标确保位置
           x: 10 * Style.scale
            y: parent.height - height - 10 * Style.scale
            anchors.margins: Style.margin
            width: 260 * Style.scale
            height: 38 * Style.scale
            color: "#80000000"
            radius: 19 * Style.scale
            z: 3

            Row {
                spacing: 6 * Style.scale
                anchors.fill: parent
                anchors.margins: 5 * Style.scale

                Rectangle {
                    width: 170 * Style.scale
                    height: 28 * Style.scale
                    color: "transparent"
                    clip: true

                    TextInput {
                        id: barrageInput
                        anchors.fill: parent
                        color: "white"
                        font.pixelSize: Style.fontSizeNormal
                        selectByMouse: true
                        onAccepted: sendBarrage()
                    }

                    Text {
                        anchors.fill: parent
                        text: "发条弹幕..."
                        color: "#aaa"
                        font.pixelSize: Style.fontSizeNormal
                        visible: barrageInput.text === "" && !barrageInput.activeFocus
                    }
                }

                Rectangle {
                    width: 60 * Style.scale
                    height: 28 * Style.scale
                    radius: 14 * Style.scale
                    color: sendMouse.pressed ? Style.primaryPressed : Style.primaryColor

                    Text {
                        anchors.centerIn: parent
                        text: "发送"
                        color: "white"
                        font.pixelSize: Style.fontSizeNormal
                    }

                    MouseArea {
                        id: sendMouse
                        anchors.fill: parent
                        onClicked: sendBarrage()
                    }
                }
            }
        }
    }

    // ---- 发送弹幕函数 ----
    function sendBarrage() {
        var text = barrageInput.text.trim()
        if (text === "") return
        barrageModel.append({
            text: text,
            isTeacher: false
        })
        barrageInput.text = ""
    }

    // ---- 进度保存定时器 ----
    Timer {
        id: saveTimer
        interval: 5000
        repeat: false
        onTriggered: {
            if (mediaPlayer.duration > 0) {
                mediaPlayerHelper.savePosition(mediaPlayer.source.toString(), mediaPlayer.position)
            }
        }
    }

    // ---- 格式化时间 ----
    function formatTime(ms) {
        if (ms <= 0) return "00:00:00"
        var s = Math.floor(ms / 1000)
        var h = Math.floor(s / 3600)
        var m = Math.floor((s % 3600) / 60)
        s = s % 60
        return (h < 10 ? "0" : "") + h + ":" + (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s
    }

    // ---- 控制面板 ----
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 85 * Style.scale
        color: "#80000000"
        z: 1

        Row {
            anchors.fill: parent
            anchors.margins: Style.margin
            spacing: Style.spacing

            // 播放/暂停按钮
            Rectangle {
                width: 70 * Style.scale
                height: 42 * Style.scale
                radius: Style.radiusSmall
                color: playMouse.pressed ? Style.primaryPressed : Style.primaryColor

                Text {
                    anchors.centerIn: parent
                    text: mediaPlayer.playbackState === MediaPlayer.PlayingState ? "暂停" : "播放"
                    color: "white"
                    font.pixelSize: Style.fontSizeNormal
                }

                MouseArea {
                    id: playMouse
                    anchors.fill: parent
                    onClicked: {
                        if (mediaPlayer.playbackState === MediaPlayer.PlayingState)
                            mediaPlayer.pause()
                        else
                            mediaPlayer.play()
                    }
                }
            }

                // ---- 进度条（带手柄） ----
                Rectangle {
                    id: progressBar
                    width: parent.width - 440 * Style.scale
                    height: 8 * Style.scale
                    color: "#555"
                    radius: 4 * Style.scale
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        id: progressFill
                        width: progressSliderValue * parent.width
                        height: parent.height
                        color: Style.primaryColor
                        radius: 4 * Style.scale
                    }

                    Rectangle {
                        id: progressHandle
                        x: progressSliderValue * (progressBar.width - width)
                        y: (progressBar.height - height) / 2
                        width: 18 * Style.scale
                        height: 18 * Style.scale
                        radius: width / 2
                        color: "white"
                        border.color: Style.primaryColor
                        border.width: 2
                    }

                    MouseArea {
                        id: progressMouse
                        anchors.fill: parent
                        property bool isDragging: false

                        onPressed: {
                            isDragging = true
                            if (mediaPlayer.playbackState === MediaPlayer.PlayingState) {
                                mediaPlayer.pause()
                            }
                        }
                        onReleased: {
                            isDragging = false
                            if (mediaPlayer.duration > 0) {
                                var val = Math.max(0, Math.min(1, mouseX / width))
                                progressSliderValue = val
                                mediaPlayer.setPosition(Math.round(val * mediaPlayer.duration))
                            }
                            mediaPlayer.play()
                        }
                        onPositionChanged: {
                            if (isDragging && mediaPlayer.duration > 0) {
                                var val = Math.max(0, Math.min(1, mouseX / width))
                                progressSliderValue = val
                                // 实时跳转
                                mediaPlayer.setPosition(Math.round(val * mediaPlayer.duration))
                            }
                        }
                    }
                }

            // 时间显示
            Text {
                text: videoPage.formatTime(mediaPlayer.position) + "/" + videoPage.formatTime(mediaPlayer.duration)
                color: "white"
                font.pixelSize: Style.fontSizeNormal
                anchors.verticalCenter: parent.verticalCenter
                width: 110 * Style.scale
            }

            // ---- 音量滑块（带手柄） ----
            Rectangle {
                id: volumeBar
                width: 70 * Style.scale
                height: 6 * Style.scale
                color: "#555"
                radius: 3 * Style.scale
                anchors.verticalCenter: parent.verticalCenter

                // 音量填充
                Rectangle {
                    id: volumeFill
                    width: volumeSliderValue * parent.width
                    height: parent.height
                    color: Style.primaryColor
                    radius: 3 * Style.scale
                }

                // 圆形手柄
                Rectangle {
                    id: volumeHandle
                    x: volumeSliderValue * (volumeBar.width - width)
                    y: (volumeBar.height - height) / 2
                    width: 14 * Style.scale
                    height: 14 * Style.scale
                    radius: width / 2
                    color: "white"
                    border.color: Style.primaryColor
                    border.width: 2
                }

                MouseArea {
                    anchors.fill: parent
                    onPressed: volumeDrag = true
                    onReleased: volumeDrag = false
                    onPositionChanged: {
                        if (volumeDrag) {
                            volumeSliderValue = Math.max(0, Math.min(1, mouseX / width))
                        }
                    }
                    property bool volumeDrag: false
                }
            }

            // 全屏按钮
            Rectangle {
                width: 70 * Style.scale
                height: 42 * Style.scale
                radius: Style.radiusSmall
                color: fsMouse.pressed ? Style.primaryPressed : Style.primaryColor

                Text {
                    anchors.centerIn: parent
                    text: mainWindow && mainWindow.visibility === Window.FullScreen ? "退出" : "全屏"
                    color: "white"
                    font.pixelSize: Style.fontSizeNormal
                }

                MouseArea {
                    id: fsMouse
                    anchors.fill: parent
                    onClicked: {
                        if (mainWindow) {
                            if (mainWindow.visibility === Window.FullScreen) {
                                mainWindow.showNormal()
                                mainWindow.flags = Qt.Window
                            } else {
                                mainWindow.flags = Qt.Window | Qt.FramelessWindowHint
                                mainWindow.showFullScreen()
                            }
                            Qt.callLater(function() {
                                videoOutput.forceActiveFocus()
                                videoOutput.update()
                            })
                        }
                    }
                }
            }


            // ---- 倍速按钮（带弹出菜单） ----
            Rectangle {
                id: speedBtn
                width: 70 * Style.scale
                height: 42 * Style.scale
                radius: Style.radiusSmall
                color: speedMouse.pressed ? "#0069d9" : "#409EFF"
                z: 1

                Text {
                    id: speedText
                    anchors.centerIn: parent
                    text: {
                        var rate = mediaPlayer.playbackRate
                        if (rate === 1.0) return "1x"
                        if (rate === 1.25) return "1.25x"
                        if (rate === 1.5) return "1.5x"
                        if (rate === 2.0) return "2x"
                        if (rate === 0.75) return "0.75x"
                        if (rate === 0.5) return "0.5x"
                        return rate.toFixed(2) + "x"
                    }
                    color: "white"
                    font.pixelSize: Style.fontSizeNormal
                    font.bold: true
                }

                MouseArea {
                    id: speedMouse
                    anchors.fill: parent
                    onClicked: {
                        speedPopup.visible = !speedPopup.visible
                    }
                }

                // ---- 倍速上拉菜单 ----
                Rectangle {
                    id: speedPopup
                    visible: false
                    anchors.bottom: speedBtn.top
                    anchors.bottomMargin: 5 * Style.scale
                    anchors.horizontalCenter: speedBtn.horizontalCenter
                    width: 90 * Style.scale
                    height: 220 * Style.scale
                    color: "#2c3e50"
                    radius: 8 * Style.scale
                    z: 100

                    // 菜单项
                    Column {
                        anchors.fill: parent
                        anchors.margins: 5 * Style.scale
                        spacing: 2 * Style.scale

                        Repeater {
                            model: [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 2.0]

                            Rectangle {
                                width: parent.width
                                height: 28 * Style.scale
                                radius: 4 * Style.scale
                                color: {
                                    if (mediaPlayer.playbackRate === modelData) return "#409EFF"
                                    if (mouse.containsMouse) return "#3a4a5a"
                                    return "transparent"
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData + "x"
                                    color: player.playbackRate === modelData ? "white" : "#ccc"
                                    font.pixelSize: Style.fontSizeSmall
                                }

                                MouseArea {
                                    id: mouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: {
                                        mediaPlayer.playbackRate = modelData
                                        speedPopup.visible = false
                                        console.log("倍速切换为:", modelData)
                                    }
                                }
                            }
                        }
                    }
                }

                // ---- 点击其他地方关闭菜单 ----
                MouseArea {
                    anchors.fill: parent
                    z: -1
                    enabled: speedPopup.visible
                    onClicked: {
                        speedPopup.visible = false
                    }
                }
            }
        }
    }

    // ---- 内部状态变量 ----
    property real progressSliderValue: 0
    property real volumeSliderValue: 0.8

    // ---- setSource 外部接口 ----

    function setSource(url) {
        console.log("原始路径:", url)

        if (url.startsWith("file://") || url.startsWith("http://") || url.startsWith("rtmp://")) {
            mediaPlayer.source = url
            console.log("最终路径(完整URL):", url)
            return
        }

        if (url.startsWith("file:") && !url.startsWith("file://")) {
            url = url.replace("file:", "file:///")
            console.log("修正 file: 为 file:///:", url)
            mediaPlayer.source = url
            return
        }

        // 使用 appDir 上下文属性
        if (typeof appDir !== "undefined" && appDir !== "") {
            var fullPath = "file:///" + appDir + "/" + url
            console.log("最终路径(拼接):", fullPath)
            mediaPlayer.source = fullPath
        } else {
            console.log("错误: appDir 未定义")
            mediaPlayer.source = ""   // 或者提示错误
        }
    }
}

