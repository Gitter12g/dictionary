#include "hotkeymanager.h"
#include <QCoreApplication>
#include <QVariant>
#include <QDebug>

#ifdef Q_OS_WIN
#include <windows.h>
#endif

static const int HOTKEY_ID = 0x42;

HotkeyManager::HotkeyManager(QObject *parent)
    : QObject(parent)
    , m_id(HOTKEY_ID)
    , m_modifiers(0)
    , m_key(0)
    , m_registered(false)
{
    QCoreApplication::instance()->installNativeEventFilter(this);
}

void HotkeyManager::registerHotkey(int modifiers, int key)
{
    if (m_registered) {
        unregisterHotkey();
    }

    m_modifiers = modifiers;
    m_key = key;

#ifdef Q_OS_WIN
    UINT fsModifiers = 0;

    if (modifiers & 0x02000000) // Qt::ControlModifier
        fsModifiers |= MOD_CONTROL;
    if (modifiers & 0x04000000) // Qt::ShiftModifier
        fsModifiers |= MOD_SHIFT;
    if (modifiers & 0x08000000) // Qt::AltModifier
        fsModifiers |= MOD_ALT;
    if (modifiers & 0x10000000) // Qt::MetaModifier
        fsModifiers |= MOD_WIN;

    HWND hwnd = reinterpret_cast<HWND>(QCoreApplication::instance()->property("hwnd").value<qintptr>());
    if (!hwnd) {
        hwnd = GetActiveWindow();
    }

    BOOL ok = ::RegisterHotKey(hwnd, m_id, fsModifiers, key);
    if (ok) {
        m_registered = true;
        qDebug() << "Hotkey registered successfully";
    } else {
        qWarning() << "Failed to register hotkey:" << GetLastError();
    }
#else
    m_registered = true;
    Q_UNUSED(m_id);
#endif
}

void HotkeyManager::unregisterHotkey()
{
    if (!m_registered) return;

#ifdef Q_OS_WIN
    HWND hwnd = reinterpret_cast<HWND>(QCoreApplication::instance()->property("hwnd").value<qintptr>());
    if (!hwnd) {
        hwnd = GetActiveWindow();
    }
    ::UnregisterHotKey(hwnd, m_id);
#endif

    m_registered = false;
}

void HotkeyManager::reregisterHotkey()
{
    if (m_registered) {
        int mods = m_modifiers;
        int key = m_key;
        unregisterHotkey();
        registerHotkey(mods, key);
    }
}

#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
bool HotkeyManager::nativeEventFilter(const QByteArray &eventType, void *message, qintptr *result)
#else
bool HotkeyManager::nativeEventFilter(const QByteArray &eventType, void *message, long *result)
#endif
{
    Q_UNUSED(eventType)
    Q_UNUSED(result)

#ifdef Q_OS_WIN
    MSG *msg = static_cast<MSG *>(message);
    if (msg->message == WM_HOTKEY && msg->wParam == m_id) {
        emit activated();
        return true;
    }
#else
    Q_UNUSED(message)
#endif

    return false;
}
