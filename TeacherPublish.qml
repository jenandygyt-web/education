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
    property var courseList: []

    // 使用 Style.scale 替代 sf
    readonly property real scale: Style.scale

    Column {
        anchors.fill: parent
        anchors.margins: 30 * scale
        spacing: 25 * scale

        Text {
            text: "发布新作业"
            font.pixelSize: 28 * scale
            font.bold: true
            color: "#2c3e50"
        }

        Rectangle { width: parent.width; height: 1 * scale; color: "#ddd" }

        Row {
            spacing: 20 * scale
            Text {
                text: "选择课程："
                font.pixelSize: 18 * scale
                width: 120 * scale
                anchors.verticalCenter: parent.verticalCenter
            }
            ComboBox {
                id: courseCombo
                width: 350 * scale
                height: 44 * scale
                font.pixelSize: 16 * scale
                model: courseList
                textRole: "name"
                valueRole: "id"
            }
        }

        Row {
            spacing: 20 * scale
            Text {
                text: "作业标题："
                font.pixelSize: 18 * scale
                width: 120 * scale
                anchors.verticalCenter: parent.verticalCenter
            }
            Rectangle {
                width: 450 * scale
                height: 44 * scale
                border.color: "#ccc"
                border.width: 1
                radius: 4
                color: "white"
                TextInput {
                    id: titleInput
                    anchors.fill: parent
                    anchors.margins: 8 * scale
                    font.pixelSize: 16 * scale
                    selectByMouse: true
                }
                Text {
                    anchors.fill: parent
                    anchors.margins: 10 * scale
                    text: "请输入作业标题"
                    color: "#aaa"
                    font.pixelSize: 16 * scale
                    visible: titleInput.text === "" && !titleInput.activeFocus
                }
            }
        }

        Row {
            spacing: 20 * scale
            Text {
                text: "作业描述："
                font.pixelSize: 18 * scale
                width: 120 * scale
                anchors.verticalCenter: parent.verticalCenter
            }
            Rectangle {
                width: 450 * scale
                height: 140 * scale
                border.color: "#ccc"
                border.width: 1
                radius: 4
                color: "white"
                TextArea {
                    id: descInput
                    anchors.fill: parent
                    anchors.margins: 8 * scale
                    font.pixelSize: 16 * scale
                    wrapMode: TextEdit.Wrap
                    selectByMouse: true
                }
                Text {
                    anchors.fill: parent
                    anchors.margins: 10 * scale
                    text: "请输入作业描述"
                    color: "#aaa"
                    font.pixelSize: 16 * scale
                    visible: descInput.text === "" && !descInput.activeFocus
                }
            }
        }

        Row {
            spacing: 20 * scale
            Text {
                text: "截止时间："
                font.pixelSize: 18 * scale
                width: 120 * scale
                anchors.verticalCenter: parent.verticalCenter
            }
            Rectangle {
                width: 350 * scale
                height: 44 * scale
                border.color: "#ccc"
                border.width: 1
                radius: 4
                color: "white"
                TextInput {
                    id: deadlineInput
                    anchors.fill: parent
                    anchors.margins: 8 * scale
                    font.pixelSize: 16 * scale
                    selectByMouse: true
                }
                Text {
                    anchors.fill: parent
                    anchors.margins: 10 * scale
                    text: "格式：2026-07-20 23:59:59"
                    color: "#aaa"
                    font.pixelSize: 16 * scale
                    visible: deadlineInput.text === "" && !deadlineInput.activeFocus
                }
            }
            Rectangle {
                width: 80 * scale
                height: 36 * scale
                radius: 4
                color: "#007bff"
                Text {
                    anchors.centerIn: parent
                    text: "现在"
                    color: "white"
                    font.pixelSize: 14 * scale
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        var now = new Date()
                        var str = Qt.formatDateTime(now, "yyyy-MM-dd hh:mm:ss")
                        deadlineInput.text = str
                    }
                }
            }
        }

        Row {
            spacing: 25 * scale
            Rectangle {
                width: 140 * scale
                height: 44 * scale
                radius: 4
                color: mousePublish.pressed ? "#0069d9" : "#007bff"
                Text {
                    anchors.centerIn: parent
                    text: "发布作业"
                    color: "white"
                    font.pixelSize: 18 * scale
                }
                MouseArea {
                    id: mousePublish
                    anchors.fill: parent
                    onClicked: {
                        var courseId = courseCombo.currentValue
                        if (courseId === undefined || courseId === null) {
                            toastMessage = "请选择课程"
                            toast.visible = true
                            return
                        }
                        if (titleInput.text.trim() === "") {
                            toastMessage = "请输入作业标题"
                            toast.visible = true
                            return
                        }
                        if (deadlineInput.text.trim() === "") {
                            toastMessage = "请输入截止时间"
                            toast.visible = true
                            return
                        }
                        var ok = homeworkManager.publishHomework(
                            courseId,
                            titleInput.text,
                            descInput.text,
                            deadlineInput.text
                        )
                        if (ok) {
                            toastMessage = "作业发布成功！"
                            titleInput.text = ""
                            descInput.text = ""
                            deadlineInput.text = ""
                        } else {
                            toastMessage = "发布失败，请检查控制台错误"
                        }
                        toast.visible = true
                    }
                }
            }
            Rectangle {
                width: 120 * scale
                height: 44 * scale
                radius: 4
                color: mouseClear.pressed ? "#cce0ff" : "#e0e0e0"
                Text {
                    anchors.centerIn: parent
                    text: "清空"
                    color: "#333"
                    font.pixelSize: 18 * scale
                }
                MouseArea {
                    id: mouseClear
                    anchors.fill: parent
                    onClicked: {
                        titleInput.text = ""
                        descInput.text = ""
                        deadlineInput.text = ""
                    }
                }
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
        courseList = list
        courseCombo.model = list
    }

    Component.onCompleted: {
        loadCourses()
    }
}
