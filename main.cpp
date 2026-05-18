#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QSystemTrayIcon>
#include <QMenu>
#include <QAction>
#include <QQuickWindow>
#include <QTimer>
#include <QIcon>

#include "settingsmanager.h"
#include "translator.h"
#include "hotkeymanager.h"
#include "desktoppanel.h"

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);
    app.setApplicationName("dict");
    app.setOrganizationName("dict");
    app.setQuitOnLastWindowClosed(false);

    app.setWindowIcon(QIcon(":/assets/icon.png"));

    SettingsManager settings;
    Translator translator;
    HotkeyManager hotkey;
    DesktopPanel panel;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("settingsManager", &settings);
    engine.rootContext()->setContextProperty("translator", &translator);
    engine.rootContext()->setContextProperty("hotkeyManager", &hotkey);
    engine.rootContext()->setContextProperty("desktopPanel", &panel);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.loadFromModule("dict", "Main");

    if (engine.rootObjects().isEmpty()) {
        return -1;
    }

    QObject *rootObj = engine.rootObjects().first();
    QQuickWindow *mainWin = qobject_cast<QQuickWindow *>(rootObj);

    app.setProperty("hwnd", QVariant::fromValue(static_cast<qintptr>(mainWin->winId())));

    auto registerCurrentHotkey = [&]() {
        hotkey.registerHotkey(settings.hotkeyModifiers(), settings.hotkeyKey());
    };

    QTimer::singleShot(300, &app, registerCurrentHotkey);

    QSystemTrayIcon *tray = new QSystemTrayIcon(&app);
    tray->setIcon(QIcon(":/assets/icon.png"));
    tray->setToolTip("Dictionary");

    QMenu *trayMenu = new QMenu();
    QAction *showMain = trayMenu->addAction("Show Main Window");
    QAction *toggleWidget = trayMenu->addAction("Toggle Desktop Widget");
    trayMenu->addSeparator();
    QAction *settingsAction = trayMenu->addAction("Settings");
    trayMenu->addSeparator();
    QAction *quitAction = trayMenu->addAction("Quit");

    tray->setContextMenu(trayMenu);
    tray->show();

    QObject::connect(tray, &QSystemTrayIcon::activated,
        [mainWin](QSystemTrayIcon::ActivationReason reason) {
            if (reason == QSystemTrayIcon::DoubleClick) {
                if (mainWin) {
                    mainWin->show();
                    mainWin->raise();
                    mainWin->requestActivate();
                }
            }
        });

    QObject::connect(showMain, &QAction::triggered, [mainWin]() {
        if (mainWin) {
            mainWin->show();
            mainWin->raise();
            mainWin->requestActivate();
        }
    });

    QObject::connect(toggleWidget, &QAction::triggered, [&panel]() {
        panel.toggle();
    });

    QObject::connect(settingsAction, &QAction::triggered, [mainWin]() {
        if (mainWin) {
            QMetaObject::invokeMethod(mainWin, "showSettings");
        }
    });

    QObject::connect(quitAction, &QAction::triggered, &app, &QCoreApplication::quit);

    QObject::connect(&hotkey, &HotkeyManager::activated, [mainWin]() {
        if (!mainWin) return;
        if (mainWin->isVisible()) {
            mainWin->hide();
        } else {
            mainWin->show();
            mainWin->raise();
            mainWin->requestActivate();
        }
    });

    QObject::connect(&settings, &SettingsManager::hotkeyModifiersChanged, &app, registerCurrentHotkey);
    QObject::connect(&settings, &SettingsManager::hotkeyKeyChanged, &app, registerCurrentHotkey);

    return QCoreApplication::exec();
}
