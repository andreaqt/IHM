// GraficaTendencia.qml — gráfica de tendencia con datos de ejemplo (RF-19, RF-20)
// Dibujada con Canvas para no depender de módulos extra en el prototipo; en la
// entrega 5 se puede pasar a Qt Graphs con los datos del histórico.
// Las series se distinguen por color Y por trazo (continuo, discontinuo,
// punteado), así que no dependen solo del color (RNF-05).
import QtQuick
import "../estilo"
import "../datos"

Canvas {
    id: g
    property int n: 3
    property string variable: "temp"     // temp | hum | suelo | rad
    property int dias: 1                 // 1, 7 o 30
    property int dia: 1                  // 0 = 29 nov, 1 = 30 nov, 2 = 1 dic (para 24 h)
    property bool exterior: true
    property string comparar: ""         // "" | "anterior" | "inv"
    property int otroInv: 1
    signal eventoPulsado(var evento)

    readonly property var etiquetasDia: ["29 nov", "30 nov", "1 dic"]
    readonly property var unidades: ({ temp: "°C", hum: "%", suelo: "%", rad: "W/m²" })
    property var marcas: []              // {x, y, ev}

    onNChanged: requestPaint(); onVariableChanged: requestPaint(); onDiasChanged: requestPaint(); onDiaChanged: requestPaint()
    onExteriorChanged: requestPaint(); onCompararChanged: requestPaint(); onOtroInvChanged: requestPaint()
    onWidthChanged: requestPaint(); onHeightChanged: requestPaint()
    Connections { target: Estilo; function onModoNocheChanged() { g.requestPaint() } function onBocetoChanged() { g.requestPaint() } }

    // ── Datos de ejemplo (deterministas) ─────────────────────────────────
    function ext(d, h) {                   // temperatura exterior
        var base = 9 + 6 * Math.sin((h - 9) / 24 * 2 * Math.PI)
        if (d === 1) base -= 6 * Math.exp(-Math.pow(h - 4, 2) / 8)
        if (d === 0) base -= 2 * Math.exp(-Math.pow(h - 4, 2) / 8)
        return base
    }
    function valor(k, d, h, exterior) {
        if (variable === "temp") {
            if (exterior) return ext(d, h)
            var v = Math.max(ext(d, h) + 8 + (k - 2) * 0.6, 9 + (k - 2) * 0.4)
            if (d === 1 && k === 3 && h < 8) {          // noche de la helada (E2/E5)
                if (h < 3.17) v = 9 - 3.6 * (h / 3.17)
                else if (h < 3.67) v = 5.4 - 1.7 * (h - 3.17)
                else if (h < 4.2) v = 4.55 - 0.8 * (h - 3.67)
                else if (h < 5.2) v = 4.0
                else { var b8 = Math.max(ext(d, 8) + 8 + 0.6, 9.4); v = 4.0 + (b8 - 4.0) * (h - 5.2) / 2.8 }
            }
            return v
        }
        if (variable === "hum") return exterior ? 70 + 20 * Math.cos((h - 4) / 24 * 2 * Math.PI) : 72 + 10 * Math.cos((h - 4) / 24 * 2 * Math.PI) - k
        if (variable === "suelo") { var t = (h + 18) % 24; return exterior ? NaN : 38 - t * 0.9 + (t > 12 ? 14 : 0) - (k === 2 ? 6 : 0) }
        if (variable === "rad") { var r = Math.max(0, 850 * Math.sin((h - 7.5) / 10 * Math.PI)); return exterior ? r : r * 0.72 }
        return 0
    }
    function serie(k, diaBase, exteriorS) {
        var p = []
        var pasos = dias === 1 ? 96 : dias * 12
        for (var i = 0; i <= pasos; i++) {
            var horas = i * (24 * dias) / pasos
            var d = dias === 1 ? diaBase : 2 - Math.floor((24 * dias - horas) / 24)
            var h = dias === 1 ? Math.min(horas, 23.99) : horas % 24
            var ruido = Math.sin(i * 1.7 + k) * (variable === "rad" ? 15 : 0.15)
            p.push({ x: horas, y: valor(k, d, h, exteriorS) + (dias > 1 ? Math.sin(Math.floor(horas / 24) * 2.3) * 1.2 : 0) + ruido })
        }
        return p
    }
    function eventosDelDia() {
        if (dias !== 1 || dia !== 1 || n !== 3 || variable !== "temp") return []
        var r = []
        for (var e of Datos.eventos) if (e.fecha === "30 nov" && e.inv === 3) r.push(e)
        return r
    }
    // v2: evento resumen de un grupo de marcas cercanas (se abre en el detalle)
    function agrupar(gr) {
        var lineas = gr.map(function (x) { return x.hora + " · " + x.descripcion + (x.usuario && x.usuario !== "—" ? " (" + x.usuario + ")" : "") })
        return { fecha: gr[0].fecha, hora: gr[0].hora + "–" + gr[gr.length - 1].hora, tipo: gr.length + " eventos en menos de 10 min",
                 inv: gr[0].inv, equipo: gr.map(function (x) { return x.equipo }).filter(function (v, i, a) { return a.indexOf(v) === i }).join(", "),
                 descripcion: gr.length + " eventos entre las " + gr[0].hora + " y las " + gr[gr.length - 1].hora,
                 origen: gr[0].origen, usuario: gr[0].usuario, anterior: "—", causa: lineas.join("\n"), resultado: "Ver cada línea" }
    }
    function horas(hhmm) { var p = hhmm.split(":"); return parseInt(p[0]) + parseInt(p[1]) / 60 }

    onPaint: {
        var ctx = getContext("2d")
        ctx.reset()
        var izq = 64, der = 20, arr = 16, aba = 44
        var W = width - izq - der, H = height - arr - aba
        var spanX = 24 * dias
        var s1 = serie(n, dia, false)
        var s2 = exterior && variable !== "suelo" ? serie(n, dia, true) : []
        var s3 = comparar === "anterior" ? serie(n, Math.max(0, dia - 1), false) : (comparar === "inv" ? serie(otroInv, dia, false) : [])
        var todos = s1.concat(s2).concat(s3)
        var mn = 1e9, mx = -1e9
        for (var q of todos) if (!isNaN(q.y)) { mn = Math.min(mn, q.y); mx = Math.max(mx, q.y) }
        if (variable === "temp") { mn = Math.min(mn, 0); }
        var marg = (mx - mn) * 0.1 + 0.5
        mn = Math.floor(mn - marg); mx = Math.ceil(mx + marg)
        function X(x) { return izq + x / spanX * W }
        function Y(y) { return arr + (1 - (y - mn) / (mx - mn)) * H }

        ctx.fillStyle = Estilo.superficie2; ctx.fillRect(izq, arr, W, H)
        ctx.font = (Estilo.panel ? 14 : 13) + "px sans-serif"
        ctx.fillStyle = Estilo.textoSec; ctx.strokeStyle = Estilo.borde; ctx.lineWidth = 1
        // rejilla Y
        var pasosY = 5
        for (var i = 0; i <= pasosY; i++) {
            var vy = mn + (mx - mn) * i / pasosY
            ctx.beginPath(); ctx.moveTo(izq, Y(vy)); ctx.lineTo(izq + W, Y(vy)); ctx.stroke()
            ctx.textAlign = "right"; ctx.textBaseline = "middle"
            ctx.fillText(Datos.num(vy, variable === "rad" ? 0 : (mx - mn < 20 ? 1 : 0)), izq - 6, Y(vy))
        }
        ctx.save(); ctx.translate(14, arr + H / 2); ctx.rotate(-Math.PI / 2); ctx.textAlign = "center"; ctx.fillText(unidades[variable], 0, 0); ctx.restore()
        // rejilla X (horas en formato 24 h, RNF-12)
        ctx.textAlign = "center"; ctx.textBaseline = "top"
        if (dias === 1) {
            for (var hx = 0; hx <= 24; hx += 3) {
                ctx.beginPath(); ctx.moveTo(X(hx), arr); ctx.lineTo(X(hx), arr + H); ctx.stroke()
                ctx.fillText((hx < 10 ? "0" : "") + hx + ":00", X(hx), arr + H + 6)
            }
        } else {
            var paso = dias === 7 ? 1 : 5
            for (var dx = 0; dx <= dias; dx += paso) {
                ctx.beginPath(); ctx.moveTo(X(dx * 24), arr); ctx.lineTo(X(dx * 24), arr + H); ctx.stroke()
                var dd = 2 - dias + dx  // índice relativo a 1 dic
                var diaMes = dd <= 2 ? (dd >= 0 ? etiquetasDia[dd] : (29 + dd) + " nov") : ""
                ctx.fillText(diaMes, X(dx * 24), arr + H + 6)
            }
        }
        // umbral de helada
        if (variable === "temp") {
            ctx.strokeStyle = Estilo.critica; ctx.setLineDash([2, 4]); ctx.lineWidth = 1.5
            ctx.beginPath(); ctx.moveTo(izq, Y(Datos.config.umbralHelada)); ctx.lineTo(izq + W, Y(Datos.config.umbralHelada)); ctx.stroke()
            ctx.setLineDash([]); ctx.fillStyle = Estilo.criticaTexto; ctx.textAlign = "left"; ctx.textBaseline = "bottom"
            ctx.fillText("Umbral de helada " + Datos.num(Datos.config.umbralHelada) + " °C", izq + 6, Y(Datos.config.umbralHelada) - 2)
        }
        // banda de la alarma de helada (03:10 a 04:40)
        var evs = eventosDelDia()
        if (evs.length) {
            ctx.fillStyle = Estilo.boceto ? "rgba(0,0,0,0.12)" : "rgba(198,40,40,0.16)"
            ctx.fillRect(X(3 + 10 / 60), arr, X(4 + 40 / 60) - X(3 + 10 / 60), H)
            ctx.fillStyle = Estilo.criticaTexto; ctx.textAlign = "left"; ctx.textBaseline = "top"
            ctx.fillText("Alarma de helada", X(3 + 10 / 60) + 4, arr + 4)
        }
        function linea(s, color, guion, ancho) {
            ctx.strokeStyle = color; ctx.lineWidth = ancho; ctx.setLineDash(guion)
            ctx.beginPath()
            var primero = true
            for (var p of s) { if (isNaN(p.y)) continue; if (primero) { ctx.moveTo(X(p.x), Y(p.y)); primero = false } else ctx.lineTo(X(p.x), Y(p.y)) }
            ctx.stroke(); ctx.setLineDash([])
        }
        if (s3.length) linea(s3, Estilo.serieComparada, [2, 5], 2.5)
        if (s2.length) linea(s2, Estilo.serieExterior, [10, 6], 2.5)
        linea(s1, Estilo.serieInterior, [], 3)
        // marcas de eventos pulsables
        // v2 (cambio 4 / H2): las actuaciones separadas menos de 10 min se agrupan en
        // un solo marcador «▼ n» y cada marcador tiene un área táctil de 44 × 44 px
        var m = []
        var ord = evs.slice().sort(function (p, q) { return horas(p.hora) - horas(q.hora) })
        var grupos = []
        for (var e of ord) {
            var ult = grupos.length ? grupos[grupos.length - 1] : null
            if (ult && (horas(e.hora) - horas(ult[ult.length - 1].hora)) * 60 < 10) ult.push(e)
            else grupos.push([e])
        }
        for (var gr of grupos) {
            var hx2 = horas(gr[0].hora)
            var yy = Y(valor(3, 1, hx2, false))
            var auto = gr.every(function (x) { return x.origen === "Automático" })
            ctx.fillStyle = auto ? Estilo.textoSec : Estilo.texto
            var tam = gr.length > 1 ? 13 : 9
            ctx.beginPath(); ctx.moveTo(X(hx2), yy - 16); ctx.lineTo(X(hx2) - tam, yy - 16 - 2 * tam); ctx.lineTo(X(hx2) + tam, yy - 16 - 2 * tam); ctx.closePath(); ctx.fill()
            if (gr.length > 1) {
                ctx.fillStyle = Estilo.boceto ? "#FFFFFF" : Estilo.superficie; ctx.textAlign = "center"; ctx.textBaseline = "middle"
                ctx.font = "bold " + (Estilo.panel ? 14 : 13) + "px sans-serif"
                ctx.fillText(gr.length, X(hx2), yy - 16 - 1.4 * tam)
            }
            m.push({ x: X(hx2), y: yy - 16 - tam, ev: gr.length === 1 ? gr[0] : agrupar(gr) })
        }
        marcas = m
        ctx.strokeStyle = Estilo.borde; ctx.lineWidth = 1; ctx.strokeRect(izq, arr, W, H)
    }

    MouseArea {
        anchors.fill: parent
        onClicked: function (raton) {
            // v2: área táctil de 44 × 44 px centrada en cada marcador (RNF-01)
            var mejor = null, dist = 1e9
            for (var m of g.marcas) {
                if (Math.abs(m.x - raton.x) > 22 || Math.abs(m.y - raton.y) > 22) continue
                var dd = Math.hypot(m.x - raton.x, m.y - raton.y); if (dd < dist) { dist = dd; mejor = m }
            }
            if (mejor) g.eventoPulsado(mejor.ev)
        }
    }
}
