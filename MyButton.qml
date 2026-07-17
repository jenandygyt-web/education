import QtQuick 2.14
import QtQuick.Controls 2.14
import "."
//Button {

//    property real scaleFactor: 1.0
//       implicitWidth: 120 * scaleFactor
//       implicitHeight: 40 * scaleFactor
//       font.pixelSize: 16 * scaleFactor
//    width: 160
//    height: 40
////    font.pixelSize: 16
//    // 背景用background.rect.color，不要直接写color
//    background: Rectangle {
//        radius: 4
//        //color: "#409EFF"
//        // 悬浮变色
//        color: parent.hovered ? "#4096ff" : "#66a8ff"
//    }
//    contentItem: Text {
//        text: parent.text
//        color: "white"
//    }
//}

Rectangle {
    id: root
    property string text: ""
    //property alias textItem: textLabel
    property alias font: textLabel.font

    width: Style.buttonWidth
    height: Style.buttonHeight
    radius: Style.radiusSmall
    color: mouse.pressed ? Style.primaryPressed : (mouse.containsMouse ? Style.primaryHover : Style.primaryColor)

    Text {
        id: textLabel
        anchors.centerIn: parent
        text: root.text
        color: Style.white
        font.pixelSize: Style.fontSizeNormal
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }

    signal clicked()
}
