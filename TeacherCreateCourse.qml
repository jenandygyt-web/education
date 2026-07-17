import QtQuick 2.12
import QtQuick.Controls 2.12
import "../Base"

Rectangle {
    id: root
    anchors.fill: parent
    color: "#f5f7fa"

    property var mainWindow: null
    function setMainWindow(win) { mainWindow = win }
    property string toastMessage: ""

    readonly property real scale: Style.scale

    Column {
        anchors.fill: parent
        anchors.margins: 30 * scale
        spacing: 25 * scale

        Text {
            text: "创建新课堂"
            font.pixelSize: 28 * scale
            font.bold: true
            color: "#2c3e50"
        }

        Rectangle { width: parent.width; height: 1 * scale; color: "#ddd" }

        // ---- 课程名称 ----
        Row {
            spacing: 20 * scale
            Text {
                text: "课程名称："
                font.pixelSize: 18 * scale
                width: 120 * scale
                anchors.verticalCenter: parent.verticalCenter
            }
            Rectangle {
                width: 400 * scale
                height: 44 * scale
                border.color: "#ccc"
                border.width: 1
                radius: 4 * scale
                color: "white"
                TextInput {
                    id: courseNameInput
                    anchors.fill: parent
                    anchors.margins: 8 * scale
                    font.pixelSize: 16 * scale
                    selectByMouse: true
                }
                Text {
                    anchors.fill: parent
                    anchors.margins: 10 * scale
                    text: "请输入课程名称"
                    color: "#aaa"
                    font.pixelSize: 16 * scale
                    visible: courseNameInput.text === "" && !courseNameInput.activeFocus
                }
            }
        }

        // ---- 课程描述 ----
        Row {
            spacing: 20 * scale
            Text {
                text: "课程描述："
                font.pixelSize: 18 * scale
                width: 120 * scale
                anchors.verticalCenter: parent.verticalCenter
            }
            Rectangle {
                width: 400 * scale
                height: 120 * scale
                border.color: "#ccc"
                border.width: 1
                radius: 4 * scale
                color: "white"
                TextArea {
                    id: courseDescInput
                    anchors.fill: parent
                    anchors.margins: 8 * scale
                    font.pixelSize: 16 * scale
                    wrapMode: TextEdit.Wrap
                    selectByMouse: true
                }
                Text {
                    anchors.fill: parent
                    anchors.margins: 10 * scale
                    text: "请输入课程描述"
                    color: "#aaa"
                    font.pixelSize: 16 * scale
                    visible: courseDescInput.text === "" && !courseDescInput.activeFocus
                }
            }
        }

        // ---- 按钮行 ----
        Row {
            spacing: 25 * scale
            Rectangle {
                width: 140 * scale
                height: 44 * scale
                radius: 4 * scale
                color: mouseCreate.pressed ? "#0069d9" : "#007bff"
                Text {
                    anchors.centerIn: parent
                    text: "创建课堂"
                    color: "white"
                    font.pixelSize: 18 * scale
                }
                MouseArea {
                    id: mouseCreate
                    anchors.fill: parent
                    onClicked: {
                        var name = courseNameInput.text.trim()
                        if (name === "") {
                            toastMessage = "请输入课程名称"
                            toast.visible = true
                            return
                        }
                        var ok = teacherManager.createCourse(name, courseDescInput.text)
                        if (ok) {
                            toastMessage = "课堂创建成功！"
                            courseNameInput.text = ""
                            courseDescInput.text = ""
                            loadCourses()
                        } else {
                            toastMessage = "创建失败，请重试"
                        }
                        toast.visible = true
                    }
                }
            }
            Rectangle {
                width: 120 * scale
                height: 44 * scale
                radius: 4 * scale
                color: mouseReset.pressed ? "#cce0ff" : "#e0e0e0"
                Text {
                    anchors.centerIn: parent
                    text: "清空"
                    color: "#333"
                    font.pixelSize: 18 * scale
                }
                MouseArea {
                    id: mouseReset
                    anchors.fill: parent
                    onClicked: {
                        courseNameInput.text = ""
                        courseDescInput.text = ""
                    }
                }
            }
        }

        // ---- 已有课程列表 ----
        Text {
            text: "已有课程："
            font.pixelSize: 18 * scale
            font.bold: true
            color: "#2c3e50"
            anchors.topMargin: 20 * scale
        }

        ListView {
            width: parent.width
            height: 200 * scale
            clip: true
            model: ListModel { id: courseModel }

            delegate: Rectangle {
                width: parent.width
                height: 44 * scale
                color: index % 2 === 0 ? "#f8f9fa" : "white"
                Row {
                    anchors.fill: parent
                    anchors.margins: 10 * scale
                    spacing: 20 * scale
                    Text {
                        text: name
                        font.pixelSize: 16 * scale
                        width: 250 * scale
                    }
                    Text {
                        text: "ID: " + id
                        color: "#666"
                        font.pixelSize: 14 * scale
                    }

                    // ===== 新增删除按钮 =====
                            Rectangle {
                                width: 60 * scale
                                height: 28 * scale
                                radius: 4 * scale
                                color: deleteMouse.pressed ? "#c0392b" : "#e74c3c"
                                Text {
                                    anchors.centerIn: parent
                                    text: "删除"
                                    color: "white"
                                    font.pixelSize: 13 * scale
                                }
                                MouseArea {
                                    id: deleteMouse
                                    anchors.fill: parent
                                    onClicked: {
                                        // 确认删除对话框
                                        deleteConfirmDialog.courseId = id
                                        deleteConfirmDialog.courseName = name
                                        deleteConfirmDialog.visible = true
                                    }
                                }
                            }

                }
            }

            Rectangle {
                visible: courseModel.count === 0
                anchors.centerIn: parent
                color: "transparent"
                Text {
                    text: "暂无课程"
                    color: "#999"
                    font.pixelSize: 16 * scale
                }
            }
        }

        // ---- 刷新按钮 ----
        Rectangle {
            width: 100 * scale
            height: 36 * scale
            radius: 4 * scale
            color: mouseRefresh.pressed ? "#cce0ff" : "#e0e0e0"
            Text {
                anchors.centerIn: parent
                text: "刷新列表"
                color: "#333"
                font.pixelSize: 15 * scale
            }
            MouseArea {
                id: mouseRefresh
                anchors.fill: parent
                onClicked: loadCourses()
            }
        }
    }

    // ---- 提示弹窗 ----
    Rectangle {
        id: toast
        visible: false
        anchors.centerIn: parent
        width: 360 * scale
        height: 120 * scale
        color: "white"
        radius: 8 * scale
        border.color: "#ccc"
        z: 20
        Column {
            anchors.centerIn: parent
            spacing: 12 * scale
            Text {
                text: toastMessage
                font.pixelSize: 16 * scale
                color: "#333"
            }
            Rectangle {
                width: 90 * scale
                height: 34 * scale
                radius: 4 * scale
                color: "#007bff"
                Text {
                    anchors.centerIn: parent
                    text: "确定"
                    color: "white"
                    font.pixelSize: 16 * scale
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: toast.visible = false
                }
            }
        }
    }

    function loadCourses() {
        var list = teacherManager.getCourseList()
        courseModel.clear()
        for (var i = 0; i < list.length; i++) {
            courseModel.append(list[i])
        }
    }

    Component.onCompleted: {
        loadCourses()
    }

    // ---- 确认删除对话框 ----
    Rectangle {
        id: deleteConfirmDialog
        visible: false
        anchors.centerIn: parent
        width: 350 * scale
        height: 150 * scale
        color: "white"
        radius: 8 * scale
        border.color: "#ccc"
        border.width: 1
        z: 50

        property int courseId: -1
        property string courseName: ""

        Column {
            anchors.centerIn: parent
            spacing: 12 * scale
            Text {
                text: "确认删除课程"
                font.pixelSize: 18 * scale
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Text {
                text: "确定要删除课程 \"" + deleteConfirmDialog.courseName + "\" 吗？\n该课程下的所有作业和提交记录也将被删除。"
                font.pixelSize: 14 * scale
                color: "#666"
                anchors.horizontalCenter: parent.horizontalCenter
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                width: 300 * scale
            }
            Row {
                spacing: 20 * scale
                anchors.horizontalCenter: parent.horizontalCenter
                Rectangle {
                    width: 80 * scale
                    height: 34 * scale
                    radius: 4 * scale
                    color: mouseCancel.pressed ? "#cce0ff" : "#e0e0e0"
                    Text { anchors.centerIn: parent; text: "取消"; color: "#333"; font.pixelSize: 14 * scale }
                    MouseArea {
                        id: mouseCancel
                        anchors.fill: parent
                        onClicked: deleteConfirmDialog.visible = false
                    }
                }
                Rectangle {
                    width: 80 * scale
                    height: 34 * scale
                    radius: 4 * scale
                    color: mouseConfirm.pressed ? "#c0392b" : "#e74c3c"
                    Text { anchors.centerIn: parent; text: "确认删除"; color: "white"; font.pixelSize: 14 * scale }
                    MouseArea {
                        id: mouseConfirm
                        anchors.fill: parent
                        onClicked: {
                            var ok = teacherManager.deleteCourse(deleteConfirmDialog.courseId)
                            if (ok) {
                                toastMessage = "课程已删除！"
                                toast.visible = true
                                loadCourses()
                            } else {
                                toastMessage = "删除失败，请重试"
                                toast.visible = true
                            }
                            deleteConfirmDialog.visible = false
                        }
                    }
                }
            }
        }
    }


}
