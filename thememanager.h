#ifndef THEMEMANAGER_H
#define THEMEMANAGER_H

#include <QObject>

class ThemeManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool darkMode READ darkMode NOTIFY themeChange)
public:
    static ThemeManager& getInstance();
    bool darkMode() const;
    Q_INVOKABLE void toggleTheme();

signals:
    void themeChange();

private:
    ThemeManager() = default;
    bool m_dark = false;
};

#endif // THEMEMANAGER_H
