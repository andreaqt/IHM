// VistaInvernadero.qml — contenedor «Vista del invernadero» (entrega 3)
// Lecturas con unidades y hora (RF-02), «sin datos» con la hora del último
// dato válido (RF-06), equipos en manual (RF-34) y acceso a intervenir.
// Desde el inicio: tarjeta (1) → grupo de equipos (2) → orden (3) = RNF-04.
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"
import "../componentes"

Item {
    id: raiz
    property int n: 1
    property string nombre: "VistaInvernadero"
    readonly property var i: Datos.inv[n - 1]
    property string titulo: i ? i.nombre + " · " + i.cultivo : ""
    readonly property bool sc: Datos.sinComunicacion

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Estilo.margen
        spacing: Estilo.separacion

        // Estado y motivo (nombre y color siempre visibles: entrega 2, T3 error 1)
        RowLayout {
            Layout.fillWidth: true
            spacing: 12
            Rectangle { width: 14; height: 34; radius: 3; color: Estilo.colorInv(raiz.n) }
            EtiquetaEstado { nivel: Datos.estadoInv(raiz.n); tamTexto: Estilo.fuenteGrande }
            Text {
                Layout.fillWidth: true
                text: Datos.motivoInv(raiz.n)
                font.pixelSize: Estilo.fuenteBase; font.family: Estilo.fuente; color: Estilo.texto
                elide: Text.ElideRight
            }
            Boton {
                visible: Datos.equiposEnManual(raiz.n).length > 0
                texto: "Volver todo a automático"
                implicitHeight: Estilo.panel ? 52 : 40
                onPulsado: Datos.todosAuto(raiz.n)
            }
        }

        // Clima interior y exterior (RF-02)
        GridLayout {
            Layout.fillWidth: true
            columns: 5
            columnSpacing: Estilo.separacion
            Valor { Layout.fillWidth: true; etiqueta: "Temperatura interior"; valor: raiz.i ? Datos.num(raiz.i.tInt) : ""; unidad: "°C"; hora: Datos.hora; sinDatos: raiz.sc; ultimo: "03:31"
                    nivel: raiz.i && raiz.i.tInt < 6 && !raiz.sc ? "critica" : "" }
            Valor { Layout.fillWidth: true; etiqueta: "Humedad interior"; valor: raiz.i ? raiz.i.hInt : ""; unidad: "%"; hora: Datos.hora; sinDatos: raiz.sc; ultimo: "03:31" }
            Valor { Layout.fillWidth: true; etiqueta: "Temperatura exterior"; valor: Datos.num(Datos.tExt); unidad: "°C"; hora: Datos.hora; sinDatos: raiz.sc; ultimo: "03:31" }
            Valor { Layout.fillWidth: true; etiqueta: "Humedad exterior"; valor: Datos.hExt; unidad: "%"; hora: Datos.hora; sinDatos: raiz.sc; ultimo: "03:31" }
            Valor { Layout.fillWidth: true; etiqueta: "Radiación"; valor: raiz.i ? raiz.i.rad : ""; unidad: "W/m²"; hora: Datos.hora; sinDatos: raiz.sc; ultimo: "03:31" }
        }

        // Humedad del suelo por sector (RF-02, RF-06)
        RowLayout {
            Layout.fillWidth: true
            spacing: Estilo.separacion
            Repeater {
                model: raiz.i ? raiz.i.sectores : []
                delegate: Valor {
                    Layout.fillWidth: true
                    etiqueta: "Humedad del suelo · sector " + modelData.s
                    valor: modelData.hum
                    unidad: "%"
                    estado: modelData.baja ? "baja" : ""
                    nivel: modelData.baja ? "aviso" : ""
                    hora: modelData.hora
                    sinDatos: modelData.sinDatos || raiz.sc
                    ultimo: modelData.ultimo !== "" ? modelData.ultimo : "03:31"
                }
            }
        }

        // Grupos de equipos: estado y modo juntos (RF-03); un toque lleva al control manual
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Estilo.separacion
            Repeater {
                model: ["Ventanas", "Calefacción", "Mallas", "Riego"]
                delegate: Boton {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: Estilo.alturaBoton
                    Layout.maximumHeight: Estilo.panel ? 10000 : 150
                    Layout.alignment: Qt.AlignTop
                    grande: true
                    texto: modelData
                    detalle: Datos.resumenGrupo(raiz.n, modelData)
                    tipo: Datos.resumenGrupo(raiz.n, modelData).indexOf("averiada") >= 0 ? "peligro" : "normal"
                    onPulsado: Nav.ir("ControlManual", { n: raiz.n, grupo: modelData })
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Estilo.separacion
            Boton { Layout.fillWidth: true; texto: "Todos los equipos"; detalle: "estado, modo y regla"; onPulsado: Nav.ir("Equipos", { n: raiz.n }) }
            Boton { Layout.fillWidth: true; texto: "Riegos de hoy"; detalle: "próximo: " + Datos.proximoRiego(raiz.n); onPulsado: Nav.ir("RiegosHoy", { n: raiz.n }) }
            Boton { Layout.fillWidth: true; texto: "Tendencias"; detalle: "24 h · 7 días"; onPulsado: Nav.ir("Tendencias", { n: raiz.n }) }
        }
    }
}
