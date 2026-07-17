import QtQuick 2.12
import "../Base"

Rectangle {
    id: root
    anchors.fill: parent
    color: "#f5f7fa"

    property var mainWindow: null
    function setMainWindow(win) { mainWindow = win }

    property string selectedClass: ""
    property int selectedStudentId: -1
    property var studentDetail: ({})

    readonly property real scale: Style.scale

    // ---- 班级列表 ----
    Rectangle {
        id: classListView
        anchors.fill: parent
        visible: selectedClass === ""
        color: "transparent"

        Column {
            anchors.fill: parent
            anchors.margins: 20 * scale
            spacing: 15 * scale

            Text {
                text: "我的班级"
                font.pixelSize: 26 * scale
                font.bold: true
            }

            Row {
                spacing: 10 * scale
                Rectangle {
                    width: 80 * scale
                    height: 30 * scale
                    radius: 4 * scale
                    color: mouseRefresh.pressed ? "#cce0ff" : "#e0e0e0"
                    Text {
                        anchors.centerIn: parent
                        text: "刷新"
                        color: "#333"
                        font.pixelSize: 13 * scale
                    }
                    MouseArea {
                        id: mouseRefresh
                        anchors.fill: parent
                        onClicked: loadClassList()
                    }
                }
            }

            ListView {
                id: classList
                width: parent.width
                height: parent.height - 100 * scale
                spacing: 10 * scale
                clip: true
                model: ListModel { id: classModel }

                delegate: Rectangle {
                    width: parent.width
                    height: 70 * scale
                    radius: 6 * scale
                    color: mouseArea.containsMouse ? "#e8f0fe" : "white"
                    border.color: "#d0d7de"
                    border.width: 1

                    Row {
                        anchors.fill: parent
                        anchors.margins: 15 * scale
                        spacing: 15 * scale

                        Column {
                            width: parent.width - 120 * scale
                            spacing: 4 * scale
                            Text {
                                text: className
                                font.pixelSize: 17 * scale
                                font.bold: true
                            }
                            Text {
                                text: "学生人数：" + studentCount + " 人"
                                font.pixelSize: 14 * scale
                                color: "#666"
                            }
                        }

                        Rectangle {
                            width: 90 * scale
                            height: 30 * scale
                            radius: 4 * scale
                            color: mouseBtn.pressed ? "#0069d9" : "#007bff"
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                anchors.centerIn: parent
                                text: "查看学生"
                                color: "white"
                                font.pixelSize: 13 * scale
                            }
                            MouseArea {
                                id: mouseBtn
                                anchors.fill: parent
                                onClicked: {
                                    selectedClass = className
                                    loadClassStudents(className)
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: mouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            selectedClass = className
                            loadClassStudents(className)
                        }
                    }
                }

                Rectangle {
                    visible: classList.count === 0
                    anchors.centerIn: parent
                    color: "transparent"
                    Text {
                        text: "暂无班级\n学生填写班级后会自动显示"
                        font.pixelSize: 15 * scale
                        color: "#999"
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }
        }
    }

    // ---- 学生列表 ----
    Rectangle {
        id: studentListView
        anchors.fill: parent
        visible: selectedClass !== "" && selectedStudentId < 0
        color: "transparent"

        Column {
            anchors.fill: parent
            anchors.margins: 20 * scale
            spacing: 15 * scale

            Row {
                spacing: 10 * scale
                height: 40 * scale
                anchors.left: parent.left
                anchors.right: parent.right

                Rectangle {
                    id: backBtn
                    width: 110 * scale
                    height: 30 * scale
                    radius: 4 * scale
                    color: mouseBack.pressed ? "#cce0ff" : "#e0e0e0"
                    Text {
                        anchors.centerIn: parent
                        text: "← 返回班级列表"
                        color: "#333"
                        font.pixelSize: 13 * scale
                    }
                    MouseArea {
                        id: mouseBack
                        anchors.fill: parent
                        onClicked: {
                            selectedClass = ""
                            selectedStudentId = -1
                        }
                    }
                }
                Text {
                    text: "班级：" + selectedClass
                    font.pixelSize: 20 * scale
                    font.bold: true
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 120 * scale
                    elide: Text.ElideRight
                }
            }

            ListView {
                id: studentList
                width: parent.width
                height: parent.height - 80 * scale
                spacing: 10 * scale
                clip: true
                model: ListModel { id: studentModel }

                delegate: Rectangle {
                    width: parent.width
                    height: 60 * scale
                    radius: 6 * scale
                    color: mouseArea2.containsMouse ? "#e8f0fe" : "white"
                    border.color: "#d0d7de"
                    border.width: 1

                    Row {
                        anchors.fill: parent
                        anchors.margins: 15 * scale
                        spacing: 15 * scale

                        Column {
                            width: parent.width - 120 * scale
                            spacing: 2 * scale
                            Text {
                                text: realName || username
                                font.pixelSize: 15 * scale
                                font.bold: true
                            }
                            Row {
                                spacing: 10 * scale
                                Text {
                                    text: "账号：" + username
                                    font.pixelSize: 12 * scale
                                    color: "#666"
                                }
                                Text {
                                    text: "专业：" + (major || "未设置")
                                    font.pixelSize: 12 * scale
                                    color: "#666"
                                }
                            }
                        }

                        Rectangle {
                            width: 80 * scale
                            height: 28 * scale
                            radius: 4 * scale
                            color: mouseBtn2.pressed ? "#0069d9" : "#007bff"
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                anchors.centerIn: parent
                                text: "查看详情"
                                color: "white"
                                font.pixelSize: 12 * scale
                            }
                            MouseArea {
                                id: mouseBtn2
                                anchors.fill: parent
                                onClicked: {
                                    selectedStudentId = id
                                    loadStudentDetail(id)
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: mouseArea2
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            selectedStudentId = id
                            loadStudentDetail(id)
                        }
                    }
                }

                Rectangle {
                    visible: studentList.count === 0
                    anchors.centerIn: parent
                    color: "transparent"
                    Text {
                        text: "该班级暂无学生"
                        font.pixelSize: 15 * scale
                        color: "#999"
                    }
                }
            }
        }
    }

    // ---- 学生详情 ----
    Rectangle {
        id: studentDetailView
        anchors.fill: parent
        visible: selectedStudentId >= 0
        color: "transparent"

        Column {
            anchors.fill: parent
            anchors.margins: 20 * scale
            spacing: 15 * scale

            Row {
                spacing: 10 * scale
                height: 40 * scale
                anchors.left: parent.left
                anchors.right: parent.right

                Rectangle {
                    id: backBtn2
                    width: 110 * scale
                    height: 30 * scale
                    radius: 4 * scale
                    color: mouseBack2.pressed ? "#cce0ff" : "#e0e0e0"
                    Text {
                        anchors.centerIn: parent
                        text: "← 返回学生列表"
                        color: "#333"
                        font.pixelSize: 13 * scale
                    }
                    MouseArea {
                        id: mouseBack2
                        anchors.fill: parent
                        onClicked: {
                            selectedStudentId = -1
                        }
                    }
                }
                Text {
                    text: "学生详细信息"
                    font.pixelSize: 20 * scale
                    font.bold: true
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 120 * scale
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                width: parent.width
                height: 200 * scale
                radius: 6 * scale
                color: "white"
                border.color: "#d0d7de"
                border.width: 1

                Column {
                    anchors.fill: parent
                    anchors.margins: 20 * scale
                    spacing: 12 * scale

                    Row {
                        spacing: 20 * scale
                        Text {
                            text: "姓名："
                            font.pixelSize: 15 * scale
                            font.bold: true
                        }
                        Text {
                            text: studentDetail.realName || "未设置"
                            font.pixelSize: 15 * scale
                        }
                    }
                    Row {
                        spacing: 20 * scale
                        Text {
                            text: "账号："
                            font.pixelSize: 15 * scale
                            font.bold: true
                        }
                        Text {
                            text: studentDetail.username || ""
                            font.pixelSize: 15 * scale
                        }
                    }
                    Row {
                        spacing: 20 * scale
                        Text {
                            text: "班级："
                            font.pixelSize: 15 * scale
                            font.bold: true
                        }
                        Text {
                            text: studentDetail.class || "未设置"
                            font.pixelSize: 15 * scale
                        }
                    }
                    Row {
                        spacing: 20 * scale
                        Text {
                            text: "专业："
                            font.pixelSize: 15 * scale
                            font.bold: true
                        }
                        Text {
                            text: studentDetail.major || "未设置"
                            font.pixelSize: 15 * scale
                        }
                    }
                }
            }
        }
    }

    // ---- 加载函数 ----
    function loadClassList() {
        var list = teacherManager.getTeacherClassList()
        classModel.clear()
        for (var i = 0; i < list.length; i++) {
            classModel.append(list[i])
        }
    }

    function loadClassStudents(className) {
        var list = teacherManager.getClassStudents(className)
        studentModel.clear()
        for (var i = 0; i < list.length; i++) {
            studentModel.append(list[i])
        }
    }

    function loadStudentDetail(studentId) {
        studentDetail = teacherManager.getStudentDetail(studentId)
    }

    Component.onCompleted: {
        loadClassList()
    }
}
