// Panel.qml — agrupación visual (Wickens P1: grupos naturales)
import QtQuick
import "../estilo"

Rectangle {
    property string titulo: ""
    property string nivel: ""            // si tiene nivel, el borde y el fondo lo indican
    default property alias contenido: interior.data
    property alias interior: interior
    color: nivel !== "" ? Estilo.fondoNivel(nivel) : Estilo.superficie
    border.color: nivel !== "" ? Estilo.colorNivel(nivel) : Estilo.borde
    border.width: nivel === "critica" ? 3 : (nivel !== "" ? 2 : 1)
    radius: Estilo.radio
    implicitHeight: interior.implicitHeight + (cab.visible ? cab.height + 6 : 0) + 2 * Estilo.margen * 0.75
    Text {
        id: cab
        visible: parent.titulo !== ""
        x: Estilo.margen; y: Estilo.margen * 0.6
        text: parent.titulo
        font.pixelSize: Estilo.fuentePequena
        font.bold: true
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 0.5
        font.family: Estilo.fuente
        color: Estilo.textoSec
    }
    Item {
        id: interior
        x: Estilo.margen * 0.75
        y: cab.visible ? cab.y + cab.height + 6 : Estilo.margen * 0.75
        width: parent.width - 2 * x
        height: parent.height - y - Estilo.margen * 0.75
        implicitHeight: childrenRect.height
    }
}
