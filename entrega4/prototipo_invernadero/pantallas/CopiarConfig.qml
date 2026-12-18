// CopiarConfig.qml — contenedor «Copiar configuración» (entrega 3)
// Copiar en 3 pulsaciones o menos (RF-31): marcar destinos, ver qué va a
// cambiar en cada uno antes de aplicar, aplicar, y lista de qué está activo
// en cada sector con los modificados marcados. Deshacer en un toque (RF-30).
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"
import "../componentes"

Item {
    id: raiz
    property string nombre: "CopiarConfig"
    property string origen: "2A"
    property string titulo: "Copiar el programa del sector " + origen.charAt(1) + " (Inv. " + origen.charAt(0) + ")"
    property var destinos: []
    property bool aplicado: false

    function alternar(k) {
        var l = destinos.slice()
        var i = l.indexOf(k)
        if (i >= 0) l.splice(i, 1); else l.push(k)
        destinos = l
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Estilo.margen
        spacing: Estilo.margen

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Estilo.separacion
            Text { text: "1. Marca los sectores de destino. Origen: riego " + Datos.describirPrograma(Datos.programas[raiz.origen]); font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente; Layout.fillWidth: true; elide: Text.ElideRight }
            GridLayout {
                columns: 4
                columnSpacing: 8; rowSpacing: 8
                Repeater {
                    model: [1, 2, 3]
                    delegate: Item {
                        Layout.columnSpan: 4
                        Layout.fillWidth: true
                        implicitHeight: filaInv.implicitHeight
                        RowLayout {
                            id: filaInv
                            spacing: 8
                            readonly property int nInv: modelData
                            Text { text: "Invernadero " + filaInv.nInv; Layout.preferredWidth: 150; font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente }
                            Repeater {
                                model: ["A", "B", "C"]
                                delegate: Boton {
                                    readonly property string k: filaInv.nInv + modelData
                                    texto: (raiz.destinos.indexOf(k) >= 0 ? "☑ " : "☐ ") + "Sector " + modelData
                                    marcado: raiz.destinos.indexOf(k) >= 0
                                    habilitado: k !== raiz.origen
                                    motivo: "Origen"
                                    Layout.preferredWidth: Estilo.panel ? 150 : 140
                                    implicitHeight: Estilo.panel ? 56 : 44
                                    onPulsado: { raiz.alternar(k); raiz.aplicado = false }
                                }
                            }
                        }
                    }
                }
            }
            Text { text: "2. Revisa qué va a cambiar"; font.pixelSize: Estilo.fuenteBase; color: Estilo.textoSec; font.family: Estilo.fuente }
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 70
                clip: true
                color: Estilo.superficie; border.color: Estilo.borde; radius: Estilo.radio
                Column {
                    x: 12; y: 10; width: parent.width - 24; spacing: 4
                    Repeater {
                        model: raiz.destinos
                        delegate: Text {
                            width: parent.width
                            text: "Inv. " + modelData.charAt(0) + " sector " + modelData.charAt(1) + ": sustituye «" + Datos.describirPrograma(Datos.programas[modelData]) + "»"
                            font.pixelSize: Estilo.fuenteBase; color: Estilo.texto; font.family: Estilo.fuente; wrapMode: Text.WordWrap
                        }
                    }
                    Text { visible: raiz.destinos.length === 0; text: "Ningún destino marcado."; font.pixelSize: Estilo.fuenteBase; color: Estilo.textoSec; font.family: Estilo.fuente }
                }
            }
            RowLayout {
                spacing: Estilo.separacion
                Boton { texto: "3. Aplicar la copia"; tipo: "primario"; grande: true; habilitado: raiz.destinos.length > 0 && !raiz.aplicado; motivo: raiz.aplicado ? "Ya aplicada" : "Marca un destino"
                        onPulsado: { Datos.copiar(raiz.origen, raiz.destinos); raiz.aplicado = true; Datos.aviso("Copia aplicada a " + raiz.destinos.length + " sectores. Puedes deshacerla.", "info") } }
                Boton { texto: "Deshacer la copia"; grande: true; habilitado: raiz.aplicado; motivo: "Nada que deshacer"
                        onPulsado: { Datos.deshacer(); raiz.aplicado = false } }
            }
        }

        // Qué está activo en cada sector (RF-31)
        Panel {
            titulo: "Qué está activo en cada sector"
            Layout.preferredWidth: Estilo.panel ? 330 : 560
            Layout.fillHeight: true
            Column {
                width: parent.width
                spacing: 4
                Repeater {
                    model: ["1A", "1B", "1C", "2A", "2B", "2C", "3A", "3B", "3C"]
                    delegate: Rectangle {
                        readonly property var pr: Datos.programas[modelData]
                        width: parent.width
                        height: Estilo.panel ? 34 : 40
                        radius: 3
                        color: pr.modificado ? Estilo.infoFondo : "transparent"
                        border.color: pr.modificado ? Estilo.info : "transparent"; border.width: 2
                        Text {
                            anchors.verticalCenter: parent.verticalCenter; x: 6; width: parent.width - 12
                            text: modelData + ": " + (pr.modo === "reloj" ? pr.hora + ", " + pr.duracion + " min" : "humedad < " + pr.umbral + " %, " + pr.duracion + " min") + (pr.modificado ? " · modificado ahora" : "")
                            font.pixelSize: Estilo.fuentePequena; font.bold: pr.modificado; color: Estilo.texto; font.family: Estilo.fuente; elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }
}
