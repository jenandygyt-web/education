#include "taskthreadpool.h"

TaskThreadPool& TaskThreadPool::getInstance()
{
    static TaskThreadPool ins;
    return ins;
}

TaskThreadPool::TaskThreadPool()
{
    // 网络线程最大4条
    m_netPool.setMaxThreadCount(4);
    // 数据库读写最大2条，防止锁冲突
    m_dbPool.setMaxThreadCount(2);
}

QThreadPool* TaskThreadPool::getNetPool()
{
    return &m_netPool;
}

QThreadPool* TaskThreadPool::getDbPool()
{
    return &m_dbPool;
}

void TaskThreadPool::submitNetTask(QRunnable *task)
{
    m_netPool.start(task);
}

void TaskThreadPool::submitDbTask(QRunnable *task)
{
    m_dbPool.start(task);
}
