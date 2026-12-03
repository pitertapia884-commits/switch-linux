#pragma once
#include <QQuickImageProvider>
class AppIconProvider final:public QQuickImageProvider {
public:
    AppIconProvider();
    QPixmap requestPixmap(const QString &id,QSize *size,const QSize &requestedSize) override;
};
