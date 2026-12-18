// ConfigAvisos.qml — contenedor «Configurar avisos y umbrales» (entrega 3)
// Solo responsable (C8). Canales y destinatarios del aviso externo (RF-15),
// antelación de la helada (RF-10), retardo e histéresis (RF-17), escalado
// (RF-16) y volumen (RNF-06). Valida antes de guardar y registra el cambio.
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"
import "../componentes"

Item {
    id: raiz
    property string nombre: "ConfigAvisos"
    property string titulo: "Configurar avisos y umbrales"
    property var c: JSON.parse(JSON.stringify(Datos.config))
    readonly property bool hayErrores: fAnt.fueraDeRango || fUmb.fueraDeRango || fRet.fueraDeRango || fHis.fueraDeRango || fEsc.fueraDeRango || fVol.fueraDeRango

    Flickable {
        anchors.fill: parent
        anchors.margins: Estilo.margen
        contentHeight: col.implicitHeight
        clip: true
        ColumnLayout {
            id: col
            width: parent.width
            spacing: Estilo.separacion

            Panel {
                titulo: "Aviso externo (fuera de la caseta)"
                Layout.fillWidth: true
                ColumnLayout {
                    width: parent.width
                    spacing: 8
                    RowLayout {
                        spacing: Estilo.separacion
                        Text { text: "Canal principal:"; font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente; Layout.preferredWidth: 200 }
                        Repeater {
                            model: [["movil", "Notificación en el móvil"], ["sms", "SMS"], ["llamada", "Llamada"]]
                            delegate: Boton { texto: modelData[1]; marcado: raiz.c.canal === modelData[0]; onPulsado: { raiz.c.canal = modelData[0]; raiz.cChanged() } }
                        }
                    }
                    RowLayout {
                        spacing: Estilo.separacion
                        Text { text: "Respaldo:"; font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente; Layout.preferredWidth: 200 }
                        Boton { texto: raiz.c.respaldo ? "Sí: SMS o llamada si no hay acuse" : "No"; marcado: raiz.c.respaldo; onPulsado: { raiz.c.respaldo = !raiz.c.respaldo; raiz.cChanged() } }
                    }
                    Text { text: "Destinatarios: " + raiz.c.principal + " (principal) · " + raiz.c.segunda + " (segunda persona si nadie reconoce)"; font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente }
                }
            }
            Panel {
                titulo: "Helada y falsas alarmas"
                Layout.fillWidth: true
                ColumnLayout {
                    width: parent.width
                    spacing: 8
                    CampoNumero { id: fAnt; Layout.fillWidth: true; etiqueta: "Antelación del aviso de helada"; valor: raiz.c.antelacion; unidad: "h"; minimo: 0.5; maximo: 6; paso: 0.5; decimales: 1; ayuda: "Valor inicial: 2 h" }
                    CampoNumero { id: fUmb; Layout.fillWidth: true; etiqueta: "Umbral de helada (temperatura interior)"; valor: raiz.c.umbralHelada; unidad: "°C"; minimo: -2; maximo: 6; paso: 0.5; decimales: 1; ayuda: "Valor inicial: 2 °C (a validar con el cliente)" }
                    CampoNumero { id: fRet; Layout.fillWidth: true; etiqueta: "Retardo contra falsas alarmas"; valor: raiz.c.retardo; unidad: "s"; minimo: 0; maximo: 120; paso: 10; ayuda: "Los 2 s de aviso cuentan desde que se cumple la condición" }
                    CampoNumero { id: fHis; Layout.fillWidth: true; etiqueta: "Histéresis"; valor: raiz.c.histeresis; unidad: "°C"; minimo: 0; maximo: 2; paso: 0.1; decimales: 1 }
                }
            }
            Panel {
                titulo: "Escalado y sonido"
                Layout.fillWidth: true
                ColumnLayout {
                    width: parent.width
                    spacing: 8
                    CampoNumero { id: fEsc; Layout.fillWidth: true; etiqueta: "Avisar a la segunda persona si nadie reconoce en"; valor: raiz.c.escalado; unidad: "min"; minimo: 5; maximo: 60; paso: 5 }
                    CampoNumero { id: fVol; Layout.fillWidth: true; etiqueta: "Volumen del aviso en la caseta"; valor: raiz.c.volumen; unidad: "%"; minimo: 40; maximo: 100; paso: 10; ayuda: "Mínimo 40 %: las alarmas críticas no se pueden dejar sin sonido" }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: Estilo.separacion
                Text {
                    Layout.fillWidth: true
                    text: raiz.hayErrores ? "Hay valores fuera de rango: corrígelos para poder guardar." : "Los cambios quedan registrados con tu nombre y la hora."
                    color: raiz.hayErrores ? Estilo.avisoTexto : Estilo.textoSec
                    font.bold: raiz.hayErrores
                    font.pixelSize: Estilo.fuenteBase; font.family: Estilo.fuente; wrapMode: Text.WordWrap
                }
                Boton { texto: "Cancelar"; onPulsado: Nav.atras() }
                Boton {
                    texto: "Guardar"
                    tipo: "primario"
                    habilitado: !raiz.hayErrores && Datos.esResponsable
                    motivo: Datos.esResponsable ? "Corrige los valores" : "Solo responsable"
                    onPulsado: {
                        raiz.c.antelacion = fAnt.valor; raiz.c.umbralHelada = fUmb.valor; raiz.c.retardo = fRet.valor
                        raiz.c.histeresis = fHis.valor; raiz.c.escalado = fEsc.valor; raiz.c.volumen = fVol.valor
                        Datos.guardarConfig(raiz.c)
                        Datos.aviso("Configuración de avisos guardada.", "info")
                        Nav.atras()
                    }
                }
            }
        }
    }
}
