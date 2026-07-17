#include "loginctrl.h"
#include<usersession.h>

LoginCtrl::LoginCtrl(QObject *parent)
    : QObject(parent)
{
}

void LoginCtrl::setCurrentUserId(int id)
{
    if (m_currentUserId != id) {
            m_currentUserId = id;
            emit currentUserIdChanged();
        }
}

int LoginCtrl::login(QString username, QString password)
{
    QVariantMap userMap;
    // 区分学生/教师登录查询
    if(username.isEmpty() || password.isEmpty())
    {
        emit loginFailed("账号或密码不能为空");
        return 0;
    }

    QVariantMap userData;
        // 先尝试学生登录
        userData = DBHelper::getInstance().studentLogin(username, password);
        if (!userData.isEmpty()) {
                int userId = userData["userId"].toInt();   // 获取用户ID
                setCurrentUserId(userId);                  // 新增：保存ID
                UserSession::getInstance().setLoginUser(userData);
                emit loginSuccess(1);
                return 1;
            }

        // 学生无匹配，尝试教师登录
        userData = DBHelper::getInstance().teacherLogin(username, password);
        if (!userData.isEmpty()) {
                int userId = userData["userId"].toInt();   // 获取用户ID
                setCurrentUserId(userId);                  // 新增：保存ID
                UserSession::getInstance().setLoginUser(userData);
                emit loginSuccess(2);
                return 2;
            }

    // 都没匹配到
    emit loginFailed("账号或密码错误");
    return 0;
}

QVariantMap LoginCtrl::getCurrentUserInfo()
{
    int userId = UserSession::getInstance().getCurrentUserId();
    return DBHelper::getInstance().queryUserInfoById(userId);
}

void LoginCtrl::saveStudentInfo(QString name, QString className, QString major)
{
    //从UserSession获取当前登录学生ID
    int uid=UserSession::getInstance().getCurrentUserId();
    bool ok = DBHelper::getInstance().updateStudentBaseInfoById(uid, name, className, major);
    if(ok)
    {
     qDebug()<<"保存成功！";
    }else{
        qDebug()<<"保存失败！";
    }
        // 可加弹窗信号提示成功失败
}
