#include "thememanager.h"

ThemeManager& ThemeManager::getInstance()
{
    static ThemeManager obj;
    return obj;
}

bool ThemeManager::darkMode() const
{
    return m_dark;
}

void ThemeManager::toggleTheme()
{
    m_dark = !m_dark;
    emit themeChange();
}
