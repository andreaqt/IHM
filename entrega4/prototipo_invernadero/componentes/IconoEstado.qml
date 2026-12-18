// IconoEstado.qml — icono de estado dibujado (sin imágenes de terceros, RNF-14)
// La forma cambia con el nivel, así que no depende solo del color (RNF-05):
// crítica = triángulo, aviso = rombo, información = círculo, normal = círculo
// con marca, sin datos = cuadrado discontinuo.
import QtQuick
import "../estilo"

Canvas {
    id: c
    property string nivel: "normal"     // critica | aviso | info | normal | sindatos
    property int tam: Estilo.panel ? 30 : 24
    width: tam; height: tam
    onNivelChanged: requestPaint()
    Connections { target: Estilo; function onModoNocheChanged() { c.requestPaint() } function onBocetoChanged() { c.requestPaint() } }

    onPaint: {
        var ctx = getContext("2d")
        ctx.reset()
        var w = width, h = height
        ctx.lineWidth = Math.max(2, w / 12)
        ctx.font = "bold " + Math.round(h * 0.62) + "px sans-serif"
        ctx.textAlign = "center"
        ctx.textBaseline = "middle"
        if (nivel === "critica") {
            ctx.fillStyle = Estilo.boceto ? "#FFFFFF" : Estilo.critica
            ctx.strokeStyle = Estilo.boceto ? "#000000" : Estilo.critica
            ctx.beginPath(); ctx.moveTo(w / 2, 1); ctx.lineTo(w - 1, h - 1); ctx.lineTo(1, h - 1); ctx.closePath()
            ctx.fill(); ctx.stroke()
            ctx.fillStyle = Estilo.boceto ? "#000000" : "#FFFFFF"
            ctx.fillText("!", w / 2, h * 0.64)
        } else if (nivel === "aviso") {
            ctx.fillStyle = Estilo.boceto ? "#FFFFFF" : Estilo.aviso
            ctx.strokeStyle = Estilo.boceto ? "#000000" : "#7A4A00"
            ctx.beginPath(); ctx.moveTo(w / 2, 1); ctx.lineTo(w - 1, h / 2); ctx.lineTo(w / 2, h - 1); ctx.lineTo(1, h / 2); ctx.closePath()
            ctx.fill(); ctx.stroke()
            ctx.fillStyle = "#000000"
            ctx.fillText("!", w / 2, h * 0.53)
        } else if (nivel === "info") {
            ctx.fillStyle = Estilo.boceto ? "#FFFFFF" : Estilo.info
            ctx.strokeStyle = Estilo.boceto ? "#000000" : Estilo.info
            ctx.beginPath(); ctx.arc(w / 2, h / 2, w / 2 - 1, 0, 2 * Math.PI); ctx.fill(); ctx.stroke()
            ctx.fillStyle = Estilo.boceto ? "#000000" : "#FFFFFF"
            ctx.font = "bold italic " + Math.round(h * 0.6) + "px serif"
            ctx.fillText("i", w / 2, h * 0.54)
        } else if (nivel === "sindatos") {
            ctx.strokeStyle = Estilo.textoSec
            ctx.setLineDash([3, 2])
            ctx.strokeRect(2, 2, w - 4, h - 4)
            ctx.setLineDash([])
            ctx.fillStyle = Estilo.textoSec
            ctx.fillText("?", w / 2, h * 0.54)
        } else {
            ctx.strokeStyle = Estilo.textoSec
            ctx.beginPath(); ctx.arc(w / 2, h / 2, w / 2 - 2, 0, 2 * Math.PI); ctx.stroke()
            ctx.beginPath(); ctx.moveTo(w * 0.28, h * 0.52); ctx.lineTo(w * 0.44, h * 0.68); ctx.lineTo(w * 0.73, h * 0.34); ctx.stroke()
        }
    }
}
