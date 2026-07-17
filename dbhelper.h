#ifndef DBHELPER_H
#define DBHELPER_H

#include <QSqlDatabase>
#include <QSqlQuery>
#include <QSqlError>
#include <QDebug>
#include<QVariantMap>

class DBHelper
{
public:
    // 获取单例数据库对象
    static DBHelper& getInstance();
    // 打开数据库
    bool openDB();
    // 关闭数据库
    void closeDB();
    // 通用执行增删改
    bool execSql(const QString &sql);
    // 查询语句，返回QSqlQuery
    QSqlQuery querySql(const QString &sql);

    void createAllTable();


    //旧接口
    //个人主页
    // 根据用户名查询完整个人信息
    QVariantMap queryUserInfo(const QString& username);
    // 修改用户密码
    bool updateUserPassword(const QString& username, const QString& newPwd);
    // 更新用户头像路径
    bool updateUserAvatar(const QString& username, const QString& avatarPath);
    // 查询用户学习统计（总上课、完成作业数）
    QVariantMap queryUserStudyStat(const QString& username);


    // ========== 登录相关：根据登录账号username校验 ==========
        // 学生登录：账号+密码，成功返回包含userId、username、角色的map，失败空map
        QVariantMap studentLogin(const QString& username, const QString& pwd);
        // 教师登录同理
        QVariantMap teacherLogin(const QString& username, const QString& pwd);

        // ========== 业务操作：全部使用 userId 作为唯一条件（推荐全局调用） ==========
        // 根据userId查询完整个人信息
        QVariantMap queryUserInfoById(int userId);
        // 根据userId修改密码
        bool updateUserPasswordById(int userId, const QString& newPwd);
        // 根据userId更新头像
        bool updateUserAvatarById(int userId, const QString& avatarPath);
        // 根据userId查询学习统计
        QVariantMap queryUserStudyStatById(int userId);
        // 根据userId更新姓名/班级/专业等基础信息（学生个人信息页用）
        bool updateStudentBaseInfoById(int userId, const QString& realName, const QString& className, const QString& major);

private:
    DBHelper();
    QSqlDatabase db;
};

#endif // DBHELPER_H
