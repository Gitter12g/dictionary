#pragma once

#include <QObject>
#include <QSettings>

class SettingsManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QString apiKey READ apiKey WRITE setApiKey NOTIFY apiKeyChanged)
    Q_PROPERTY(QString modelName READ modelName WRITE setModelName NOTIFY modelNameChanged)
    Q_PROPERTY(int hotkeyModifiers READ hotkeyModifiers WRITE setHotkeyModifiers NOTIFY hotkeyModifiersChanged)
    Q_PROPERTY(int hotkeyKey READ hotkeyKey WRITE setHotkeyKey NOTIFY hotkeyKeyChanged)
    Q_PROPERTY(int themeMode READ themeMode WRITE setThemeMode NOTIFY themeModeChanged)
    Q_PROPERTY(bool autoStart READ autoStart WRITE setAutoStart NOTIFY autoStartChanged)

public:
    explicit SettingsManager(QObject *parent = nullptr);

    static SettingsManager *instance();

    QString apiKey() const;
    void setApiKey(const QString &key);

    QString modelName() const;
    void setModelName(const QString &name);

    int hotkeyModifiers() const;
    void setHotkeyModifiers(int mods);

    int hotkeyKey() const;
    void setHotkeyKey(int key);

    int themeMode() const;
    void setThemeMode(int mode);

    bool autoStart() const;
    void setAutoStart(bool enable);

    Q_INVOKABLE void save();

signals:
    void apiKeyChanged();
    void modelNameChanged();
    void hotkeyModifiersChanged();
    void hotkeyKeyChanged();
    void themeModeChanged();
    void autoStartChanged();

private:
    QSettings m_settings;
    QString m_apiKey;
    QString m_modelName;
    int m_hotkeyModifiers;
    int m_hotkeyKey;
    int m_themeMode;
    bool m_autoStart;

    void updateAutoStartRegistry(bool enable);
};
