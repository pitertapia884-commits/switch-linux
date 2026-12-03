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
}
ApplicationModel::ApplicationModel(QObject *parent):QAbstractListModel(parent){discoverApplications();}
int ApplicationModel::rowCount(const QModelIndex &parent) const{return parent.isValid()?0:m_applications.size();}
QVariant ApplicationModel::data(const QModelIndex &index,int role) const {
    if(!index.isValid()||index.row()<0||index.row()>=m_applications.size()) return {};
    const auto &a=m_applications.at(index.row());
    switch(role){case NameRole:return a.name;case IconNameRole:return a.iconName;case DesktopFileRole:return a.desktopFile;default:return {};}
}
QHash<int,QByteArray> ApplicationModel::roleNames() const {
    return {{NameRole,"name"},{IconNameRole,"iconName"},{DesktopFileRole,"desktopFile"}};
}
int ApplicationModel::count() const{return m_applications.size();}
QString ApplicationModel::nameAt(int row) const {
    return row<0||row>=m_applications.size()?QStringLiteral("Sin programas"):m_applications.at(row).name;
}
bool ApplicationModel::launch(int row) {
    if(row<0||row>=m_applications.size()) return false;
    const QString gio=QStandardPaths::findExecutable(QStringLiteral("gio"));
    if(gio.isEmpty()){qWarning()<<"No se encontró gio para lanzar aplicaciones .desktop.";return false;}
    const bool started=QProcess::startDetached(gio,{QStringLiteral("launch"),m_applications.at(row).desktopFile});
    if(!started) qWarning()<<"No se pudo iniciar:"<<m_applications.at(row).desktopFile;
    return started;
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
            entry.endGroup();
            m_applications.push_back({name,icon,QFileInfo(path).absoluteFilePath()});
        }
    }
    QCollator collator; collator.setCaseSensitivity(Qt::CaseInsensitive);
    std::sort(m_applications.begin(),m_applications.end(),[&](const auto&a,const auto&b){return collator.compare(a.name,b.name)<0;});
    emit countChanged();
    qInfo()<<"Switch Linux: aplicaciones gráficas detectadas:"<<m_applications.size();
}
