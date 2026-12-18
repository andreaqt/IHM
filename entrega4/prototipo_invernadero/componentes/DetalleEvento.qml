// DetalleEvento.qml — contenedor «Detalle del evento» (RF-21, RF-32)
// Explica qué pasó, quién actuó y, si fue automático, por qué.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../estilo"
import "../datos"

Popup {
    id: p
    property var ev: ({})
    modal: true
    focus: true
    anchors.centerIn: Overlay.overlay
    width: Math.min(700, parent ? parent.width - 40 : 700)
    padding: 22
    background: Rectangle { color: Estilo.superficie; border.color: Estilo.borde; border.width: 2; radius: Estilo.radio }
    Overlay.modal: Rectangle { color: "#88000000" }
    function abrir(e) { ev = e; Datos.registrar("detalle", e.descripcion); open() }

    contentItem: ColumnLayout {
        spacing: 10
        Text { Layout.fillWidth: true; text: p.ev.descripcion || ""; font.pixelSize: Estilo.fuenteTitulo; font.bold: true; color: Estilo.texto; wrapMode: Text.WordWrap; font.family: Estilo.fuente }
        GridLayout {
            columns: 2; columnSpacing: 16; rowSpacing: 6
            Layout.fillWidth: true
            Repeater {
                model: [
                    ["Fecha y hora", (p.ev.fecha || "") + " · " + (p.ev.hora || "")],
                    ["Tipo", p.ev.tipo || ""],
                    ["Invernadero", p.ev.inv ? "Invernadero " + p.ev.inv : "Todos"],
                    ["Equipo", p.ev.equipo || "—"],
                    ["Origen", (p.ev.origen || "") + (p.ev.usuario && p.ev.usuario !== "—" ? " (" + p.ev.usuario + ")" : "")],
                    ["Estado anterior", p.ev.anterior || "—"],
                    [p.ev.origen === "Automático" ? "Causa (regla)" : "Causa", p.ev.causa || "—"],
                    ["Resultado", p.ev.resultado || "—"]
                ]
                delegate: Item {
                    Layout.columnSpan: 2
                    Layout.fillWidth: true
                    implicitHeight: Math.max(k.implicitHeight, vv.implicitHeight)
                    Text { id: k; width: 190; text: modelData[0]; font.pixelSize: Estilo.fuenteBase; color: Estilo.textoSec; font.family: Estilo.fuente }
                    Text { id: vv; x: 200; width: parent.width - 200; text: modelData[1]; font.pixelSize: Estilo.fuenteBase; font.bold: modelData[0].indexOf("Causa") === 0; color: Estilo.texto; wrapMode: Text.WordWrap; font.family: Estilo.fuente }
                }
            }
        }
        Boton { Layout.alignment: Qt.AlignRight; texto: "Volver"; tipo: "primario"; onPulsado: p.close() }
    }
}
