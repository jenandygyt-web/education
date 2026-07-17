#include "homeworkmanager.h"
#include <QSqlQuery>
#include <QSqlError>
#include <QDebug>
#include <QDateTime>

HomeworkManager::HomeworkManager(QObject *parent)
    : QObject(parent), m_currentStudentId(-1)   // 初始化为-1
{
}

// 新增：设置当前学生ID
void HomeworkManager::setCurrentStudentId(int id)
{
    if (m_currentStudentId != id) {
        m_currentStudentId = id;
        emit currentStudentIdChanged();
        emit homeworkListChanged();  // 切换学生时刷新列表
        qDebug() << "当前学生ID已设置为:" << id;
    }
}

// ---- 学生端 ----
QVariantList HomeworkManager::getHomeworkList(int status)
{
    QVariantList list;
    QSqlQuery query;
    QString sql = "SELECT id, title, description, deadline FROM homework ORDER BY deadline ASC";

    if (!query.exec(sql)) {
        qDebug() << "查询作业失败:" << query.lastError().text();
        return list;
    }

    while (query.next()) {
        int homeworkId = query.value("id").toInt();
        QVariantMap item;
        item["id"] = homeworkId;
        item["title"] = query.value("title").toString();
        item["description"] = query.value("description").toString();
        item["deadline"] = query.value("deadline").toString();

        // --- 修改：查询该作业当前学生的提交状态 ---
        int submitStatus = 0;
        int score = -1;
        if (m_currentStudentId > 0) {
            QSqlQuery submitQuery;
            submitQuery.prepare("SELECT status, score FROM homework_submit "
                                "WHERE homework_id = ? AND student_id = ?");
            submitQuery.addBindValue(homeworkId);
            submitQuery.addBindValue(m_currentStudentId);
            if (submitQuery.exec() && submitQuery.next()) {
                submitStatus = submitQuery.value("status").toInt();
                score = submitQuery.value("score").toInt();
            }
        }

        // 如果筛选状态不为-1，且不匹配则跳过
        if (status >= 0 && submitStatus != status) {
            continue;
        }

        item["submitStatus"] = submitStatus;
        item["score"] = score;
        list.append(item);
    }
    return list;
}

QVariantMap HomeworkManager::getHomeworkDetail(int homeworkId)
{
    QVariantMap detail;
    QSqlQuery query;
    query.prepare("SELECT id, title, description, deadline FROM homework WHERE id = ?");
    query.addBindValue(homeworkId);
    if (!query.exec() || !query.next()) {
        qDebug() << "获取作业详情失败:" << query.lastError().text();
        return detail;
    }

    detail["id"] = query.value("id").toInt();
    detail["title"] = query.value("title").toString();
    detail["description"] = query.value("description").toString();
    detail["deadline"] = query.value("deadline").toString();

    // --- 修改：查询当前学生的提交记录 ---
    detail["answerText"] = "";
    detail["filePath"] = "";
    detail["score"] = -1;
    detail["comment"] = "";
    detail["submitStatus"] = 0;

    if (m_currentStudentId > 0) {
        QSqlQuery submitQuery;
        submitQuery.prepare("SELECT answer_text, file_path, score, comment, status "
                            "FROM homework_submit WHERE homework_id = ? AND student_id = ?");
        submitQuery.addBindValue(homeworkId);
        submitQuery.addBindValue(m_currentStudentId);
        if (submitQuery.exec() && submitQuery.next()) {
            detail["answerText"] = submitQuery.value("answer_text").toString();
            detail["filePath"] = submitQuery.value("file_path").toString();
            detail["score"] = submitQuery.value("score").toInt();
            detail["comment"] = submitQuery.value("comment").toString();
            detail["submitStatus"] = submitQuery.value("status").toInt();
        }
    }

    return detail;
}

bool HomeworkManager::submitHomework(int homeworkId, const QString &answerText, const QString &filePath)
{
    // --- 修改：使用动态学生ID ---
    if (m_currentStudentId <= 0) {
        emit submitFailed("未登录或学生ID无效");
        return false;
    }

    QSqlQuery checkQuery;
    checkQuery.prepare("SELECT id FROM homework_submit WHERE homework_id = ? AND student_id = ?");
    checkQuery.addBindValue(homeworkId);
    checkQuery.addBindValue(m_currentStudentId);

    if (checkQuery.exec() && checkQuery.next()) {
        // 更新已有提交
        QSqlQuery updateQuery;
        updateQuery.prepare("UPDATE homework_submit SET answer_text = ?, file_path = ?, "
                            "status = 1, submit_time = ? WHERE id = ?");
        updateQuery.addBindValue(answerText);
        updateQuery.addBindValue(filePath);
        updateQuery.addBindValue(QDateTime::currentDateTime().toString("yyyy-MM-dd hh:mm:ss"));
        updateQuery.addBindValue(checkQuery.value("id").toInt());
        if (updateQuery.exec()) {
            emit submitSuccess();
            emit homeworkListChanged();
            return true;
        }
    } else {
        // 新增提交
        QSqlQuery insertQuery;
        insertQuery.prepare("INSERT INTO homework_submit (homework_id, student_id, answer_text, "
                            "file_path, status, submit_time) VALUES (?, ?, ?, ?, 1, ?)");
        insertQuery.addBindValue(homeworkId);
        insertQuery.addBindValue(m_currentStudentId);
        insertQuery.addBindValue(answerText);
        insertQuery.addBindValue(filePath);
        insertQuery.addBindValue(QDateTime::currentDateTime().toString("yyyy-MM-dd hh:mm:ss"));
        if (insertQuery.exec()) {
            emit submitSuccess();
            emit homeworkListChanged();
            return true;
        }
    }

    emit submitFailed("提交作业失败: " + checkQuery.lastError().text());
    return false;
}

QVariantMap HomeworkManager::getSubmitInfo(int homeworkId)
{
    QVariantMap info;
    if (m_currentStudentId <= 0) return info;

    QSqlQuery query;
    query.prepare("SELECT answer_text, file_path, score, comment, status "
                  "FROM homework_submit WHERE homework_id = ? AND student_id = ?");
    query.addBindValue(homeworkId);
    query.addBindValue(m_currentStudentId);
    if (query.exec() && query.next()) {
        info["answerText"] = query.value("answer_text").toString();
        info["filePath"] = query.value("file_path").toString();
        info["score"] = query.value("score").toInt();
        info["comment"] = query.value("comment").toString();
        info["status"] = query.value("status").toInt();
    }
    return info;
}

// ---- 教师端（保持不变，已经正确） ----
bool HomeworkManager::publishHomework(int courseId, const QString &title, const QString &description, const QString &deadline)
{
    QSqlQuery query;
    query.prepare("INSERT INTO homework (course_id, title, description, deadline) VALUES (?, ?, ?, ?)");
    query.addBindValue(courseId);
    query.addBindValue(title);
    query.addBindValue(description);
    query.addBindValue(deadline);
    if (query.exec()) {
        emit homeworkListChanged();
        return true;
    }
    qDebug() << "发布作业失败:" << query.lastError().text();
    return false;
}

QVariantList HomeworkManager::getSubmissions(int homeworkId)
{
    QVariantList list;
    QSqlQuery query;
    query.prepare("SELECT hs.id, hs.student_id, u.username, u.realName, hs.answer_text, hs.file_path, "
                  "hs.score, hs.comment, hs.status "
                  "FROM homework_submit hs "
                  "LEFT JOIN user u ON hs.student_id = u.id "
                  "WHERE hs.homework_id = ?");
    query.addBindValue(homeworkId);
    if (!query.exec()) {
        qDebug() << "获取提交列表失败:" << query.lastError().text();
        return list;
    }
    while (query.next()) {
        QVariantMap item;
        item["submitId"] = query.value("id").toInt();
        item["studentId"] = query.value("student_id").toInt();
        item["username"] = query.value("username").toString();
        item["realName"] = query.value("realName").toString();
        item["answerText"] = query.value("answer_text").toString();
        item["filePath"] = query.value("file_path").toString();
        item["score"] = query.value("score").toInt();
        item["comment"] = query.value("comment").toString();
        item["status"] = query.value("status").toInt();
        list.append(item);
    }
    return list;
}

bool HomeworkManager::gradeSubmission(int submitId, int score, const QString &comment)
{
    QSqlQuery query;
    query.prepare("UPDATE homework_submit SET score = ?, comment = ?, status = 2 WHERE id = ?");
    query.addBindValue(score);
    query.addBindValue(comment);
    query.addBindValue(submitId);
    if (query.exec()) {
        emit homeworkListChanged();
        return true;
    }
    qDebug() << "批改失败:" << query.lastError().text();
    return false;
}

QVariantList HomeworkManager::getCourseList()
{
    QVariantList list;
    QSqlQuery query("SELECT id, course_name as name FROM course");
    while (query.next()) {
        QVariantMap item;
        item["id"] = query.value("id").toInt();
        item["name"] = query.value("name").toString();
        list.append(item);
    }
    return list;
}
