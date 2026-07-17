import QtQuick 2.14
import QtQuick.Controls 2.14
import QtQuick.Window 2.14
import "."
import "../Base/"
Window {
    id:loginWindow
    width: 750
    height: 420
    visible: true
    title: "在线教育平台 - 登录"

    property string uname
    property string pwd




    // ===== 关键：初始化 Style =====
    Component.onCompleted: {
        Style.winWidth = loginWindow.width
        Style.winHeight = loginWindow.height
    }
    onWidthChanged: {
        Style.winWidth = loginWindow.width
        Style.winHeight = loginWindow.height
    }
    onHeightChanged: {
        Style.winWidth = loginWindow.width
        Style.winHeight = loginWindow.height
    }



    Column {
        spacing: 40
        anchors.centerIn: parent
        width: 400

        Text {
            text: "在线课堂登录"
            font.pixelSize: 34
            anchors.horizontalCenter: parent.horizontalCenter
        }

//        TextField {
//            id: editAccount
//            text: "tea"   // 直接写死
//        }
//        TextField {
//            id: editPwd
//            text: "123"

//        }

        MyTextField {
            id: editAccount
            placeholderText: "请输入账号"
//            width: 425
//            height:60
//            font.pixelSize: 24
            text: uname
            onTextChanged: uname = text


        }
        MyTextField {
            id: editPwd
            placeholderText: "请输入密码"
            echoMode: TextInput.Password
//            width: 425
//            height:60
//            font.pixelSize: 24
            text: pwd
            onTextChanged: pwd = text



        }

        Row {
            spacing: 15
            anchors.horizontalCenter: parent.horizontalCenter
            Button {
                text: "学生登录"
                onClicked: {
                    loginCtrl.login(uname, pwd)
                }
            }
            Button {
                text: "教师登录"
                onClicked: {
                    loginCtrl.login(uname, pwd)
                }
            }
        }

        Text {
            color: "red"
            id: tipText
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

    // 绑定登录信号
    Connections {
        target: loginCtrl
        function onLoginSuccess(role){
            console.log("QML收到role：", role)
            let compPath;
            if(role === 1){
                // 学生登录：把当前用户ID传给 homeworkManager
                homeworkManager.currentStudentId = loginCtrl.currentUserId
                console.log("学生ID已设置:", loginCtrl.currentUserId)
                compPath = "qrc:/qml/Student/StudentMain.qml";
            }else if(role === 2){
                compPath = "qrc:/qml/Teacher/TeacherMain.qml";
            }

            // 创建组件
            const comp = Qt.createComponent(compPath);
            // 先判断comp不为空再操作
            if (!comp) {
                tipText.text = "组件创建失败，文件不存在";
                return;
            }
            function onLoginFailed(msg) {
                    tipText.text = msg
                    console.log("登录失败：", msg)
                }

            // 组件加载完成逻辑
            const loadFunc = function() {
                if (comp.status === Component.Ready) {
                    const win = comp.createObject(null);
                    win.visible = true;
                    win.show();
                    close();
                } else if (comp.status === Component.Error) {
                    tipText.text = "页面加载错误：" + comp.errorString();
                }
            }
            // 先执行一次判断当前状态
            loadFunc();
            // 绑定状态变更信号
            comp.statusChanged.connect(loadFunc);
        }
        function onLoginFailed(msg){
            tipText.text = msg
            console.log("登录失败：", msg)
        }
    }
}
