import QtQuick 2.12
import QtQuick.Window 2.12
import "."
import "../Base/"

Window {
    id: mainWindow
    width: 1200
    height: 700
    visible: true
    title: "学生主界面"
    color: "#f5f7fa"

    property var infoWindow: null

    // ===== 初始化 Style =====
    Component.onCompleted: {
        Style.winWidth = mainWindow.width
        Style.winHeight = mainWindow.height
    }
    onWidthChanged: {
        Style.winWidth = mainWindow.width
        Style.winHeight = mainWindow.height
    }
    onHeightChanged: {
        Style.winWidth = mainWindow.width
        Style.winHeight = mainWindow.height
    }

    Row {
        anchors.fill: parent
        spacing: 0

        // 左侧导航栏
        Rectangle {
            id: navBar
            width: 200
            height: parent.height          // 直接用 height 而不是 anchors
            color: "#304156"

            Column {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: 40
                spacing: 16

//                // 在在线课堂按钮的 onClicked 中
//                MyButton {
//                    text: "在线课堂"
//                    width: 160
//                    onClicked: {
//                        contentLoader.source = "qrc:/qml/Video/VideoPage.qml"
//                        if (contentLoader.item && contentLoader.item.setSource) {
//                            // 假设当前课程ID为 1，可以从登录信息或全局变量获取
//                            var videoPath = teacherManager.getCourseVideoPath(1)
//                            if (videoPath) {
//                                contentLoader.item.setSource("file:" + videoPath)
//                            } else {
//                                contentLoader.item.setSource("")
//                            }
//                        }
//                    }
//                }

                MyButton {
                    text: "在线课堂"
                    width: 160
                    onClicked: {
                        contentLoader.source = "qrc:/qml/Video/VideoPage.qml"
                        if (contentLoader.item && contentLoader.item.setSource) {
                            var videoPath = teacherManager.getCourseVideoPath(1)  // 假设课程ID为1
                            console.log("学生端读取到的视频路径:", videoPath)
                            if (videoPath) {
                                contentLoader.item.setSource(videoPath)   // 不加 file: 前缀
                            } else {
                                contentLoader.item.setSource("")
                            }
                        }
                    }
                }

                MyButton {
                    text: "我的作业"
                    width: 160
                    onClicked: {
                        console.log("我的作业按钮被点击")
                        contentLoader.source = "qrc:/qml/Student/StudentHomework.qml"
                    }
                }

                MyButton {
                    text: "互动白板"
                    width: 160
                    onClicked: {
                        contentLoader.source = "qrc:/qml/Student/WhiteboardPage.qml"
                        if (contentLoader.item) {
                            contentLoader.item.isTeacherMode = false   // 学生模式
                            //contentLoader.item.courseId = currentCourseId
                        }
                    }
                }

                MyButton {
                    text: "个人信息"
                    width: 160
                    onClicked: {
                        if (infoWindow === null) {
                            var component = Qt.createComponent("qrc:/qml/Student/StudentInfo.qml")
                            if (component.status === Component.Ready) {
                                infoWindow = component.createObject(mainWindow)
                                if (infoWindow) {
                                    infoWindow.show()
                                    infoWindow.closing.connect(function() { infoWindow = null })
                                }
                            } else {
                                console.log("加载个人信息失败:", component.errorString())
                            }
                        } else {
                            infoWindow.show()
                            infoWindow.raise()
                        }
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

        // 右侧内容区域
        Rectangle {
            id: contentArea
            width: mainWindow.width - 200
            height: parent.height          // 直接用 height
            color: "#ffffff"

            Loader {
                id: contentLoader
                anchors.fill: parent
                anchors.margins: 10

                sourceComponent: Component {
                    Text {
                        text: "欢迎进入学生课堂，左侧选择功能"
                        font.pixelSize: 24
                        anchors.centerIn: parent
                        color: "#333333"
                    }
                }

                onLoaded: {
                    if (item) {
                        if (typeof item.mainWindow !== "undefined") {
                            item.mainWindow = mainWindow
                        }
                        if (item.setSource && source.toString().indexOf("VideoPage") !== -1) {
                            item.setSource("file:///C:/test.mp4")
                        }
                    }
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
