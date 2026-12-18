// RiegosHoy.qml — contenedor «Riegos de hoy» (entrega 3)
// Un riego no se da por hecho si falla: queda «No ejecutado» (RF-27) y se
// puede recuperar con «Regar ahora» cuando cesa la causa. Escenario E6.
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"
import "../componentes"

Item {
    id: raiz
    property int n: 1
    property string nombre: "RiegosHoy"
    readonly property var i: Datos.inv[n - 1]
    property string titulo: i ? "Riegos de hoy · " + i.nombre : ""
    property string sectorElegido: ""
    readonly property bool averia: Datos.inv.length ? Datos.bombaAveriada(n) : false

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Estilo.margen
        spacing: Estilo.separacion

        Text {
            Layout.fillWidth: true
            visible: raiz.averia
            text: "La bomba " + raiz.n + " está averiada: los riegos programados están suspendidos hasta que se repare."
            font.pixelSize: Estilo.fuenteBase; font.bold: true; color: Estilo.criticaTexto; font.family: Estilo.fuente
            wrapMode: Text.WordWrap
        }

        ListView {
            id: lista
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            model: Datos.riegos[raiz.n - 1]
            delegate: Rectangle {
                readonly property bool fallido: modelData.estado.indexOf("No ejecutado") === 0
                readonly property bool suspendido: modelData.estado.indexOf("Suspendido") === 0
                width: lista.width
                height: Estilo.panel ? 66 : 54
                radius: Estilo.radio
                color: fallido ? Estilo.criticaFondo : (suspendido ? Estilo.avisoFondo : Estilo.superficie)
                border.color: fallido ? Estilo.critica : (suspendido ? Estilo.aviso : Estilo.borde)
                border.width: fallido || suspendido ? 2 : 1
                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14
                    spacing: 16
                    Text { text: modelData.hora; font.pixelSize: Estilo.fuenteGrande; font.bold: true; color: Estilo.texto; font.family: Estilo.fuente }
                    Text { text: "Sector " + modelData.sector + " · " + modelData.duracion + " min"; font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente; Layout.preferredWidth: 220 }
                    IconoEstado { visible: fallido || suspendido; nivel: fallido ? "critica" : "aviso" }
                    Text { Layout.fillWidth: true; text: modelData.estado; font.pixelSize: Estilo.fuenteBase; font.bold: fallido || suspendido; color: fallido ? Estilo.criticaTexto : Estilo.texto; font.family: Estilo.fuente; elide: Text.ElideRight }
                }
            }
        }

        // Regar ahora: elegir sector y duración (botones grandes, sin teclado)
        Panel {
            Layout.fillWidth: true
            titulo: "Regar ahora (manual)"
            implicitHeight: filaRegar.implicitHeight + 50
            RowLayout {
                id: filaRegar
                width: parent.width
                spacing: Estilo.separacion
                Text { text: "Sector:"; font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente }
                Repeater {
                    model: ["A", "B", "C"]
                    delegate: Boton {
                        texto: modelData
                        marcado: raiz.sectorElegido === modelData
                        Layout.preferredWidth: Estilo.panel ? 80 : 70
                        onPulsado: raiz.sectorElegido = modelData
                    }
                }
                Item { Layout.fillWidth: true }
                Text { text: "Duración:"; font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente }
                Repeater {
                    model: [10, 15, 20]
                    delegate: Boton {
                        texto: modelData + " min"
                        Layout.preferredWidth: Estilo.panel ? 110 : 100
                        habilitado: raiz.sectorElegido !== "" && !raiz.averia
                        motivo: raiz.averia ? "Bomba averiada" : "Elige sector"
                        onPulsado: {
                            var s = raiz.sectorElegido, m = modelData
                            Nav.pedirConfirmacion("¿Regar el sector " + s + " durante " + m + " min?",
                                                  "El riego se hace en manual y queda en el histórico de actuaciones.", "Regar " + m + " min",
                                                  function () { Datos.regarAhora(raiz.n, s, m); raiz.sectorElegido = "" }, false)
                        }
                    }
                }
            }
        }
    }
}
