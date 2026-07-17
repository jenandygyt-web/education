pragma Singleton
import QtQuick 2.14
import QtQuick.Controls 2.14

QtObject {

//    // ===== 全局缩放系数（改这一个，所有控件变大小） =====
//    property real scale: 1.4





    // ===== 窗口尺寸（默认值，防止未初始化时报错） =====
        property real winWidth: 1200
        property real winHeight: 700

        // ===== 基础单位 =====
        property real scale: Math.min(winWidth / 800, winHeight / 600)



    // ===== 字体大小 =====
    property real fontSizeSmall: 11 * scale
    property real fontSizeNormal: 14 * scale
    property real fontSizeLarge: 17 * scale
    property real fontSizeTitle: 22 * scale
    property real fontSizeBig: 26 * scale

    // ===== 控件尺寸 =====
    property real buttonHeight: 38 * scale
    property real buttonWidth: 150 * scale
    property real inputHeight: 38 * scale
    property real inputWidth: 400 * scale

    // ===== 间距 =====
    property real spacing: 10 * scale
    property real margin: 12 * scale

    // ===== 圆角 =====
    property real radiusSmall: 4 * scale
    property real radiusNormal: 6 * scale
    property real radiusLarge: 8 * scale

    // ===== 颜色 =====
    property color primaryColor: "#409EFF"
    property color primaryHover: "#66a8ff"
    property color primaryPressed: "#4096ff"
    property color bgColor: "#f5f7fa"
    property color textColor: "#333333"
    property color borderColor: "#cccccc"
    property color white: "#ffffff"
}
