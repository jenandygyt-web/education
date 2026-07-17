#include "usersession.h"

UserSession& UserSession::getInstance()
{
    static UserSession ins;
    return ins;
}

void UserSession::setLoginUser(const QVariantMap &userInfo)
{
    m_userData = userInfo;
    emit userChanged();
}

void UserSession::logout()
{
    m_userData.clear();
    emit userChanged();
}

int UserSession::getCurrentUserId() const
{
    return m_userData.value("userId",0).toInt();
}
int UserSession::userId() const
{
    return m_userData.value("userId", 0).toInt();
}

QString UserSession::username() const
{
    return m_userData["username"].toString();
}

int UserSession::userRole() const
{
    return m_userData["role"].toInt();
}

QVariantMap UserSession::getUserInfo() const
{
    return m_userData;
}
