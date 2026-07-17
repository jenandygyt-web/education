#ifndef HOMEWORKMANAGER_H
#define HOMEWORKMANAGER_H

#include <QObject>
#include <QVariantList>
#include <QVariantMap>

class HomeworkManager : public QObject
{
    Q_OBJECT
    // 新增：暴露当前学生ID给QML
        Q_PROPERTY(int currentStudentId READ currentStudentId WRITE setCurrentStudentId NOTIFY currentStudentIdChanged)
public:
    explicit HomeworkManager(QObject *parent = nullptr);

    // 新增：getter/setter
       int currentStudentId() const { return m_currentStudentId; }
       void setCurrentStudentId(int id);

    // 学生端
       Q_INVOKABLE QVariantList getHomeworkList(int status = -1);
       Q_INVOKABLE QVariantMap getHomeworkDetail(int homeworkId);
       Q_INVOKABLE bool submitHomework(int homeworkId, const QString &answerText, const QString &filePath);
       Q_INVOKABLE QVariantMap getSubmitInfo(int homeworkId);

       // 教师端（新增）
       Q_INVOKABLE bool publishHomework(int courseId, const QString &title, const QString &description, const QString &deadline);
       Q_INVOKABLE QVariantList getSubmissions(int homeworkId);
       Q_INVOKABLE bool gradeSubmission(int submitId, int score, const QString &comment);
       Q_INVOKABLE QVariantList getCourseList();

signals:
    void homeworkListChanged();
    void submitSuccess();
    void submitFailed(const QString &error);
    void currentStudentIdChanged();

private:
    int m_currentStudentId;
};

#endif
