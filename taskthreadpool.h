#ifndef TASKTHREADPOOL_H
#define TASKTHREADPOOL_H

#include <QThreadPool>
#include <QRunnable>
#include <QDebug>

class TaskThreadPool
{
public:
    // 单例全局线程池
    static TaskThreadPool& getInstance();

    // 网络任务线程池（独立队列）
    QThreadPool* getNetPool();
    // 数据库任务线程池（独立队列）
    QThreadPool* getDbPool();

    // 提交网络任务
    void submitNetTask(QRunnable* task);
    // 提交数据库任务
    void submitDbTask(QRunnable* task);

private:
    TaskThreadPool();
    TaskThreadPool(const TaskThreadPool&) = delete;
    TaskThreadPool& operator=(const TaskThreadPool&) = delete;

    QThreadPool m_netPool;
    QThreadPool m_dbPool;
};

#endif // TASKTHREADPOOL_H
