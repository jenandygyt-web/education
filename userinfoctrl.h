#ifndef USERINFOCTRL_H
#define USERINFOCTRL_H

#include <QObject>
#include <QVariantMap>

class UserInfoCtrl : public QObject
{
    Q_OBJECT
public:
    explicit UserInfoCtrl(QObject *parent = nullptr);

    // 异步加载个人信息
    Q_INVOKABLE void asyncLoadUserInfo();
    // 异步修改密码
    Q_INVOKABLE void asyncModifyPwd(QString oldPwd, QString newPwd);
    // 切换主题
    Q_INVOKABLE void switchTheme();

signals:
    // 数据回调给QML
    void userInfoReady(QVariantMap info);
    void modifyPwdResult(bool ok, QString msg);
};

#endif // USERINFOCTRL_H
