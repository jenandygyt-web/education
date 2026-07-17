import QtQuick 2.12
import "../Base"

Rectangle {
    id: root
    anchors.fill: parent
    color: "#f5f7fa"

    property var mainWindow: null
    function setMainWindow(win) { mainWindow = win }

    property int selectedCourseId: -1
    property var courseList: []
    property string toastMessage: ""
    property bool popupVisible: false

    Column {
        anchors.fill: parent
        anchors.margins: 30 * Style.scale
        spacing: 25 * Style.scale

        Text {
            text: "课程视频管理"
            font.pixelSize: Style.fontSizeBig
            font.bold: true
            color: "#2c3e50"
        }

        Rectangle { width: parent.width; height: 1 * Style.scale; color: "#ddd" }

        // ---- 课程选择（自定义下拉） ----
        Row {
            spacing: 20 * Style.scale

            Text {
                text: "选择课程："
                font.pixelSize: Style.fontSizeLarge
                width: 120 * Style.scale
                anchors.verticalCenter: parent.verticalCenter
            }

            Rectangle {
                id: courseSelector
                width: 350 * Style.scale
                height: 44 * Style.scale
                border.color: Style.borderColor
                border.width: 1
                radius: Style.radiusSmall
                color: "white"

                Text {
                    id: selectedCourseText
                    anchors.left: parent.left
                    anchors.leftMargin: 10 * Style.scale
                    anchors.verticalCenter: parent.verticalCenter
                    text: {
                        if (!courseList || courseList.length === 0)
                            return "暂无课程"
                        for (var i = 0; i < courseList.length; ++i) {
                            if (courseList[i].id === selectedCourseId)
                                return courseList[i].name
                        }
                        return courseList[0] ? courseList[0].name : "请选择"
                    }
                    font.pixelSize: Style.fontSizeNormal
                    color: Style.textColor
                }

                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 10 * Style.scale
                    anchors.verticalCenter: parent.verticalCenter
                    text: "▼"
                    font.pixelSize: Style.fontSizeNormal
                    color: "#999"
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (courseList && courseList.length > 0) {
                            popupVisible = !popupVisible
                        } else {
                            toastMessage = "暂无课程，请先创建课程"
                            toast.visible = true
                        }
                    }
                }

                // 下拉列表
                Rectangle {
                    id: popupList
                    visible: popupVisible
                    anchors.top: parent.bottom
                    anchors.topMargin: 2
                    width: parent.width
                    height: Math.min(courseList.length * 40 * Style.scale, 200 * Style.scale)
                    color: "white"
                    border.color: Style.borderColor
                    border.width: 1
                    radius: Style.radiusSmall
                    z: 10
                    clip: true

                    ListView {
                        anchors.fill: parent
                        model: courseList
                        delegate: Rectangle {
                            width: parent.width
                            height: 40 * Style.scale
                            color: mouse.containsMouse ? "#e8f0fe" : "transparent"
                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 10 * Style.scale
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.name
                                font.pixelSize: Style.fontSizeNormal
                                color: Style.textColor
                            }
                            MouseArea {
                                id: mouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    selectedCourseId = modelData.id
                                    popupVisible = false
                                    var path = teacherManager.getCourseVideoPath(selectedCourseId)
                                    videoPathDisplay.text = path || "未上传"
                                }
                            }
                        }
                    }
                }
            }
        }

        // ---- 当前视频路径 ----
        Row {
            spacing: 20 * Style.scale
            Text {
                text: "当前视频："
                font.pixelSize: Style.fontSizeLarge
                width: 120 * Style.scale
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                id: videoPathDisplay
                text: "请选择课程"
                font.pixelSize: Style.fontSizeNormal
                color: "#666"
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // ---- 上传按钮（调用 C++ 原生文件对话框） ----
        MyButton {
            text: "选择视频上传"
            width: 160 * Style.scale
            onClicked: {
                if (selectedCourseId <= 0) {
                    toastMessage = "请先选择有效课程"
                    toast.visible = true
                    return
                }
                // 调用 C++ 原生文件对话框
                var path = teacherManager.openVideoFileDialog()
                if (path !== "") {
                    var ok = teacherManager.uploadVideo(selectedCourseId, path)
                    if (ok) {
                        toastMessage = "视频上传成功！"
                        var p = teacherManager.getCourseVideoPath(selectedCourseId)
                        videoPathDisplay.text = p || "未上传"
                    } else {
                        toastMessage = "上传失败，请检查文件格式或权限"
                    }
                    toast.visible = true
                }
            }
        }

        // ---- 刷新课程列表 ----
        MyButton {
            text: "刷新课程列表"
            width: 140 * Style.scale
            onClicked: loadCourses()
        }
    }

    // ---- 提示弹窗 ----
    Rectangle {
        id: toast
        visible: false
        anchors.centerIn: parent
        width: 360 * Style.scale
        height: 120 * Style.scale
        color: "white"
        radius: Style.radiusNormal
        border.color: "#ccc"
        border.width: 1
        z: 20

        Column {
            anchors.centerIn: parent
            spacing: 12 * Style.scale

            Text {
                text: toastMessage
                font.pixelSize: Style.fontSizeNormal
                color: Style.textColor
            }

            Rectangle {
                width: 90 * Style.scale
                height: 34 * Style.scale
                radius: Style.radiusSmall
                color: Style.primaryColor

                Text {
                    anchors.centerIn: parent
                    text: "确定"
                    color: "white"
                    font.pixelSize: Style.fontSizeNormal
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: toast.visible = false
                }
            }
        }
    }

    // ---- 加载函数 ----
    function loadCourses() {
        var list = teacherManager.getCourseList()
        courseList = list || []
        if (courseList.length > 0) {
            var first = courseList[0]
            if (first && first.id !== undefined) {
                selectedCourseId = first.id
                var path = teacherManager.getCourseVideoPath(selectedCourseId)
                videoPathDisplay.text = path || "未上传"
            } else {
                selectedCourseId = -1
                videoPathDisplay.text = "课程数据异常"
            }
        } else {
            selectedCourseId = -1
            videoPathDisplay.text = "暂无课程，请先创建"
        }
        popupVisible = false
    }

    Component.onCompleted: {
        loadCourses()
    }
}
