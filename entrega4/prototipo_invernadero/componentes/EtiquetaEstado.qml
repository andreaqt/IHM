// EtiquetaEstado.qml — estado con icono + palabra (+ color): tres códigos a la vez (RF-11, RNF-05)
import QtQuick
import "../estilo"

Row {
    property string nivel: "normal"
    property string palabra: Estilo.palabraNivel(nivel)
    property int tamTexto: Estilo.fuenteBase
    spacing: 8
    IconoEstado { nivel: parent.nivel; anchors.verticalCenter: parent.verticalCenter }
    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: parent.palabra
        font.pixelSize: parent.tamTexto
        font.bold: parent.nivel !== "normal"
        font.family: Estilo.fuente
        color: Estilo.textoNivel(parent.nivel)
    }
}
