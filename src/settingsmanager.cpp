#include "settingsmanager.h"
#include <QCoreApplication>
#include <QDir>

SettingsManager *s_instance = nullptr;

SettingsManager::SettingsManager(QObject *parent)
    : QObject(parent)
    , m_settings("dict", "dict")
{
    m_apiKey = m_settings.value("apiKey", "").toString();
    m_modelName = m_settings.value("modelName", "deepseek-chat").toString();
    m_hotkeyModifiers = m_settings.value("hotkeyModifiers", 2).toInt(); // Ctrl
    m_hotkeyKey = m_settings.value("hotkeyKey", 0x46).toInt();          // F key
    m_themeMode = m_settings.value("themeMode", 0).toInt();             // Light default
    m_autoStart = m_settings.value("autoStart", false).toBool();
    s_instance = this;
}

SettingsManager *SettingsManager::instance()
{
    return s_instance;
}

QString SettingsManager::apiKey() const { return m_apiKey; }

void SettingsManager::setApiKey(const QString &key)
{
    if (m_apiKey != key) {
        m_apiKey = key;
        emit apiKeyChanged();
    }
}

QString SettingsManager::modelName() const { return m_modelName; }

void SettingsManager::setModelName(const QString &name)
{
    if (m_modelName != name) {
        m_modelName = name;
        emit modelNameChanged();
    }
}

int SettingsManager::hotkeyModifiers() const { return m_hotkeyModifiers; }

void SettingsManager::setHotkeyModifiers(int mods)
{
    if (m_hotkeyModifiers != mods) {
        m_hotkeyModifiers = mods;
        emit hotkeyModifiersChanged();
    }
}

int SettingsManager::hotkeyKey() const { return m_hotkeyKey; }

void SettingsManager::setHotkeyKey(int key)
{
    if (m_hotkeyKey != key) {
        m_hotkeyKey = key;
        emit hotkeyKeyChanged();
    }
}

int SettingsManager::themeMode() const { return m_themeMode; }

void SettingsManager::setThemeMode(int mode)
{
    if (m_themeMode != mode) {
        m_themeMode = mode;
        emit themeModeChanged();
    }
}

bool SettingsManager::autoStart() const { return m_autoStart; }

void SettingsManager::setAutoStart(bool enable)
{
    if (m_autoStart != enable) {
        m_autoStart = enable;
        emit autoStartChanged();
        updateAutoStartRegistry(enable);
    }
}

void SettingsManager::updateAutoStartRegistry(bool enable)
{
#ifdef Q_OS_WIN
    QString appPath = QDir::toNativeSeparators(QCoreApplication::applicationFilePath());
    QSettings reg("HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Run",
                  QSettings::NativeFormat);
    if (enable) {
        reg.setValue("dict", appPath);
    } else {
        reg.remove("dict");
    }
    reg.sync();
#endif
}

void SettingsManager::save()
{
    m_settings.setValue("apiKey", m_apiKey);
    m_settings.setValue("modelName", m_modelName);
    m_settings.setValue("hotkeyModifiers", m_hotkeyModifiers);
    m_settings.setValue("hotkeyKey", m_hotkeyKey);
    m_settings.setValue("themeMode", m_themeMode);
    m_settings.setValue("autoStart", m_autoStart);
    m_settings.sync();
    updateAutoStartRegistry(m_autoStart);
}
