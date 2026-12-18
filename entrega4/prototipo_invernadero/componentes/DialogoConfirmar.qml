// DialogoConfirmar.qml — contenedor «Confirmar acción» (RF-05, RF-26)
// Solo aparece si la acción empeora la situación, es irreversible o
// sustituye una programación. «Cancelar» a la izquierda y separado de la
// acción peligrosa (Tema 6: distancia entre botones destructivos e inocuos).
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../estilo"
import "../datos"

Popup {
    id: p
    property string titulo: ""
    property string texto: ""
    property string textoSi: "Confirmar"
    property bool peligro: true
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape
    anchors.centerIn: Overlay.overlay
    width: Math.min(Estilo.panel ? 760 : 720, parent ? parent.width - 40 : 700)
    padding: 24
    background: Rectangle { color: Estilo.superficie; border.color: p.peligro ? Estilo.critica : Estilo.borde; border.width: p.peligro ? 3 : 2; radius: Estilo.radio }
    Overlay.modal: Rectangle { color: "#99000000" }

    function abrir(t, x, si, pe) { titulo = t; texto = x; textoSi = si; peligro = pe; Datos.registrar("confirmar", "abrir: " + t); open() }

    contentItem: ColumnLayout {
        spacing: 16
        RowLayout {
            spacing: 12
            IconoEstado { nivel: p.peligro ? "aviso" : "info"; tam: 36 }
            Text { Layout.fillWidth: true; text: p.titulo; font.pixelSize: Estilo.fuenteTitulo; font.bold: true; font.family: Estilo.fuente; color: Estilo.texto; wrapMode: Text.WordWrap }
        }
        Text { Layout.fillWidth: true; text: p.texto; font.pixelSize: Estilo.fuenteBase; font.family: Estilo.fuente; color: Estilo.texto; wrapMode: Text.WordWrap }
        RowLayout {
            Layout.fillWidth: true
            spacing: Estilo.separacion
            Boton {
                Layout.preferredWidth: 220
                texto: "Cancelar"
                tipo: p.peligro ? "primario" : "normal"
                grande: true
                onPulsado: { Datos.registrar("confirmar", "cancelar"); Nav.alConfirmar = null; p.close() }
            }
            Item { Layout.fillWidth: true; Layout.minimumWidth: 60 }   // separación deliberada
            Boton {
                Layout.preferredWidth: 280
                texto: p.textoSi
                tipo: p.peligro ? "peligro" : "primario"
                grande: true
                onPulsado: {
                    Datos.registrar("confirmar", "sí: " + p.textoSi)
                    var f = Nav.alConfirmar
                    Nav.alConfirmar = null
                    p.close()
                    if (f) f()
                }
            }
        }
    }
}
