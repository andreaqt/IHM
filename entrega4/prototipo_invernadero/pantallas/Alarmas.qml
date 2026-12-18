// Alarmas.qml — contenedor «Alarmas activas» (entrega 3, sección 6)
// Ordenadas por nivel (RF-11). Cada alarma dice qué ocurre, dónde, desde
// cuándo y qué hacer (RF-12); la de helada añade temperatura, tendencia y
// tiempo estimado (RF-33). «Reconozco» sin identificarse (RNF-10); la alarma
// crítica sigue visible como «Reconocida» hasta que cese la causa (RF-13).
// Las críticas no se pueden silenciar (RF-14, C4). Escenarios E2 y E6.
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"
import "../componentes"

Item {
    id: raiz
    property string nombre: "Alarmas"
    property string titulo: "Alarmas y avisos · " + Datos.activas().length + " activos"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Estilo.margen
        spacing: Estilo.separacion

        ListView {
            id: lista
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: Estilo.separacion
            model: Datos.activas()
            delegate: Rectangle {
                id: tarj
                readonly property var a: modelData
                readonly property bool critica: a.nivel === "critica"
                property bool verTecnico: false
                width: lista.width
                height: col.implicitHeight + 24
                radius: Estilo.radio
                color: Estilo.fondoNivel(a.nivel)
                border.color: Estilo.colorNivel(a.nivel)
                border.width: critica ? 4 : 2
                ColumnLayout {
                    id: col
                    x: 14; y: 12
                    width: parent.width - 28
                    spacing: 6
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        IconoEstado { nivel: tarj.a.nivel; tam: Estilo.panel ? 34 : 30 }
                        Text { text: Estilo.palabraNivel(tarj.a.nivel).toUpperCase(); font.pixelSize: Estilo.fuentePequena; font.bold: true; color: Estilo.textoNivel(tarj.a.nivel); font.family: Estilo.fuente }
                        Text {
                            Layout.fillWidth: true
                            text: tarj.a.titulo + " · " + tarj.a.donde
                            font.pixelSize: tarj.critica ? Estilo.fuenteTitulo : Estilo.fuenteGrande; font.bold: true
                            color: Estilo.textoNivel(tarj.a.nivel); font.family: Estilo.fuente
                            wrapMode: Text.WordWrap
                        }
                    }
                    Text {
                        Layout.fillWidth: true
                        text: tarj.a.nivel === "info" ? "Desde " + tarj.a.inicio : "Desde " + tarj.a.inicio + " · " +
                              (tarj.a.estado === "reconocida" ? "Reconocida por " + tarj.a.reconocidaPor + " a las " + tarj.a.horaAcuse + " (sigue activa hasta que cese la causa)"
                                                              : (tarj.critica ? "SIN RECONOCER · suena en la caseta" : "Sin reconocer")) +
                              (tarj.a.silenciadaHasta !== "" ? " · silenciada hasta las " + tarj.a.silenciadaHasta : "")
                        font.pixelSize: Estilo.fuenteBase; font.family: Estilo.fuente; color: Estilo.texto
                        font.bold: tarj.a.estado !== "reconocida" && tarj.critica
                        wrapMode: Text.WordWrap
                    }
                    Text {
                        Layout.fillWidth: true
                        text: tarj.a.tipo === "helada" ? Datos.textoHelada() : tarj.a.texto
                        visible: text !== ""
                        font.pixelSize: Estilo.fuenteBase; font.family: Estilo.fuente; color: Estilo.texto
                        wrapMode: Text.WordWrap
                    }
                    Text {
                        Layout.fillWidth: true
                        text: "Qué hacer: " + tarj.a.queHacer
                        font.pixelSize: Estilo.fuenteBase; font.bold: true; font.family: Estilo.fuente; color: Estilo.texto
                        wrapMode: Text.WordWrap
                    }
                    // v2 (problema 5 / H6): 17 px (antes 14–15 px) e icono de móvil dibujado con Canvas
                    RowLayout {
                        Layout.fillWidth: true
                        visible: tarj.a.avisoExterno !== ""
                        spacing: 8
                        Canvas {
                            Layout.preferredWidth: 18; Layout.preferredHeight: 26
                            onPaint: {
                                var c = getContext("2d"); c.reset()
                                c.strokeStyle = Estilo.texto; c.lineWidth = 2
                                c.beginPath(); c.roundedRect(2, 1, 14, 24, 3, 3); c.stroke()
                                c.beginPath(); c.moveTo(6, 20); c.lineTo(12, 20); c.stroke()
                            }
                        }
                        Text {
                            Layout.fillWidth: true
                            text: "Aviso externo: " + tarj.a.avisoExterno + "."
                            font.pixelSize: Estilo.panel ? 17 : 16; font.bold: true; font.family: Estilo.fuente; color: Estilo.texto
                            wrapMode: Text.WordWrap
                        }
                    }
                    Text {
                        Layout.fillWidth: true
                        visible: tarj.verTecnico && tarj.a.tecnico !== ""
                        text: "Para el instalador: " + tarj.a.tecnico
                        font.pixelSize: Estilo.fuentePequena; font.family: "monospace"; color: Estilo.texto
                        wrapMode: Text.WordWrap
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        spacing: Estilo.separacion
                        Boton {
                            visible: tarj.a.estado === "activa" && tarj.a.nivel !== "info"
                            Layout.preferredWidth: Estilo.panel ? 220 : 200
                            texto: "Reconozco"
                            tipo: tarj.critica ? "critico" : "primario"
                            grande: true
                            onPulsado: Datos.reconocer(tarj.a.id)
                        }
                        Boton {
                            visible: tarj.a.inv > 0
                            Layout.preferredWidth: Estilo.panel ? 230 : 220
                            texto: "Ir al Invernadero " + tarj.a.inv
                            grande: true
                            onPulsado: Nav.ir("VistaInvernadero", { n: tarj.a.inv })
                        }
                        Boton {
                            visible: tarj.a.accion === "auto"
                            texto: "Volver todo a automático"
                            tipo: "primario"
                            grande: true
                            onPulsado: Datos.todosAuto(tarj.a.inv)
                        }
                        Boton {
                            visible: tarj.a.accion === "riegos"
                            texto: "Ver riegos de hoy"
                            tipo: "primario"
                            grande: true
                            onPulsado: Nav.ir("RiegosHoy", { n: tarj.a.inv })
                        }
                        Item { Layout.fillWidth: true }
                        Boton {
                            visible: tarj.a.nivel !== "info"
                            texto: "Silenciar 30 min"
                            habilitado: tarj.a.silenciable && tarj.a.silenciadaHasta === ""
                            motivo: tarj.a.silenciable ? "Ya silenciada" : "Las críticas no se silencian"
                            onPulsado: Datos.silenciar(tarj.a.id)
                        }
                        Boton {
                            visible: tarj.a.nivel === "info"
                            texto: "Entendido"
                            onPulsado: Datos.cerrarInfo(tarj.a.id)
                        }
                        Boton {
                            visible: tarj.a.tecnico !== ""
                            tipo: "sutil"
                            texto: tarj.verTecnico ? "Ocultar datos técnicos" : "Datos técnicos"
                            onPulsado: tarj.verTecnico = !tarj.verTecnico
                        }
                    }
                }
            }
            // Estado vacío
            Text {
                anchors.centerIn: parent
                visible: lista.count === 0
                text: "No hay alarmas ni avisos activos."
                font.pixelSize: Estilo.fuenteGrande; color: Estilo.textoSec; font.family: Estilo.fuente
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Estilo.separacion
            Text {
                Layout.fillWidth: true
                text: "Reconocer no necesita identificarse. Las alarmas resueltas pasan al histórico."
                font.pixelSize: Estilo.fuentePequena; color: Estilo.textoSec; font.family: Estilo.fuente
                wrapMode: Text.WordWrap
            }
            Boton {
                texto: "Configurar avisos y umbrales"
                habilitado: Datos.esResponsable
                motivo: "Solo responsable"
                onPulsado: Nav.ir("ConfigAvisos", {})
            }
        }
    }
}
