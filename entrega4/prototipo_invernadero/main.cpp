// main.cpp — arranque del prototipo navegable (entrega 4)
// No hay lógica de negocio en C++: solo se carga main.qml y se guarda el
// registro de la sesión de evaluación (Tema 9: «la aplicación Qt guarda en un
// fichero cada acción del usuario y cada alarma con marca de tiempo»).
//
// Uso:  InvernaderoProto            → panel de la caseta (1024 × 600)
//       InvernaderoProto --oficina  → ordenador de la oficina (1920 × 1080)
// El registro se guarda en registro_sesion_AAAAMMDD_hhmmss.csv junto al ejecutable.

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QTextStream>
#include <cstdio>

static QFile *ficheroRegistro = nullptr;

static void manejador(QtMsgType tipo, const QMessageLogContext &, const QString &msg)
{
    // Las líneas que empiezan por "EVT;" las genera Datos.registrar() en QML
    if (ficheroRegistro && msg.startsWith(QStringLiteral("EVT;"))) {
        QTextStream s(ficheroRegistro);
        s << msg.mid(4) << '\n';
        s.flush();
    }
    if (tipo != QtDebugMsg || !msg.startsWith(QStringLiteral("EVT;")))
        fprintf(stderr, "%s\n", qPrintable(msg));
}

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    const QString nombre = QDir(QCoreApplication::applicationDirPath()).filePath(
        QStringLiteral("registro_sesion_%1.csv").arg(QDateTime::currentDateTime().toString(QStringLiteral("yyyyMMdd_hhmmss"))));
    ficheroRegistro = new QFile(nombre);
    if (ficheroRegistro->open(QIODevice::WriteOnly | QIODevice::Text)) {
        QTextStream(ficheroRegistro) << "instante;hora_simulada;rol;tipo;detalle\n";
        qInstallMessageHandler(manejador);
    } else {
        delete ficheroRegistro;
        ficheroRegistro = nullptr;
    }

    QQmlApplicationEngine engine;
    const QUrl url(QStringLiteral("qrc:/main.qml"));
    QObject::connect(
        &engine, &QQmlApplicationEngine::objectCreated, &app,
        [url](QObject *obj, const QUrl &objUrl) {
            if (!obj && url == objUrl)
                QCoreApplication::exit(-1);
        },
        Qt::QueuedConnection);
    engine.load(url);

    return QGuiApplication::exec();
}
