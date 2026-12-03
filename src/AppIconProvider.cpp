#include "AppIconProvider.h"
#include <QFileInfo>
#include <QIcon>
#include <QPainter>
#include <QColor>
AppIconProvider::AppIconProvider():QQuickImageProvider(QQuickImageProvider::Pixmap){}
QPixmap AppIconProvider::requestPixmap(const QString &id,QSize *size,const QSize &requestedSize) {
    const QSize target=requestedSize.isValid()?requestedSize:QSize(128,128);
    QIcon icon=QFileInfo::exists(id)?QIcon(id):QIcon::fromTheme(id);
    if(icon.isNull()) icon=QIcon::fromTheme(QStringLiteral("application-x-executable"));
    QPixmap pixmap=icon.pixmap(target);
    if(pixmap.isNull()) {
        pixmap=QPixmap(target); pixmap.fill(Qt::transparent);
        QPainter p(&pixmap); p.setRenderHint(QPainter::Antialiasing);
        p.setPen(QPen(QColor(QStringLiteral("#888888")),5));
        p.drawRoundedRect(pixmap.rect().adjusted(12,12,-12,-12),18,18);
        p.drawLine(target.width()/2,target.height()/4,target.width()/2,target.height()*3/4);
        p.drawLine(target.width()/4,target.height()/2,target.width()*3/4,target.height()/2);
    }
    if(size)*size=pixmap.size();
    return pixmap;
}
