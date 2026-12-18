// main.qml — ventana principal del prototipo navegable (entrega 4)
// Interfaz Humano-Máquina · Tema A: invernadero automatizado
//
// Plataformas (RF-08): panel táctil de la caseta 1024 × 600 (por defecto)
// y ordenador de la oficina 1920 × 1080 (argumento --oficina, o desde el
// panel del mago de Oz con F2).
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "estilo"
import "datos"
import "componentes"

ApplicationWindow {
    id: app
    readonly property bool oficina: Qt.application.arguments.indexOf("--oficina") >= 0
    width: oficina ? 1920 : 1024
    height: oficina ? 1080 : 600
    minimumWidth: 1024
    minimumHeight: 600
    visible: true
    title: "Invernaderos · prototipo navegable (entrega 4 · v2 tras la evaluación)"
    color: Estilo.fondo
    font.family: Estilo.fuente

    property string pantallaActual: "Principal"

    // v2 (problema 3 / H4): el contador ya no mezcla alarmas y avisos.
    // ▲ = alarmas críticas (rojo), ◆ = avisos (ámbar). Forma + número + color.
    function contadorAlarmas() {
        var c = Datos.cuenta("critica"), a = Datos.cuenta("aviso"), r = []
        if (c) r.push("▲ " + c)
        if (a) r.push("◆ " + a)
        return r.length ? "  " + r.join("  ") : ""
    }
    readonly property bool esPanel: Estilo.panel

    Component.onCompleted: {
        Estilo.panel = !oficina
        Datos.plataforma = oficina ? "oficina" : "panel"
        if (oficina) { Datos.rol = "responsable"; Datos.usuario = "Marta" }
        Datos.registrar("inicio", Datos.plataforma)
    }

    function cambiarPlataforma(aOficina) {
        Estilo.panel = !aOficina
        Datos.plataforma = aOficina ? "oficina" : "panel"
        width = aOficina ? 1920 : 1024
        height = aOficina ? 1080 : 600
        pila.clear(); pila.push(Qt.resolvedUrl("pantallas/Principal.qml"))
    }

    // ── Navegación (enlaces del diagrama de contenidos) ──────────────────
    function ir(pantalla, props) {
        Datos.registrar("navegar", pantalla)
        var url = Qt.resolvedUrl("pantallas/" + pantalla + ".qml")
        if (pantalla === "Principal") { pila.pop(null); return }
        pila.push(url, props || {})
    }
    Connections {
        target: Nav
        function onIr(pantalla, propiedades) { app.ir(pantalla, propiedades) }
        function onAtras() { if (pila.depth > 1) pila.pop() }
        function onInicio() { pila.pop(null) }
        function onConfirmar(titulo, texto, textoSi, peligro) { confirmacion.abrir(titulo, texto, textoSi, peligro) }
        function onVerEvento(evento) { detalle.abrir(evento) }
    }

    Shortcut { sequences: ["F2", "Ctrl+M"]; onActivated: mago.open() }
    Shortcut { sequence: "Esc"; onActivated: if (pila.depth > 1) pila.pop() }

    // ── Estructura: cabecera + (barra lateral en oficina) + banda de alarma + contenido
    RowLayout {
        anchors.fill: parent
        spacing: 0

        // Barra lateral (solo oficina)
        Rectangle {
            visible: !app.esPanel
            Layout.fillHeight: true
            Layout.preferredWidth: 250
            color: Estilo.cabecera
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10
                Text { text: "Invernaderos"; color: Estilo.textoCabecera; font.pixelSize: 22; font.bold: true; font.family: Estilo.fuente }
                Text { text: "Oficina · " + (Datos.esResponsable ? "Responsable" : "Operario") + " (" + Datos.usuario + ")"; color: Estilo.textoCabecera; opacity: 0.8; font.pixelSize: 14; font.family: Estilo.fuente }
                Item { Layout.preferredHeight: 8 }
                Repeater {
                    model: navModelo
                    delegate: Boton {
                        Layout.fillWidth: true
                        texto: modelData.texto + (modelData.p === "Alarmas" ? app.contadorAlarmas() : "")
                        tipo: modelData.p === "Alarmas" && Datos.cuenta("critica") ? "critico" : "normal"
                        marcado: app.pantallaActual === modelData.p && tipo !== "critico"
                        habilitado: !modelData.resp || Datos.esResponsable
                        motivo: "Solo responsable"
                        onPulsado: app.ir(modelData.p)
                    }
                }
                Item { Layout.fillHeight: true }
                Boton { Layout.fillWidth: true; texto: Datos.esResponsable ? "Cerrar sesión de responsable" : "Identificarse"; onPulsado: app.ir("Identificarse") }
                Boton { Layout.fillWidth: true; texto: Estilo.modoNoche ? "Modo día" : "Modo noche"; onPulsado: Estilo.modoNoche = !Estilo.modoNoche }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            // ── Cabecera ────────────────────────────────────────────────
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: Estilo.alturaCabecera
                color: Estilo.cabecera
                border.width: Estilo.boceto ? 1 : 0
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 6; anchors.rightMargin: 6
                    spacing: Estilo.separacionCabecera     // v2: 12 px (problema 1)
                    BotonCabecera {
                        visible: pila.depth > 1
                        texto: "‹ Atrás"
                        onPulsado: pila.pop()
                    }
                    Text {
                        Layout.fillWidth: true
                        Layout.leftMargin: 6
                        text: pila.currentItem && pila.currentItem.titulo ? pila.currentItem.titulo : ""
                        color: Estilo.textoCabecera
                        font.pixelSize: Estilo.fuenteTitulo; font.bold: true; font.family: Estilo.fuente
                        elide: Text.ElideRight
                    }
                    Repeater {
                        model: app.esPanel ? navModelo : []
                        delegate: BotonCabecera {
                            texto: modelData.corto + (modelData.p === "Alarmas" ? app.contadorAlarmas() : "")
                            alerta: modelData.p === "Alarmas" && Datos.cuenta("critica") > 0
                            activo: app.pantallaActual === modelData.p
                            habilitado: !modelData.resp || Datos.esResponsable
                            onPulsado: app.ir(modelData.p)
                        }
                    }
                    // Reloj y rol: abre «Identificarse»
                    Rectangle {
                        Layout.preferredWidth: app.esPanel ? 108 : 190
                        Layout.preferredHeight: Estilo.alturaBotonCabecera
                        color: zonaRol.pressed ? Estilo.botonPulsado : "transparent"
                        radius: Estilo.radio
                        border.color: Estilo.textoCabecera; border.width: app.esPanel ? 1 : 0
                        Column {
                            anchors.centerIn: parent
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: Datos.hora; color: Estilo.textoCabecera; font.pixelSize: Estilo.fuenteGrande; font.bold: true; font.family: Estilo.fuente }
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: Datos.esResponsable ? "Responsable" : "Operario"; color: Estilo.textoCabecera; font.pixelSize: Estilo.fuentePequena - 1; font.family: Estilo.fuente }
                        }
                        MouseArea { id: zonaRol; anchors.fill: parent; onClicked: { Datos.registrar("pulsar", "reloj/rol"); app.ir("Identificarse") } }
                    }
                }
            }

            // ── Banda de alarma crítica (visible en todas las pantallas salvo Alarmas)
            BandaAlarma {
                Layout.fillWidth: true
                visible: Datos.criticaPrincipal() !== null && app.pantallaActual !== "Alarmas"
            }

            // ── Contenido ───────────────────────────────────────────────
            StackView {
                id: pila
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                Component.onCompleted: push(Qt.resolvedUrl("pantallas/Principal.qml"))
                onCurrentItemChanged: if (currentItem) app.pantallaActual = currentItem.nombre || ""
                // Transiciones cortas: la respuesta debe parecer inmediata (RNF-07)
                pushEnter: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 90 } }
                pushExit: Transition { NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 60 } }
                popEnter: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 90 } }
                popExit: Transition { NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 60 } }
            }
        }
    }

    property var navModelo: [
        { p: "Principal", texto: "Inicio", corto: "Inicio", resp: false },
        { p: "Alarmas", texto: "Alarmas", corto: "Alarmas", resp: false },
        { p: "Tendencias", texto: "Tendencias", corto: "Tendencias", resp: false },
        { p: "Historico", texto: "Histórico", corto: "Histórico", resp: false },
        { p: "Programacion", texto: "Programación de riego y clima", corto: "Programar", resp: true }
    ]

    // ── Mensajes breves (toast) ──────────────────────────────────────────
    Rectangle {
        id: toast
        property string nivel: "info"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 16
        width: Math.min(parent.width - 40, txtToast.implicitWidth + 80)
        height: Math.max(52, txtToast.implicitHeight + 20)
        radius: Estilo.radio
        color: Estilo.fondoNivel(nivel)
        border.color: Estilo.colorNivel(nivel); border.width: 2
        visible: opacity > 0
        opacity: 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
        Row {
            anchors.centerIn: parent
            spacing: 10
            IconoEstado { nivel: toast.nivel; anchors.verticalCenter: parent.verticalCenter }
            Text { id: txtToast; width: Math.min(implicitWidth, toast.parent.width - 140); wrapMode: Text.WordWrap; color: Estilo.texto; font.pixelSize: Estilo.fuenteBase; font.family: Estilo.fuente; anchors.verticalCenter: parent.verticalCenter }
        }
        Timer { id: tToast; interval: 4500; onTriggered: toast.opacity = 0 }
        Connections {
            target: Datos
            function onAviso(texto, nivel) { txtToast.text = texto; toast.nivel = nivel; toast.opacity = 1; tToast.restart() }
        }
    }

    // ── Simulación del aviso externo (contenedor «Avisar de una alarma», RF-15/RF-16)
    Rectangle {
        id: movil
        anchors.right: parent.right; anchors.top: parent.top
        anchors.margins: 12; anchors.topMargin: Estilo.alturaCabecera + 72
        width: 330; height: colMovil.implicitHeight + 24
        radius: 14
        color: "#202428"; border.color: "#8A949C"; border.width: 2
        visible: opacity > 0; opacity: 0
        Behavior on opacity { NumberAnimation { duration: 200 } }
        Column {
            id: colMovil
            x: 14; y: 12; width: parent.width - 28; spacing: 4
            Text { text: "SIMULACIÓN · móvil del encargado"; color: "#B8C0C7"; font.pixelSize: 12; font.family: Estilo.fuente }
            Text { id: txtMovil; width: parent.width; wrapMode: Text.WordWrap; color: "#FFFFFF"; font.pixelSize: 15; font.bold: true; font.family: Estilo.fuente }
            Text { text: "Notificación + sonido. Si no hay acuse: repetición y aviso a una segunda persona."; width: parent.width; wrapMode: Text.WordWrap; color: "#B8C0C7"; font.pixelSize: 12; font.family: Estilo.fuente }
        }
        MouseArea { anchors.fill: parent; onClicked: movil.opacity = 0 }
        Timer { id: tMovil; interval: 7000; onTriggered: movil.opacity = 0 }
        Connections {
            target: Datos
            function onAvisoExterno(texto) { txtMovil.text = texto; movil.opacity = 1; tMovil.restart() }
        }
    }

    DialogoConfirmar { id: confirmacion }
    DetalleEvento { id: detalle }
    MagoDeOz { id: mago }
}
