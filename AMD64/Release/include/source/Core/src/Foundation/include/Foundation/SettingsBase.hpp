#pragma once

#include <QString>

namespace GeoPlatform {

class SettingsBase {
public:
    virtual ~SettingsBase() = default;

    // Returns the current absolute configuration root, or an empty string if unavailable.
    static QString configRoot();

    // Resolves the file or directory lexically. Absolute paths and parent components
    // are invalid. Returns an empty string if the path is invalid or the root is unavailable.
    QString configPath() const;

protected:
    explicit SettingsBase(QString relativePath = {});

    // Override when the relative path cannot be declared at construction.
    virtual QString relativePath() const;

private:
    QString m_relativePath;
};

} // namespace GeoPlatform
