#ifndef DBQUERYTASK_H
#define DBQUERYTASK_H

#include <QRunnable>
#include <QObject>
#include <QVariantList>
#include <QVariantMap>
#include <QSqlRecord>
#include "dbhelper.h"

// 同时继承QObject（支持信号槽）、QRunnable（线程任务）
class DbQueryTask : public QObject, public QRunnable
{
    Q_OBJECT
public:
    explicit DbQueryTask(const QString& sqlStr);
    // 线程执行入口
    void run() override;

signals:
    // 子线程查询完成，把数据抛回主线程
    void queryFinished(QVariantList result);

private:
    QString m_sql;
};

#endif // DBQUERYTASK_H
