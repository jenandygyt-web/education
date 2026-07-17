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
    property int selectedHomeworkId: -1
    property var homeworkList: []

    readonly property real scale: Style.scale

    Column {
        anchors.fill: parent
        anchors.margins: 20 * scale
        spacing: 15 * scale

        Text {
            text: "批改作业"
            font.pixelSize: 26 * scale
            font.bold: true
            color: "#2c3e50"
        }

        Rectangle { width: parent.width; height: 1 * scale; color: "#ddd" }

        // 作业选择
        Row {
            spacing: 15 * scale
            Text {
                text: "选择作业："
                font.pixelSize: 16 * scale
                anchors.verticalCenter: parent.verticalCenter
            }
            ComboBox {
                id: homeworkCombo
                width: 300 * scale
                font.pixelSize: 14 * scale
                model: homeworkList
                textRole: "title"
                valueRole: "id"
                onCurrentIndexChanged: {
                    if (currentValue !== undefined) loadSubmissions(currentValue)
                }
            }
            Rectangle {
                width: 80 * scale
                height: 30 * scale
                radius: 4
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
                    onClicked: {
                        loadHomeworkList()
                        if (homeworkCombo.currentValue !== undefined)
                            loadSubmissions(homeworkCombo.currentValue)
                    }
                }
            }
        }

        // 提交列表
        ListView {
            id: listView
            width: parent.width
            height: parent.height - 120 * scale
            spacing: 10 * scale
            clip: true
            model: ListModel { id: submissionModel }

            delegate: Rectangle {
                id: delegateRoot
                width: parent.width
                height: Math.max(160 * scale, column.implicitHeight + 30 * scale)
                color: mouseArea.containsMouse ? "#e8f0fe" : "white"
                border.color: "#d0d7de"
                border.width: 1
                radius: 6 * scale

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    propagateComposedEvents: true
                    onClicked: mouse.accepted = false
                }

                Column {
                    id: column
                    anchors.fill: parent
                    anchors.margins: 15 * scale
                    spacing: 8 * scale

                    Row {
                        spacing: 20 * scale
                        Text {
                            text: "学生：" + realName + " (" + username + ")"
                            font.bold: true
                            font.pixelSize: 15 * scale
                            wrapMode: Text.NoWrap
                        }
                        Text {
                            text: status === 0 ? "未提交" : status === 1 ? "待批改" : "已批改"
                            color: status === 0 ? "#ff9800" : status === 1 ? "#2196f3" : "#28a745"
                            font.pixelSize: 13 * scale
                            wrapMode: Text.NoWrap
                        }
                        Text {
                            text: "得分：" + (score === -1 ? "未评" : score)
                            color: "#666"
                            font.pixelSize: 13 * scale
                            wrapMode: Text.NoWrap
                        }
                    }

                    Text {
                        text: "回答：" + answerText
                        wrapMode: Text.WordWrap
                        width: column.width
                        font.pixelSize: 13 * scale
                        color: "#333"
                    }

                    Text {
                        text: "文件：" + filePath
                        color: "#666"
                        font.pixelSize: 12 * scale
                        visible: filePath !== ""
                        width: column.width
                        wrapMode: Text.WordWrap
                    }

                    Row {
                        visible: status >= 1
                        spacing: 10 * scale
                        anchors.topMargin: 4 * scale

                        Text {
                            text: "得分："
                            font.pixelSize: 14 * scale
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Rectangle {
                            width: 50 * scale
                            height: 30 * scale
                            border.color: "#ccc"
                            border.width: 1
                            radius: 3 * scale
                            TextInput {
                                id: scoreInput
                                anchors.fill: parent
                                anchors.margins: 4 * scale
                                text: score === -1 ? "" : score
                                font.pixelSize: 14 * scale
                                validator: IntValidator { bottom: 0; top: 100 }
                                readOnly: false
                                selectByMouse: true
                            }
                        }

                        Text {
                            text: "评语："
                            font.pixelSize: 14 * scale
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Rectangle {
                            width: 180 * scale
                            height: 30 * scale
                            border.color: "#ccc"
                            border.width: 1
                            radius: 3 * scale
                            TextInput {
                                id: commentInput
                                anchors.fill: parent
                                anchors.margins: 4 * scale
                                text: comment
                                font.pixelSize: 13 * scale
                                readOnly: false
                                selectByMouse: true
                            }
                        }

                        Rectangle {
                            width: 80 * scale
                            height: 30 * scale
                            radius: 4 * scale
                            color: mouseGrade.pressed ? "#0069d9" : "#007bff"
                            Text {
                                anchors.centerIn: parent
                                text: "保存批改"
                                color: "white"
                                font.pixelSize: 13 * scale
                            }
                            MouseArea {
                                id: mouseGrade
                                anchors.fill: parent
                                onClicked: {
                                    var ok = homeworkManager.gradeSubmission(
                                        submitId,
                                        parseInt(scoreInput.text) || 0,
                                        commentInput.text
                                    )
                                    if (ok) {
                                        toastMessage = "批改保存成功"
                                        toast.visible = true
                                        loadSubmissions(homeworkCombo.currentValue)
                                    } else {
                                        toastMessage = "保存失败"
                                        toast.visible = true
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                visible: submissionModel.count === 0
                anchors.centerIn: parent
                color: "transparent"
                Text {
                    text: "暂无提交记录"
                    color: "#999"
                    font.pixelSize: 16 * scale
                }
            }
        }
    }

    // ---- 提示弹窗 ----
    Rectangle {
        id: toast
        visible: false
        anchors.centerIn: parent
        width: 300 * scale
        height: 100 * scale
        color: "white"
        radius: 8 * scale
        border.color: "#ccc"
        z: 20
        Column {
            anchors.centerIn: parent
            spacing: 10 * scale
            Text {
                text: toastMessage
                font.pixelSize: 14 * scale
                color: "#333"
            }
            Rectangle {
                width: 80 * scale
                height: 28 * scale
                radius: 4 * scale
                color: "#007bff"
                Text {
                    anchors.centerIn: parent
                    text: "确定"
                    color: "white"
                    font.pixelSize: 13 * scale
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: toast.visible = false
                }
            }
        }
    }

    function loadHomeworkList() {
        var list = homeworkManager.getHomeworkList(-1)
        homeworkList = list
        homeworkCombo.model = list
    }

    function loadSubmissions(homeworkId) {
        var list = homeworkManager.getSubmissions(homeworkId)
        submissionModel.clear()
        for (var i = 0; i < list.length; i++) {
            submissionModel.append(list[i])
        }
    }

    Component.onCompleted: {
        loadHomeworkList()
    }
}
