#include "dbhelper.h"
#include <QSqlQuery>
#include <QSqlError>
#include <QDebug>

// 获取单例对象
DBHelper& DBHelper::getInstance()
{
    static DBHelper instance;
    return instance;
}

// 私有构造函数：初始化SQLite驱动
DBHelper::DBHelper()
{
    db = QSqlDatabase::addDatabase("QSQLITE");
    // 设置数据库文件名 edu.db，生成在程序运行目录
    db.setDatabaseName("edu.db");
}

// 打开数据库 + 自动创建表
bool DBHelper::openDB()
{
    if (!db.open())
    {
        qDebug() << "数据库打开失败：" << db.lastError().text();
        return false;
    }
    qDebug() << "数据库edu.db打开成功";
    // 打开后自动执行建表
    createAllTable();

    // 测试账号：学生 stu 123；教师 tea 123
    execSql("insert or ignore into user(username,password,role) values('stu','123','student')");
    execSql("insert or ignore into user(username,password,role) values('tea','123','teacher')");

    // ===== 新增测试学生数据（含班级信息） =====
    execSql("insert or ignore into user(username,password,role,realName,class,major) values('s001','123','student','张三','计科2401','计算机科学与技术')");
    execSql("insert or ignore into user(username,password,role,realName,class,major) values('s002','123','student','李四','计科2401','计算机科学与技术')");
    execSql("insert or ignore into user(username,password,role,realName,class,major) values('s003','123','student','王五','计科2402','计算机科学与技术')");
    execSql("insert or ignore into user(username,password,role,realName,class,major) values('s004','123','student','赵六','计科2402','计算机科学与技术')");
    execSql("insert or ignore into user(username,password,role,realName,class,major) values('s005','123','student','孙七','软工2401','软件工程')");


    return true;
}

// 关闭数据库
void DBHelper::closeDB()
{
    if (db.isOpen())
    {
        db.close();
        qDebug() << "数据库已关闭";
    }
}

// 执行增删改、建表类无返回结果SQL
bool DBHelper::execSql(const QString &sql)
{
    QSqlQuery query;
    if (!query.exec(sql))
    {
        qDebug() << "SQL执行失败:" << sql << " 错误:" << query.lastError().text();
        return false;
    }
    return true;
}

// 执行查询select语句，返回结果集
QSqlQuery DBHelper::querySql(const QString &sql)
{
    QSqlQuery query;
    query.exec(sql);
    return query;
}

// 一次性创建四张数据表
void DBHelper::createAllTable()
{
    // 1. 用户表 user
    QString sqlUser = R"(
        create table if not exists user(
            id integer primary key autoincrement,
            username varchar(20),
            password varchar(20),
            role varchar(10),
            realName varchar(20),
            class varchar(20),
            major varchar(50)
        );
    )";
    execSql(sqlUser);

    // 2. 课程表 course
//    QString sqlCourse = R"(
//        create table if not exists course(
//            id integer primary key autoincrement,
//            course_name varchar(50),
//            description text,
//            teacher_id integer,
//            video_path varchar(200)
//        );
//    )";
//    execSql(sqlCourse);

    QString sqlCourse = R"(
        create table if not exists course(
            id integer primary key autoincrement,
            course_name varchar(50),
            description text,
            teacher_id integer,
            video_path text,
            live_url text,
            record_url text,
            is_live integer default 0
        );
    )";
    execSql(sqlCourse);


    // 3. 作业表 homework（修正结构）
    QString sqlHomework = R"(
        create table if not exists homework(
            id integer primary key autoincrement,
            course_id integer,
            title varchar(100),
            description text,
            deadline text,
            created_at text default current_timestamp
        );
    )";
    execSql(sqlHomework);

    // 4. 作业提交表 homework_submit（新增）
    QString sqlHomeworkSubmit = R"(
        create table if not exists homework_submit(
            id integer primary key autoincrement,
            homework_id integer,
            student_id integer,
            answer_text text,
            file_path text,
            score integer default -1,
            comment text,
            status integer default 0,
            submit_time text
        );
    )";
    execSql(sqlHomeworkSubmit);


    // 5. 弹幕表 barrage
    QString sqlBarrage = R"(
        create table if not exists barrage(
            id integer primary key autoincrement,
            course_id integer,
            send_name varchar(20),
            content varchar(500),
            send_time varchar(30)
        );
    )";
    execSql(sqlBarrage);

    // ===== 6. 新增：班级表 =====
        QString sqlClass = R"(
            create table if not exists class(
                id integer primary key autoincrement,
                class_name varchar(50) not null,
                teacher_id integer,
                created_at text default current_timestamp,
                foreign key(teacher_id) references user(id)
            );
        )";
        execSql(sqlClass);

    qDebug() << "所有数据表校验/创建完成";
}

//个人主页
QVariantMap DBHelper::queryUserInfo(const QString &username)
{
    QVariantMap res;
    QString sql = "SELECT username,password,avatar,role FROM user WHERE username = ?";
    QSqlQuery query;
    query.prepare(sql);
    query.addBindValue(username);
    if(query.exec() && query.next())
    {
        res["username"] = query.value("username");
        res["password"] = query.value("password");
        res["avatar"] = query.value("avatar");
        res["role"] = query.value("role");
    }
    return res;
}

bool DBHelper::updateUserPassword(const QString &username, const QString &newPwd)
{
    QString sql = "UPDATE user SET password = ? WHERE username = ?";
    QSqlQuery query;
    query.prepare(sql);
    query.addBindValue(newPwd);
    query.addBindValue(username);
    return query.exec();
}

bool DBHelper::updateUserAvatar(const QString &username, const QString &avatarPath)
{
    QString sql = "UPDATE user SET avatar = ? WHERE username = ?";
    QSqlQuery query;
    query.prepare(sql);
    query.addBindValue(avatarPath);
    query.addBindValue(username);
    return query.exec();
}

QVariantMap DBHelper::queryUserStudyStat(const QString &username)
{
    QVariantMap stat;
    // 此处预留SQL，后续课程、作业表建好再补统计逻辑
    stat["totalCourse"] = 0;
    stat["finishHomework"] = 0;
    return stat;
}

QVariantMap DBHelper::studentLogin(const QString &username, const QString &pwd)
{
    QVariantMap res;
    QSqlQuery query;
    query.prepare("SELECT id, username FROM user WHERE username=? AND password=? AND role='student'");
    query.addBindValue(username);
    query.addBindValue(pwd);
    if (query.exec() && query.next())
    {
        res["userId"] = query.value("id").toInt();
        res["username"] = query.value("username").toString();
        res["userRole"] = 1; // 和注释统一：1学生
    }
    return res;
}

QVariantMap DBHelper::teacherLogin(const QString &username, const QString &pwd)
{
    QVariantMap res;
    QSqlQuery query;
    query.prepare("SELECT id, username FROM user WHERE username=? AND password=? AND role='teacher'");
    query.addBindValue(username);
    query.addBindValue(pwd);
    if (query.exec() && query.next())
    {
        res["userId"] = query.value("id").toInt();
        res["username"] = query.value("username").toString();
        res["userRole"] = 2; // 2教师
    }
    return res;
}

QVariantMap DBHelper::queryUserInfoById(int userId)
{
    QVariantMap res;
        QSqlQuery query;
        query.prepare("SELECT id, username, realName, class, major, role FROM user WHERE id = ?");
        query.addBindValue(userId);
        if (query.exec() && query.next()) {
            res["id"] = query.value("id").toInt();
            res["username"] = query.value("username").toString();
            res["realName"] = query.value("realName").toString();
            res["class"] = query.value("class").toString();
            res["major"] = query.value("major").toString();
            res["role"] = query.value("role").toString();
        }
        return res;
}

bool DBHelper::updateStudentBaseInfoById(int userId, const QString &realName, const QString &className, const QString &major)
{
    QString sql = "UPDATE user SET realName=?, class=?, major=? WHERE id=?";
        QSqlQuery query;
        query.prepare(sql);
        query.addBindValue(realName);
        query.addBindValue(className);
        query.addBindValue(major);
        query.addBindValue(userId);
        return query.exec();
}



