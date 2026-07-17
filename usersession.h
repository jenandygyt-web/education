#ifndef USERSESSION_H
#define USERSESSION_H

#include <QObject>
#include <QString>
#include <QVariantMap>

class UserSession : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString username READ username NOTIFY userChanged)
    Q_PROPERTY(int userRole READ userRole NOTIFY userChanged) // 1学生 2教师
    Q_PROPERTY(int userId READ userId NOTIFY userChanged)
public:
    static UserSession& getInstance();

    // 登录后存入当前用户信息
    void setLoginUser(const QVariantMap& userInfo);
    // 退出登录清空用户
    void logout();

    //获取ID
    int getCurrentUserId() const;
    int userId() const;
    QString username() const;
    int userRole() const;
    QVariantMap getUserInfo() const;

signals:
    void userChanged(); // 用户登录/退出触发更新

private:
    UserSession() = default;
    QVariantMap m_userData;
};

#endif // USERSESSION_H
