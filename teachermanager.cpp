#include "TeacherManager.h"
#include <QSqlQuery>
#include <QSqlError>
#include <QDebug>

TeacherManager::TeacherManager(QObject *parent) : QObject(parent) {}

bool TeacherManager::createCourse(const QString &name, const QString &description)
{
    QSqlQuery query;
    query.prepare("INSERT INTO course (course_name, description) VALUES (?, ?)");
    query.addBindValue(name);
    query.addBindValue(description);
    if (query.exec()) {
        emit courseListChanged();
        return true;
    }
    qDebug() << "创建课程失败:" << query.lastError().text();
    return false;
}

QVariantList TeacherManager::getCourseList()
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

QVariantList TeacherManager::getTeacherClassList()
{
    QVariantList list;
    QSqlQuery query;
    // 查询当前教师的所有学生，按班级分组
    query.prepare("SELECT DISTINCT class FROM user WHERE role = 'student' AND class IS NOT NULL AND class != ''");
    if (!query.exec()) {
        qDebug() << "获取班级列表失败:" << query.lastError().text();
        return list;
    }

    while (query.next()) {
        QVariantMap item;
        QString className = query.value("class").toString();
        item["className"] = className;

        // 统计该班级学生人数
        QSqlQuery countQuery;
        countQuery.prepare("SELECT COUNT(*) FROM user WHERE role = 'student' AND class = ?");
        countQuery.addBindValue(className);
        if (countQuery.exec() && countQuery.next()) {
            item["studentCount"] = countQuery.value(0).toInt();
        } else {
            item["studentCount"] = 0;
        }
        list.append(item);
    }
    return list;
}

QVariantList TeacherManager::getClassStudents(const QString &className)
{
    QVariantList list;
    QSqlQuery query;
    query.prepare("SELECT id, username, realName, class, major FROM user WHERE role = 'student' AND class = ?");
    query.addBindValue(className);
    if (!query.exec()) {
        qDebug() << "获取学生列表失败:" << query.lastError().text();
        return list;
    }

    while (query.next()) {
        QVariantMap item;
        item["id"] = query.value("id").toInt();
        item["username"] = query.value("username").toString();
        item["realName"] = query.value("realName").toString();
        item["class"] = query.value("class").toString();
        item["major"] = query.value("major").toString();
        list.append(item);
    }
    return list;
}

QVariantMap TeacherManager::getStudentDetail(int studentId)
{
    QVariantMap res;
    QSqlQuery query;
    query.prepare("SELECT id, username, realName, class, major FROM user WHERE id = ?");
    query.addBindValue(studentId);
    if (query.exec() && query.next()) {
        res["id"] = query.value("id").toInt();
        res["username"] = query.value("username").toString();
        res["realName"] = query.value("realName").toString();
        res["class"] = query.value("class").toString();
        res["major"] = query.value("major").toString();
    }
    return res;
}

#include <QFile>
#include <QFileInfo>
#include <QDir>
#include <QCoreApplication>
#include <QDateTime>

bool TeacherManager::uploadVideo(int courseId, const QString &localFilePath)
{
    // 1. 检查文件是否存在
    QFileInfo info(localFilePath);
    if (!info.exists()) {
        qDebug() << "文件不存在:" << localFilePath;
        return false;
    }

    // 2. 创建 videos 目录（与 exe 同级）
    QString exeDir = QCoreApplication::applicationDirPath();
    QString videoDir = exeDir + "/videos/";
    QDir dir;
    if (!dir.exists(videoDir)) {
        dir.mkpath(videoDir);
    }

    // 3. 生成新文件名：课程ID_时间戳.后缀
    QString suffix = info.suffix();
    QString newFileName = QString("%1_%2.%3")
                          .arg(courseId)
                          .arg(QDateTime::currentDateTime().toTime_t())
                          .arg(suffix);
    QString targetPath = videoDir + newFileName;

    // 4. 拷贝文件
    if (!QFile::copy(localFilePath, targetPath)) {
        qDebug() << "拷贝文件失败:" << localFilePath << "->" << targetPath;
        return false;
    }

    // 5. 更新数据库
    QString relativePath = "videos/" + newFileName;
    QSqlQuery query;
    query.prepare("UPDATE course SET video_path = ? WHERE id = ?");
    query.addBindValue(relativePath);
    query.addBindValue(courseId);
    if (!query.exec()) {
        qDebug() << "更新数据库失败:" << query.lastError().text();
        return false;
    }

    emit courseListChanged();
    return true;
}

QString TeacherManager::getCourseVideoPath(int courseId)
{
    QSqlQuery query;
    query.prepare("SELECT video_path FROM course WHERE id = ?");
    query.addBindValue(courseId);
    if (query.exec() && query.next()) {
        return query.value("video_path").toString();
    }
    return "";
}

QVariantMap TeacherManager::getCourseDetail(int courseId)
{
    QVariantMap info;
    QSqlQuery query;
    query.prepare("SELECT id, course_name, description, video_path, live_url, record_url, is_live FROM course WHERE id = ?");
    query.addBindValue(courseId);
    if (query.exec() && query.next()) {
        info["id"] = query.value("id").toInt();
        info["name"] = query.value("course_name").toString();
        info["description"] = query.value("description").toString();
        info["videoPath"] = query.value("video_path").toString();
        info["liveUrl"] = query.value("live_url").toString();
        info["recordUrl"] = query.value("record_url").toString();
        info["isLive"] = query.value("is_live").toInt();
    }
    return info;
}

#include <QFileDialog>
QString TeacherManager::openVideoFileDialog()
{
    return QFileDialog::getOpenFileName(nullptr, "选择视频文件", "",
                                        "视频文件 (*.mp4 *.avi *.mkv *.flv *.mov);;所有文件 (*.*)");
}

bool TeacherManager::deleteCourse(int courseId)
{
    QSqlQuery query;
    // 1. 删除该课程下的所有作业提交记录
    query.prepare("DELETE FROM homework_submit WHERE homework_id IN (SELECT id FROM homework WHERE course_id = ?)");
    query.addBindValue(courseId);
    query.exec();

    // 2. 删除该课程下的所有作业
    query.prepare("DELETE FROM homework WHERE course_id = ?");
    query.addBindValue(courseId);
    query.exec();

    // 3. 删除课程本身
    query.prepare("DELETE FROM course WHERE id = ?");
    query.addBindValue(courseId);
    if (query.exec()) {
        emit courseListChanged();
        return true;
    }
    qDebug() << "删除课程失败:" << query.lastError().text();
    return false;
}
