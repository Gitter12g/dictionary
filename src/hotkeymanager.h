#pragma once

#include <QObject>
#include <QAbstractNativeEventFilter>

class HotkeyManager : public QObject, public QAbstractNativeEventFilter
{
    Q_OBJECT

public:
    explicit HotkeyManager(QObject *parent = nullptr);

    Q_INVOKABLE void registerHotkey(int modifiers, int key);
    Q_INVOKABLE void unregisterHotkey();
    Q_INVOKABLE void reregisterHotkey();

#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
    bool nativeEventFilter(const QByteArray &eventType, void *message, qintptr *result) override;
#else
    bool nativeEventFilter(const QByteArray &eventType, void *message, long *result) override;
#endif

signals:
    void activated();

private:
    int m_id;
    int m_modifiers;
    int m_key;
    bool m_registered;
};
