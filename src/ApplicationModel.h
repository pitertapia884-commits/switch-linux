#pragma once
#include <QAbstractListModel>
#include <QString>
#include <QVector>
struct DesktopApplication { QString name; QString iconName; QString desktopFile; };
class ApplicationModel final : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(int count READ count NOTIFY countChanged)
public:
    enum Role { NameRole = Qt::UserRole + 1, IconNameRole, DesktopFileRole };
    Q_ENUM(Role)
    explicit ApplicationModel(QObject *parent = nullptr);
    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;
    int count() const;
    Q_INVOKABLE QString nameAt(int row) const;
    Q_INVOKABLE bool launch(int row);
signals:
    void countChanged();
private:
    void discoverApplications();
    QVector<DesktopApplication> m_applications;
};
