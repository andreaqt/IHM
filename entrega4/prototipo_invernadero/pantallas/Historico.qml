// Historico.qml — contenedor «Histórico de alarmas y actuaciones» (entrega 3)
// Alarmas con reconocimiento y resolución (RF-18), actuaciones manuales y
// automáticas con hora y origen (RF-21), cambios de programación (RF-28).
// Filtrar, elegir un evento (detalle con su causa, RF-32) y exportar (RF-22).
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"
import "../componentes"

Item {
    id: raiz
    property string nombre: "Historico"
    property string titulo: "Histórico de alarmas y actuaciones"
    property string filtroTipo: "Todos"
    property int filtroInv: 0
    readonly property var filtrados: {
        var r = []
        for (var e of Datos.eventos)
            if ((filtroTipo === "Todos" || e.tipo === filtroTipo) && (filtroInv === 0 || e.inv === filtroInv || e.inv === 0)) r.push(e)
        return r
    }
    readonly property int altoSel: Estilo.panel ? 54 : 40

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Estilo.margen
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            Repeater {
                model: ["Todos", "Alarma", "Actuación", "Riego", "Programación"]
                delegate: Boton { texto: modelData === "Todos" ? "Todo" : modelData; implicitHeight: raiz.altoSel; Layout.fillWidth: true
                                  marcado: raiz.filtroTipo === modelData; onPulsado: raiz.filtroTipo = modelData }
            }
            Item { Layout.preferredWidth: 12 }
            Repeater {
                model: [0, 1, 2, 3]
                delegate: Boton { texto: modelData === 0 ? "Todos" : "Inv. " + modelData; implicitHeight: raiz.altoSel; Layout.preferredWidth: Estilo.panel ? 84 : 90
                                  marcado: raiz.filtroInv === modelData; onPulsado: raiz.filtroInv = modelData }
            }
        }

        ListView {
            id: lista
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 4
            model: raiz.filtrados
            delegate: Rectangle {
                width: lista.width
                height: Estilo.panel ? 60 : 46
                radius: 4
                color: zona.pressed ? Estilo.botonPulsado : Estilo.superficie
                border.color: Estilo.borde
                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                    spacing: 12
                    Text { text: modelData.fecha + " " + modelData.hora; Layout.preferredWidth: Estilo.panel ? 120 : 130; font.pixelSize: Estilo.fuenteBase; font.bold: true; color: Estilo.texto; font.family: Estilo.fuente }
                    IconoEstado { nivel: modelData.tipo === "Alarma" && modelData.resultado !== "Resuelta" ? (modelData.descripcion.indexOf("Helada") === 0 || modelData.descripcion.indexOf("HELADA") === 0 || modelData.descripcion.indexOf("BOMBA") === 0 ? "critica" : "aviso") : "normal"; tam: Estilo.panel ? 24 : 20 }
                    Text { text: modelData.tipo; Layout.preferredWidth: Estilo.panel ? 120 : 120; font.pixelSize: Estilo.fuentePequena; color: Estilo.textoSec; font.family: Estilo.fuente }
                    Text { text: modelData.inv ? "Inv. " + modelData.inv : "Todos"; Layout.preferredWidth: 60; font.pixelSize: Estilo.fuentePequena; color: Estilo.textoSec; font.family: Estilo.fuente }
                    Text { Layout.fillWidth: true; text: modelData.descripcion; font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; elide: Text.ElideRight; font.family: Estilo.fuente }
                    Text { text: modelData.origen + (modelData.usuario !== "—" ? " (" + modelData.usuario + ")" : ""); Layout.preferredWidth: Estilo.panel ? 170 : 200; font.pixelSize: Estilo.fuentePequena; color: Estilo.textoSec; elide: Text.ElideRight; font.family: Estilo.fuente }
                    Text { text: "›"; font.pixelSize: Estilo.fuenteTitulo; color: Estilo.textoSec }
                }
                MouseArea { id: zona; anchors.fill: parent; onClicked: Nav.verEvento(modelData) }
            }
            Text { anchors.centerIn: parent; visible: lista.count === 0; text: "No hay eventos con este filtro."; font.pixelSize: Estilo.fuenteGrande; color: Estilo.textoSec; font.family: Estilo.fuente }
        }

        RowLayout {
            Layout.fillWidth: true
            Text { Layout.fillWidth: true; text: raiz.filtrados.length + " eventos · se guardan aunque se cierre la aplicación (RNF-09 en la versión final)"; font.pixelSize: Estilo.fuentePequena; color: Estilo.textoSec; font.family: Estilo.fuente }
            Boton { texto: "Exportar CSV"; habilitado: Datos.esResponsable; motivo: "Solo responsable"
                    onPulsado: Datos.aviso("Exportado «historico.csv» con " + raiz.filtrados.length + " eventos (simulado).", "info") }
        }
    }
}
