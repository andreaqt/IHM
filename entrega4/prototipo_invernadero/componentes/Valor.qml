// Valor.qml — lectura de una variable con unidad y hora (RF-02, RF-06, RNF-12)
// Sin datos: nunca se muestra un 0 ni el último valor como actual.
import QtQuick
import "../estilo"

Rectangle {
    id: v
    property string etiqueta: ""
    property string valor: ""
    property string unidad: ""
    property string hora: ""
    property bool sinDatos: false
    property string ultimo: ""
    property string nivel: ""            // "aviso" si está fuera de rango
    property string estado: ""           // texto del estado (p. ej. «baja»)
    color: sinDatos ? Estilo.superficie2 : (nivel !== "" ? Estilo.fondoNivel(nivel) : Estilo.superficie2)
    border.color: nivel !== "" ? Estilo.colorNivel(nivel) : Estilo.borde
    border.width: nivel !== "" ? 2 : 1
    radius: Estilo.radio
    implicitHeight: col.implicitHeight + 14
    implicitWidth: 150

    // borde discontinuo para «sin datos»
    Canvas {
        anchors.fill: parent
        visible: v.sinDatos
        onPaint: { var c = getContext("2d"); c.reset(); c.strokeStyle = Estilo.textoSec; c.lineWidth = 2; c.setLineDash([6, 4]); c.strokeRect(1, 1, width - 2, height - 2) }
    }

    Column {
        id: col
        x: 10; y: 7
        width: parent.width - 20
        spacing: 0
        Text { text: v.etiqueta; font.pixelSize: Estilo.fuentePequena; font.family: Estilo.fuente; color: Estilo.textoSec; width: parent.width; elide: Text.ElideRight }
        Row {
            spacing: 6
            visible: !v.sinDatos
            IconoEstado { visible: v.nivel !== ""; nivel: v.nivel; tam: Estilo.panel ? 22 : 18; anchors.verticalCenter: parent.verticalCenter }
            Text { id: txtValor; text: v.valor; font.pixelSize: Estilo.fuenteValor; font.bold: true; font.family: Estilo.fuente; color: Estilo.texto }
            Text { text: v.unidad + (v.estado !== "" ? " · " + v.estado : ""); font.pixelSize: Estilo.fuenteBase; font.bold: v.estado !== ""; font.family: Estilo.fuente
                   color: v.estado !== "" ? Estilo.textoNivel(v.nivel) : Estilo.textoSec; anchors.baseline: txtValor.baseline }
        }
        Row {
            spacing: 6
            visible: v.sinDatos
            IconoEstado { nivel: "sindatos"; tam: Estilo.panel ? 24 : 20; anchors.verticalCenter: parent.verticalCenter }
            Text { text: "Sin datos"; font.pixelSize: Estilo.fuenteGrande; font.bold: true; font.family: Estilo.fuente; color: Estilo.texto }
        }
        Text {
            width: parent.width
            text: v.sinDatos ? (v.ultimo !== "" ? "Último dato válido: " + v.ultimo : "Sin lectura") : (v.hora !== "" ? "Lectura " + v.hora : "")
            visible: text !== ""
            font.pixelSize: Estilo.fuentePequena; font.family: Estilo.fuente
            font.bold: v.sinDatos
            color: Estilo.textoSec
            elide: Text.ElideRight
        }
    }
}
