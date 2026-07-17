INCLUDEPATH += $$PWD/Headers
INCLUDEPATH += $$PWD/Headers/Core
INCLUDEPATH += $$PWD/Headers/Ctrl
INCLUDEPATH += $$PWD/Headers/Database

QT += core gui qml quick sql network concurrent multimedia multimediawidgets

greaterThan(QT_MAJOR_VERSION, 4): QT += widgets

CONFIG += c++11

# 可执行程序名称
TARGET = EduOnline
TEMPLATE = app

HEADERS += \
    Headers/Core/TeacherManager.h \
    Headers/Core/homeworkmanager.h \
    Headers/Core/mediaplayer.h \
    Headers/Core/taskthreadpool.h \
    Headers/Core/usersession.h \
    Headers/Core/thememanager.h \
    Headers/Core/whiteboardmanager.h \
    Headers/Database/dbhelper.h \
    Headers/Database/dbquerytask.h \
    Headers/Ctrl/loginctrl.h \
    Headers/Ctrl/userinfoctrl.h

SOURCES += \
    Sources/Core/homeworkmanager.cpp \
    Sources/Core/mediaplayer.cpp \
    Sources/Core/taskthreadpool.cpp \
    Sources/Core/teachermanager.cpp \
    Sources/Core/thememanager.cpp \
    Sources/Core/usersession.cpp \
    Sources/Core/whiteboardmanager.cpp \
    Sources/Ctrl/loginctrl.cpp \
    Sources/Ctrl/userinfoctrl.cpp \
    Sources/Database/dbhelper.cpp \
    Sources/Database/dbquerytask.cpp \
    Sources/main.cpp

FORMS += \
    mainwindow.ui

#SOURCES += main.cpp\
#        mainwindow.cpp

#HEADERS  += mainwindow.h

#FORMS    += mainwindow.ui

# 引入qml资源文件，后面创建qml页面用
RESOURCES += qml.qrc
# The following define makes your compiler emit warnings if you use
# any Qt feature that has been marked deprecated (the exact warnings
# depend on your compiler). Please consult the documentation of the
# deprecated API in order to know how to port your code away from it.
DEFINES += QT_DEPRECATED_WARNINGS

# You can also make your code fail to compile if it uses deprecated APIs.
# In order to do so, uncomment the following line.
# You can also select to disable deprecated APIs only up to a certain version of Qt.
#DEFINES += QT_DISABLE_DEPRECATED_BEFORE=0x060000    # disables all the APIs deprecated before Qt 6.0.0



# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target

DISTFILES +=
