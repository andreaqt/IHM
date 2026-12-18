// Estilo.qml — guía de estilo común del proyecto (RNF-13)
// Singleton: se usa desde cualquier QML como Estilo.<propiedad>.
// Criterios (Tema 6): ISA-101 (fondos neutros grises, el color se reserva
// para lo anormal), IEC 60073 (rojo = crítico, ámbar = anormal, azul = informativo)
// y RNF-01/RNF-05 (botones grandes, contraste >= 4,5:1, nunca solo color).
pragma Singleton
import QtQuick

QtObject {
    // ── Modo de la aplicación ────────────────────────────────────────────
    // panel: true = panel táctil de la caseta (1024 × 600, guantes)
    //        false = ordenador de la oficina (1920 × 1080, ratón)
    property bool panel: true
    // modoNoche: tonos oscuros para la caseta de madrugada (RNF-05)
    property bool modoNoche: false
    // boceto: escala de grises para imprimir las hojas del prototipo en papel
    property bool boceto: false

    // ── Fondos y texto (neutros, ISA-101) ────────────────────────────────
    readonly property color fondo:       boceto ? "#FFFFFF" : (modoNoche ? "#1C2024" : "#D5D9DD")
    readonly property color superficie:  boceto ? "#FFFFFF" : (modoNoche ? "#272C31" : "#ECEEF0")
    readonly property color superficie2: boceto ? "#F2F2F2" : (modoNoche ? "#30363C" : "#F7F8F9")
    readonly property color cabecera:    boceto ? "#FFFFFF" : (modoNoche ? "#14171A" : "#37424B")
    readonly property color textoCabecera: boceto ? "#000000" : "#F1F3F5"
    readonly property color borde:       boceto ? "#000000" : (modoNoche ? "#4B545C" : "#9EA6AD")
    readonly property color texto:       boceto ? "#000000" : (modoNoche ? "#E8EBEE" : "#1A1E22")
    readonly property color textoSec:    boceto ? "#333333" : (modoNoche ? "#B3BBC2" : "#465059")
    readonly property color desactivado: boceto ? "#888888" : (modoNoche ? "#6C757D" : "#7D868E")

    // ── Botones ──────────────────────────────────────────────────────────
    readonly property color boton:         boceto ? "#FFFFFF" : (modoNoche ? "#3A424A" : "#FFFFFF")
    readonly property color botonPulsado:  boceto ? "#DDDDDD" : (modoNoche ? "#525C66" : "#C9CFD4")
    readonly property color botonPrimario: boceto ? "#FFFFFF" : (modoNoche ? "#5B7183" : "#37424B")
    readonly property color textoPrimario: boceto ? "#000000" : "#FFFFFF"

    // ── Estados anormales (IEC 60073 / diseño de alarmas, entrega 3) ─────
    readonly property color critica:      boceto ? "#000000" : "#C62828"
    readonly property color criticaTexto: boceto ? "#000000" : (modoNoche ? "#FF8A80" : "#B71C1C")
    readonly property color criticaFondo: boceto ? "#FFFFFF" : (modoNoche ? "#4A1E1E" : "#FBE3E1")
    readonly property color aviso:        boceto ? "#000000" : "#F2A900"
    readonly property color avisoTexto:   boceto ? "#000000" : (modoNoche ? "#FFD166" : "#7A4A00")
    readonly property color avisoFondo:   boceto ? "#FFFFFF" : (modoNoche ? "#46391A" : "#FFF1CC")
    readonly property color info:         boceto ? "#000000" : "#1565C0"
    readonly property color infoTexto:    boceto ? "#000000" : (modoNoche ? "#90CAF9" : "#0D47A1")
    readonly property color infoFondo:    boceto ? "#FFFFFF" : (modoNoche ? "#1B3048" : "#E1ECFA")

    // ── Identidad de cada invernadero (tonos apagados: no compiten con las alarmas)
    function colorInv(n) {
        if (boceto) return "#000000"
        return n === 1 ? "#5D6F8F" : (n === 2 ? "#7B5F8C" : "#4C7E80")
    }

    // ── Colores de las series de las gráficas ────────────────────────────
    readonly property color serieInterior: boceto ? "#000000" : (modoNoche ? "#E8EBEE" : "#1A1E22")
    readonly property color serieExterior: boceto ? "#555555" : "#1565C0"
    readonly property color serieComparada: boceto ? "#999999" : "#7B5F8C"

    // ── Medidas (RNF-01: >= 10 mm en el panel ≈ 64 px en 7" a 1024 × 600) ─
    readonly property int alturaBoton:  panel ? 68 : 44
    readonly property int alturaBotonGrande: panel ? 80 : 52
    readonly property int separacion:   panel ? 12 : 12   // nunca menos: botones separados (RNF-02)
    readonly property int margen:       panel ? 12 : 20
    readonly property int radio:        6
    // v2 (tras la evaluación, problema 1 / H1): la cabecera sube de 64 a 80 px para
    // que sus botones midan 68 px (antes 56 px ≈ 8 mm) y se separen 12 px (antes 6–8 px)
    readonly property int alturaCabecera: panel ? 80 : 56
    readonly property int alturaBotonCabecera: panel ? 68 : 44
    readonly property int separacionCabecera: 12


    // ── Tipografía ───────────────────────────────────────────────────────
    readonly property string fuente: "Segoe UI, Noto Sans, DejaVu Sans, sans-serif"
    readonly property int fuentePequena: panel ? 15 : 13
    readonly property int fuenteBase:    panel ? 18 : 15
    readonly property int fuenteGrande:  panel ? 22 : 18
    readonly property int fuenteTitulo:  panel ? 24 : 22
    readonly property int fuenteValor:   panel ? 30 : 28

    // ── Ayudas ───────────────────────────────────────────────────────────
    function colorNivel(nivel) {
        if (nivel === "critica") return critica
        if (nivel === "aviso") return aviso
        if (nivel === "info") return info
        return borde
    }
    function textoNivel(nivel) {
        if (nivel === "critica") return criticaTexto
        if (nivel === "aviso") return avisoTexto
        if (nivel === "info") return infoTexto
        return texto
    }
    function fondoNivel(nivel) {
        if (nivel === "critica") return criticaFondo
        if (nivel === "aviso") return avisoFondo
        if (nivel === "info") return infoFondo
        return superficie
    }
    function palabraNivel(nivel) {
        if (nivel === "critica") return "Alarma"
        if (nivel === "aviso") return "Aviso"
        if (nivel === "info") return "Información"
        if (nivel === "sindatos") return "Sin datos"
        return "Normal"
    }
}
