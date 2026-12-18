// BotonCabecera.qml — botón de la barra de navegación (fondo oscuro)
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"

Rectangle {
    id: b
    property string texto: ""
    property bool activo: false
    property bool alerta: false
    property bool habilitado: true
    signal pulsado()
    Layout.preferredHeight: Estilo.alturaBotonCabecera     // v2: 68 px en el panel (RNF-01)
    Layout.alignment: Qt.AlignVCenter
    Layout.preferredWidth: Math.max(Estilo.panel ? 92 : 100, t.implicitWidth + 22)
    radius: Estilo.radio
    opacity: habilitado ? 1 : 0.5
    color: zona.pressed && habilitado ? Estilo.botonPulsado
         : Estilo.boceto ? (alerta || activo ? "#D0D0D0" : "#FFFFFF")
         : alerta ? Estilo.critica
         : activo ? Estilo.superficie : "transparent"
    border.color: Estilo.boceto ? "#000000" : (alerta ? "#FFFFFF" : Estilo.textoCabecera)
    border.width: Estilo.boceto && alerta ? 3 : 1
    Column {
        anchors.centerIn: parent
        Text {
            id: t
            anchors.horizontalCenter: parent.horizontalCenter
            text: b.texto
            font.pixelSize: Estilo.panel ? 16 : 15
            font.bold: true
            font.family: Estilo.fuente
            color: Estilo.boceto ? "#000000" : (zona.pressed && b.habilitado ? Estilo.texto : (b.activo && !b.alerta ? Estilo.texto : "#FFFFFF"))
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !b.habilitado
            text: "solo responsable"
            font.pixelSize: 11
            font.family: Estilo.fuente
            color: Estilo.boceto ? "#000000" : "#FFFFFF"
        }
    }
    MouseArea {
        id: zona
        anchors.fill: parent
        onClicked: { Datos.registrar("pulsar", b.texto + (b.habilitado ? "" : " [deshabilitado]")); if (b.habilitado) b.pulsado() }
    }
}
