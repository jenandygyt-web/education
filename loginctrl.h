#ifndef LOGINCTRL_H
#define LOGINCTRL_H

#include <QObject>
#include "dbhelper.h"
#include <QSqlQuery>
#include <QVariant>

class LoginCtrl : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int currentUserId READ currentUserId WRITE setCurrentUserId NOTIFY currentUserIdChanged)
public:
    explicit LoginCtrl(QObject *parent = nullptr);

    int currentUserId() const { return m_currentUserId; }
    void setCurrentUserId(int id);


    // 给QML调用的登录函数
    Q_INVOKABLE int login(QString username, QString password);
    // 返回值：0失败 1学生 2教师

    Q_INVOKABLE QVariantMap getCurrentUserInfo();

signals:
    // 登录成功通知界面跳转
    void loginSuccess(int role);
    // 登录失败提示
    void loginFailed(QString msg);

    void currentUserIdChanged();

public slots:
    void saveStudentInfo(QString name, QString className, QString major);

private:
    int m_currentUserId;
};

#endif // LOGINCTRL_H
