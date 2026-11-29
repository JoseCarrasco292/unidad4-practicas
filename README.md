[readme (4).md](https://github.com/user-attachments/files/35565360/readme.4.md)
# Prácticas de la Unidad 4 — Lenguajes de Interfaz

**Alumno:** José Mario Carrasco Larios  
**Asignatura:** Lenguajes de Interfaz (SCC-1014)  
**Institución:** Tecnológico Nacional de México — Campus Culiacán  
**Docente:** Dr. José Luis Medina Jiménez  
**Entorno:** MASM x86 (32 bits), biblioteca Irvine32 y C en Visual Studio 2022 (`Debug`, `x86`)

---

## Estructura del repositorio

```text
Practicas_Unidad4/
├── README.md
├── 01_Posicionamiento_Cursor_Y_Colores/
│   └── Practica1_CursorYColores.asm
├── 02_Programacion_Hibrida_C_ASM/
│   ├── main.c
│   └── operaciones.asm
└── 03_Consulta_Y_Deteccion_Unidades/
    └── Practica3_DeteccionUnidades.asm
```

---

## Descripción de las prácticas

### 1. Posicionamiento del cursor y cambio de colores en consola
- **Archivo:** [01\_Posicionamiento\_Cursor\_Y\_Colores/Practica1\_CursorYColores.asm](https://www.google.com/search?q=01_Posicionamiento_Cursor_Y_Colores/Practica1_CursorYColores.asm)
- **Descripción:** Utiliza `Gotoxy` y `SetTextColor` de `Irvine32` para dibujar un encabezado en coordenadas fijas, mostrar combinaciones de color de texto y fondo según el estado del programa, y actualizar dinámicamente un mismo renglón de estado limpiando caracteres residuales antes de restaurar la configuración normal de la consola.

### 2. Programación híbrida entre C y ensamblador
- **Archivos:**
  - [02\_Programacion\_Hibrida\_C\_ASM/main.c](https://www.google.com/search?q=02_Programacion_Hibrida_C_ASM/main.c)
  - [02\_Programacion\_Hibrida\_C\_ASM/operaciones.asm](https://www.google.com/search?q=02_Programacion_Hibrida_C_ASM/operaciones.asm)
- **Descripción:** Integra un módulo principal en lenguaje C con rutinas escritas en ensamblador MASM x86 (32 bits) bajo la convención de llamada `cdecl` (`.model flat, C`). Desde C se capturan enteros y se define un arreglo para invocar `SumarEnteros`, `MultiplicarEnteros` y `SumarArreglo` (recorrido mediante puntero `ESI`) implementados en ensamblador.

### 3. Consulta de unidades de almacenamiento y detección de una nueva unidad
- **Archivo:** [03\_Consulta\_Y\_Deteccion\_Unidades/Practica3\_DeteccionUnidades.asm](https://www.google.com/search?q=03_Consulta_Y_Deteccion_Unidades/Practica3_DeteccionUnidades.asm)
- **Descripción:** Consulta las unidades lógicas conectadas en Windows mediante `GetLogicalDrives` (`kernel32.lib`), decodifica la máscara de bits de las letras `A:`–`Z:` y mantiene un monitoreo periódico con operaciones a nivel de bits (`NOT`, `AND`, `TEST`, `SHR`) para detectar en tiempo real la conexión o desconexión de una unidad (por ejemplo, una memoria USB). Presionar `ESC` finaliza el monitoreo.

---

## Instrucciones de compilación en Visual Studio 2022 (x86)

### Prácticas 1 y 3 (MASM + Irvine32)
1. Abrir un proyecto configurado para **MASM x86 (32 bits)** con `Irvine32` (plataforma **x86**, configuración **Debug**).
2. Agregar el archivo `.asm` correspondiente al proyecto.
3. Compilar (`Ctrl + Shift + B`) y ejecutar (`Ctrl + F5`).

### Práctica 2 (Programación híbrida C + MASM)
1. Crear un **Proyecto vacío de C/C++** en Visual Studio 2022 y seleccionar la plataforma **x86 (Win32)**.
2. Hacer clic derecho sobre el proyecto → **Dependencias de compilación → Personalizaciones de compilación...** y activar **masm (.targets, .props)**.
3. Agregar `main.c` y `operaciones.asm` a **Archivos de origen**.
4. Verificar en las propiedades de `operaciones.asm` que **Tipo de elemento** sea **Microsoft Macro Assembler**.
5. Compilar (`Ctrl + Shift + B`) y ejecutar (`Ctrl + F5`).
