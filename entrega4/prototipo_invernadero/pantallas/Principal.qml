// Principal.qml — contenedor principal (ficha «Principal», entrega 3)
// Da de un vistazo el estado de los tres invernaderos (RF-01) y el resumen de
// lo ocurrido desde la última consulta (RF-35). No realiza acciones: solo
// enlaza con la vista de cada invernadero y con las alarmas.
// Escenario de referencia: E1 «Ronda de revisión por la mañana».
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"
import "../componentes"

Item {
    id: raiz
    property string nombre: "Principal"
    property string titulo: Estilo.panel ? "Inicio · " + Datos.fecha : "Inicio · estado de los invernaderos · " + Datos.fecha

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Estilo.margen
        spacing: Estilo.separacion

        // Resumen y contador (RF-35, RF-11)
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: filaRes.implicitHeight + 16
            color: Estilo.superficie; border.color: Estilo.borde; radius: Estilo.radio
            RowLayout {
                id: filaRes
                anchors.fill: parent; anchors.margins: 8; anchors.leftMargin: 14
                spacing: 16
                Text {
                    Layout.fillWidth: true
                    text: Datos.resumenNovedades()
                    font.pixelSize: Estilo.fuenteBase; font.family: Estilo.fuente; color: Estilo.texto
                    wrapMode: Text.WordWrap
                }
                Row {
                    spacing: 14
                    EtiquetaEstado { nivel: Datos.cuenta("critica") ? "critica" : "normal"; palabra: Datos.cuenta("critica") + (Datos.cuenta("critica") === 1 ? " alarma" : " alarmas") }
                    EtiquetaEstado { nivel: Datos.cuenta("aviso") ? "aviso" : "normal"; palabra: Datos.cuenta("aviso") + (Datos.cuenta("aviso") === 1 ? " aviso" : " avisos") }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Estilo.separacion

            // Tres tarjetas, una por invernadero
            GridLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: 3
                columnSpacing: Estilo.separacion
                Repeater {
                    model: 3
                    delegate: TarjetaInvernadero {
                        n: index + 1
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredWidth: 100
                    }
                }
            }

            // Oficina: columna con las alarmas activas y los próximos riegos
            ColumnLayout {
                visible: !Estilo.panel
                Layout.preferredWidth: 520
                Layout.fillHeight: true
                spacing: Estilo.separacion
                Panel {
                    titulo: "Alarmas y avisos activos"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Column {
                        width: parent.width
                        spacing: 8
                        Repeater {
                            model: Datos.activas()
                            delegate: Rectangle {
                                width: parent.width
                                height: 62
                                color: Estilo.fondoNivel(modelData.nivel); border.color: Estilo.colorNivel(modelData.nivel); border.width: 2; radius: Estilo.radio
                                RowLayout {
                                    anchors.fill: parent; anchors.margins: 8; spacing: 10
                                    IconoEstado { nivel: modelData.nivel }
                                    Column {
                                        Layout.fillWidth: true
                                        Text { width: parent.width; text: modelData.titulo + " · " + modelData.donde; font.bold: true; font.pixelSize: Estilo.fuenteBase; color: Estilo.textoNivel(modelData.nivel); elide: Text.ElideRight; font.family: Estilo.fuente }
                                        Text { width: parent.width; text: "Desde " + modelData.inicio + (modelData.estado === "reconocida" ? " · reconocida por " + modelData.reconocidaPor : " · sin reconocer"); font.pixelSize: Estilo.fuentePequena; color: Estilo.texto; font.family: Estilo.fuente }
                                    }
                                }
                                MouseArea { anchors.fill: parent; onClicked: Nav.ir("Alarmas", {}) }
                            }
                        }
                        Text { visible: Datos.activas().length === 0; text: "No hay alarmas ni avisos activos."; font.pixelSize: Estilo.fuenteBase; color: Estilo.textoSec; font.family: Estilo.fuente }
                    }
                }
                Panel {
                    titulo: "Próximos riegos"
                    Layout.fillWidth: true
                    implicitHeight: 190
                    Column {
                        width: parent.width
                        spacing: 6
                        Repeater {
                            model: 3
                            delegate: Text {
                                text: "Invernadero " + (index + 1) + ": " + Datos.proximoRiego(index + 1)
                                font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente
                            }
                        }
                    }
                }
            }
        }

        // Accesos a tareas frecuentes desde el inicio (solo en el panel; en la oficina están en la barra lateral)
        RowLayout {
            Layout.fillWidth: true
            visible: Estilo.panel
            spacing: Estilo.separacion
            Boton {
                Layout.fillWidth: true
                texto: "Alarmas y avisos  ·  ▲ " + Datos.cuenta("critica") + (Datos.cuenta("critica") === 1 ? " alarma" : " alarmas") + "  ·  ◆ " + Datos.cuenta("aviso") + (Datos.cuenta("aviso") === 1 ? " aviso" : " avisos")
                tipo: Datos.cuenta("critica") ? "critico" : "normal"
                onPulsado: Nav.ir("Alarmas", {})
            }
            Boton {
                Layout.fillWidth: true
                texto: Datos.esResponsable ? "Sesión: " + Datos.usuario + " (responsable)" : "Identificarse como responsable"
                onPulsado: Nav.ir("Identificarse", {})
            }
            Boton {
                Layout.preferredWidth: 190
                texto: Estilo.modoNoche ? "Modo día" : "Modo noche"
                onPulsado: Estilo.modoNoche = !Estilo.modoNoche
            }
        }
    }
}
