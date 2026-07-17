import QtQuick 2.12
import "../Base"

Rectangle {
    id: root
    anchors.fill: parent
    color: Style.bgColor
    property string toastMessage: ""
    property var mainWindow: null

    property int selectedHomeworkId: -1
    property string selectedHomeworkTitle: ""
    property int filterStatus: -1
    property bool filterPopupVisible: false

    // ---- 作业列表 ----
    Rectangle {
        id: listView
        anchors.fill: parent
        visible: selectedHomeworkId < 0
        color: "transparent"

        Column {
            anchors.fill: parent
            anchors.margins: Style.margin * 1.5
            spacing: Style.spacing * 1.5

            Row {
                width: parent.width
                height: 40 * Style.scale
                spacing: Style.spacing

                Text {
                    text: "我的作业"
                    font.pixelSize: Style.fontSizeBig
                    font.bold: true
                    anchors.verticalCenter: parent.verticalCenter
                }
                Item { width: parent.width - 260 * Style.scale; height: 1 }

                Rectangle {
                    id: filterBtn
                    width: 120 * Style.scale
                    height: 36 * Style.scale
                    radius: Style.radiusSmall
                    color: "white"
                    border.color: Style.borderColor
                    anchors.verticalCenter: parent.verticalCenter

                    Row {
                        anchors.centerIn: parent
                        spacing: 8 * Style.scale
                        Text {
                            id: filterText
                            text: "全部"
                            color: Style.textColor
                            font.pixelSize: Style.fontSizeNormal
                        }
                        Text {
                            text: "▼"
                            color: "#999"
                            font.pixelSize: Style.fontSizeSmall
                        }
                    }
                    MouseArea { anchors.fill: parent; onClicked: filterPopupVisible = !filterPopupVisible }
                }
            }

            Rectangle {
                id: filterPopup
                width: 120 * Style.scale
                height: 160 * Style.scale
                color: "white"
                border.color: Style.borderColor
                radius: Style.radiusSmall
                visible: filterPopupVisible
                x: filterBtn.x
                y: filterBtn.y + filterBtn.height + 5 * Style.scale
                z: 10

                Column {
                    anchors.fill: parent
                    anchors.margins: 2 * Style.scale
                    Repeater {
                        model: ["全部", "待完成", "已提交", "已批改"]
                        Rectangle {
                            width: parent.width
                            height: 36 * Style.scale
                            color: mouse.containsMouse ? "#e0e0e0" : "transparent"
                            Text {
                                anchors.centerIn: parent
                                text: modelData
                                color: Style.textColor
                                font.pixelSize: Style.fontSizeNormal
                            }
                            MouseArea {
                                id: mouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    filterStatus = index - 1
                                    filterPopupVisible = false
                                    filterText.text = modelData
                                    loadHomeworkList()
                                }
                            }
                        }
                    }
                }
            }

            ListView {
                id: homeworkList
                width: parent.width
                height: parent.height - 60 * Style.scale
                spacing: Style.spacing
                clip: true
                model: ListModel { id: homeworkModel }

                delegate: Rectangle {
                    id: delegateRoot
                    width: parent.width
                    implicitHeight: column.implicitHeight + 2 * Style.margin


                    //height: Math.max(80 * Style.scale, column.implicitHeight + 30 * Style.scale)
                    radius: Style.radiusNormal
                    color: mouseArea.containsMouse ? "#e8f0fe" : "white"
                    border.color: "#d0d7de"
                    border.width: 1

                    Row {
                        id: rowLayout
                        anchors.fill: parent
                        anchors.margins: Style.margin
                        spacing: Style.spacing

                        Column {
                            id: column
                            width: parent.width - 100 * Style.scale
                            spacing: 10 * Style.scale

                            Text {
                                text: title
                                font.pixelSize: Style.fontSizeNormal
                                font.bold: true
                                wrapMode: Text.WordWrap
                                width: parent.width
                            }

                            Row {
                                spacing: 6*Style.spacing
                                Text {
                                    text: "截止：" + deadline
                                    color: "#666"
                                    font.pixelSize: Style.fontSizeSmall
                                }
                                Text {
                                    text: getStatusText(submitStatus)
                                    color: getStatusColor(submitStatus)
                                    font.pixelSize: Style.fontSizeSmall
                                    font.bold: true
                                }
                                Text {
                                    visible: submitStatus === 2
                                    text: "得分：" + score
                                    color: "#28a745"
                                    font.pixelSize: Style.fontSizeSmall
                                    font.bold: true
                                }
                            }
                        }

                        Rectangle {
                            width: 80 * Style.scale
                            height: 32 * Style.scale
                            radius: Style.radiusSmall
                            color: mouseBtn.pressed ? Style.primaryPressed : Style.primaryColor
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                anchors.centerIn: parent
                                text: submitStatus === 0 ? "去完成" : "查看详情"
                                color: "white"
                                font.pixelSize: Style.fontSizeSmall
                            }
                            MouseArea {
                                id: mouseBtn
                                anchors.fill: parent
                                onClicked: {
                                    selectedHomeworkId = id
                                    selectedHomeworkTitle = title
                                    loadHomeworkDetail(id)
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: mouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            selectedHomeworkId = id
                            selectedHomeworkTitle = title
                            loadHomeworkDetail(id)
                        }
                    }
                }

                Rectangle {
                    visible: homeworkList.count === 0
                    anchors.centerIn: parent
                    color: "transparent"
                    Text {
                        text: "暂无作业"
                        color: "#999"
                        font.pixelSize: Style.fontSizeLarge
                    }
                }
            }
        }
    }

    // ---- 作业详情 ----
    Rectangle {
        id: detailView
        anchors.fill: parent
        visible: selectedHomeworkId >= 0
        color: "white"

        Column {
            anchors.fill: parent
            anchors.margins: Style.margin * 1.5
            spacing: Style.spacing * 1.5

            Row {
                width: parent.width
                height: 40 * Style.scale
                spacing: Style.spacing

                Rectangle {
                    id: backBtn
                    width: 100 * Style.scale
                    height: 32 * Style.scale
                    radius: Style.radiusSmall
                    color: mouseBack.pressed ? "#cce0ff" : "#e0e0e0"
                    Text {
                        anchors.centerIn: parent
                        text: "← 返回列表"
                        color: Style.textColor
                        font.pixelSize: Style.fontSizeNormal
                    }
                    MouseArea {
                        id: mouseBack
                        anchors.fill: parent
                        onClicked: {
                            selectedHomeworkId = -1
                            selectedHomeworkTitle = ""
                        }
                    }
                }

                Text {
                    text: selectedHomeworkTitle
                    font.pixelSize: Style.fontSizeTitle
                    font.bold: true
                    width: parent.width - backBtn.width - 40 * Style.scale
                    wrapMode: Text.NoWrap
                    elide: Text.ElideRight
                }
            }

            Flickable {
                width: parent.width
                height: parent.height - 60 * Style.scale
                contentHeight: detailColumn.height + 80 * Style.scale
                clip: true

                Column {
                    id: detailColumn
                    width: parent.width
                    spacing: Style.spacing * 3

                    Rectangle {
                        width: parent.width
                        color: "#f8f9fa"
                        radius: Style.radiusNormal
                        border.color: "#dee2e6"
                        border.width: 1

                        Column {
                            anchors.fill: parent
                            anchors.margins: Style.margin *5
                            spacing: 10 * Style.scale

                            Text {
                                text: "题目：" + detailData.title
                                font.bold: true
                                font.pixelSize: Style.fontSizeNormal
                            }
                            Text {
                                text: "截止时间：" + detailData.deadline
                                color: "#666"
                                font.pixelSize: Style.fontSizeSmall
                            }
                            Text {
                                text: "题目描述：" + detailData.description
                                wrapMode: Text.WordWrap
                                width: parent.width
                                font.pixelSize: Style.fontSizeNormal
                            }
                        }
                    }

                    Rectangle {
                        visible: detailData.submitStatus === 2
                        width: parent.width
                        color: "#d4edda"
                        radius: Style.radiusNormal
                        border.color: "#c3e6cb"
                        border.width: 1

                        Column {
                            anchors.fill: parent
                            anchors.margins: Style.margin
                            spacing: 4 * Style.scale

                            Text {
                                text: "得分：" + detailData.score + " 分"
                                font.bold: true
                                color: "#28a745"
                                font.pixelSize: Style.fontSizeNormal
                            }
                            Text {
                                text: "评语：" + detailData.comment
                                wrapMode: Text.WordWrap
                                width: parent.width
                                font.pixelSize: Style.fontSizeSmall
                            }
                        }
                    }


                    // ---- 提交区 ----
                    Rectangle {
                        width: parent.width
                        color: "#f8f9fa"
                        radius: Style.radiusNormal
                        border.color: "#dee2e6"
                        border.width: 1
                        enabled: detailData.submitStatus !== 2
                        opacity: detailData.submitStatus === 2 ? 0.55 : 1.0

                        Column {
                            anchors.fill: parent
                            anchors.margins: 2*Style.margin
                            spacing: 12*Style.spacing

                            //Item { height: 20 * Style.scale }

                            Text {
                                text: detailData.submitStatus === 0 ? "📝 提交作业" :
                                      detailData.submitStatus === 1 ? "        ✏️ 已提交（可修改）" : "        ✅ 已批改（无法修改）"
                                font.bold: true
                                font.pixelSize: Style.fontSizeNormal
                            }

//                            // ---- 文字回答区 ----
//                            Rectangle {
//                                width: parent.width
//                                height: 120 * Style.scale
//                                border.color: "#ced4da"
//                                border.width: 1
//                                radius: Style.radiusSmall
//                                color: "white"
//                                clip: true

//                                Flickable {
//                                    id: flickAnswer
//                                    anchors.fill: parent
//                                    anchors.margins: 4 * Style.scale
//                                    contentHeight: answerTextEdit.contentHeight
//                                    clip: true

//                                    TextEdit {
//                                        id: answerTextEdit
//                                        width: parent.width
//                                        text: detailData.answerText || ""
//                                        wrapMode: TextEdit.Wrap
//                                        selectByMouse: true
//                                        font.pixelSize: Style.fontSizeNormal
//                                    }
//                                }

//                                // 占位文本
//                                Text {
//                                    anchors.fill: parent
//                                    anchors.margins: 8 * Style.scale
//                                    text: "请输入你的回答..."
//                                    color: "#999"
//                                    font.pixelSize: Style.fontSizeNormal
//                                    visible: !answerTextEdit.activeFocus && answerTextEdit.text === ""
//                                    z: 1
//                                }
//                            }

                            // ---- 文字回答区 ----
                            Rectangle {
                                width: parent.width
                                height: 120 * Style.scale
                                border.color: "#ced4da"
                                border.width: 1
                                radius: Style.radiusSmall
                                color: "white"
                                clip: true

                                Flickable {
                                    id: flickAnswer
                                    anchors.fill: parent
                                    anchors.margins: 4 * Style.scale
                                    // 修正：动态适配文本高度，避免溢出重叠
                                    contentHeight: Math.max(answerTextEdit.contentHeight, flickAnswer.height)
                                    clip: true

                                    TextEdit {
                                        id: answerTextEdit
                                        width: parent.width
                                        text: detailData.answerText || ""
                                        wrapMode: TextEdit.Wrap
                                        selectByMouse: true
                                        font.pixelSize: Style.fontSizeNormal
                                    }
                                }

                                // 【修复占位文字】不铺满全屏，改为内边距定位，不再和输入文字重叠
                                Text {
                                    anchors.left: parent.left
                                    anchors.top: parent.top
                                    anchors.margins: 8 * Style.scale
                                    text: "请输入你的回答..."
                                    color: "#999"
                                    font.pixelSize: Style.fontSizeNormal
                                    visible: !answerTextEdit.activeFocus && answerTextEdit.text === ""
                                    z: 1
                                }
                            }

                            // ---- 提交按钮 ----
                            Rectangle {
                                width: 130 * Style.scale
                                height: 40 * Style.scale
                                radius: Style.radiusSmall
                                color: mouseSubmit.enabled ? (mouseSubmit.pressed ? Style.primaryPressed : Style.primaryColor) : "#cccccc"
                                anchors.right: parent.right

                                Text {
                                    anchors.centerIn: parent
                                    text: detailData.submitStatus === 0 ? "提交作业" : "重新提交"
                                    color: mouseSubmit.enabled ? "white" : "#999"
                                    font.pixelSize: Style.fontSizeNormal
                                }

                                MouseArea {
                                    id: mouseSubmit
                                    anchors.fill: parent
                                    enabled: answerTextEdit.text.trim() !== ""
                                    onClicked: {
                                        var success = homeworkManager.submitHomework(
                                            selectedHomeworkId,
                                            answerTextEdit.text,
                                            ""
                                        )
                                        if (success) {
                                            toastMessage = "提交成功！"
                                            toast.visible = true
                                            loadHomeworkDetail(selectedHomeworkId)
                                            loadHomeworkList()
                                        } else {
                                            toastMessage = "提交失败，请重试"
                                            toast.visible = true
                                        }
                                    }
                                }
                            }
                        }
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
        width: 300 * Style.scale
        height: 120 * Style.scale
        color: "white"
        radius: Style.radiusNormal
        border.color: Style.borderColor
        border.width: 1
        z: 20

        Column {
            anchors.centerIn: parent
            spacing: Style.spacing * 1.5

            Text {
                text: toastMessage
                font.pixelSize: Style.fontSizeNormal
                color: Style.textColor
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Rectangle {
                width: 80 * Style.scale
                height: 32 * Style.scale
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

    // ---- 函数 ----
    function loadHomeworkList() {
        var list = homeworkManager.getHomeworkList(filterStatus)
        homeworkModel.clear()
        for (var i = 0; i < list.length; i++) {
            homeworkModel.append(list[i])
        }
    }

    property var detailData: ({})
    function loadHomeworkDetail(id) {
        detailData = homeworkManager.getHomeworkDetail(id)
        answerTextEdit.text = detailData.answerText || ""
    }

    function getStatusText(status) {
        if (status === 0) return "待完成"
        if (status === 1) return "已提交"
        if (status === 2) return "已批改"
        return "未知"
    }

    function getStatusColor(status) {
        if (status === 0) return "#ff9800"
        if (status === 1) return "#2196f3"
        if (status === 2) return "#28a745"
        return "#999"
    }

    Component.onCompleted: {
        loadHomeworkList()
        filterText.text = "全部"
    }
}
