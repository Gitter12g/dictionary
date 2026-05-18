#pragma once

#include <QObject>

class DesktopPanel : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool visible READ isVisible NOTIFY visibleChanged)

public:
    explicit DesktopPanel(QObject *parent = nullptr);

    Q_INVOKABLE void toggle();
    Q_INVOKABLE void showPanel();
    Q_INVOKABLE void hidePanel();
    bool isVisible() const;

signals:
    void showRequested();
    void hideRequested();
    void visibleChanged();

private:
    bool m_visible;
};
