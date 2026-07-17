#ifndef MEDIAPLAYER_H
#define MEDIAPLAYER_H

#include <QObject>
#include <QSettings>
#include <QProcess>

class MediaPlayer : public QObject
{
    Q_OBJECT
public:
    explicit MediaPlayer(QObject *parent = nullptr);

    // 进度记忆
    Q_INVOKABLE void savePosition(const QString &url, qint64 pos);
    Q_INVOKABLE qint64 loadPosition(const QString &url);

    // 录屏（调用 ffmpeg）
    Q_INVOKABLE bool startRecord(const QString &outputFile, int x, int y, int w, int h);
    Q_INVOKABLE void stopRecord();

private:
    QSettings m_settings;
    QProcess *m_recordProcess;
    bool m_recording;
};

#endif
