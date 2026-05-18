#include "translator.h"
#include "settingsmanager.h"
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QNetworkRequest>
#include <QUrl>
#include <QRegularExpression>

Translator::Translator(QObject *parent)
    : QObject(parent)
    , m_nam(new QNetworkAccessManager(this))
    , m_busy(false)
{
}

bool Translator::isBusy() const { return m_busy; }

void Translator::setBusy(bool busy)
{
    if (m_busy != busy) {
        m_busy = busy;
        emit busyChanged();
    }
}

bool Translator::isSingleWord(const QString &text) const
{
    QString trimmed = text.trimmed();
    if (trimmed.isEmpty()) return false;
    if (trimmed.contains(QRegularExpression("\\s"))) return false;
    if (trimmed.length() > 45) return false;
    return true;
}

void Translator::translate(const QString &text)
{
    auto *settings = SettingsManager::instance();
    if (!settings || settings->apiKey().isEmpty()) {
        emit translationResult(text, QString(), false, "Please configure DeepSeek API key in settings.");
        return;
    }

    setBusy(true);

    QNetworkRequest request(QUrl("https://api.deepseek.com/chat/completions"));
    request.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");
    request.setRawHeader("Authorization", ("Bearer " + settings->apiKey()).toUtf8());

    QString systemPrompt;
    if (isSingleWord(text)) {
        systemPrompt =
            "You are a Chinese-English dictionary. Output ONLY:\n"
            "UK: /xxx/   US: /xxx/\n"
            "1. [pos] definition in Chinese\n"
            "2. [pos] definition in Chinese\n"
            "Examples:\n"
            "- English → Chinese\n"
            "- English → Chinese\n"
            "All definitions must be in Chinese.";
    } else {
        systemPrompt =
            "Translate English to Simplified Chinese. Output only the translation, nothing else.";
    }

    QString model = settings->modelName().isEmpty() ? "deepseek-chat" : settings->modelName();

    QJsonObject sysMsg;
    sysMsg["role"] = "system";
    sysMsg["content"] = systemPrompt;

    QJsonObject userMsg;
    userMsg["role"] = "user";
    userMsg["content"] = text;

    QJsonArray messages;
    messages.append(sysMsg);
    messages.append(userMsg);

    QJsonObject body;
    body["model"] = model;
    body["messages"] = messages;
    body["temperature"] = 0.1;
    body["max_tokens"] = 1024;
    body["stream"] = false;

    QNetworkReply *reply = m_nam->post(request, QJsonDocument(body).toJson());

    connect(reply, &QNetworkReply::finished, this, [this, reply, text]() {
        reply->deleteLater();
        setBusy(false);

        if (reply->error() != QNetworkReply::NoError) {
            QByteArray responseData = reply->readAll();
            QString errorMsg;

            QJsonDocument doc = QJsonDocument::fromJson(responseData);
            if (doc.isObject() && doc.object().contains("error")) {
                QJsonObject errObj = doc.object()["error"].toObject();
                errorMsg = errObj["message"].toString();
            }
            if (errorMsg.isEmpty()) {
                errorMsg = reply->errorString();
            }

            emit translationResult(text, QString(), false, errorMsg);
            return;
        }

        QByteArray responseData = reply->readAll();
        QJsonDocument doc = QJsonDocument::fromJson(responseData);
        QJsonObject obj = doc.object();

        QJsonArray choices = obj["choices"].toArray();
        if (choices.isEmpty()) {
            emit translationResult(text, QString(), false, "No translation returned.");
            return;
        }

        QJsonObject choice = choices[0].toObject();
        QJsonObject msg = choice["message"].toObject();
        QString translated = msg["content"].toString().trimmed();

        emit translationResult(text, translated, true, QString());
    });
}
