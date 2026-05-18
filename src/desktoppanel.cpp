#include "desktoppanel.h"

DesktopPanel::DesktopPanel(QObject *parent)
    : QObject(parent)
    , m_visible(false)
{
}

bool DesktopPanel::isVisible() const { return m_visible; }

void DesktopPanel::toggle()
{
    if (m_visible)
        hidePanel();
    else
        showPanel();
}

void DesktopPanel::showPanel()
{
    if (m_visible) return;
    m_visible = true;
    emit showRequested();
    emit visibleChanged();
}

void DesktopPanel::hidePanel()
{
    if (!m_visible) return;
    m_visible = false;
    emit hideRequested();
    emit visibleChanged();
}
