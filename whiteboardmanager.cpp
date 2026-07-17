#include "whiteboardmanager.h"
#include <QFile>
#include <QJsonDocument>
#include <QJsonArray>
#include <QDebug>
#include <QQuickItem>
#include <QQuickWindow>
#include <QImage>

WhiteboardManager::WhiteboardManager(QObject *parent) : QObject(parent) {}

//bool WhiteboardManager::saveDrawing(int courseId, const QString &jsonData)
//{
//    QString fileName = QString("whiteboard_%1.json").arg(courseId);
//    QFile file(fileName);
//    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) {
//        qDebug() << "保存白板失败:" << fileName;
//        return false;
//    }
//    file.write(jsonData.toUtf8());
//    file.close();
//    emit drawingSaved();
//    return true;
//}

//QString WhiteboardManager::loadDrawing(int courseId)
//{
//    QString fileName = QString("whiteboard_%1.json").arg(courseId);
//    QFile file(fileName);
//    if (!file.exists() || !file.open(QIODevice::ReadOnly | QIODevice::Text)) {
//        return "[]";
//    }
//    QString content = file.readAll();
//    file.close();
//    emit drawingLoaded(content);
//    return content;
//}

bool WhiteboardManager::captureItem(QObject *item, const QString &filePath)
{
    QQuickItem *quickItem = qobject_cast<QQuickItem*>(item);
    if (!quickItem) {
        qDebug() << "无效的 QQuickItem";
        return false;
    }
    QQuickWindow *window = quickItem->window();
    if (!window) {
        qDebug() << "无法获取窗口";
        return false;
    }
    QImage image = window->grabWindow();
    return image.save(filePath);
}

bool WhiteboardManager::saveDrawing(int courseId, const QString &jsonData)
{
    QString fileName = QString("whiteboard_%1.json").arg(courseId);
    QFile file(fileName);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        return false;
    }
    file.write(jsonData.toUtf8());
    file.close();
    return true;
}

QString WhiteboardManager::loadDrawing(int courseId)
{
    QString fileName = QString("whiteboard_%1.json").arg(courseId);
    QFile file(fileName);
    if (!file.exists() || !file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        return "[]";
    }
    QString content = file.readAll();
    file.close();
    return content;
}
