import QtQuick 2.12
import QtQuick.Window 2.12
import "."
import "../Base/"

Window {
    id: teacherWindow
    width: 1200
    height: 700
    visible: true
    title: "教师主界面"
    color: "#f5f7fa"

    property int currentCourseId: 1

    // ===== 初始化 Style =====
    Component.onCompleted: {
        Style.winWidth = teacherWindow.width
        Style.winHeight = teacherWindow.height
    }
    onWidthChanged: {
        Style.winWidth = teacherWindow.width
        Style.winHeight = teacherWindow.height
    }
    onHeightChanged: {
        Style.winWidth = teacherWindow.width
        Style.winHeight = teacherWindow.height
    }

    Row {
        anchors.fill: parent
        spacing: 0

        // ---- 左侧导航 ----
        Rectangle {
            id: navBar
            width: 200
            height: parent.height
            color: "#283747"

            Column {
                anchors.left: navBar.left
                anchors.right: navBar.right
                anchors.top: navBar.top
                anchors.topMargin: 40
                spacing: 16

                MyButton {
                    text: "创建课堂"
                    width: 160
                    onClicked: {
                        console.log("创建课堂按钮被点击")
                        contentLoader.source = "qrc:/qml/Teacher/TeacherCreateCourse.qml"
                    }
                }

                MyButton {
                    text: "视频管理"
                    width: 160
                    onClicked: {
                        contentLoader.source = "qrc:/qml/Teacher/TeacherVideoUpload.qml"
                    }
                }

                MyButton {
                    text: "开启白板"
                    width: 160
                    onClicked: {
                        console.log("开启白板按钮被点击")
                        contentLoader.source = "qrc:/qml/Student/WhiteboardPage.qml"
                        if (contentLoader.item) {
                            contentLoader.item.isTeacherMode = true
                            contentLoader.item.courseId = currentCourseId
                        }
                    }
                }

                MyButton {
                    text: "发布作业"
                    width: 160
                    onClicked: {
                        console.log("发布作业按钮被点击")
                        contentLoader.source = "qrc:/qml/Teacher/TeacherPublish.qml"
                    }
                }

                MyButton {
                    text: "批改作业"
                    width: 160
                    onClicked: {
                        console.log("批改作业按钮被点击")
                        contentLoader.source = "qrc:/qml/Teacher/TeacherGrade.qml"
                    }
                }

                MyButton {
                    text: "班级管理"
                    width: 160
                    onClicked: {
                        console.log("班级管理按钮被点击")
                        contentLoader.source = "qrc:/qml/Teacher/TeacherClassManager.qml"
                    }
                }


                MyButton {
                    text: "退出登录"
                    width: 160
                    onClicked: {
                        close()
                        var loginComp = Qt.createComponent("qrc:/qml/Login/Login.qml")
                        if (loginComp.status === Component.Ready) {
                            loginComp.createObject(null).show()
                        }
                    }
                }
            }
        }

        // ---- 右侧内容区 ----
        Rectangle {
            id: contentArea
            width: teacherWindow.width - 200
            height: parent.height
            color: "#ffffff"

            Loader {
                id: contentLoader
                anchors.fill: parent
                anchors.margins: 10

                sourceComponent: Component {
                    Text {
                        text: "欢迎教师，请选择左侧功能"
                        font.pixelSize: 24
                        anchors.centerIn: parent
                        color: "#333333"
                    }
                }

                onLoaded: {
                    if (item && typeof item.setMainWindow === "function") {
                        item.setMainWindow(teacherWindow)
                    }
                    console.log("Loader 加载成功:", source)
                }

                onStatusChanged: {
                    if (status === Loader.Error) {
                        console.log("Loader 加载错误:", source, contentLoader.errorString)
                    }
                }
            }
        }
    }
}
