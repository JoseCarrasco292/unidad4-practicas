; =============================================================================
; PRACTICA 2 - UNIDAD 4: PROGRAMACION HIBRIDA ENTRE C Y ENSAMBLADOR (Archivo ASM)
; Asignatura: Lenguajes de Interfaz (SCC-1014)
; Alumno: Jose Mario Carrasco Larios
; Entorno: MASM x86 (32 bits) en Visual Studio 2022 (Win32 / x86)
; =============================================================================
; Descripcion:
;   Implementa rutinas en ensamblador x86 (32 bits) con convencion de llamada
;   C (cdecl) para ser enlazadas y llamadas desde main.c:
;     - SumarEnteros(int a, int b)
;     - MultiplicarEnteros(int a, int b)
;     - SumarArreglo(const int *arreglo, int longitud)
;
; Nota sobre convencion cdecl (.model flat, C):
;   - MASM agrega automaticamente el guion bajo inicial (_) a los simbolos.
;   - El valor de retorno se entrega en el registro EAX.
;   - Se preservan los registros no volatiles utilizados (USES esi).
; =============================================================================

.386
.model flat, C

.code

; -----------------------------------------------------------------------------
; SumarEnteros
;   Calcula la suma de dos enteros con signo de 32 bits.
; Parametros:
;   a (SDWORD), b (SDWORD)
; Retorno:
;   EAX = a + b
; -----------------------------------------------------------------------------
SumarEnteros PROC a:SDWORD, b:SDWORD
    mov eax, a
    add eax, b
    ret
SumarEnteros ENDP

; -----------------------------------------------------------------------------
; MultiplicarEnteros
;   Calcula el producto con signo de dos enteros de 32 bits.
; Parametros:
;   a (SDWORD), b (SDWORD)
; Retorno:
;   EAX = a * b
; -----------------------------------------------------------------------------
MultiplicarEnteros PROC a:SDWORD, b:SDWORD
    mov eax, a
    imul eax, b
    ret
MultiplicarEnteros ENDP

; -----------------------------------------------------------------------------
; SumarArreglo
;   Recorre un arreglo de enteros de 32 bits usando ESI y devuelve la suma.
; Parametros:
;   ptrArreglo (PTR SDWORD) : direccion base del arreglo en memoria
;   longitud   (SDWORD)     : numero de elementos
; Retorno:
;   EAX = suma acumulada (0 si longitud <= 0 o puntero nulo)
; -----------------------------------------------------------------------------
SumarArreglo PROC USES esi, ptrArreglo:PTR SDWORD, longitud:SDWORD
    xor eax, eax                ; Acumulador en 0
    mov ecx, longitud
    cmp ecx, 0
    jle FinSuma                 ; Si longitud <= 0, regresar 0

    mov esi, ptrArreglo
    cmp esi, 0
    je FinSuma                  ; Proteccion contra puntero nulo

CicloSuma:
    add eax, SDWORD PTR [esi]   ; Sumar elemento actual (4 bytes)
    add esi, 4                  ; Avanzar al siguiente entero
    loop CicloSuma

FinSuma:
    ret
SumarArreglo ENDP

END
