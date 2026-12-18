// Tendencias.qml — contenedor «Tendencias» (entrega 3, parte 3)
// Gráficas por invernadero y variable (RF-19), 24 h ↔ 7 días en un toque,
// superponer la exterior y comparar con la noche anterior u otro invernadero
// (RF-20, RF-38), alarmas y actuaciones marcadas (pulsables → detalle, RF-32)
// y exportación a CSV (RF-22, solo responsable). Escenario E5.
import QtQuick
import QtQuick.Layouts
import "../estilo"
import "../datos"
import "../componentes"

Item {
    id: raiz
    property int n: 3
    property string nombre: "Tendencias"
    property string titulo: "Tendencias · Invernadero " + grafica.n + (grafica.dias === 1 ? " · " + grafica.etiquetasDia[grafica.dia] : " · últimos " + grafica.dias + " días")
    readonly property int altoSel: Estilo.panel ? 54 : 40

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Estilo.margen
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            Repeater {
                model: 3
                delegate: Boton { texto: "Inv. " + (index + 1); implicitHeight: raiz.altoSel; Layout.preferredWidth: Estilo.panel ? 86 : 90
                                  marcado: grafica.n === index + 1; onPulsado: grafica.n = index + 1 }
            }
            Item { Layout.preferredWidth: 14 }
            Repeater {
                model: [["temp", "Temperatura"], ["hum", "Humedad"], ["suelo", "Hum. suelo"], ["rad", "Radiación"]]
                delegate: Boton { texto: modelData[1]; implicitHeight: raiz.altoSel; Layout.fillWidth: true
                                  marcado: grafica.variable === modelData[0]; onPulsado: grafica.variable = modelData[0] }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            Repeater {
                model: [[1, "24 h"], [7, "7 días"], [30, "30 días"]]
                delegate: Boton { texto: modelData[1]; implicitHeight: raiz.altoSel; Layout.preferredWidth: Estilo.panel ? 92 : 90
                                  marcado: grafica.dias === modelData[0]; onPulsado: grafica.dias = modelData[0] }
            }
            Item { Layout.preferredWidth: 10 }
            Boton { texto: "‹"; implicitHeight: raiz.altoSel; Layout.preferredWidth: 56; habilitado: grafica.dias === 1 && grafica.dia > 0; motivo: " "; onPulsado: grafica.dia-- }
            Text { text: grafica.dias === 1 ? grafica.etiquetasDia[grafica.dia] : "—"; font.pixelSize: Estilo.fuenteBase; font.bold: true; color: Estilo.texto; font.family: Estilo.fuente; Layout.preferredWidth: 64; horizontalAlignment: Text.AlignHCenter }
            Boton { texto: "›"; implicitHeight: raiz.altoSel; Layout.preferredWidth: 56; habilitado: grafica.dias === 1 && grafica.dia < 2; motivo: " "; onPulsado: grafica.dia++ }
            Item { Layout.fillWidth: true }
            Boton { texto: "Exterior"; detalle: grafica.exterior ? "superpuesta" : "oculta"; implicitHeight: raiz.altoSel; marcado: grafica.exterior; onPulsado: grafica.exterior = !grafica.exterior }
            Boton { texto: "Comparar"; detalle: grafica.comparar === "anterior" ? "día anterior" : (grafica.comparar === "inv" ? "Inv. " + grafica.otroInv : "no"); implicitHeight: raiz.altoSel
                    marcado: grafica.comparar !== ""
                    onPulsado: {
                        // ciclo: no → día anterior → (oficina) otro invernadero → no
                        if (grafica.comparar === "") grafica.comparar = "anterior"
                        else if (grafica.comparar === "anterior" && !Estilo.panel) { grafica.comparar = "inv"; grafica.otroInv = grafica.n === 1 ? 2 : 1 }
                        else grafica.comparar = ""
                    } }
            Boton { texto: "Exportar CSV"; implicitHeight: raiz.altoSel; habilitado: Datos.esResponsable; motivo: "Solo responsable"
                    onPulsado: Datos.aviso("Exportado «invernadero" + grafica.n + "_" + (grafica.dias === 1 ? grafica.etiquetasDia[grafica.dia].replace(" ", "") : grafica.dias + "dias") + ".csv»: fecha, invernadero, sector, variable, valor, unidad (simulado).", "info") }
        }

        GraficaTendencia {
            id: grafica
            Layout.fillWidth: true
            Layout.fillHeight: true
            n: raiz.n
            dia: raiz.n === 3 ? 1 : 2
            onEventoPulsado: function (ev) { Nav.verEvento(ev) }
        }

        // Leyenda: trazo + texto (no solo color)
        Row {
            spacing: 22
            Repeater {
                model: [["Interior", Estilo.serieInterior, "solido", true],
                        ["Exterior", Estilo.serieExterior, "guiones", grafica.exterior && grafica.variable !== "suelo"],
                        [grafica.comparar === "inv" ? "Invernadero " + grafica.otroInv : "Día anterior", Estilo.serieComparada, "puntos", grafica.comparar !== ""],
                        ["▼ Actuación · ▼ n = varias en menos de 10 min (pulsa para ver el detalle)", Estilo.texto, "", grafica.dias === 1 && grafica.dia === 1 && grafica.n === 3 && grafica.variable === "temp"]]
                delegate: Row {
                    visible: modelData[3]
                    spacing: 6
                    Canvas {
                        visible: modelData[2] !== ""
                        width: 36; height: 14
                        onPaint: { var c = getContext("2d"); c.reset(); c.strokeStyle = modelData[1]; c.lineWidth = 3
                                   c.setLineDash(modelData[2] === "guiones" ? [10, 6] : (modelData[2] === "puntos" ? [2, 5] : []))
                                   c.beginPath(); c.moveTo(0, 7); c.lineTo(36, 7); c.stroke() }
                    }
                    Text { text: modelData[0]; font.pixelSize: Estilo.fuentePequena; color: Estilo.texto; font.family: Estilo.fuente }
                }
            }
        }
    }
}
