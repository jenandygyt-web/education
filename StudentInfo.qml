//import QtQuick 2.14
//import QtQuick.Window 2.14
//import QtQuick.Controls 2.14
//import QtQuick.Layouts 1.12   // 注意引入 Layouts 模块

//Window {
//    id: infoWindow
//    visible: true
//    title: "学生个人信息"
//    width: 1000
//    height: 700
//    minimumWidth: 800
//    minimumHeight: 600
//    // 新增定义，和你表单标签宽度保持一致
//    property int labelWidth: 110

//    // 整个窗口采用 ColumnLayout 做主布局，方便拉伸
//    ColumnLayout {
//        anchors.fill: parent
//        anchors.margins: 40
//        spacing: 20

//        // ---- 顶部标题栏 ----
//        RowLayout {
//            Layout.fillWidth: true
//            spacing: 20

//            Text {
//                text: "个人信息"
//                font.pixelSize: 32
//                font.bold: true
//                Layout.alignment: Qt.AlignLeft
//            }
//            Item { Layout.fillWidth: true } // 撑开
//            Button {
//                text: "返回首页"
//                implicitWidth: 140
//                implicitHeight: 45
//                onClicked: close()
//            }
//        }

//        // ---- 信息卡片 ----
//        Rectangle {
//            Layout.fillWidth: true
//            Layout.fillHeight: true   // 让卡片占满剩余高度
//            radius: 12
//            border.color: "#cccccc"
//            border.width: 1

//            // 卡片内部使用 GridLayout 整齐排列字段
//            GridLayout {
//                anchors.fill: parent
//                anchors.margins: 30
//                columns: 2
//                columnSpacing: 20
//                rowSpacing: 18

//                // 标签统一宽度，由 Layout.preferredWidth 控制，并右对齐
//                property int labelWidth: 100

//                // 学号
//                Label { text: "学号："; Layout.preferredWidth: labelWidth; horizontalAlignment: Text.AlignRight;}
//                TextField {
//                    id: editStuId
//                    Layout.fillWidth: true
//                    placeholderText: "系统分配学号"
//                    readOnly: true
//                }

//                // 姓名
//                Label { text: "姓名："; Layout.preferredWidth: labelWidth; horizontalAlignment: Text.AlignRight;}
//                TextField {
//                    id: editName
//                    Layout.fillWidth: true
//                    placeholderText: "请输入姓名"
//                }

//                // 性别（标签独占一列，内容跨两列？不，性别直接在同一行）
//                Label { text: "性别："; Layout.preferredWidth: labelWidth; horizontalAlignment: Text.AlignRight;}
//                RowLayout {
//                    spacing: 30
//                    RadioButton { id: maleBtn; text: "男"; checked: true }
//                    RadioButton { id: femaleBtn; text: "女" }
//                }

//                // 班级
//                Label { text: "班级："; Layout.preferredWidth: labelWidth; horizontalAlignment: Text.AlignRight }
//                TextField {
//                    id: editClass
//                    Layout.fillWidth: true
//                    placeholderText: "如：计科2401"
//                }

//                // 专业
//                Label { text: "专业："; Layout.preferredWidth: labelWidth; horizontalAlignment: Text.AlignRight }
//                TextField {
//                    id: editMajor
//                    Layout.fillWidth: true
//                    placeholderText: "如：计算机科学与技术"
//                }

//                // 登录账号
//                Label { text: "登录账号："; Layout.preferredWidth: labelWidth; horizontalAlignment: Text.AlignRight }
//                TextField {
//                    id: editAccount
//                    Layout.fillWidth: true
//                    readOnly: true
//                }
//            }
//        }

//        // ---- 底部操作按钮 ----
//        RowLayout {
//            Layout.fillWidth: true
//            spacing: 40
//            Layout.alignment: Qt.AlignHCenter

//            Button {
//                text: "保存修改"
//                implicitWidth: 180
//                implicitHeight: 50
//                font.pixelSize: 18
//                onClicked: {
//                    // 调用 C++ 对象保存
//                    loginCtrl.saveStudentInfo(editName.text, editClass.text, editMajor.text)
//                }
//            }
//            Button {
//                text: "重置"
//                implicitWidth: 180
//                implicitHeight: 50
//                font.pixelSize: 18
//                onClicked: {
//                    editName.text = ""
//                    editClass.text = ""
//                    editMajor.text = ""
//                }
//            }
//        }
//    }
//}
import QtQuick 2.14
import QtQuick.Window 2.14
import QtQuick.Controls 2.14
import QtQuick.Layouts 1.12

Window {
    id: infoWindow
    visible: true
    title: "学生个人信息"
    width: 1000
    height: 700
    minimumWidth: 800
    minimumHeight: 600
    property int labelWidth: 110

    // ===== 加载个人信息 =====
    Component.onCompleted: {
        loadUserInfo()
    }

    function loadUserInfo() {
        var info = loginCtrl.getCurrentUserInfo()
        if (info && info.id) {
            var idStr = String(info.id)
            while (idStr.length < 4) {
                idStr = "0" + idStr
            }
            editStuId.text = "S" + idStr
            editName.text = info.realName || ""
            editClass.text = info.class || ""
            editMajor.text = info.major || ""
            editAccount.text = info.username || ""
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 40
        spacing: 20

        // ---- 顶部标题栏 ----
        RowLayout {
            Layout.fillWidth: true
            spacing: 20

            Text {
                text: "个人信息"
                font.pixelSize: 32
                font.bold: true
                Layout.alignment: Qt.AlignLeft
            }
            Item { Layout.fillWidth: true }
            Button {
                text: "返回首页"
                implicitWidth: 140
                implicitHeight: 45
                onClicked: close()
            }
        }

        // ---- 信息卡片 ----
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 12
            border.color: "#cccccc"
            border.width: 1

            GridLayout {
                anchors.fill: parent
                anchors.margins: 30
                columns: 2
                columnSpacing: 20
                rowSpacing: 18

                property int labelWidth: 100

                Label { text: "学号："; Layout.preferredWidth: labelWidth; horizontalAlignment: Text.AlignRight}
                TextField {
                    id: editStuId
                    Layout.fillWidth: true
                    placeholderText: "系统分配学号"
                    readOnly: true
                }

                Label { text: "姓名："; Layout.preferredWidth: labelWidth; horizontalAlignment: Text.AlignRight}
                TextField {
                    id: editName
                    Layout.fillWidth: true
                    placeholderText: "请输入姓名"
                }

                Label { text: "性别："; Layout.preferredWidth: labelWidth; horizontalAlignment: Text.AlignRight}
                RowLayout {
                    spacing: 30
                    RadioButton { id: maleBtn; text: "男"; checked: true }
                    RadioButton { id: femaleBtn; text: "女" }
                }

                Label { text: "班级："; Layout.preferredWidth: labelWidth; horizontalAlignment: Text.AlignRight }
                TextField {
                    id: editClass
                    Layout.fillWidth: true
                    placeholderText: "如：计科2401"
                }

                Label { text: "专业："; Layout.preferredWidth: labelWidth; horizontalAlignment: Text.AlignRight }
                TextField {
                    id: editMajor
                    Layout.fillWidth: true
                    placeholderText: "如：计算机科学与技术"
                }

                Label { text: "登录账号："; Layout.preferredWidth: labelWidth; horizontalAlignment: Text.AlignRight }
                TextField {
                    id: editAccount
                    Layout.fillWidth: true
                    readOnly: true
                }
            }
        }

        // ---- 底部操作按钮 ----
        RowLayout {
            Layout.fillWidth: true
            spacing: 40
            Layout.alignment: Qt.AlignHCenter

            Button {
                text: "保存修改"
                implicitWidth: 180
                implicitHeight: 50
                font.pixelSize: 18
                onClicked: {
                    loginCtrl.saveStudentInfo(editName.text, editClass.text, editMajor.text)
                    loadUserInfo()  // 保存后重新加载
                }
            }
            Button {
                text: "重置"
                implicitWidth: 180
                implicitHeight: 50
                font.pixelSize: 18
                onClicked: {
                    editName.text = ""
                    editClass.text = ""
                    editMajor.text = ""
                }
            }
        }
    }
}
