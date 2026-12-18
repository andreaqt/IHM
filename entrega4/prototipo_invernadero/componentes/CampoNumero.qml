// CampoNumero.qml — entrada de consigna (Tema 6: «valor numérico con límites
// y unidades visibles»). Valida mientras se escribe (RF-26, Nielsen H5/H9):
// fuera de rango se marca en ámbar e indica el rango válido. Botones − y +
// grandes para el panel táctil, sin depender del teclado ni del arrastre.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../estilo"
import "../datos"

RowLayout {
    id: c
    property string etiqueta: ""
    property real valor: 0
    property string unidad: ""
    property real minimo: 0
    property real maximo: 100
    property real paso: 1
    property int decimales: 0
    property string ayuda: ""                 // texto del rango recomendado
    readonly property bool fueraDeRango: valor < minimo || valor > maximo
    readonly property string mensaje: fueraDeRango ? "Fuera de rango: entre " + Datos.num(minimo, decimales) + " y " + Datos.num(maximo, decimales) + " " + unidad : ""
    spacing: 8

    function fijar(v) { valor = Math.round(v / paso) * paso; campo.text = Datos.num(valor, decimales) }

    Text {
        Layout.preferredWidth: Estilo.panel ? 250 : 300
        text: c.etiqueta
        font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente
        wrapMode: Text.WordWrap
    }
    Boton { texto: "−"; Layout.preferredWidth: Estilo.panel ? 64 : 44; implicitHeight: Estilo.panel ? 56 : 40; tamTexto: Estilo.fuenteTitulo
            onPulsado: c.fijar(c.valor - c.paso) }
    TextField {
        id: campo
        Layout.preferredWidth: Estilo.panel ? 100 : 90
        Layout.preferredHeight: Estilo.panel ? 56 : 40
        text: Datos.num(c.valor, c.decimales)
        horizontalAlignment: Text.AlignHCenter
        font.pixelSize: Estilo.fuenteGrande
        font.bold: true
        font.family: Estilo.fuente
        color: Estilo.texto
        inputMethodHints: Qt.ImhFormattedNumbersOnly
        validator: RegularExpressionValidator { regularExpression: /^\d{0,4}([.,]\d{0,1})?$/ }
        background: Rectangle {
            color: c.fueraDeRango ? Estilo.avisoFondo : Estilo.superficie2
            border.color: c.fueraDeRango ? Estilo.aviso : (campo.activeFocus ? Estilo.info : Estilo.borde)
            border.width: c.fueraDeRango || campo.activeFocus ? 3 : 1
            radius: 4
        }
        onTextEdited: {
            var v = parseFloat(text.replace(",", "."))
            if (!isNaN(v)) { c.valor = v; Datos.registrar("campo", c.etiqueta + "=" + v) }
        }
    }
    Boton { texto: "+"; Layout.preferredWidth: Estilo.panel ? 64 : 44; implicitHeight: Estilo.panel ? 56 : 40; tamTexto: Estilo.fuenteTitulo
            onPulsado: c.fijar(c.valor + c.paso) }
    Text { text: c.unidad; font.pixelSize: Estilo.fuenteBase; color: Estilo.textoSec; font.family: Estilo.fuente; Layout.preferredWidth: 60 }
    Row {
        Layout.fillWidth: true
        spacing: 6
        IconoEstado { visible: c.fueraDeRango; nivel: "aviso"; tam: 22; anchors.verticalCenter: parent.verticalCenter }
        Text {
            width: parent.width - 30
            text: c.fueraDeRango ? c.mensaje : c.ayuda
            font.pixelSize: Estilo.fuentePequena; font.bold: c.fueraDeRango; font.family: Estilo.fuente
            color: c.fueraDeRango ? Estilo.avisoTexto : Estilo.textoSec
            wrapMode: Text.WordWrap
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
