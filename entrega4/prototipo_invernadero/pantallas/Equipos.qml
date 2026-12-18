// Equipos.qml — contenedor «Equipos del invernadero» (entrega 3)
// Estado y modo siempre juntos (RF-03), regla que gobierna cada equipo en
// automático (RF-32), tiempo en manual (RF-34) y próximo riego.
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"
import "../componentes"

Item {
    id: raiz
    property int n: 1
    property string nombre: "Equipos"
    readonly property var i: Datos.inv[n - 1]
    property string titulo: i ? "Equipos · " + i.nombre : ""

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Estilo.margen
        spacing: 8

        Text {
            text: "Próximo riego: " + Datos.proximoRiego(raiz.n) + " (automático)"
            font.pixelSize: Estilo.fuenteBase; font.family: Estilo.fuente; color: Estilo.texto
        }
        // Cabecera de la tabla
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Repeater {
                model: [["Equipo", 0.22], ["Estado", 0.18], ["Modo", 0.16], ["Regla en automático", 0.44]]
                delegate: Text { Layout.preferredWidth: (raiz.width - 2 * Estilo.margen - (Estilo.panel ? 150 : 170)) * modelData[1]; text: modelData[0]; font.pixelSize: Estilo.fuentePequena; font.bold: true; color: Estilo.textoSec; font.family: Estilo.fuente }
            }
        }
        ListView {
            id: lista
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 6
            model: raiz.i ? raiz.i.equipos : []
            delegate: Rectangle {
                width: lista.width
                height: Estilo.panel ? 64 : 52
                radius: Estilo.radio
                color: modelData.modo === "manual" ? Estilo.infoFondo : Estilo.superficie
                border.color: modelData.estado === "Averiada" || modelData.estado === "Sin respuesta" ? Estilo.critica : Estilo.borde
                border.width: modelData.estado === "Averiada" || modelData.estado === "Sin respuesta" ? 2 : 1
                readonly property real anchoUtil: width - (Estilo.panel ? 150 : 170) - 30
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10; anchors.rightMargin: 6
                    spacing: 10
                    Text { Layout.preferredWidth: anchoUtil * 0.22; text: modelData.nombre; font.pixelSize: Estilo.fuenteBase; font.bold: true; color: Estilo.texto; elide: Text.ElideRight; font.family: Estilo.fuente }
                    Text { Layout.preferredWidth: anchoUtil * 0.18; text: modelData.estado; font.pixelSize: Estilo.fuenteBase; color: modelData.estado === "Averiada" ? Estilo.criticaTexto : Estilo.texto; font.bold: modelData.estado === "Averiada"; elide: Text.ElideRight; font.family: Estilo.fuente }
                    Text { Layout.preferredWidth: anchoUtil * 0.16; text: modelData.modo === "auto" ? "Automático" : "Manual · desde " + modelData.desde; font.pixelSize: Estilo.fuenteBase; font.bold: modelData.modo === "manual"; color: modelData.modo === "manual" ? Estilo.infoTexto : Estilo.texto; elide: Text.ElideRight; font.family: Estilo.fuente }
                    Text { Layout.preferredWidth: anchoUtil * 0.44; Layout.fillWidth: true; text: modelData.regla; font.pixelSize: Estilo.fuentePequena; color: Estilo.textoSec; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight; font.family: Estilo.fuente }
                    Boton {
                        Layout.preferredWidth: Estilo.panel ? 140 : 160
                        implicitHeight: parent.height - 8
                        texto: "Controlar"
                        onPulsado: Nav.ir("ControlManual", { n: raiz.n, grupo: modelData.grupo })
                    }
                }
            }
        }
    }
}
