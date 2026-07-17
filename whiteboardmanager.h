#ifndef WHITEBOARDMANAGER_H
#define WHITEBOARDMANAGER_H

#include <QObject>
#include <QVariantList>

class WhiteboardManager : public QObject
{
    Q_OBJECT
public:
    explicit WhiteboardManager(QObject *parent = nullptr);

    // 保存绘制轨迹（JSON 字符串）
    Q_INVOKABLE bool saveDrawing(int courseId, const QString &jsonData);
    // 加载绘制轨迹
    Q_INVOKABLE QString loadDrawing(int courseId);
    // 截图保存 QML 元素
    Q_INVOKABLE bool captureItem(QObject *item, const QString &filePath);

signals:
    void drawingSaved();
    void drawingLoaded(const QString &json);
};

#endif
