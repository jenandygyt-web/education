#include "mediaplayer.h"
#include <QDebug>


MediaPlayer::MediaPlayer(QObject *parent)
    : QObject(parent), m_recording(false)
{
    m_recordProcess = new QProcess(this);
}

void MediaPlayer::savePosition(const QString &url, qint64 pos)
{
    m_settings.setValue("video/" + url + "/position", pos);
}

qint64 MediaPlayer::loadPosition(const QString &url)
{
    return m_settings.value("video/" + url + "/position", 0).toLongLong();
}

bool MediaPlayer::startRecord(const QString &outputFile, int x, int y, int w, int h)
{
    if (m_recording) return false;
    QStringList args;
    args << "-f" << "gdigrab" << "-framerate" << "30"
         << "-offset_x" << QString::number(x) << "-offset_y" << QString::number(y)
         << "-video_size" << QString("%1x%2").arg(w).arg(h)
         << "-i" << "desktop"
         << "-c:v" << "libx264" << "-preset" << "ultrafast"
         << "-y" << outputFile;
    m_recordProcess->start("ffmpeg", args);
    if (m_recordProcess->waitForStarted()) {
        m_recording = true;
        return true;
    }
    return false;
}

void MediaPlayer::stopRecord()
{
    if (m_recording) {
        m_recordProcess->terminate();
        m_recordProcess->waitForFinished(3000);
        m_recording = false;
    }
}
