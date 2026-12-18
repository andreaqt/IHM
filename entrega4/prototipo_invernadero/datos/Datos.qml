// Datos.qml — datos SIMULADOS del prototipo navegable (entrega 4)
// No hay backend C++ ni simulador: los valores son fijos por escenario y los
// cambios de estado se imitan con temporizadores (Tema 7: «prototipo QML con
// datos simulados»). En la entrega 5 este objeto se sustituye por el modelo
// C++ conectado al simulador, sin tocar las pantallas.
pragma Singleton
import QtQuick

QtObject {
    id: d

    // ── Sesión ───────────────────────────────────────────────────────────
    property string rol: "operario"            // "operario" | "responsable"
    property string usuario: "Antonio"          // quien está delante del panel
    readonly property bool esResponsable: rol === "responsable"
    property string escenario: "normal"
    property bool sinComunicacion: false
    property bool equipoNoResponde: false
    // v2 (problema 4, RF-34/RF-37): tiempo en manual tras el que se avisa de que un
    // equipo sigue en manual. En el prototipo, 30 s reales representan «un rato»
    // (en la aplicación final será configurable, p. ej. 30 min)
    property int avisoManualMs: 30000       // mago de Oz: el siguiente equipo no responde (RF-36)

    // ── Reloj simulado ───────────────────────────────────────────────────
    property int minutosBase: 7 * 60 + 30
    property double inicioMs: Date.now()
    property int minutoActual: minutosBase
    property string hora: fmt(minutoActual)
    property string fecha: "1 dic"

    function fmt(m) {
        m = ((m % 1440) + 1440) % 1440
        var h = Math.floor(m / 60), mi = m % 60
        return (h < 10 ? "0" : "") + h + ":" + (mi < 10 ? "0" : "") + mi
    }
    function num(v, dec) {           // coma decimal (RNF-12)
        var t = Number(v).toFixed(dec === undefined ? 1 : dec)
        if (parseFloat(t) === 0) t = t.replace("-", "")
        return t.replace(".", ",")
    }

    // ── Señales hacia la interfaz ────────────────────────────────────────
    signal aviso(string texto, string nivel)        // mensaje breve (toast)
    signal avisoExterno(string texto)               // simulación del móvil (contenedor «Avisar de una alarma»)

    // ── Datos ────────────────────────────────────────────────────────────
    property real tExt: 12.5
    property real hExt: 85
    property var inv: []
    property var alarmas: []
    property var eventos: []
    property var riegos: [[], [], []]
    property var programas: ({})
    property var consignas: [{}, {}, {}]
    property var config: ({ canal: "movil", respaldo: true, principal: "Antonio", segunda: "Marta",
                           antelacion: 2, umbralHelada: 2, retardo: 30, histeresis: 0.5,
                           escalado: 15, volumen: 80 })
    property var pilaDeshacer: []
    property var pendientes: []
    property int ultimaConsulta: 20 * 60     // RF-35: «desde ayer a las 20:00»

    // Helada (RF-33): datos que muestra la alarma
    property real heladaTemp: 5.4
    property real heladaRitmo: 1.7          // °C/h que baja
    property string heladaEstimada: "05:10"

    // ── Registro de la sesión (Tema 9: tiempos y errores sin cronómetro) ──
    function registrar(tipo, detalle) {
        console.log("EVT;" + new Date().toISOString() + ";" + hora + ";" + rol + ";" + tipo + ";" + detalle)
    }

    // ── Construcción de los datos de partida ─────────────────────────────
    function equiposBase(n) {
        return [
            { id: "v" + n + "A", nombre: "Ventana " + n + "A", tipo: "ventana", grupo: "Ventanas", estado: "Cerrada", apertura: 0, modo: "auto",
              regla: "Se abren a partir de 28 °C de temperatura interior", desde: "" },
            { id: "v" + n + "B", nombre: "Ventana " + n + "B", tipo: "ventana", grupo: "Ventanas", estado: "Cerrada", apertura: 0, modo: "auto",
              regla: "Se abren a partir de 28 °C de temperatura interior", desde: "" },
            { id: "c" + n, nombre: "Calefacción " + n, tipo: "calefaccion", grupo: "Calefacción", estado: "Apagada", apertura: 0, modo: "auto",
              regla: "Se enciende por debajo de 8 °C y se apaga por encima de 10 °C", desde: "" },
            { id: "m" + n, nombre: "Malla de sombreo " + n, tipo: "malla", grupo: "Mallas", estado: "Replegada", apertura: 0, modo: "auto",
              regla: "Se extiende con radiación superior a 700 W/m²", desde: "" },
            { id: "b" + n, nombre: "Bomba " + n, tipo: "bomba", grupo: "Riego", estado: "Parada", apertura: 0, modo: "auto",
              regla: "Arranca con cada riego programado", desde: "" },
            { id: "r" + n + "A", nombre: "Válvula sector A", tipo: "valvula", grupo: "Riego", estado: "Cerrada", apertura: 0, modo: "auto",
              regla: "Riego por horario: 06:00, 20 min", desde: "" },
            { id: "r" + n + "B", nombre: "Válvula sector B", tipo: "valvula", grupo: "Riego", estado: "Cerrada", apertura: 0, modo: "auto",
              regla: "Riego por horario: 09:00, 15 min", desde: "" },
            { id: "r" + n + "C", nombre: "Válvula sector C", tipo: "valvula", grupo: "Riego", estado: "Cerrada", apertura: 0, modo: "auto",
              regla: "Riego por horario: 10:00, 15 min", desde: "" }
        ]
    }
    function sectoresBase(hora, a, b, c) {
        return [
            { s: "A", hum: a, baja: a < 25, hora: hora, sinDatos: false, ultimo: "" },
            { s: "B", hum: b, baja: b < 25, hora: hora, sinDatos: false, ultimo: "" },
            { s: "C", hum: c, baja: c < 25, hora: hora, sinDatos: false, ultimo: "" }
        ]
    }
    function programasBase() {
        var p = {}
        var horas = { "A": "06:00", "B": "09:00", "C": "10:00" }
        for (var n = 1; n <= 3; n++)
            for (var s of ["A", "B", "C"])
                p[n + s] = { modo: "reloj", hora: horas[s], duracion: s === "A" ? 20 : 15, umbral: 25,
                             desde: "06:00", hasta: "20:00", dias: [true, true, true, true, true, true, true],
                             cambio: "Marta · 24 nov 10:12", modificado: false }
        return p
    }
    function historicoBase() {
        return [
            { fecha: "1 dic", hora: "07:00", tipo: "Riego", inv: 1, equipo: "Válvula sector C", descripcion: "Riego del sector C ejecutado (15 min)", origen: "Automático", usuario: "—", causa: "Riego por horario: 07:00, 15 min", anterior: "Cerrada · Automático", resultado: "Ejecutado" },
            { fecha: "1 dic", hora: "06:00", tipo: "Riego", inv: 1, equipo: "Válvula sector A", descripcion: "Riego del sector A ejecutado (20 min)", origen: "Automático", usuario: "—", causa: "Riego por horario: 06:00, 20 min", anterior: "Cerrada · Automático", resultado: "Ejecutado" },
            { fecha: "1 dic", hora: "05:40", tipo: "Alarma", inv: 2, equipo: "Sonda humedad 2B", descripcion: "Aviso: humedad del suelo baja en el sector B", origen: "Sistema", usuario: "—", causa: "Humedad 24 % por debajo de 25 %", anterior: "—", resultado: "Activo" },
            { fecha: "30 nov", hora: "06:30", tipo: "Actuación", inv: 3, equipo: "Calefacción 3", descripcion: "Calefacción apagada", origen: "Automático", usuario: "—", causa: "La temperatura interior superó 8 °C", anterior: "En marcha · Automático", resultado: "Ejecutado" },
            { fecha: "30 nov", hora: "04:52", tipo: "Actuación", inv: 3, equipo: "Ventana 3B", descripcion: "Volver a automático", origen: "Manual", usuario: "Antonio", causa: "Orden desde el panel de la caseta", anterior: "Cerrada · Manual", resultado: "Ejecutado" },
            { fecha: "30 nov", hora: "04:40", tipo: "Alarma", inv: 3, equipo: "Sonda T interior 3", descripcion: "Helada prevista: resuelta", origen: "Sistema", usuario: "—", causa: "La temperatura exterior subió y la interior se estabilizó en 4,0 °C", anterior: "Reconocida", resultado: "Resuelta" },
            { fecha: "30 nov", hora: "03:40", tipo: "Actuación", inv: 3, equipo: "Calefacción 3", descripcion: "Calefacción encendida", origen: "Manual", usuario: "Antonio", causa: "Orden desde el panel de la caseta", anterior: "Apagada · Automático", resultado: "Ejecutado" },
            { fecha: "30 nov", hora: "03:36", tipo: "Actuación", inv: 3, equipo: "Ventana 3B", descripcion: "Ventana cerrada", origen: "Manual", usuario: "Antonio", causa: "Orden desde el panel de la caseta", anterior: "Abierta 100 % · Automático", resultado: "Ejecutado" },
            { fecha: "30 nov", hora: "03:34", tipo: "Alarma", inv: 3, equipo: "Sonda T interior 3", descripcion: "Helada prevista: reconocida por Antonio", origen: "Manual", usuario: "Antonio", causa: "Acuse en el panel de la caseta", anterior: "Activa", resultado: "Reconocida" },
            { fecha: "30 nov", hora: "03:10", tipo: "Alarma", inv: 3, equipo: "Sonda T interior 3", descripcion: "Helada prevista en el Invernadero 3", origen: "Sistema", usuario: "—", causa: "5,4 °C bajando 1,7 °C/h: 2 °C hacia las 05:10", anterior: "—", resultado: "Avisado al móvil de Antonio" },
            { fecha: "24 nov", hora: "10:12", tipo: "Programación", inv: 2, equipo: "Programa sector A", descripcion: "Cambio de programa de riego", origen: "Manual", usuario: "Marta", causa: "Cambio desde la oficina", anterior: "Riego por horario 06:00, 25 min", resultado: "Guardado" }
        ]
    }

    function nuevaAlarma(tipo, n, sector) {
        var a = { id: tipo + "_" + Date.now(), tipo: tipo, inv: n, sector: sector || "", inicio: hora,
                  estado: "activa", reconocidaPor: "", horaAcuse: "", silenciadaHasta: "",
                  avisoExterno: "", escalada: false, nivel: "aviso", silenciable: true,
                  titulo: "", donde: "", texto: "", queHacer: "", tecnico: "", accion: "" }
        if (tipo === "helada") {
            a.nivel = "critica"; a.silenciable = false
            a.titulo = "HELADA PREVISTA"; a.donde = "Invernadero " + n + " · todos los sectores"
            a.queHacer = "Cerrar las ventanas y encender la calefacción."
            a.tecnico = "Previsión de helada · sonda T interior INV" + n + " · umbral " + num(config.umbralHelada) + " °C · antelación " + num(config.antelacion, 0) + " h"
        } else if (tipo === "bomba") {
            a.nivel = "critica"; a.silenciable = false
            a.titulo = "BOMBA " + n + " AVERIADA"; a.donde = "Invernadero " + n
            a.texto = "El riego de las 09:00 del sector B no se ha ejecutado. El riego programado queda suspendido hasta que se repare."
            a.queHacer = "Avisar al instalador. Cuando esté reparada, lanza el riego perdido desde «Riegos de hoy»."
            a.tecnico = "Fallo de bomba B" + n + " · sin caudal tras la orden de marcha · " + hora
        } else if (tipo === "agua") {
            a.nivel = "critica"; a.silenciable = false
            a.titulo = "CORTE DE AGUA"; a.donde = "Invernadero " + n + " · toma general"
            a.texto = "No llega agua a la red de riego. Los riegos programados quedan suspendidos."
            a.queHacer = "Comprobar la toma general y avisar al instalador."
            a.tecnico = "Presión de red < 0,3 bar"
        } else if (tipo === "comunicacion") {
            a.nivel = "critica"; a.silenciable = false; a.inv = 0
            a.titulo = "SIN COMUNICACIÓN CON EL CONTROLADOR"; a.donde = "Todos los invernaderos"
            a.texto = "Los valores en pantalla no son actuales: se muestra la hora del último dato válido."
            a.queHacer = "Comprobar el cable y la alimentación del controlador. Avisar al instalador."
            a.tecnico = "Sin respuesta del controlador desde hace más de 10 s"
        } else if (tipo === "sensor") {
            a.nivel = "aviso"
            a.titulo = "SENSOR SIN DATOS"; a.donde = "Invernadero " + n + " · sector " + sector
            a.texto = "La humedad del suelo del sector " + sector + " no envía datos desde las 08:41."
            a.queHacer = "Revisar el sector a simple vista y avisar al instalador."
            a.tecnico = "Sonda de humedad S" + n + sector + " · sin lectura desde hace más de 10 min"
        } else if (tipo === "humedad") {
            a.nivel = "aviso"; a.inicio = "05:40"
            a.titulo = "HUMEDAD DEL SUELO BAJA"; a.donde = "Invernadero " + n + " · sector " + sector
            a.texto = "La humedad del suelo del sector " + sector + " está en 18 % (baja). El riego automático está previsto a las 09:00."
            a.queHacer = "No hace falta actuar si el riego de las 09:00 está previsto. Si hace falta, riega ahora desde «Riegos de hoy»."
            a.tecnico = "Sonda S" + n + sector + " · 18 % por debajo del umbral de 25 %"
        } else if (tipo === "manual") {
            a.nivel = "info"
            a.titulo = "EQUIPOS EN MANUAL"; a.donde = "Invernadero " + n
            a.texto = fraseManual(n) + "."
            a.queHacer = "Devuélvelos a automático si ya no hace falta el control manual."
            a.accion = "auto"
        } else if (tipo === "noresponde") {
            a.nivel = "aviso"
            a.titulo = "EL EQUIPO NO HA RESPONDIDO"; a.donde = "Invernadero " + n
            a.queHacer = "Comprobar el equipo en el invernadero. Si no se mueve, avisar al instalador."
            a.tecnico = "Sin confirmación de posición tras 6 s"
        } else if (tipo === "riego") {
            a.nivel = "info"
            a.titulo = "RIEGO NO EJECUTADO"; a.donde = "Invernadero " + n + " · sector " + sector
            a.texto = "El riego de las 09:00 del sector " + sector + " no se ejecutó por la avería. La bomba ya funciona."
            a.queHacer = "Lanza el riego perdido desde «Riegos de hoy» si el cultivo lo necesita."
            a.accion = "riegos"
        }
        return a
    }

    function textoHelada() {
        return "Temperatura interior " + num(heladaTemp) + " °C, " +
               (heladaRitmo > 0.05 ? "bajando " + num(heladaRitmo) + " °C/h. Se llegará a " + num(config.umbralHelada) + " °C hacia las " + heladaEstimada + "."
                                   : "estable. Ya no baja.")
    }

    // ── Escenarios (mago de Oz) ──────────────────────────────────────────
    function cargarEscenario(nombre) {
        escenario = nombre
        sinComunicacion = false
        equipoNoResponde = false
        pilaDeshacer = []
        pendientes = []
        inicioMs = Date.now()
        var i1 = { n: 1, nombre: "Invernadero 1", cultivo: "Tomate", tInt: 21.4, hInt: 72, rad: 310, hora: "", sectores: sectoresBase("07:28", 38, 36, 40), equipos: equiposBase(1) }
        var i2 = { n: 2, nombre: "Invernadero 2", cultivo: "Pimiento", tInt: 20.8, hInt: 75, rad: 300, hora: "", sectores: sectoresBase("07:28", 33, 18, 31), equipos: equiposBase(2) }
        var i3 = { n: 3, nombre: "Invernadero 3", cultivo: "Tomate", tInt: 19.9, hInt: 78, rad: 305, hora: "", sectores: sectoresBase("07:28", 35, 34, 37), equipos: equiposBase(3) }
        tExt = 12.5; hExt = 85
        var al = []
        var rg = [
            [ { sector: "A", hora: "06:00", duracion: 20, estado: "Ejecutado" }, { sector: "B", hora: "06:30", duracion: 15, estado: "Ejecutado" }, { sector: "C", hora: "07:00", duracion: 15, estado: "Ejecutado" } ],
            [ { sector: "A", hora: "06:00", duracion: 20, estado: "Ejecutado" }, { sector: "B", hora: "09:00", duracion: 15, estado: "Previsto" }, { sector: "C", hora: "10:00", duracion: 15, estado: "Previsto" } ],
            [ { sector: "A", hora: "08:00", duracion: 20, estado: "Previsto" }, { sector: "B", hora: "08:30", duracion: 15, estado: "Previsto" }, { sector: "C", hora: "11:00", duracion: 15, estado: "Previsto" } ]
        ]
        consignas = [ { ventanas: 28, calefaccion: 8, sombreo: 700 }, { ventanas: 28, calefaccion: 8, sombreo: 700 }, { ventanas: 28, calefaccion: 8, sombreo: 700 } ]
        programas = programasBase()
        eventos = historicoBase()
        ultimaConsulta = 20 * 60

        if (nombre === "normal") {                       // E1: ronda de la mañana
            minutosBase = 7 * 60 + 30
            al.push(nuevaAlarma("humedad", 2, "B"))
        } else if (nombre === "helada") {               // E2: helada de madrugada
            minutosBase = 3 * 60 + 32
            ultimaConsulta = 23 * 60
            tExt = 0.8; hExt = 92
            i1.tInt = 9.6; i2.tInt = 9.1; i3.tInt = 5.4
            i1.rad = 0; i2.rad = 0; i3.rad = 0
            for (var k = 0; k < 3; k++) { i1.sectores[k].hora = "03:31"; i2.sectores[k].hora = "03:31"; i3.sectores[k].hora = "03:31" }
            i3.equipos[1].estado = "Abierta 100 %"; i3.equipos[1].apertura = 100
            heladaTemp = 5.4; heladaRitmo = 1.7; heladaEstimada = "05:10"
            var h = nuevaAlarma("helada", 3, "")
            h.inicio = "03:10"
            h.avisoExterno = "Enviado al móvil de Antonio a las 03:10"
            al.push(h)
        } else if (nombre === "calor") {                // E3: día de calor
            minutosBase = 13 * 60
            tExt = 27.5; hExt = 40
            i1.tInt = 31.0; i1.hInt = 55; i1.rad = 820
            i2.tInt = 27.2; i3.tInt = 26.8
            i1.equipos[0].estado = "Abierta 40 %"; i1.equipos[0].apertura = 40
            i1.equipos[1].estado = "Abierta 40 %"; i1.equipos[1].apertura = 40
            i1.equipos[3].estado = "Extendida"
            for (var c = 0; c < 3; c++) { rg[c][0].estado = "Ejecutado"; rg[c][1].estado = "Ejecutado"; rg[c][2].estado = "Ejecutado" }
            i2.sectores[1].hum = 31; i2.sectores[1].baja = false
        } else if (nombre === "bomba") {                // E6: bomba averiada y sensor sin datos
            minutosBase = 9 * 60 + 1
            i2.sectores[1].sinDatos = true; i2.sectores[1].ultimo = "08:41"
            i2.equipos[4].estado = "Averiada"
            rg[1][1].estado = "No ejecutado: bomba averiada"
            rg[1][2].estado = "Suspendido hasta que se repare"
            var b = nuevaAlarma("bomba", 2, "B"); b.inicio = "09:00"
            var s = nuevaAlarma("sensor", 2, "B"); s.inicio = "09:00"
            al.push(b); al.push(s)
        }
        inv = [i1, i2, i3]
        riegos = rg
        alarmas = al
        minutoActual = minutosBase
        registrar("escenario", nombre)
    }

    // ── Consultas ────────────────────────────────────────────────────────
    function alarmasDe(n) {
        var r = []
        for (var a of alarmas) if (a.estado !== "resuelta" && (a.inv === n || a.inv === 0)) r.push(a)
        return r
    }
    function activas() {
        var r = []
        for (var a of alarmas) if (a.estado !== "resuelta") r.push(a)
        var orden = { critica: 0, aviso: 1, info: 2 }
        r.sort(function (x, y) { return orden[x.nivel] - orden[y.nivel] })
        return r
    }
    function cuenta(nivel) {
        var c = 0
        for (var a of alarmas) if (a.estado !== "resuelta" && a.nivel === nivel) c++
        return c
    }
    function criticaPrincipal() {
        for (var a of activas()) if (a.nivel === "critica") return a
        return null
    }
    function estadoInv(n) {
        if (sinComunicacion) return "sindatos"
        var niv = "normal"
        for (var a of alarmasDe(n)) {
            if (a.nivel === "critica") return "critica"
            if (a.nivel === "aviso") niv = "aviso"
        }
        return niv
    }
    function motivoInv(n) {
        if (sinComunicacion) return "Sin comunicación: valores no actuales"
        var l = alarmasDe(n)
        for (var a of l) if (a.nivel === "critica") return a.titulo.charAt(0) + a.titulo.slice(1).toLowerCase()
        for (var b of l) if (b.nivel === "aviso") return b.titulo.charAt(0) + b.titulo.slice(1).toLowerCase() + (b.sector ? " en sector " + b.sector : "")
        var m = equiposEnManual(n)
        if (m.length) return "En manual: " + m.join(", ")
        return "Todo en automático"
    }
    function equiposEnManual(n) {
        var r = []
        for (var e of inv[n - 1].equipos) if (e.modo === "manual") r.push(e.nombre)
        return r
    }
    // v2: «Ventanas 1A y 1B siguen en manual», «Calefacción 3 sigue en manual»…
    function fraseManual(n) {
        var l = []
        for (var e of inv[n - 1].equipos) if (e.modo === "manual") l.push(e)
        if (!l.length) return ""
        var nombres, todasVentanas = l.every(function (x) { return x.tipo === "ventana" })
        if (todasVentanas && l.length > 1) nombres = l.map(function (x) { return x.nombre.replace("Ventana ", "") })
        else nombres = l.map(function (x) { return x.nombre })
        var lista = nombres.length > 1 ? nombres.slice(0, -1).join(", ") + " y " + nombres[nombres.length - 1] : nombres[0]
        return (todasVentanas && l.length > 1 ? "Ventanas " : "") + lista + (l.length > 1 ? " siguen" : " sigue") + " en manual"
    }
    function avisoManualActivo(n) {
        for (var a of alarmas) if (a.tipo === "manual" && a.inv === n && a.estado !== "resuelta") return a
        return null
    }
    // v2 (problema 4): si un equipo lleva un rato en manual y no hay una alarma
    // crítica en ese invernadero (que justificaría el manual), se avisa con un
    // botón para volver a automático (RF-34, RF-37)
    function comprobarManual(forzar) {
        var ahora = Date.now()
        for (var n = 1; n <= inv.length; n++) {
            if (avisoManualActivo(n)) continue
            var critica = false
            for (var a of alarmasDe(n)) if (a.nivel === "critica") critica = true
            if (critica) continue
            var largo = false
            for (var e of inv[n - 1].equipos)
                if (e.modo === "manual" && e.estado.indexOf("…") < 0 && (forzar || (e.desdeMs && ahora - e.desdeMs >= avisoManualMs))) largo = true
            if (!largo) continue
            var al = nuevaAlarma("manual", n, "")
            al.inicio = hora
            alarmas.push(al); alarmasChanged()
            aviso(fraseManual(n) + ". Pulsa «Volver a automático» si ya no hace falta.", "info")
            registrar("aviso_manual", fraseManual(n))
        }
    }
    function equipo(n, id) {
        for (var e of inv[n - 1].equipos) if (e.id === id) return e
        return null
    }
    function grupo(n, g) {
        var r = []
        for (var e of inv[n - 1].equipos) if (e.grupo === g) r.push(e)
        return r
    }
    function resumenGrupo(n, g) {
        var l = grupo(n, g)
        if (!l.length) return ""
        var est = l[0].estado, mismo = true, manual = false
        for (var e of l) { if (e.estado !== est) mismo = false; if (e.modo === "manual") manual = true }
        if (g === "Riego") est = l[0].estado === "Averiada" ? "Bomba averiada" : (l[0].estado === "En marcha" ? "Regando" : "Sin regar")
        else if (!mismo) { var partes = []; for (var x of l) partes.push(x.nombre.split(" ").pop() + " " + x.estado.toLowerCase()); est = partes.join(", ") }
        return est + " · " + (manual ? "Manual" : "Automático")
    }
    function proximoRiego(n) {
        for (var r of riegos[n - 1]) if (r.estado === "Previsto") return "sector " + r.sector + ", " + r.hora
        return "ninguno hoy"
    }
    function bombaAveriada(n) { return inv[n - 1].equipos[4].estado === "Averiada" }
    function resumenNovedades() {
        var desde = fmt(ultimaConsulta)
        if (escenario === "helada") return "Desde las " + desde + ": 1 alarma de helada en el Invernadero 3 (03:10)."
        if (escenario === "bomba") return "Desde ayer a las " + desde + ": 1 aviso (humedad baja en 2B, 05:40). Hoy a las 09:00: bomba 2 averiada."
        if (escenario === "calor") return "Desde ayer a las " + desde + ": sin alarmas. 9 riegos ejecutados."
        return "Desde ayer a las " + desde + ": 1 aviso (humedad del suelo baja en 2B, 05:40). Ninguna alarma."
    }

    // ── Acciones sobre alarmas ───────────────────────────────────────────
    function reconocer(id) {
        for (var a of alarmas) if (a.id === id && a.estado === "activa") {
            a.estado = "reconocida"; a.reconocidaPor = usuario; a.horaAcuse = hora
            eventos.unshift({ fecha: fecha, hora: hora, tipo: "Alarma", inv: a.inv, equipo: "—", descripcion: a.titulo + ": reconocida por " + usuario,
                              origen: "Manual", usuario: usuario, causa: "Acuse en " + (rolPlataforma()), anterior: "Activa", resultado: "Reconocida" })
            registrar("reconocer", a.tipo)
        }
        alarmasChanged(); eventosChanged()
    }
    function silenciar(id) {
        for (var a of alarmas) if (a.id === id && a.silenciable) {
            a.silenciadaHasta = fmt(minutoActual + 30)
            registrar("silenciar", a.tipo)
            aviso("Aviso silenciado hasta las " + a.silenciadaHasta + ". Queda registrado.", "info")
        }
        alarmasChanged()
    }
    function escalar() {
        for (var a of alarmas) if (a.nivel === "critica" && a.estado === "activa" && !a.escalada) {
            a.escalada = true
            a.avisoExterno += (a.avisoExterno ? ". " : "") + "Sin acuse en " + config.escalado + " min: aviso repetido y enviado a " + config.segunda
            avisoExterno("Aviso repetido a " + config.principal + " y enviado a " + config.segunda + ": «" + a.titulo + " · " + a.donde + "»")
            registrar("escalado", a.tipo)
        }
        alarmasChanged()
    }
    property string plataforma: "panel"
    function rolPlataforma() { return plataforma === "panel" ? "el panel de la caseta" : "el ordenador de la oficina" }

    // ── Mago de Oz: inyectar y resolver fallos ───────────────────────────
    function inyectar(tipo) {
        var a
        if (tipo === "helada") {
            if (escenario !== "helada") { heladaTemp = 5.4; heladaRitmo = 1.7; heladaEstimada = fmt(minutoActual + 120) }
            a = nuevaAlarma("helada", 3, "")
            inv[2].tInt = heladaTemp
        } else if (tipo === "bomba") {
            a = nuevaAlarma("bomba", 2, "B")
            inv[1].equipos[4].estado = "Averiada"
            riegos[1][1].estado = "No ejecutado: bomba averiada"
            riegosChanged()
        } else if (tipo === "sensor") {
            a = nuevaAlarma("sensor", 2, "B")
            inv[1].sectores[1].sinDatos = true; inv[1].sectores[1].ultimo = fmt(minutoActual - 20)
            a.texto = "La humedad del suelo del sector B no envía datos desde las " + inv[1].sectores[1].ultimo + "."
        } else if (tipo === "agua") {
            a = nuevaAlarma("agua", 1, "")
        } else if (tipo === "comunicacion") {
            a = nuevaAlarma("comunicacion", 0, "")
            sinComunicacion = true
        }
        if (!a) return
        if (a.nivel === "critica") {
            a.avisoExterno = "Enviado al móvil de " + config.principal + " a las " + hora
            avisoExterno("Móvil de " + config.principal + ": «" + a.titulo + " · " + a.donde + "»")
        }
        alarmas.push(a)
        alarmasChanged(); invChanged()
        registrar("inyectar", tipo)
    }
    function resolver(tipo) {
        for (var a of alarmas) if (a.tipo === tipo && a.estado !== "resuelta") {
            a.estado = "resuelta"
            eventos.unshift({ fecha: fecha, hora: hora, tipo: "Alarma", inv: a.inv, equipo: "—", descripcion: a.titulo + ": resuelta",
                              origen: "Sistema", usuario: "—", causa: "Ha cesado la causa", anterior: a.reconocidaPor ? "Reconocida" : "Activa", resultado: "Resuelta" })
            if (tipo === "helada" && equiposEnManual(3).length) alarmas.push(nuevaAlarma("manual", 3, ""))
            if (tipo === "bomba") {
                inv[1].equipos[4].estado = "Parada"
                if (riegos[1][2].estado.indexOf("Suspendido") === 0) riegos[1][2].estado = "Previsto"
                alarmas.push(nuevaAlarma("riego", 2, "B"))
                riegosChanged()
            }
            if (tipo === "sensor") { inv[1].sectores[1].sinDatos = false; inv[1].sectores[1].hum = 19; inv[1].sectores[1].hora = hora }
            if (tipo === "comunicacion") sinComunicacion = false
        }
        alarmasChanged(); invChanged(); eventosChanged()
        registrar("resolver", tipo)
    }
    function resolverTodo() {
        for (var t of ["helada", "bomba", "sensor", "agua", "comunicacion", "noresponde", "humedad"]) resolver(t)
    }
    function cerrarInfo(id) {
        for (var a of alarmas) if (a.id === id) a.estado = "resuelta"
        alarmasChanged()
    }

    // ── Órdenes manuales (RF-04, RF-36) ──────────────────────────────────
    function textoFinal(e, accion) {
        if (e.tipo === "ventana") return accion === "abrir" ? "Abierta 100 %" : (accion === "abrir50" ? "Abierta 50 %" : "Cerrada")
        if (e.tipo === "calefaccion") return accion === "encender" ? "En marcha" : "Apagada"
        if (e.tipo === "malla") return accion === "extender" ? "Extendida" : "Replegada"
        if (e.tipo === "bomba" || e.tipo === "valvula") return accion === "encender" ? (e.tipo === "bomba" ? "En marcha" : "Abierta") : (e.tipo === "bomba" ? "Parada" : "Cerrada")
        return e.estado
    }
    function textoTransitorio(e, accion) {
        if (e.tipo === "ventana") return accion === "cerrar" ? "Cerrando…" : "Abriendo…"
        if (e.tipo === "calefaccion") return accion === "encender" ? "Encendiendo…" : "Apagando…"
        if (e.tipo === "malla") return accion === "extender" ? "Extendiendo…" : "Replegando…"
        return accion === "encender" ? "Arrancando…" : "Parando…"
    }
    // ¿La acción empeora la situación? (RF-05): pide confirmación
    function empeora(n, e, accion) {
        var helada = false
        for (var a of alarmasDe(n)) if (a.tipo === "helada") helada = true
        if (helada && e.tipo === "calefaccion" && accion === "apagar") return "Hay una alarma de helada en el " + inv[n - 1].nombre + ". Si apagas la calefacción, la temperatura bajará más deprisa."
        if (helada && e.tipo === "ventana" && accion !== "cerrar") return "Hay una alarma de helada en el " + inv[n - 1].nombre + ". Si abres la ventana, entrará aire frío."
        return ""
    }
    function ordenar(n, id, accion) {
        var e = equipo(n, id)
        if (!e) return
        pilaDeshacer.push({ tipo: "equipo", n: n, id: id, prev: JSON.parse(JSON.stringify(e)) }); pilaDeshacerChanged()
        var anterior = e.estado + " · " + (e.modo === "auto" ? "Automático" : "Manual")
        e.estado = textoTransitorio(e, accion)
        e.modo = "manual"
        e.desde = hora
        e.desdeMs = Date.now()      // v2: para el aviso de «sigue en manual»
        pendientes.push({ n: n, id: id, fin: Date.now() + (e.tipo === "ventana" || e.tipo === "malla" ? 3000 : 2000),
                          final: textoFinal(e, accion), falla: equipoNoResponde, aviso: Date.now() + 6000 })
        equipoNoResponde = false
        eventos.unshift({ fecha: fecha, hora: hora, tipo: "Actuación", inv: n, equipo: e.nombre, descripcion: e.nombre + ": " + accion,
                          origen: "Manual", usuario: usuario, causa: "Orden desde " + rolPlataforma(), anterior: anterior, resultado: "Orden enviada" })
        invChanged(); eventosChanged()
        registrar("orden", e.nombre + ":" + accion)
        comprobarHelada()
    }
    function volverAuto(n, id) {
        var e = equipo(n, id)
        if (!e || e.modo === "auto") return
        pilaDeshacer.push({ tipo: "equipo", n: n, id: id, prev: JSON.parse(JSON.stringify(e)) }); pilaDeshacerChanged()
        e.modo = "auto"; e.desde = ""; e.desdeMs = 0
        eventos.unshift({ fecha: fecha, hora: hora, tipo: "Actuación", inv: n, equipo: e.nombre, descripcion: e.nombre + ": volver a automático",
                          origen: "Manual", usuario: usuario, causa: "Orden desde " + rolPlataforma(), anterior: e.estado + " · Manual", resultado: "Ejecutado" })
        aviso(e.nombre + " en automático. " + e.regla + ".", "info")
        for (var a of alarmas) if (a.tipo === "manual" && a.inv === n && a.estado !== "resuelta" && equiposEnManual(n).length === 0) a.estado = "resuelta"
        invChanged(); eventosChanged(); alarmasChanged()
        registrar("auto", e.nombre)
    }
    function todosAuto(n) {
        for (var e of inv[n - 1].equipos) if (e.modo === "manual") volverAuto(n, e.id)
    }
    function deshacer() {
        if (!pilaDeshacer.length) { aviso("No hay nada que deshacer.", "info"); return }
        var u = pilaDeshacer.pop(); pilaDeshacerChanged()
        if (u.tipo === "equipo") {
            var l = inv[u.n - 1].equipos
            for (var i = 0; i < l.length; i++) if (l[i].id === u.id) l[i] = u.prev
            aviso("Deshecho: " + u.prev.nombre + " vuelve a «" + u.prev.estado + " · " + (u.prev.modo === "auto" ? "Automático" : "Manual") + "».", "info")
            invChanged()
        } else if (u.tipo === "programas") {
            programas = u.prev
            aviso("Deshecho: se restaura la programación anterior.", "info")
        }
        eventos.unshift({ fecha: fecha, hora: hora, tipo: u.tipo === "equipo" ? "Actuación" : "Programación", inv: u.n || 0, equipo: "—",
                          descripcion: "Deshacer el último cambio", origen: "Manual", usuario: usuario, causa: "Botón «Deshacer»", anterior: "—", resultado: "Ejecutado" })
        eventosChanged()
        registrar("deshacer", u.tipo)
    }

    // Tendencia de la helada tras actuar (E2, paso 7)
    function comprobarHelada() {
        if (inv.length < 3) return
        var v = equipo(3, "v3B"), c = equipo(3, "c3")
        var hay = false
        for (var a of alarmas) if (a.tipo === "helada" && a.estado !== "resuelta") hay = true
        if (hay && v && c && v.estado === "Cerrada" && c.estado === "En marcha") faseHelada.start()
    }
    property Timer faseHelada: Timer {
        interval: 6000; repeat: true
        property int paso: 0
        onTriggered: {
            paso++
            if (paso === 1) { d.heladaRitmo = 0.5; d.heladaTemp = 4.6; d.heladaEstimada = d.fmt(d.minutoActual + 310) }
            else { d.heladaRitmo = 0; d.heladaTemp = 4.0; stop(); paso = 0 }
            d.inv[2].tInt = d.heladaTemp
            d.invChanged(); d.alarmasChanged()
        }
    }

    // ── Riegos (RF-27) ───────────────────────────────────────────────────
    function regarAhora(n, sector, minutos) {
        for (var r of riegos[n - 1]) if (r.sector === sector && r.estado.indexOf("No ejecutado") === 0) r.estado = "Recuperado: regando " + minutos + " min · Manual"
        riegos[n - 1].push({ sector: sector, hora: hora, duracion: minutos, estado: "Regando · Manual" })
        inv[n - 1].equipos[4].estado = "En marcha"; inv[n - 1].equipos[4].modo = "manual"
        eventos.unshift({ fecha: fecha, hora: hora, tipo: "Riego", inv: n, equipo: "Válvula sector " + sector, descripcion: "Riego manual del sector " + sector + " (" + minutos + " min)",
                          origen: "Manual", usuario: usuario, causa: "«Regar ahora» en Riegos de hoy", anterior: "Cerrada · Automático", resultado: "Regando" })
        for (var a of alarmas) if (a.tipo === "riego" && a.inv === n) a.estado = "resuelta"
        riegosChanged(); invChanged(); eventosChanged(); alarmasChanged()
        aviso("Regando el sector " + sector + " durante " + minutos + " min. Queda en el histórico.", "info")
        registrar("regar", n + sector + ":" + minutos)
    }

    // ── Programación (RF-23 a RF-31) ─────────────────────────────────────
    function guardarPrograma(clave, p, conConsignas, n, c) {
        pilaDeshacer.push({ tipo: "programas", prev: JSON.parse(JSON.stringify(programas)) }); pilaDeshacerChanged()
        var nuevo = JSON.parse(JSON.stringify(programas))
        p.cambio = usuario + " · " + fecha + " " + hora
        p.modificado = true
        nuevo[clave] = p
        programas = nuevo
        if (conConsignas) { consignas[n - 1] = c; consignasChanged() }
        eventos.unshift({ fecha: fecha, hora: hora, tipo: "Programación", inv: parseInt(clave.charAt(0)), equipo: "Programa sector " + clave.charAt(1),
                          descripcion: "Programa guardado: " + describirPrograma(p), origen: "Manual", usuario: usuario, causa: "Cambio desde " + rolPlataforma(), anterior: "—", resultado: "Guardado" })
        eventosChanged()
        registrar("guardar", clave + ":" + describirPrograma(p))
    }
    function describirPrograma(p) {
        if (p.modo === "humedad") return "por humedad: si baja del " + p.umbral + " %, entre " + p.desde + " y " + p.hasta + ", " + p.duracion + " min"
        return "por horario: " + p.hora + ", " + p.duracion + " min"
    }
    function copiar(origen, destinos) {
        pilaDeshacer.push({ tipo: "programas", prev: JSON.parse(JSON.stringify(programas)) }); pilaDeshacerChanged()
        var nuevo = JSON.parse(JSON.stringify(programas))
        for (var k in nuevo) nuevo[k].modificado = false
        for (var dd of destinos) {
            var p = JSON.parse(JSON.stringify(programas[origen]))
            p.modificado = true; p.cambio = usuario + " · " + fecha + " " + hora + " (copiado de " + origen + ")"
            nuevo[dd] = p
        }
        programas = nuevo
        eventos.unshift({ fecha: fecha, hora: hora, tipo: "Programación", inv: parseInt(origen.charAt(0)), equipo: "Programa " + origen,
                          descripcion: "Copia a " + destinos.join(", "), origen: "Manual", usuario: usuario, causa: "«Copiar a…»", anterior: "—", resultado: "Aplicado" })
        eventosChanged()
        registrar("copiar", origen + "->" + destinos.join(","))
    }
    function guardarConfig(c) {
        config = c
        eventos.unshift({ fecha: fecha, hora: hora, tipo: "Programación", inv: 0, equipo: "Avisos", descripcion: "Configuración de avisos y umbrales guardada",
                          origen: "Manual", usuario: usuario, causa: "Configurar avisos y umbrales", anterior: "—", resultado: "Guardado" })
        eventosChanged()
        registrar("config", JSON.stringify(c))
    }

    // ── Temporizador general: reloj y estados transitorios ───────────────
    property Timer tic: Timer {
        interval: 500; running: true; repeat: true
        onTriggered: {
            d.minutoActual = d.minutosBase + Math.floor((Date.now() - d.inicioMs) / 60000)
            d.comprobarManual(false)
            if (!d.pendientes.length) return
            var ahora = Date.now(), quedan = [], cambio = false
            for (var p of d.pendientes) {
                var e = d.equipo(p.n, p.id)
                if (!e) continue
                if (!p.falla && ahora >= p.fin) {
                    e.estado = p.final; cambio = true
                    d.registrar("confirmado", e.nombre + ":" + p.final)
                    d.comprobarHelada()
                } else if (p.falla && ahora >= p.aviso) {
                    e.estado = "Sin respuesta"; cambio = true
                    var a = d.nuevaAlarma("noresponde", p.n, "")
                    a.texto = e.nombre + " no ha llegado a «" + p.final + "» tras la orden."
                    d.alarmas.push(a); d.alarmasChanged()
                    d.aviso(e.nombre + " no ha respondido.", "aviso")
                    d.registrar("noresponde", e.nombre)
                } else quedan.push(p)
            }
            d.pendientes = quedan
            if (cambio) d.invChanged()
        }
    }

    Component.onCompleted: cargarEscenario("normal")
}
