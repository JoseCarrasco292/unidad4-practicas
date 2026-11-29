; =============================================================================
; PRACTICA 3 - UNIDAD 4: CONSULTA DE UNIDADES Y DETECCION DE UNA NUEVA UNIDAD
; Asignatura: Lenguajes de Interfaz (SCC-1014)
; Alumno: Jose Mario Carrasco Larios
; Entorno: MASM x86 (32 bits) + Irvine32 en Visual Studio 2022 (Debug, x86)
; =============================================================================
; Descripcion:
;   Consulta las unidades logicas de almacenamiento disponibles en Windows
;   mediante la funcion GetLogicalDrives de la API Win32 (kernel32.lib) y
;   monitorea periodicamente cambios en la mascara de bits para detectar la
;   conexion de una nueva unidad (como una memoria USB) o su desconexion.
;
; Funcionamiento de bits de GetLogicalDrives:
;   - Devuelve en EAX una mascara de 32 bits (bit 0 = A:, bit 1 = B:, ...,
;     bit 25 = Z:).
;   - Nuevas unidades:     (NOT mascaraAnterior) AND mascaraActual
;   - Unidades retiradas:  (NOT mascaraActual)   AND mascaraAnterior
; =============================================================================

INCLUDE Irvine32.inc

; Prototipo de la API Win32 GetLogicalDrives (incluida en kernel32.lib)
GetLogicalDrives PROTO

; -----------------------------------------------------------------------------
; CONSTANTES
; -----------------------------------------------------------------------------
TOTAL_LETRAS        EQU 26
INTERVALO_MS        EQU 500
TECLA_ESC           EQU 1Bh

COLOR_NORMAL        EQU lightGray + (black * 16)
COLOR_TITULO        EQU lightCyan + (black * 16)
COLOR_UNIDAD_NUEVA  EQU lightGreen + (black * 16)
COLOR_UNIDAD_RETIR  EQU yellow + (black * 16)
COLOR_INFO          EQU white + (black * 16)

.data
strBanner1      BYTE "================================================================", 0
strBanner2      BYTE "  UNIDAD 4 - PRACTICA 3: CONSULTA Y DETECCION DE UNIDADES      ", 0
strBanner3      BYTE "  Alumno: Jose Mario Carrasco Larios  (MASM + Win32 API)       ", 0

strUnidadesIni  BYTE "Unidades de almacenamiento detectadas actualmente: ", 0
strNinguna      BYTE "(Ninguna)", 0
strSufijoUnidad BYTE ":\  ", 0

strMonitoreo    BYTE "Monitoreando conexion de nuevas unidades (ej. memoria USB)...", 0
strInstruccion  BYTE "Inserte o retire una unidad. Presione ESC para salir.", 0

strNuevaUnidad  BYTE "[+] Nueva unidad detectada: ", 0
strRetirada     BYTE "[-] Unidad desconectada:    ", 0
strListaActual  BYTE "    Unidades activas ahora: ", 0
strSaliendo     BYTE "Monitoreo finalizado por el usuario.", 0

mascaraAnterior DWORD 0
mascaraActual   DWORD 0
mascaraNuevas   DWORD 0
mascaraQuitadas DWORD 0

.code

; -----------------------------------------------------------------------------
; MostrarUnidadesDesdeMascara
;   Recorre los bits 0..25 de la mascara recibida en EAX y muestra cada letra
;   de unidad activa en formato "C:\  D:\  ".
; Entradas:
;   EAX = mascara de bits devuelta por GetLogicalDrives (o mascara diferencial)
; -----------------------------------------------------------------------------
MostrarUnidadesDesdeMascara PROC USES eax ebx ecx edx esi edi
    mov esi, eax                ; ESI = copia de la mascara de bits
    mov ecx, TOTAL_LETRAS       ; 26 letras posibles (A..Z)
    mov bl, 'A'                 ; Letra inicial
    xor edi, edi                ; Contador de unidades mostradas

RevisarBit:
    test esi, 1                 ; Verificar el bit menos significativo
    jz SiguienteLetra

    ; Imprimir "<Letra>:\  "
    mov al, bl
    call WriteChar
    mov edx, OFFSET strSufijoUnidad
    call WriteString
    inc edi

SiguienteLetra:
    shr esi, 1                  ; Desplazar para evaluar la siguiente unidad
    inc bl                      ; Siguiente letra ASCII
    loop RevisarBit

    cmp edi, 0
    jne FinMostrar
    mov edx, OFFSET strNinguna
    call WriteString

FinMostrar:
    ret
MostrarUnidadesDesdeMascara ENDP

; -----------------------------------------------------------------------------
; main
; -----------------------------------------------------------------------------
main PROC
    mov eax, COLOR_NORMAL
    call SetTextColor
    call Clrscr

    ; Mostrar encabezado
    mov eax, COLOR_TITULO
    call SetTextColor
    mov edx, OFFSET strBanner1
    call WriteString
    call Crlf
    mov edx, OFFSET strBanner2
    call WriteString
    call Crlf
    mov edx, OFFSET strBanner3
    call WriteString
    call Crlf
    mov edx, OFFSET strBanner1
    call WriteString
    call Crlf
    call Crlf

    ; 1. Consulta inicial de unidades disponibles
    invoke GetLogicalDrives
    mov mascaraAnterior, eax

    mov eax, COLOR_INFO
    call SetTextColor
    mov edx, OFFSET strUnidadesIni
    call WriteString

    mov eax, mascaraAnterior
    call MostrarUnidadesDesdeMascara
    call Crlf
    call Crlf

    ; 2. Iniciar ciclo de monitoreo
    mov eax, COLOR_NORMAL
    call SetTextColor
    mov edx, OFFSET strMonitoreo
    call WriteString
    call Crlf
    mov edx, OFFSET strInstruccion
    call WriteString
    call Crlf
    call Crlf

CicloMonitoreo:
    ; Verificar si el usuario presiono ESC (lectura no bloqueante)
    call ReadKey
    jz ConsultarUnidades
    cmp al, TECLA_ESC
    je SalirPrograma

ConsultarUnidades:
    invoke GetLogicalDrives
    mov mascaraActual, eax

    ; Detectar nuevas unidades: (NOT mascaraAnterior) AND mascaraActual
    mov eax, mascaraAnterior
    not eax
    and eax, mascaraActual
    mov mascaraNuevas, eax

    ; Detectar unidades retiradas: (NOT mascaraActual) AND mascaraAnterior
    mov eax, mascaraActual
    not eax
    and eax, mascaraAnterior
    mov mascaraQuitadas, eax

    ; Si hubo nueva unidad, notificar en verde claro
    cmp mascaraNuevas, 0
    je RevisarRetiradas

    mov eax, COLOR_UNIDAD_NUEVA
    call SetTextColor
    mov edx, OFFSET strNuevaUnidad
    call WriteString
    mov eax, mascaraNuevas
    call MostrarUnidadesDesdeMascara
    call Crlf

    mov eax, COLOR_NORMAL
    call SetTextColor
    mov edx, OFFSET strListaActual
    call WriteString
    mov eax, mascaraActual
    call MostrarUnidadesDesdeMascara
    call Crlf
    call Crlf

RevisarRetiradas:
    ; Si se desconecto una unidad, notificar en amarillo
    cmp mascaraQuitadas, 0
    je ActualizarMascara

    mov eax, COLOR_UNIDAD_RETIR
    call SetTextColor
    mov edx, OFFSET strRetirada
    call WriteString
    mov eax, mascaraQuitadas
    call MostrarUnidadesDesdeMascara
    call Crlf

    mov eax, COLOR_NORMAL
    call SetTextColor
    mov edx, OFFSET strListaActual
    call WriteString
    mov eax, mascaraActual
    call MostrarUnidadesDesdeMascara
    call Crlf
    call Crlf

ActualizarMascara:
    mov eax, mascaraActual
    mov mascaraAnterior, eax

    ; Pausa antes de la siguiente verificacion
    mov eax, INTERVALO_MS
    call Delay
    jmp CicloMonitoreo

SalirPrograma:
    call Crlf
    mov eax, COLOR_NORMAL
    call SetTextColor
    mov edx, OFFSET strSaliendo
    call WriteString
    call Crlf
    call WaitMsg

    exit
main ENDP

END main
