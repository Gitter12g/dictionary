#pragma once

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>

class Translator : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool busy READ isBusy NOTIFY busyChanged)

public:
    explicit Translator(QObject *parent = nullptr);

    Q_INVOKABLE void translate(const QString &text);
    bool isBusy() const;

signals:
    void translationResult(const QString &original, const QString &translated, bool success, const QString &error);
    void busyChanged();

private:
    QNetworkAccessManager *m_nam;
    bool m_busy;

    void setBusy(bool busy);
    bool isSingleWord(const QString &text) const;
};
