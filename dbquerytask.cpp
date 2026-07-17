#include "dbquerytask.h"

DbQueryTask::DbQueryTask(const QString &sqlStr)
    : m_sql(sqlStr)
{
    // 任务执行完毕自动释放对象，防止内存泄漏
    setAutoDelete(true);
}

void DbQueryTask::run()
{
    // 子线程执行数据库查询
    QSqlQuery query = DBHelper::getInstance().querySql(m_sql);
    QVariantList resultList;

    while (query.next())
    {
        QVariantMap rowData;
        QSqlRecord record = query.record();
        // 自动读取当前行所有字段，适配任意数据表
        for (int i = 0; i < record.count(); i++)
        {
            QString fieldName = record.fieldName(i);
            rowData[fieldName] = query.value(i);
        }
        resultList.append(rowData);
    }
    // 发送信号，数据传回主线程更新UI
    emit queryFinished(resultList);
}
