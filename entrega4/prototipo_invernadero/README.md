# Prototipo navegable del invernadero (entrega 4)

Interfaz Humano-Máquina · Tema A: invernadero automatizado · ETSINF, UPV.

Es un prototipo en **Qt Quick (QML) sin lógica**: no se conecta al simulador y no tiene modelo en C++.
Los datos son de ejemplo, cambian según el escenario y los cambios de estado se imitan con temporizadores.
En la entrega 5, el singleton `datos/Datos.qml` se sustituirá por el modelo en C++ conectado al simulador.

## Compilar y ejecutar en el laboratorio

1. Abre `InvernaderoProto.pro` en Qt Creator (Qt 6, el kit del laboratorio).
2. Compila y ejecuta. La ventana se abre como el **panel de la caseta (1024 × 600)**.
3. Para ver el **ordenador de la oficina (1920 × 1080)**, añade el argumento `--oficina`:
   *Proyectos → Ejecutar → Argumentos de la línea de comandos*.

Sin compilar, se puede probar con la herramienta `qml` que trae Qt 6:
`qml main.qml` (panel) o `qml main.qml -- --oficina` (oficina). En ese caso no se guarda el registro de la sesión.

## Durante la evaluación con usuarios

- **F2** o **Ctrl+M** abre el panel del evaluador, que hace de «mago de Oz». El participante no lo ve. Desde ahí se puede:
  - cargar los escenarios E1 (ronda), E2 (helada), E3 (calor) y E6 (bomba averiada);
  - provocar fallos (helada, bomba averiada, sensor sin datos, corte de agua, sin comunicación);
  - forzar el escalado de una alarma o hacer que la próxima orden «no responda»;
  - resolver los fallos;
  - cambiar de plataforma, de rol, de modo noche y de modo boceto;
  - marcar el inicio, el fin, los errores y las ayudas de cada tarea (T1–T4).
- Cada pulsación queda en `registro_sesion_AAAAMMDD_hhmmss.csv`, junto al ejecutable, con su hora.
  De ahí se sacan después los tiempos y los errores de cada tarea, sin cronómetro.
- **PIN de prueba del responsable: 1234.**
- **Esc** vuelve a la pantalla anterior.

## Estructura

```
main.qml              ventana, cabecera/navegación, banda de alarma, StackView
main.cpp              carga main.qml y guarda el registro de la sesión
estilo/Estilo.qml     guía de estilo común (singleton): colores ISA-101/IEC 60073, medidas, tipografía
datos/Datos.qml       datos simulados por escenario y acciones de ejemplo (singleton)
datos/Nav.qml         navegación entre contenedores y petición de confirmación (singleton)
componentes/          botones, iconos de estado, valores, banda de alarma, diálogo de confirmación,
                      detalle del evento, campo numérico validado, gráfica, panel del mago de Oz
pantallas/            un fichero por contenedor del diagrama de contenidos (entrega 3)
```

## Uso de IA

El código QML lo ha generado Claude (Anthropic) a partir de los contenedores, requisitos y escenarios del grupo
(entregas 1–3). El grupo lo ha revisado y lo ha organizado en componentes.
Debe declararse en la entrega, como piden las normas. No usa imágenes ni código de terceros:
los iconos se dibujan con `Canvas`.

## Versión 2 (tras la evaluación con usuarios)

Cambios hechos a partir de los problemas del apartado 4.6 del documento de la entrega 4:

| Problema | Cambio | Ficheros |
|---|---|---|
| 1. Botones de la cabecera pequeños con guantes (H1) | Los botones de la cabecera pasan de 56 px a 68 px de alto y la separación, de 6–8 px a 12 px (cabecera de 80 px) | `estilo/Estilo.qml`, `componentes/BotonCabecera.qml`, `main.qml` |
| 2. Duda en «Cerrando…» (H5) | El estado se muestra como «Orden enviada · Cerrando…», con barra de progreso, y los botones del equipo quedan deshabilitados con el motivo «En curso» | `pantallas/ControlManual.qml` |
| 3. Contador «Alarmas (n)» ambiguo (H4) | El contador se separa: ▲ n (alarmas críticas) y ◆ n (avisos), en la cabecera, la barra lateral y el inicio | `main.qml`, `pantallas/Principal.qml` |
| 4. Ventanas olvidadas en manual al acabar T3 | Al cabo de un rato en manual (30 s en el prototipo) aparece el aviso «Ventanas 1A y 1B siguen en manual» con el botón «Volver todo a automático», en la pantalla y en Alarmas. El botón «Volver a automático» es más grande, lleva icono y dice qué regla vuelve | `pantallas/ControlManual.qml`, `datos/Datos.qml`, `componentes/MagoDeOz.qml` |
| 5. Aviso externo poco visible (H6) | «Aviso externo» pasa a 17 px en negrita, con un icono de móvil dibujado con Canvas | `pantallas/Alarmas.qml` |
| H2. Marcas juntas en Tendencias | Área táctil de 44 × 44 px por marca; las actuaciones separadas menos de 10 min se agrupan en un marcador «▼ n» que abre un detalle con todas | `componentes/GraficaTendencia.qml`, `pantallas/Tendencias.qml` |

En el panel del evaluador (F2) hay un botón nuevo, «Forzar "sigue en manual"», para no tener que esperar al aviso durante la prueba.
