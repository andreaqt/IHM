// Programacion.qml — contenedor «Programación de riego y clima» (entrega 3, parte 4)
// Solo responsable (RF-07, RNF-10). Riego por horario o por humedad del suelo
// (RF-23), consignas de clima (RF-24), programa activo y próximas acciones
// (RF-25), validación antes de guardar (RF-26), registro (RF-28), deshacer
// (RF-30) y copiar a otros sectores (RF-31). Escenario E4.
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"
import "../componentes"

Item {
    id: raiz
    property string nombre: "Programacion"
    property string titulo: "Programación · Invernadero " + n + ", sector " + s
    property int n: 2
    property string s: "A"
    readonly property string clave: n + s
    property var p: JSON.parse(JSON.stringify(Datos.programas[clave]))
    property var cons: JSON.parse(JSON.stringify(Datos.consignas[n - 1]))
    onClaveChanged: cargar()
    function cargar() {
        p = JSON.parse(JSON.stringify(Datos.programas[clave])); cons = JSON.parse(JSON.stringify(Datos.consignas[n - 1]))
        fDur.fijar(p.duracion); fUmb.fijar(p.umbral); fVen.fijar(cons.ventanas); fCal.fijar(cons.calefaccion); fSom.fijar(cons.sombreo)
    }
    readonly property bool hayFueraDeRango: fDur.fueraDeRango || (p.modo === "humedad" && fUmb.fueraDeRango) || fVen.fueraDeRango || fCal.fueraDeRango || fSom.fueraDeRango
    readonly property var activo: Datos.programas[clave]

    function guardar() {
        var nuevo = JSON.parse(JSON.stringify(p))
        nuevo.duracion = fDur.valor; nuevo.umbral = fUmb.valor
        var c = { ventanas: fVen.valor, calefaccion: fCal.valor, sombreo: fSom.valor }
        var hacer = function () {
            Datos.guardarPrograma(clave, nuevo, true, n, c)
            Datos.aviso("Programa guardado: " + Datos.describirPrograma(nuevo) + ". Queda registrado.", "info")
        }
        // Conflicto: sustituye un riego por horario existente (RF-26, E4 paso 3)
        if (nuevo.modo !== activo.modo)
            Nav.pedirConfirmacion("¿Sustituir el programa actual?",
                                  "El sector " + s + " del Invernadero " + n + " tiene un riego " + Datos.describirPrograma(activo) +
                                  ".\nSi guardas, se sustituye por un riego " + Datos.describirPrograma(nuevo) + ".", "Sustituir y guardar", hacer, false)
        else hacer()
    }

    Flickable {
        anchors.fill: parent
        anchors.margins: Estilo.margen
        contentHeight: fila.implicitHeight
        clip: true
        RowLayout {
            id: fila
            width: parent.width
            spacing: Estilo.margen
            // Columna principal: formulario
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: Estilo.separacion

                RowLayout {
                    spacing: 6
                    Text { text: "Invernadero"; font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente }
                    Repeater { model: 3; delegate: Boton { texto: String(index + 1); Layout.preferredWidth: 64; marcado: raiz.n === index + 1; onPulsado: raiz.n = index + 1 } }
                    Item { Layout.preferredWidth: 20 }
                    Text { text: "Sector"; font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente }
                    Repeater { model: ["A", "B", "C"]; delegate: Boton { texto: modelData; Layout.preferredWidth: 64; marcado: raiz.s === modelData; onPulsado: raiz.s = modelData } }
                }
                Panel {
                    titulo: "Programa activo"
                    Layout.fillWidth: true
                    Text {
                        width: parent.width
                        text: "Riego " + Datos.describirPrograma(raiz.activo) + ".  Último cambio: " + raiz.activo.cambio + (raiz.activo.modificado ? "  · MODIFICADO" : "")
                        font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente; wrapMode: Text.WordWrap
                    }
                }
                Panel {
                    titulo: "Riego del sector " + raiz.s
                    Layout.fillWidth: true
                    ColumnLayout {
                        width: parent.width
                        spacing: 8
                        RowLayout {
                            spacing: Estilo.separacion
                            Text { text: "Regar"; font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente; Layout.preferredWidth: Estilo.panel ? 250 : 300 }
                            Boton { texto: "Por horario"; marcado: raiz.p.modo === "reloj"; onPulsado: { raiz.p.modo = "reloj"; raiz.pChanged() } }
                            Boton { texto: "Por humedad del suelo"; marcado: raiz.p.modo === "humedad"; onPulsado: { raiz.p.modo = "humedad"; raiz.pChanged() } }
                        }
                        RowLayout {
                            visible: raiz.p.modo === "reloj"
                            spacing: Estilo.separacion
                            Text { text: "Hora de inicio"; font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente; Layout.preferredWidth: Estilo.panel ? 250 : 300 }
                            Repeater { model: ["06:00", "09:00", "10:00", "18:00"]; delegate: Boton { texto: modelData; marcado: raiz.p.hora === modelData; onPulsado: { raiz.p.hora = modelData; raiz.pChanged() } } }
                        }
                        CampoNumero { id: fUmb; visible: raiz.p.modo === "humedad"; Layout.fillWidth: true; etiqueta: "Regar si la humedad del suelo baja del"; valor: raiz.p.umbral; unidad: "%"; minimo: 10; maximo: 60; paso: 1; ayuda: "Entre las " + raiz.p.desde + " y las " + raiz.p.hasta }
                        CampoNumero { id: fDur; Layout.fillWidth: true; etiqueta: "Duración de cada riego"; valor: raiz.p.duracion; unidad: "min"; minimo: 1; maximo: 60; paso: 1; ayuda: "Máximo recomendado: 60 min" }
                    }
                }
                Panel {
                    titulo: "Consignas de clima del Invernadero " + raiz.n
                    Layout.fillWidth: true
                    ColumnLayout {
                        width: parent.width
                        spacing: 8
                        CampoNumero { id: fVen; Layout.fillWidth: true; etiqueta: "Abrir ventanas a partir de"; valor: raiz.cons.ventanas; unidad: "°C"; minimo: 15; maximo: 40; paso: 1 }
                        CampoNumero { id: fCal; Layout.fillWidth: true; etiqueta: "Encender calefacción por debajo de"; valor: raiz.cons.calefaccion; unidad: "°C"; minimo: 0; maximo: 15; paso: 1 }
                        CampoNumero { id: fSom; Layout.fillWidth: true; etiqueta: "Extender mallas con radiación de más de"; valor: raiz.cons.sombreo; unidad: "W/m²"; minimo: 200; maximo: 1000; paso: 50 }
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Estilo.separacion
                    Text {
                        Layout.fillWidth: true
                        text: raiz.hayFueraDeRango ? "Hay un valor por revisar (en ámbar). No se puede guardar hasta corregirlo." : "Al guardar, el cambio queda registrado con tu nombre y la hora."
                        color: raiz.hayFueraDeRango ? Estilo.avisoTexto : Estilo.textoSec; font.bold: raiz.hayFueraDeRango
                        font.pixelSize: Estilo.fuenteBase; font.family: Estilo.fuente; wrapMode: Text.WordWrap
                    }
                    Boton { texto: "Deshacer"; habilitado: Datos.pilaDeshacer.length > 0; motivo: "Nada que deshacer"; onPulsado: { Datos.deshacer(); raiz.cargar() } }
                    Boton { texto: "Copiar a…"; onPulsado: Nav.ir("CopiarConfig", { origen: raiz.clave }) }
                    Boton { texto: "Guardar"; tipo: "primario"; habilitado: !raiz.hayFueraDeRango; motivo: "Valor por revisar"; onPulsado: raiz.guardar() }
                }
            }
            // Columna lateral (oficina): calendario de próximas acciones (RF-25)
            Panel {
                visible: !Estilo.panel
                titulo: "Próximas acciones · semana"
                Layout.preferredWidth: 420
                Layout.alignment: Qt.AlignTop
                Column {
                    width: parent.width
                    spacing: 6
                    Repeater {
                        model: ["Lun 1", "Mar 2", "Mié 3", "Jue 4", "Vie 5", "Sáb 6", "Dom 7"]
                        delegate: Rectangle {
                            width: parent.width; height: 46; radius: 4
                            color: Estilo.superficie2; border.color: Estilo.borde
                            Row {
                                anchors.verticalCenter: parent.verticalCenter; x: 10; spacing: 12
                                Text { text: modelData; width: 70; font.pixelSize: Estilo.fuenteBase; font.bold: true; color: Estilo.texto; font.family: Estilo.fuente }
                                Text { text: raiz.activo.modo === "reloj" ? "Riego " + raiz.activo.hora + " · " + raiz.activo.duracion + " min" : "Riego si humedad < " + raiz.activo.umbral + " %"; font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente }
                            }
                        }
                    }
                }
            }
        }
    }
}
