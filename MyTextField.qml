import QtQuick 2.14
import QtQuick.Controls 2.14
import "."
//TextField {
//    background: Rectangle {
//        radius: 4
//        border.color: "#cccccc"
//    }
//    font.pixelSize: 16
//    color: "#333333"   // 可选，统一文字颜色
//}

Rectangle {
    id: root
    property string text: ""
    property string placeholderText: ""
    property alias echoMode: input.echoMode
    property alias font: input.font

    width: Style.inputWidth
    height: Style.inputHeight
    radius: Style.radiusSmall
    border.color: Style.borderColor
    border.width: 1
    color: Style.white

    TextInput {
        id: input
        anchors.fill: parent
        anchors.margins: 8 * Style.scale
        text: root.text
        font.pixelSize: Style.fontSizeNormal
        color: Style.textColor
        selectByMouse: true
        onTextChanged: root.text = text
    }

    Text {
        anchors.fill: parent
        anchors.margins: 8 * Style.scale
        text: root.placeholderText
        color: "#aaaaaa"
        font.pixelSize: Style.fontSizeNormal
        visible: input.text === "" && !input.activeFocus
    }
}
