#include "userinfoctrl.h"
#include "taskthreadpool.h"
#include "dbquerytask.h"
#include "dbhelper.h"
#include "usersession.h"
#include "thememanager.h"

UserInfoCtrl::UserInfoCtrl(QObject *parent)
    : QObject(parent)
{}

void UserInfoCtrl::asyncLoadUserInfo()
{
    QString name = UserSession::getInstance().username();
    QString sql = QString("SELECT username,avatar,role FROM user WHERE username='%1'").arg(name);
    DbQueryTask* task = new DbQueryTask(sql);
    connect(task, &DbQueryTask::queryFinished, this, [this](QVariantList list){
        if(!list.isEmpty())
        {
            emit userInfoReady(list.first().toMap());
        }
    });
    TaskThreadPool::getInstance().submitDbTask(task);
}

void UserInfoCtrl::asyncModifyPwd(QString oldPwd, QString newPwd)
{
    QString name = UserSession::getInstance().username();
    // 先校验旧密码
    QString sql = QString("SELECT password FROM user WHERE username='%1'").arg(name);
    DbQueryTask* task = new DbQueryTask(sql);
    connect(task, &DbQueryTask::queryFinished, this, [this,name,oldPwd,newPwd](QVariantList list){
        if(list.isEmpty())
        {
            emit modifyPwdResult(false, "用户不存在");
            return;
        }
        QString realPwd = list.first().toMap()["password"].toString();
        if(realPwd != oldPwd)
        {
            emit modifyPwdResult(false, "原密码错误");
            return;
        }
        // 旧密码正确，执行更新
        bool ret = DBHelper::getInstance().updateUserPassword(name, newPwd);
        if(ret)
            emit modifyPwdResult(true, "密码修改成功");
        else
            emit modifyPwdResult(false, "数据库更新失败");
    });
    TaskThreadPool::getInstance().submitDbTask(task);
}

void UserInfoCtrl::switchTheme()
{
    ThemeManager::getInstance().toggleTheme();
}
