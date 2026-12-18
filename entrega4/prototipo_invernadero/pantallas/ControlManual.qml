// ControlManual.qml — contenedor «Control manual de equipos» (entrega 3)
// Accionar en manual (RF-04), estado transitorio y aviso si el equipo no
// responde (RF-36), confirmación solo si la acción empeora la situación
// (RF-05), volver a automático en un toque mostrando la regla (RF-32) y
// deshacer (RF-30). Escenarios E2 (helada) y E3 (calor).
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"
import "../componentes"

Item {
    id: raiz
    property int n: 1
    property string grupo: "Ventanas"
    property string nombre: "ControlManual"
    readonly property var i: Datos.inv[n - 1]
    property string titulo: i ? grupo + " · " + i.nombre : ""
    readonly property var equipos: Datos.inv.length ? Datos.grupo(n, grupo) : []

    function accionar(e, accion, etiqueta) {
        var riesgo = Datos.empeora(raiz.n, e, accion)
        if (riesgo !== "")
            Nav.pedirConfirmacion(etiqueta + " · " + e.nombre + "?", riesgo + "\n\n¿Quieres hacerlo de todos modos?", etiqueta + " de todos modos",
                                  function () { Datos.ordenar(raiz.n, e.id, accion) })
        else
            Datos.ordenar(raiz.n, e.id, accion)
    }
    function acciones(e) {
        if (e.tipo === "ventana") return [["abrir", "▲ Abrir del todo"], ["abrir50", "Abrir al 50 %"], ["cerrar", "▼ Cerrar"]]
        if (e.tipo === "calefaccion") return [["encender", "Encender"], ["apagar", "Apagar"]]
        if (e.tipo === "malla") return [["extender", "Extender"], ["replegar", "Replegar"]]
        if (e.tipo === "bomba") return [["encender", "Arrancar"], ["apagar", "Parar"]]
        return [["encender", "Abrir válvula"], ["apagar", "Cerrar válvula"]]
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Estilo.margen
        spacing: Estilo.separacion

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: raiz.equipos.length > 2 ? 2 : Math.max(1, raiz.equipos.length)
            columnSpacing: Estilo.separacion
            rowSpacing: Estilo.separacion
            Repeater {
                model: raiz.equipos
                delegate: Rectangle {
                    id: tarjeta
                    readonly property var e: modelData
                    readonly property bool transitorio: e.estado.indexOf("…") > 0
                    readonly property bool fallo: e.estado === "Averiada" || e.estado === "Sin respuesta"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 100
                    radius: Estilo.radio
                    color: fallo ? Estilo.criticaFondo : (e.modo === "manual" ? Estilo.infoFondo : Estilo.superficie)
                    border.color: fallo ? Estilo.critica : (e.modo === "manual" ? Estilo.info : Estilo.borde)
                    border.width: fallo || e.modo === "manual" ? 2 : 1
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 6
                        RowLayout {
                            Layout.fillWidth: true
                            Text { Layout.fillWidth: true; text: tarjeta.e.nombre; font.pixelSize: Estilo.fuenteGrande; font.bold: true; color: Estilo.texto; font.family: Estilo.fuente; elide: Text.ElideRight }
                            Rectangle {
                                implicitWidth: modoTxt.implicitWidth + 18; implicitHeight: modoTxt.implicitHeight + 8; radius: 4
                                color: tarjeta.e.modo === "manual" ? Estilo.info : "transparent"
                                border.color: tarjeta.e.modo === "manual" ? Estilo.info : Estilo.borde
                                Text { id: modoTxt; anchors.centerIn: parent; text: tarjeta.e.modo === "manual" ? "MANUAL" : "AUTOMÁTICO"; font.pixelSize: Estilo.fuentePequena; font.bold: true; font.family: Estilo.fuente
                                       color: tarjeta.e.modo === "manual" ? "#FFFFFF" : Estilo.texto }
                            }
                        }
                        // Estado: orden enviada frente a estado confirmado (Tema 6, Norman: feedback)
                        Text {
                            text: tarjeta.e.estado
                            font.pixelSize: Estilo.fuenteValor; font.bold: true; font.family: Estilo.fuente
                            font.italic: tarjeta.transitorio
                            color: tarjeta.fallo ? Estilo.criticaTexto : Estilo.texto
                        }
                        Text {
                            Layout.fillWidth: true
                            text: tarjeta.transitorio ? "Orden enviada. Esperando a que el equipo confirme…"
                                : tarjeta.e.estado === "Sin respuesta" ? "El equipo no ha respondido. Compruébalo en el invernadero."
                                : tarjeta.e.modo === "manual" ? "En manual desde las " + tarjeta.e.desde + ". La regla automática no se aplica."
                                : "Regla: " + tarjeta.e.regla
                            font.pixelSize: Estilo.fuentePequena; font.family: Estilo.fuente; color: Estilo.textoSec
                            wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight
                        }
                        Item { Layout.fillHeight: true }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Estilo.separacion * 1.5     // botones separados (RNF-02)
                            Repeater {
                                model: raiz.acciones(tarjeta.e)
                                delegate: Boton {
                                    Layout.fillWidth: true
                                    texto: modelData[1]
                                    habilitado: !tarjeta.transitorio && !(tarjeta.e.estado === "Averiada" && modelData[0] === "encender")
                                                && raiz.textoFinalIgual(tarjeta.e, modelData[0]) === false
                                    motivo: tarjeta.e.estado === "Averiada" ? "Equipo averiado" : (tarjeta.transitorio ? "Esperando…" : "Ya está así")
                                    onPulsado: raiz.accionar(tarjeta.e, modelData[0], modelData[1].replace("▲ ", "").replace("▼ ", ""))
                                }
                            }
                        }
                        Boton {
                            Layout.fillWidth: true
                            visible: tarjeta.e.modo === "manual"
                            texto: "Volver a automático"
                            tipo: "primario"
                            habilitado: !tarjeta.transitorio
                            onPulsado: Datos.volverAuto(raiz.n, tarjeta.e.id)
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Estilo.separacion
            Boton { texto: "Deshacer el último cambio"; Layout.preferredWidth: 300; habilitado: Datos.pilaDeshacer.length > 0; motivo: "Nada que deshacer"; onPulsado: Datos.deshacer() }
            Item { Layout.fillWidth: true }
            Boton { texto: "Ver todos los equipos"; Layout.preferredWidth: 260; onPulsado: Nav.ir("Equipos", { n: raiz.n }) }
        }
    }

    function textoFinalIgual(e, accion) {
        if (e.estado.indexOf("…") > 0) return false
        return Datos.textoFinal(e, accion) === e.estado && e.modo === "manual"
    }
}
