#include <QApplication>
#include <QDir>
#include <QFileInfo>
#include <QIcon>
#include <QStandardPaths>

#include "ui/MainWindow.h"

namespace {

// Clauzele instalate stau în share/MagiContract/templates, față de folderul executabilului (bin/).
// Dacă nu există, pornim din folderul templates/ al proiectului, cum se face la rularea din build.
QString templatesFolder()
{
    const QString installed = QCoreApplication::applicationDirPath()
                              + QStringLiteral("/../share/MagiContract/templates");
    if (QFileInfo(installed).isDir()) {
        return QDir::cleanPath(installed);
    }
    return QStringLiteral(MAGIC_TEMPLATES_DIR);
}

#ifdef MAGIC_HAS_ICON
// Pictograma se citește ca fișier din share/MagiContract/icons (după instalare), sau din
// resources/icons (la rularea din build). Nu folosim resursele Qt, fiindcă la noi nu se înregistrau.
QString iconFile(const QString &name)
{
    const QString installed = QCoreApplication::applicationDirPath()
                              + QStringLiteral("/../share/MagiContract/icons/") + name;
    if (QFileInfo::exists(installed)) {
        return QDir::cleanPath(installed);
    }
    return QStringLiteral(MAGIC_ICONS_DIR) + QStringLiteral("/") + name;
}
#endif

} // namespace

int main(int argc, char *argv[])
{
    // QApplication pornește sistemul de evenimente Qt (event loop).
    QApplication app(argc, argv);
    QApplication::setApplicationName(QStringLiteral("MagiContract"));
#ifdef MAGIC_HAS_ICON
    // Pictograma aplicației: varianta de 32 px pentru bara de activități, cea de 256 px în rest.
    QIcon icon;
    icon.addFile(iconFile(QStringLiteral("taskbar_icon_32.png")));
    icon.addFile(iconFile(QStringLiteral("magicontract.png")));
    app.setWindowIcon(icon);
#endif

    // Biblioteca de clauze: folderul instalat sau templates/ din proiect.
    // Folderul de date: setările, recentele și backup-urile. Pe Linux este ~/.local/share/MagiContract,
    // pe Windows %APPDATA%\MagiContract.
    const QString dataPath = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    MainWindow window(templatesFolder(), dataPath);
#ifdef MAGIC_HAS_ICON
    // Pictograma se pune și pe fereastra principală.
    window.setWindowIcon(icon);
#endif
    window.show();

    // exec() rulează bucla de evenimente până se închide fereastra.
    return app.exec();
}
