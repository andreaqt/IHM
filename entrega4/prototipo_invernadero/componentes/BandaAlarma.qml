// BandaAlarma.qml — la alarma crítica queda fija arriba en todas las pantallas
// (RF-13, ficha «Vista del invernadero»: «alarma activa fija arriba»).
// Se quita sola cuando cesa la causa; reconocerla no la borra.
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"

Rectangle {
    id: banda
    readonly property var a: Datos.criticaPrincipal()
    implicitHeight: a ? (Estilo.panel ? 60 : 56) : 0
    color: Estilo.criticaFondo
    border.color: Estilo.critica
    border.width: 3
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10; anchors.rightMargin: 6
        spacing: 10
        IconoEstado { nivel: "critica"; tam: Estilo.panel ? 34 : 30 }
        Column {
            Layout.fillWidth: true
            Text {
                width: parent.width
                text: Datos.alarmas && banda.a ? banda.a.titulo + " · " + banda.a.donde : ""
                font.pixelSize: Estilo.fuenteBase; font.bold: true; font.family: Estilo.fuente
                color: Estilo.criticaTexto
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: Datos.alarmas && banda.a ? ("Desde " + banda.a.inicio + " · " +
                       (banda.a.estado === "reconocida" ? "Reconocida por " + banda.a.reconocidaPor + " a las " + banda.a.horaAcuse
                                                         : "SIN RECONOCER · sonando")) : ""
                font.pixelSize: Estilo.fuentePequena; font.family: Estilo.fuente; font.bold: Datos.alarmas && banda.a && banda.a.estado !== "reconocida"
                color: Estilo.texto
                elide: Text.ElideRight
            }
        }
        Boton {
            texto: "Ver alarma"
            tipo: "critico"
            Layout.preferredHeight: banda.height - 10
            Layout.preferredWidth: Estilo.panel ? 150 : 160
            implicitHeight: banda.height - 10
            onPulsado: Nav.ir("Alarmas", {})
        }
    }
}
