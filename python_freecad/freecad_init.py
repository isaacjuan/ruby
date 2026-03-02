#!/usr/bin/env python3
"""
Script de inicialización para FreeCAD
Carga automáticamente las macros de sólidos platónicos

Instalación:
1. Copia este archivo a: ~/.local/share/FreeCAD/Macro/
2. En FreeCAD: Edit → Preferences → General → Macro → Macro path
   Agrega la ruta donde guardaste freecad_macros.py
3. O simplemente ejecuta: exec(open('freecad_macros.py').read())
   en la consola de FreeCAD cada vez que lo abras
"""

# Este archivo se puede ejecutar directamente en FreeCAD:
# exec(open('freecad_init.py').read())

import sys
import os

# Agregar el directorio actual al path para encontrar freecad_macros.py
current_dir = os.path.dirname(os.path.abspath(__file__))
if current_dir not in sys.path:
    sys.path.insert(0, current_dir)

try:
    # Importar y ejecutar las macros
    exec(open(os.path.join(current_dir, 'freecad_macros.py')).read())
    print("✅ Macros de sólidos platónicos cargadas exitosamente")
    print("Funciones disponibles:")
    print("  - create_tetrahedron(edge=10, position=(0,0,0))")
    print("  - create_octahedron(edge=10, position=(0,0,0))")
    print("  - create_cube(edge=10, position=(0,0,0))")
    print("  - create_solid(vertices, faces_indices, name, position)")
    print("  - clear_document()")
    print("  - demo_solidos()")

except FileNotFoundError:
    print("❌ No se encontró freecad_macros.py en el directorio actual")
    print("Asegúrate de que ambos archivos estén en la misma carpeta")

except Exception as e:
    print(f"❌ Error cargando macros: {e}")