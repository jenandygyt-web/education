#include <QApplication>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QQmlEngine>
#include "dbhelper.h"
#include "loginctrl.h"
#include "mediaplayer.h"
#include "homeworkmanager.h"
#include "whiteboardmanager.h"
#include "TeacherManager.h"


int main(int argc, char *argv[])
{
    QApplication a(argc, argv);
    DBHelper::getInstance().openDB();


    QQmlApplicationEngine engine;

    qmlRegisterSingletonType(QUrl("qrc:/qml/Base/Style.qml"), "Style", 1, 0, "Style");

    // 在 main 函数中，engine.load 之前添加：
    TeacherManager teacherManager;
    engine.rootContext()->setContextProperty("teacherManager", &teacherManager);

    HomeworkManager homeworkManager;
    engine.rootContext()->setContextProperty("homeworkManager", &homeworkManager);

    // 注册登录控制
    LoginCtrl loginCtrl;
    engine.rootContext()->setContextProperty("loginCtrl", &loginCtrl);

    // 注册媒体辅助对象（类名为 MediaPlayer）
    MediaPlayer mediaHelper;
    engine.rootContext()->setContextProperty("mediaPlayerHelper", &mediaHelper);

    engine.rootContext()->setContextProperty("appDir", QCoreApplication::applicationDirPath());


    qmlRegisterSingletonType(QUrl("qrc:/qml/Base/Style.qml"), "Base", 1, 0, "Style");

    engine.load(QUrl("qrc:/qml/Login/Login.qml"));
    if (engine.rootObjects().isEmpty())
        return -1;

    // 设置主窗口（登录窗口）
    QQuickWindow *mainWin = qobject_cast<QQuickWindow*>(engine.rootObjects().first());
    if (mainWin) {
        mainWin->setTitle("在线教育平台 - 登录");
        mainWin->resize(1000, 700);
        mainWin->setMinimumSize(QSize(800, 600));
    }

    // ... 已有对象 ...
    WhiteboardManager whiteboardManager;
    engine.rootContext()->setContextProperty("whiteboardManager", &whiteboardManager);

    int ret = a.exec();
    DBHelper::getInstance().closeDB();
    return ret;
}
