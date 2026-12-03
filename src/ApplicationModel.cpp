#include "ApplicationModel.h"
#include <QDirIterator>
#include <QFileInfo>
#include <QProcess>
#include <QSettings>
#include <QStandardPaths>
#include <QCollator>
#include <QLocale>
#include <QSet>
#include <algorithm>

namespace {
QString localizedName(const QSettings &s) {
    const QString locale=QLocale::system().name();
    const QString lang=locale.section(QLatin1Char('_'),0,0);
    QString value=s.value(QStringLiteral("Name[")+locale+QLatin1Char(']')).toString();
    if(!value.isEmpty()) return value;
    value=s.value(QStringLiteral("Name[")+lang+QLatin1Char(']')).toString();
    return value.isEmpty()?s.value(QStringLiteral("Name")).toString():value;
}
bool executableAvailable(const QString &program) {
    if(program.isEmpty()) return true;
    if(program.contains(QLatin1Char('/'))) return QFileInfo(program).isExecutable();
    return !QStandardPaths::findExecutable(program).isEmpty();
}
bool isGameEntry(const QStringList &categories) {
    return categories.contains(QStringLiteral("Game"), Qt::CaseInsensitive);
}
}

ApplicationModel::ApplicationModel(QObject *parent):QAbstractListModel(parent) {
    discoverApplications();
    rebuildVisibleApplications();
}
int ApplicationModel::rowCount(const QModelIndex &parent) const {
    return parent.isValid()?0:m_visibleIndices.size();
}
QVariant ApplicationModel::data(const QModelIndex &index,int role) const {
    if(!index.isValid()||index.row()<0||index.row()>=m_visibleIndices.size()) return {};
    const auto &a=m_applications.at(m_visibleIndices.at(index.row()));
    switch(role) {
    case NameRole:return a.name;
    case IconNameRole:return a.iconName;
    case DesktopFileRole:return a.desktopFile;
    case IsGameRole:return a.isGame;
    default:return {};
    }
}
QHash<int,QByteArray> ApplicationModel::roleNames() const {
    return {{NameRole,"name"},{IconNameRole,"iconName"},{DesktopFileRole,"desktopFile"},{IsGameRole,"isGame"}};
}
int ApplicationModel::count() const { return m_visibleIndices.size(); }
int ApplicationModel::filterMode() const { return m_filterMode; }
QString ApplicationModel::nameAt(int row) const {
    return row<0||row>=m_visibleIndices.size()?QStringLiteral("Sin programas"):m_applications.at(m_visibleIndices.at(row)).name;
}
bool ApplicationModel::launch(int row) {
    if(row<0||row>=m_visibleIndices.size()) return false;
    const QString gio=QStandardPaths::findExecutable(QStringLiteral("gio"));
    if(gio.isEmpty()){qWarning()<<"No se encontró gio para lanzar aplicaciones .desktop.";return false;}
    const QString desktopFile=m_applications.at(m_visibleIndices.at(row)).desktopFile;
    const bool started=QProcess::startDetached(gio,{QStringLiteral("launch"),desktopFile});
    if(!started) qWarning()<<"No se pudo iniciar:"<<desktopFile;
    return started;
}
void ApplicationModel::setFilterMode(int mode) {
    if(mode<All||mode>Games||mode==m_filterMode) return;
    m_filterMode=mode;
    rebuildVisibleApplications();
    emit filterModeChanged();
}
void ApplicationModel::rebuildVisibleApplications() {
    beginResetModel();
    m_visibleIndices.clear();
    for(int i=0;i<m_applications.size();++i) {
        const bool game=m_applications.at(i).isGame;
        if(m_filterMode==All||(m_filterMode==Games&&game)||(m_filterMode==Applications&&!game))
            m_visibleIndices.push_back(i);
    }
    endResetModel();
    emit countChanged();
}
void ApplicationModel::discoverApplications() {
    const auto dirs=QStandardPaths::standardLocations(QStandardPaths::ApplicationsLocation);
    QSet<QString> seen;
    for(const QString &dir:dirs) {
        QDirIterator it(dir,QStringList{QStringLiteral("*.desktop")},QDir::Files,QDirIterator::Subdirectories);
        while(it.hasNext()) {
            const QString path=it.next();
            const QString id=QFileInfo(path).fileName();
            if(seen.contains(id)) continue;
            seen.insert(id);
            QSettings entry(path,QSettings::IniFormat);
            entry.beginGroup(QStringLiteral("Desktop Entry"));
            if(entry.value(QStringLiteral("Type")).toString()!=QStringLiteral("Application")
               ||entry.value(QStringLiteral("Hidden"),false).toBool()
               ||entry.value(QStringLiteral("NoDisplay"),false).toBool()){entry.endGroup();continue;}
            const QString name=localizedName(entry);
            if(name.isEmpty()||!executableAvailable(entry.value(QStringLiteral("TryExec")).toString())){entry.endGroup();continue;}
            QString icon=entry.value(QStringLiteral("Icon")).toString();
            if(icon.isEmpty()) icon=QStringLiteral("application-x-executable");
            const QStringList categories=entry.value(QStringLiteral("Categories")).toString()
                .split(QLatin1Char(';'),Qt::SkipEmptyParts);
            entry.endGroup();
            m_applications.push_back({name,icon,QFileInfo(path).absoluteFilePath(),isGameEntry(categories)});
        }
    }
    QCollator collator;
    collator.setCaseSensitivity(Qt::CaseInsensitive);
    std::sort(m_applications.begin(),m_applications.end(),[&](const auto&a,const auto&b){
        return collator.compare(a.name,b.name)<0;
    });
    qInfo()<<"Switch Linux: aplicaciones gráficas detectadas:"<<m_applications.size();
}
