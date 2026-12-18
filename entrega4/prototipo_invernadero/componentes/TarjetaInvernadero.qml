// TarjetaInvernadero.qml — estado resumido de un invernadero en el inicio (RF-01)
// Estado con color + icono + palabra, y el motivo en texto llano.
// Toda la tarjeta es un objetivo táctil grande (RNF-01).
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"

Rectangle {
    id: t
    property int n: 1
    readonly property var i: Datos.inv.length ? Datos.inv[n - 1] : null
    readonly property string nivel: Datos.inv.length ? Datos.estadoInv(n) : "normal"
    color: zona.pressed ? Estilo.botonPulsado : (nivel === "normal" ? Estilo.superficie : Estilo.fondoNivel(nivel === "sindatos" ? "" : nivel))
    border.color: nivel === "normal" || nivel === "sindatos" ? Estilo.borde : Estilo.colorNivel(nivel)
    border.width: nivel === "critica" ? 4 : (nivel === "aviso" ? 3 : 1)
    radius: Estilo.radio
    implicitHeight: 200
    Layout.maximumHeight: Estilo.panel ? 10000 : 440
    Layout.alignment: Qt.AlignTop

    // franja de identidad del invernadero
    Rectangle { x: 0; y: 0; width: parent.width; height: 10; radius: Estilo.radio; color: Estilo.colorInv(t.n) }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        anchors.topMargin: 20
        spacing: 6
        Text { text: t.i ? t.i.nombre : ""; font.pixelSize: Estilo.fuenteTitulo; font.bold: true; color: Estilo.texto; font.family: Estilo.fuente }
        Text { text: t.i ? t.i.cultivo : ""; font.pixelSize: Estilo.fuentePequena; color: Estilo.textoSec; font.family: Estilo.fuente }
        EtiquetaEstado { nivel: t.nivel; tamTexto: Estilo.fuenteGrande; Layout.topMargin: 4 }
        Text {
            Layout.fillWidth: true
            text: t.i ? Datos.motivoInv(t.n) : ""
            font.pixelSize: Estilo.fuenteBase; font.family: Estilo.fuente
            font.bold: t.nivel !== "normal"
            color: Estilo.texto
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }
        Item { Layout.fillHeight: true }
        RowLayout {
            spacing: 18
            Text { text: Datos.sinComunicacion ? "— °C" : (t.i ? Datos.num(t.i.tInt) + " °C" : ""); font.pixelSize: Estilo.fuenteValor; font.bold: true; color: Estilo.texto; font.family: Estilo.fuente }
            Text { text: Datos.sinComunicacion ? "— %" : (t.i ? t.i.hInt + " % HR" : ""); font.pixelSize: Estilo.fuenteGrande; color: Estilo.textoSec; font.family: Estilo.fuente }
        }
        Text { text: "Pulsa para ver el invernadero ›"; font.pixelSize: Estilo.fuentePequena; color: Estilo.textoSec; font.family: Estilo.fuente }
    }
    MouseArea {
        id: zona
        anchors.fill: parent
        onClicked: { Datos.registrar("pulsar", "tarjeta " + t.n); Nav.ir("VistaInvernadero", { n: t.n }) }
    }
}
