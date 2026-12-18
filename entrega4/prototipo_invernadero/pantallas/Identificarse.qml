// Identificarse.qml — contenedor «Identificarse» (entrega 3, C5 y C8)
// En la caseta el modo por defecto es operario, sin bloqueo. El responsable
// se identifica con un PIN (método provisional: C5 sigue abierta).
// El acuse de alarmas nunca exige identificarse (RNF-10).
// Prototipo: PIN de prueba 1234.
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"
import "../componentes"

Item {
    id: raiz
    property string nombre: "Identificarse"
    property string titulo: "Identificarse"
    property string pin: ""
    property string error: ""

    function tecla(t) {
        error = ""
        if (t === "Borrar") { pin = pin.slice(0, -1); return }
        if (pin.length < 4) pin += t
        if (pin.length === 4) {
            if (pin === "1234") {
                Datos.rol = "responsable"; Datos.usuario = "Marta"
                Datos.registrar("identificar", "ok")
                Datos.aviso("Sesión de responsable iniciada (Marta).", "info")
                pin = ""
                Nav.atras()
            } else {
                Datos.registrar("identificar", "pin incorrecto")
                error = "PIN incorrecto. Prueba otra vez."
                pin = ""
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Estilo.margen
        spacing: Estilo.margen * 2

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Estilo.separacion
            Text { text: "Ahora: " + (Datos.esResponsable ? "responsable (" + Datos.usuario + ")" : "operario (sin identificar)"); font.pixelSize: Estilo.fuenteGrande; font.bold: true; color: Estilo.texto; font.family: Estilo.fuente }
            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: "El operario puede ver el estado, reconocer alarmas, silenciar avisos no críticos y manejar los equipos en manual.\n\nEl responsable, además, cambia la programación del riego y del clima, copia configuraciones, ajusta los avisos y exporta datos."
                font.pixelSize: Estilo.fuenteBase; color: Estilo.textoSec; font.family: Estilo.fuente
            }
            Item { Layout.fillHeight: true }
            Boton {
                Layout.fillWidth: true
                visible: Datos.esResponsable
                texto: "Cerrar sesión y volver a operario"
                tipo: "primario"
                grande: true
                onPulsado: { Datos.rol = "operario"; Datos.usuario = "Antonio"; Datos.registrar("identificar", "salir"); Nav.atras() }
            }
            Boton {
                Layout.fillWidth: true
                visible: !Datos.esResponsable
                texto: "Seguir como operario"
                grande: true
                onPulsado: Nav.atras()
            }
        }

        // Teclado de PIN con teclas grandes (RNF-01)
        ColumnLayout {
            visible: !Datos.esResponsable
            Layout.preferredWidth: Estilo.panel ? 340 : 320
            spacing: 10
            Text { text: "PIN de responsable"; font.pixelSize: Estilo.fuenteBase; font.bold: true; color: Estilo.texto; font.family: Estilo.fuente }
            Row {
                spacing: 14
                Repeater {
                    model: 4
                    delegate: Rectangle { width: 20; height: 20; radius: 10; color: index < raiz.pin.length ? Estilo.texto : "transparent"; border.color: Estilo.texto; border.width: 2 }
                }
            }
            Text { text: raiz.error; visible: text !== ""; color: Estilo.criticaTexto; font.pixelSize: Estilo.fuenteBase; font.bold: true; font.family: Estilo.fuente }
            GridLayout {
                columns: 3; columnSpacing: 10; rowSpacing: 10
                Layout.fillWidth: true
                Repeater {
                    model: ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "Borrar"]
                    delegate: Boton {
                        Layout.fillWidth: true
                        implicitHeight: Estilo.panel ? 62 : 52
                        opacity: modelData === "" ? 0 : 1
                        enabled: modelData !== ""
                        texto: modelData
                        tamTexto: modelData === "Borrar" ? Estilo.fuenteBase : Estilo.fuenteTitulo
                        onPulsado: raiz.tecla(modelData)
                    }
                }
            }
            Text { text: "Prototipo: PIN de prueba 1234"; font.pixelSize: Estilo.fuentePequena; color: Estilo.textoSec; font.family: Estilo.fuente }
        }
    }
}
