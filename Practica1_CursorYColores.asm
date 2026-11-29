; =============================================================================
; PRACTICA 1 - UNIDAD 4: POSICIONAMIENTO DEL CURSOR Y CAMBIO DE COLORES
; Asignatura: Lenguajes de Interfaz (SCC-1014)
; Alumno: Jose Mario Carrasco Larios
; Entorno: MASM x86 (32 bits) + Irvine32 en Visual Studio 2022 (Debug, x86)
; =============================================================================
; Descripcion:
;   Demuestra el control de la consola en Windows utilizando las rutinas
;   Gotoxy y SetTextColor de la biblioteca Irvine32:
;     1. Dibuja un encabezado con marco en coordenadas fijas.
;     2. Muestra una paleta de estados con distintas combinaciones de
;        color de texto (primer plano) y fondo.
;     3. Actualiza un renglon fijo de estado sobrescribiendo el campo
;        completo para evitar caracteres residuales.
;     4. Restaura los colores predeterminados antes de finalizar.
; =============================================================================

INCLUDE Irvine32.inc

; -----------------------------------------------------------------------------
; CONSTANTES DE COLORES (primer plano + fondo * 16)
; -----------------------------------------------------------------------------
COLOR_NORMAL        EQU lightGray + (black * 16)
COLOR_ENCABEZADO    EQU white + (blue * 16)
COLOR_MARCO         EQU lightCyan + (black * 16)
COLOR_ESPERA        EQU lightGray + (black * 16)
COLOR_DETECTADO     EQU lightCyan + (black * 16)
COLOR_PROCESO       EQU white + (blue * 16)
COLOR_EXITO         EQU lightGreen + (black * 16)
COLOR_ADVERTENCIA   EQU yellow + (black * 16)
COLOR_ERROR         EQU lightRed + (black * 16)

; -----------------------------------------------------------------------------
; COORDENADAS DE CONSOLA (X = columna en DL, Y = fila en DH)
; -----------------------------------------------------------------------------
COL_MARGEN          EQU 4
FILA_BORDE_SUP      EQU 2
FILA_TITULO         EQU 3
FILA_SUBTITULO      EQU 4
FILA_BORDE_INF      EQU 5

FILA_SECCION_COLOR  EQU 7
FILA_SECCION_ESTADO EQU 15
FILA_ESTADO_ACTIVO  EQU 17
FILA_SALIDA         EQU 20

.data
strBorde        BYTE "+------------------------------------------------------------+", 0
strTitulo       BYTE "|   UNIDAD 4 - PRACTICA 1: CURSOR Y COLORES EN CONSOLA      |", 0
strSubtitulo    BYTE "|   Alumno: Jose Mario Carrasco Larios  (MASM + Irvine32)   |", 0

strSecColores   BYTE "1) Demostracion de combinaciones de color en coordenadas fijas:", 0
strColor1       BYTE "[Gris claro / Negro]   -> Estado en espera", 0
strColor2       BYTE "[Cian claro / Negro]   -> Dispositivo detectado", 0
strColor3       BYTE "[Blanco / Azul]        -> Lectura o proceso en curso", 0
strColor4       BYTE "[Verde claro / Negro]  -> Operacion completada con exito", 0
strColor5       BYTE "[Amarillo / Negro]     -> Advertencia del sistema", 0
strColor6       BYTE "[Rojo claro / Negro]   -> Error de ejecucion", 0

strSecEstado    BYTE "2) Actualizacion dinamica en un mismo renglon (Gotoxy):", 0
strLimpiarLinea BYTE "                                                            ", 0

strEstado1      BYTE "Estado: Esperando conexion de dispositivo...", 0
strEstado2      BYTE "Estado: Dispositivo reconocido en consola.", 0
strEstado3      BYTE "Estado: Procesando datos en posicion fija...", 0
strEstado4      BYTE "Estado: Proceso finalizado correctamente.", 0

.code

; -----------------------------------------------------------------------------
; EscribirEnPosicion
;   Posiciona el cursor en (DL, DH), aplica el color en EAX y escribe la
;   cadena apuntada por EDX.
; Entradas:
;   DL  = columna (X)
;   DH  = fila (Y)
;   EAX = atributo de color (SetTextColor)
;   EDX = OFFSET de cadena terminada en 0
; -----------------------------------------------------------------------------
EscribirEnPosicion PROC
    call Gotoxy
    call SetTextColor
    call WriteString
    ret
EscribirEnPosicion ENDP

; -----------------------------------------------------------------------------
; ActualizarEstadoFijo
;   Limpia el renglon fijo de estado y escribe el nuevo mensaje con su color
;   correspondiente para evitar caracteres sobrantes de mensajes anteriores.
; Entradas:
;   EAX = atributo de color del nuevo estado
;   EDX = OFFSET del mensaje a mostrar
; -----------------------------------------------------------------------------
ActualizarEstadoFijo PROC USES eax edx
    push eax
    push edx

    ; Limpiar el campo completo en la fila de estado con color normal
    mov dl, COL_MARGEN
    mov dh, FILA_ESTADO_ACTIVO
    mov eax, COLOR_NORMAL
    mov edx, OFFSET strLimpiarLinea
    call EscribirEnPosicion

    ; Escribir el mensaje actualizado en la misma coordenada
    pop edx
    pop eax
    mov dl, COL_MARGEN
    mov dh, FILA_ESTADO_ACTIVO
    call EscribirEnPosicion
    ret
ActualizarEstadoFijo ENDP

; -----------------------------------------------------------------------------
; DibujarEncabezado
;   Muestra un recuadro con titulo y datos del alumno en la parte superior.
; -----------------------------------------------------------------------------
DibujarEncabezado PROC
    mov dl, COL_MARGEN
    mov dh, FILA_BORDE_SUP
    mov eax, COLOR_MARCO
    mov edx, OFFSET strBorde
    call EscribirEnPosicion

    mov dl, COL_MARGEN
    mov dh, FILA_TITULO
    mov eax, COLOR_ENCABEZADO
    mov edx, OFFSET strTitulo
    call EscribirEnPosicion

    mov dl, COL_MARGEN
    mov dh, FILA_SUBTITULO
    mov eax, COLOR_ENCABEZADO
    mov edx, OFFSET strSubtitulo
    call EscribirEnPosicion

    mov dl, COL_MARGEN
    mov dh, FILA_BORDE_INF
    mov eax, COLOR_MARCO
    mov edx, OFFSET strBorde
    call EscribirEnPosicion
    ret
DibujarEncabezado ENDP

; -----------------------------------------------------------------------------
; MostrarPaletaEstados
;   Imprime seis ejemplos de colores en filas consecutivas usando Gotoxy.
; -----------------------------------------------------------------------------
MostrarPaletaEstados PROC
    mov dl, COL_MARGEN
    mov dh, FILA_SECCION_COLOR
    mov eax, COLOR_ADVERTENCIA
    mov edx, OFFSET strSecColores
    call EscribirEnPosicion

    mov dl, COL_MARGEN + 2
    mov dh, FILA_SECCION_COLOR + 1
    mov eax, COLOR_ESPERA
    mov edx, OFFSET strColor1
    call EscribirEnPosicion

    mov dl, COL_MARGEN + 2
    mov dh, FILA_SECCION_COLOR + 2
    mov eax, COLOR_DETECTADO
    mov edx, OFFSET strColor2
    call EscribirEnPosicion

    mov dl, COL_MARGEN + 2
    mov dh, FILA_SECCION_COLOR + 3
    mov eax, COLOR_PROCESO
    mov edx, OFFSET strColor3
    call EscribirEnPosicion

    mov dl, COL_MARGEN + 2
    mov dh, FILA_SECCION_COLOR + 4
    mov eax, COLOR_EXITO
    mov edx, OFFSET strColor4
    call EscribirEnPosicion

    mov dl, COL_MARGEN + 2
    mov dh, FILA_SECCION_COLOR + 5
    mov eax, COLOR_ADVERTENCIA
    mov edx, OFFSET strColor5
    call EscribirEnPosicion

    mov dl, COL_MARGEN + 2
    mov dh, FILA_SECCION_COLOR + 6
    mov eax, COLOR_ERROR
    mov edx, OFFSET strColor6
    call EscribirEnPosicion
    ret
MostrarPaletaEstados ENDP

; -----------------------------------------------------------------------------
; main
; -----------------------------------------------------------------------------
main PROC
    mov eax, COLOR_NORMAL
    call SetTextColor
    call Clrscr

    ; 1. Dibujar encabezado en coordenadas fijas
    call DibujarEncabezado

    ; 2. Mostrar paleta de colores en posiciones especificas
    call MostrarPaletaEstados

    ; 3. Demostrar cambio dinamico de texto y color en una misma linea
    mov dl, COL_MARGEN
    mov dh, FILA_SECCION_ESTADO
    mov eax, COLOR_ADVERTENCIA
    mov edx, OFFSET strSecEstado
    call EscribirEnPosicion

    mov eax, COLOR_ESPERA
    mov edx, OFFSET strEstado1
    call ActualizarEstadoFijo
    mov eax, 1200
    call Delay

    mov eax, COLOR_DETECTADO
    mov edx, OFFSET strEstado2
    call ActualizarEstadoFijo
    mov eax, 1200
    call Delay

    mov eax, COLOR_PROCESO
    mov edx, OFFSET strEstado3
    call ActualizarEstadoFijo
    mov eax, 1200
    call Delay

    mov eax, COLOR_EXITO
    mov edx, OFFSET strEstado4
    call ActualizarEstadoFijo

    ; 4. Restaurar color normal y esperar confirmacion para salir
    mov dl, COL_MARGEN
    mov dh, FILA_SALIDA
    call Gotoxy
    mov eax, COLOR_NORMAL
    call SetTextColor
    call WaitMsg

    exit
main ENDP

END main
