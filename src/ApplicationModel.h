#pragma once
#include <QAbstractListModel>
#include <QString>
#include <QVector>

struct DesktopApplication {
    QString name;
    QString iconName;
    QString desktopFile;
    bool isGame = false;
};

class ApplicationModel final : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(int count READ count NOTIFY countChanged)
    Q_PROPERTY(int filterMode READ filterMode NOTIFY filterModeChanged)
public:
    enum Role { NameRole = Qt::UserRole + 1, IconNameRole, DesktopFileRole, IsGameRole };
    Q_ENUM(Role)
    enum FilterMode { All = 0, Applications = 1, Games = 2 };
    Q_ENUM(FilterMode)

    explicit ApplicationModel(QObject *parent = nullptr);
    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;
    int count() const;
    int filterMode() const;
    Q_INVOKABLE QString nameAt(int row) const;
    Q_INVOKABLE bool launch(int row);
    Q_INVOKABLE void setFilterMode(int mode);
signals:
    void countChanged();
    void filterModeChanged();
private:
    void discoverApplications();
    void rebuildVisibleApplications();
    QVector<DesktopApplication> m_applications;
    QVector<int> m_visibleIndices;
    int m_filterMode = All;
};
