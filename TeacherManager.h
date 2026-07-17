#ifndef TEACHERMANAGER_H
#define TEACHERMANAGER_H

#include <QObject>
#include <QVariantList>

class TeacherManager : public QObject
{
    Q_OBJECT
public:
    explicit TeacherManager(QObject *parent = nullptr);

    Q_INVOKABLE bool createCourse(const QString &name, const QString &description);
    Q_INVOKABLE QVariantList getCourseList();

    // 获取当前教师创建的所有班级列表
    Q_INVOKABLE QVariantList getTeacherClassList();

    // 获取某个班级的学生列表
    Q_INVOKABLE QVariantList getClassStudents(const QString &className);

    // 获取学生详细信息（按学号或姓名）
    Q_INVOKABLE QVariantMap getStudentDetail(int studentId);

    // 上传视频
    Q_INVOKABLE bool uploadVideo(int courseId, const QString &localFilePath);
    // 获取课程视频路径
    Q_INVOKABLE QString getCourseVideoPath(int courseId);
    // 获取课程详情（含视频路径）
    Q_INVOKABLE QVariantMap getCourseDetail(int courseId);

    Q_INVOKABLE QString openVideoFileDialog();

    // 删除课程（会同时删除关联的作业和提交记录）
    Q_INVOKABLE bool deleteCourse(int courseId);

signals:
    void courseListChanged();
};

#endif
