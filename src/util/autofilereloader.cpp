#include "util/autofilereloader.h"

#include <QDebug>
#include <QFileInfo>
#include <QString>

#include "moc_autofilereloader.cpp"
#include "util/runtimeloggingcategory.h"

AutoFileReloader::~AutoFileReloader() = default;

AutoFileReloader::AutoFileReloader(const RuntimeLoggingCategory& loggingCategory)
        : m_loggingCategory(loggingCategory) {
    connect(&m_fileWatcher,
            &QFileSystemWatcher::fileChanged,
            this,
            &AutoFileReloader::slotFileChanged);
#ifdef Q_OS_ANDROID
    m_pollTimer.setInterval(500);
    connect(&m_pollTimer, &QTimer::timeout, this, &AutoFileReloader::pollFiles);
    m_pollTimer.start();
#endif
}

void AutoFileReloader::slotFileChanged(const QString& changedFile) {
    qCDebug(m_loggingCategory) << "File" << changedFile << "has been changed.";
    if (m_pathTriggeringReload.remove(changedFile)) {
        m_fileWatcher.removePath(changedFile);
#ifdef Q_OS_ANDROID
        m_fileStates.remove(changedFile);
#endif
        emit fileChanged(changedFile);
    }
}

#ifdef Q_OS_ANDROID
AutoFileReloader::FileState AutoFileReloader::fileState(const QString& path) {
    const QFileInfo fileInfo(path);
    return {fileInfo.size(), fileInfo.lastModified().toMSecsSinceEpoch(), fileInfo.exists()};
}

void AutoFileReloader::pollFiles() {
    if (m_pathTriggeringReload.isEmpty()) {
        return;
    }
    const auto paths = m_pathTriggeringReload.values();
    for (const QString& path : paths) {
        const FileState state = fileState(path);
        auto it = m_fileStates.find(path);
        if (it == m_fileStates.end()) {
            m_fileStates.insert(path, state);
        } else if (it->size != state.size ||
                it->lastModified != state.lastModified ||
                it->exists != state.exists) {
            slotFileChanged(path);
        }
    }
}
#endif
