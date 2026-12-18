// Boton.qml — botón común (RNF-01, RNF-02, RNF-13)
// Un solo toque, sin doble pulsación ni arrastre. Realimentación inmediata
// al pulsar (< 100 ms, RNF-07). Si no está disponible se deshabilita, no se
// oculta, y dice por qué (Tema 6: «deshabilitar, no ocultar»).
import QtQuick
import "../estilo"
import "../datos"

Rectangle {
    id: b
    property string texto: ""
    property string detalle: ""          // segunda línea opcional (estado, motivo)
    property string tipo: "normal"       // normal | primario | peligro | critico | sutil
    property bool habilitado: true
    property string motivo: ""           // por qué está deshabilitado
    property bool grande: false
    property bool marcado: false         // opción seleccionada (grupos de opciones)
    property int tamTexto: grande ? Estilo.fuenteGrande : Estilo.fuenteBase
    signal pulsado()

    implicitHeight: Math.max(grande ? Estilo.alturaBotonGrande : Estilo.alturaBoton, col.implicitHeight + 12)
    implicitWidth: Math.max(Estilo.panel ? 120 : 96, col.implicitWidth + 32)
    radius: Estilo.radio
    opacity: habilitado ? 1 : 0.55

    readonly property color base: Estilo.boceto ? ((tipo === "primario" || tipo === "critico" || marcado) ? "#D0D0D0" : "#FFFFFF")
                                : tipo === "primario" ? Estilo.botonPrimario
                                : tipo === "peligro" ? Estilo.criticaFondo
                                : tipo === "critico" ? Estilo.critica
                                : marcado ? Estilo.botonPrimario
                                : tipo === "sutil" ? "transparent" : Estilo.boton
    readonly property color colorTexto: Estilo.boceto ? "#000000" : ((tipo === "primario" || tipo === "critico" || marcado) ? Estilo.textoPrimario
                                : tipo === "peligro" ? Estilo.criticaTexto : Estilo.texto)

    color: zona.pressed && habilitado ? Estilo.botonPulsado : base
    border.width: tipo === "sutil" ? 0 : (tipo === "peligro" || Estilo.boceto ? (tipo === "critico" ? 4 : 2) : 1)
    border.color: tipo === "peligro" ? Estilo.critica : Estilo.borde

    Column {
        id: col
        anchors.centerIn: parent
        spacing: 2
        Text {
            width: Math.min(implicitWidth, b.width - 16)
            text: b.texto
            font.pixelSize: b.tamTexto
            anchors.horizontalCenter: parent.horizontalCenter
            font.bold: b.tipo !== "sutil"
            font.family: Estilo.fuente
            color: zona.pressed && b.habilitado && (b.tipo === "primario" || b.tipo === "critico" || b.marcado) ? Estilo.texto : b.colorTexto
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
        }
        Text {
            width: Math.min(implicitWidth, b.width - 16)
            anchors.horizontalCenter: parent.horizontalCenter
            visible: text !== ""
            text: b.habilitado ? b.detalle : (b.motivo !== "" ? b.motivo : b.detalle)
            font.pixelSize: Estilo.fuentePequena
            font.family: Estilo.fuente
            color: zona.pressed && b.habilitado && (b.tipo === "primario" || b.tipo === "critico" || b.marcado) ? Estilo.texto : b.colorTexto
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
        }
    }

    MouseArea {
        id: zona
        anchors.fill: parent
        cursorShape: b.habilitado ? Qt.PointingHandCursor : Qt.ForbiddenCursor
        onClicked: {
            Datos.registrar("pulsar", (b.texto + (b.habilitado ? "" : " [deshabilitado]")).replace(/\n/g, " "))
            if (b.habilitado) b.pulsado()
        }
    }
}
