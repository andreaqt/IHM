// MagoDeOz.qml — panel oculto del evaluador (Tema 7: técnica del mago de Oz)
// Se abre con F2 o Ctrl+M. Permite cargar los escenarios de la entrega 2,
// provocar los fallos del simulador (helada, bomba averiada, sensor sin datos,
// corte de agua, pérdida de comunicación), resolverlos y marcar el inicio y
// el fin de cada tarea de la prueba en el registro de la sesión.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../estilo"
import "../datos"

Drawer {
    id: m
    edge: Qt.RightEdge
    width: Math.min(460, parent ? parent.width * 0.6 : 460)
    height: parent ? parent.height : 600
    background: Rectangle { color: "#262B30"; border.color: "#F2A900"; border.width: 2 }

    component Seccion: Text { color: "#F2A900"; font.pixelSize: 14; font.bold: true; font.family: Estilo.fuente; Layout.topMargin: 8 }
    component B: Rectangle {
        id: bb
        property string texto
        property bool marcado: false
        signal pulsado()
        Layout.fillWidth: true
        implicitHeight: 40
        radius: 5
        color: z.pressed ? "#5B6670" : (marcado ? "#F2A900" : "#3A4249")
        Text { anchors.centerIn: parent; text: bb.texto; color: bb.marcado ? "#000000" : "#FFFFFF"; font.pixelSize: 14; font.family: Estilo.fuente; width: parent.width - 10; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight }
        MouseArea { id: z; anchors.fill: parent; onClicked: { Datos.registrar("mago", bb.texto); bb.pulsado() } }
    }

    Flickable {
        anchors.fill: parent
        anchors.margins: 14
        contentHeight: col.implicitHeight
        clip: true
        ColumnLayout {
            id: col
            width: parent.width
            spacing: 6
            Text { text: "Panel del evaluador (mago de Oz)"; color: "#FFFFFF"; font.pixelSize: 19; font.bold: true; font.family: Estilo.fuente }
            Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: "#C6CDD3"; font.pixelSize: 13; font.family: Estilo.fuente
                   text: "No lo ve el participante. Cada pulsación queda en el registro de la sesión con su hora." }

            Seccion { text: "ESCENARIOS (entrega 2)" }
            GridLayout {
                columns: 2; Layout.fillWidth: true; columnSpacing: 6; rowSpacing: 6
                B { texto: "E1 Ronda 07:30"; marcado: Datos.escenario === "normal"; onPulsado: { Datos.cargarEscenario("normal"); Nav.inicio() } }
                B { texto: "E2 Helada 03:32"; marcado: Datos.escenario === "helada"; onPulsado: { Datos.cargarEscenario("helada"); Nav.inicio() } }
                B { texto: "E3 Calor 13:00"; marcado: Datos.escenario === "calor"; onPulsado: { Datos.cargarEscenario("calor"); Nav.inicio() } }
                B { texto: "E6 Bomba 09:01"; marcado: Datos.escenario === "bomba"; onPulsado: { Datos.cargarEscenario("bomba"); Nav.inicio() } }
            }

            Seccion { text: "PROVOCAR UN FALLO" }
            GridLayout {
                columns: 2; Layout.fillWidth: true; columnSpacing: 6; rowSpacing: 6
                B { texto: "Helada (Inv. 3)"; onPulsado: Datos.inyectar("helada") }
                B { texto: "Bomba 2 averiada"; onPulsado: Datos.inyectar("bomba") }
                B { texto: "Sensor 2B sin datos"; onPulsado: Datos.inyectar("sensor") }
                B { texto: "Corte de agua"; onPulsado: Datos.inyectar("agua") }
                B { texto: "Sin comunicación"; onPulsado: Datos.inyectar("comunicacion") }
                B { texto: "Sin acuse: escalar"; onPulsado: Datos.escalar() }
                B { texto: "Forzar «sigue en manual»"; onPulsado: Datos.comprobarManual(true); Layout.columnSpan: 2 }
                B { texto: "Próxima orden no responde"; marcado: Datos.equipoNoResponde; onPulsado: Datos.equipoNoResponde = !Datos.equipoNoResponde; Layout.columnSpan: 2 }
            }

            Seccion { text: "RESOLVER (cesa la causa)" }
            GridLayout {
                columns: 2; Layout.fillWidth: true; columnSpacing: 6; rowSpacing: 6
                B { texto: "Helada"; onPulsado: Datos.resolver("helada") }
                B { texto: "Bomba reparada"; onPulsado: Datos.resolver("bomba") }
                B { texto: "Sensor"; onPulsado: Datos.resolver("sensor") }
                B { texto: "Agua / comunicación"; onPulsado: { Datos.resolver("agua"); Datos.resolver("comunicacion") } }
                B { texto: "Resolver todo"; onPulsado: Datos.resolverTodo(); Layout.columnSpan: 2 }
            }

            Seccion { text: "PLATAFORMA Y ROL" }
            GridLayout {
                columns: 2; Layout.fillWidth: true; columnSpacing: 6; rowSpacing: 6
                B { texto: "Panel 1024 × 600"; marcado: Estilo.panel; onPulsado: app.cambiarPlataforma(false) }
                B { texto: "Oficina 1920 × 1080"; marcado: !Estilo.panel; onPulsado: app.cambiarPlataforma(true) }
                B { texto: "Operario (Antonio)"; marcado: !Datos.esResponsable; onPulsado: { Datos.rol = "operario"; Datos.usuario = "Antonio" } }
                B { texto: "Responsable (Marta)"; marcado: Datos.esResponsable; onPulsado: { Datos.rol = "responsable"; Datos.usuario = "Marta" } }
                B { texto: Estilo.modoNoche ? "Modo día" : "Modo noche"; onPulsado: Estilo.modoNoche = !Estilo.modoNoche }
                B { texto: "Boceto (grises)"; marcado: Estilo.boceto; onPulsado: Estilo.boceto = !Estilo.boceto }
            }

            Seccion { text: "MARCAS DE TAREA (registro)" }
            GridLayout {
                columns: 4; Layout.fillWidth: true; columnSpacing: 6; rowSpacing: 6
                Repeater {
                    model: ["T1", "T2", "T3", "T4"]
                    delegate: B { texto: "Inicio " + modelData; onPulsado: Datos.registrar("TAREA_INICIO", modelData) }
                }
                Repeater {
                    model: ["T1", "T2", "T3", "T4"]
                    delegate: B { texto: "Fin " + modelData; onPulsado: Datos.registrar("TAREA_FIN", modelData) }
                }
                Repeater {
                    model: ["T1", "T2", "T3", "T4"]
                    delegate: B { texto: "Error " + modelData; onPulsado: Datos.registrar("ERROR", modelData) }
                }
                Repeater {
                    model: ["T1", "T2", "T3", "T4"]
                    delegate: B { texto: "Ayuda " + modelData; onPulsado: Datos.registrar("AYUDA", modelData) }
                }
            }
            B { texto: "Cerrar panel (Esc)"; onPulsado: m.close(); Layout.topMargin: 10 }
        }
    }
}
