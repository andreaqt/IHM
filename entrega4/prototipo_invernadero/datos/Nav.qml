// Nav.qml — navegación entre contenedores (enlaces del diagrama de contenidos)
// Las pantallas piden ir a otro contenedor con Nav.ir(); main.qml las apila
// en el StackView (enlace ►) o abre un diálogo encima (enlace ►►).
pragma Singleton
import QtQuick

QtObject {
    signal ir(string pantalla, var propiedades)
    signal atras()
    signal inicio()
    signal confirmar(string titulo, string texto, string textoSi, bool peligro)
    signal verEvento(var evento)
    property var alConfirmar: null

    // Pide confirmación (RF-05, contenedor «Confirmar acción»)
    function pedirConfirmacion(titulo, texto, textoSi, funcion, peligro) {
        alConfirmar = funcion
        confirmar(titulo, texto, textoSi, peligro === undefined ? true : peligro)
    }
}
