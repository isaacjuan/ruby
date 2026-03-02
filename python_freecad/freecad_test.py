#!/usr/bin/env python3
"""
Script de prueba para las macros de sólidos platónicos en FreeCAD

Ejecución:
1. Abre FreeCAD
2. Ejecuta en la consola: exec(open('freecad_test.py').read())
3. O desde terminal: freecad -c "exec(open('freecad_test.py').read())"

Este script prueba todas las funciones disponibles y crea una escena de demostración.
"""

import sys
import os

# Determinar el directorio actual (funciona tanto en consola como en -c)
try:
    current_dir = os.path.dirname(os.path.abspath(__file__))
except NameError:
    # Cuando se ejecuta con freecad -c, __file__ no existe
    current_dir = os.getcwd()

if current_dir not in sys.path:
    sys.path.insert(0, current_dir)

def test_macros():
    """Prueba todas las funciones de las macros"""
    print("🧪 Probando macros de sólidos platónicos...")

    try:
        # Verificar que el archivo existe
        macro_path = os.path.join(current_dir, 'python_freecad', 'freecad_macros.py')
        print(f"📁 Buscando macros en: {macro_path}")
        if not os.path.exists(macro_path):
            raise FileNotFoundError(f"No se encontró {macro_path}")

        # Cargar las macros en el scope global
        print("📖 Cargando archivo de macros...")
        with open(macro_path, 'r') as f:
            macro_code = f.read()

        print("⚙️ Ejecutando código de macros en scope global...")
        exec(macro_code, globals())
        print("✅ Macros cargadas correctamente")

        # Verificar que las funciones existen
        print("🔍 Verificando funciones...")
        required_functions = ['clear_document', 'create_tetrahedron', 'create_octahedron', 'create_cube', 'demo_solidos']
        for func_name in required_functions:
            if func_name not in globals():
                raise NameError(f"Función {func_name} no encontrada en globals() después de cargar macros")

        print("✅ Todas las funciones verificadas")

        # Limpiar documento
        clear_document()
        print("✅ Documento limpiado")

        # Crear tetraedro
        tetra = create_tetrahedron(edge=15, position=(-30, 0, 0))
        print(f"✅ Tetraedro creado: {tetra.Label}")

        # Crear octaedro
        octa = create_octahedron(edge=15, position=(0, 0, 0))
        print(f"✅ Octaedro creado: {octa.Label}")

        # Crear cubo
        cube = create_cube(edge=15, position=(30, 0, 0))
        print(f"✅ Cubo creado: {cube.Label}")

        # Ejecutar demo
        print("🎬 Ejecutando demo de sólidos...")
        demo_solidos()

        print("🎉 ¡Todas las pruebas pasaron exitosamente!")
        print("Revisa la vista 3D para ver los sólidos creados")

    except Exception as e:
        print(f"❌ Error en las pruebas: {e}")
        import traceback
        traceback.print_exc()

def test_manual_creation():
    """Prueba la creación manual usando create_solid"""
    print("🔧 Probando creación manual de sólidos...")

    try:
        # Definir un octaedro manualmente (convertir a App.Vector)
        octa_vertices = [
            App.Vector(10, 0, 0), App.Vector(-10, 0, 0),
            App.Vector(0, 10, 0), App.Vector(0, -10, 0),
            App.Vector(0, 0, 10), App.Vector(0, 0, -10)
        ]

        octa_faces = [
            [0, 2, 4], [0, 4, 3], [0, 3, 5], [0, 5, 2],
            [1, 2, 4], [1, 4, 3], [1, 3, 5], [1, 5, 2]
        ]

        octa = create_solid(octa_vertices, octa_faces, "OctaedroManual", (0, 30, 0))
        print(f"✅ Octaedro manual creado: {octa.Label}")

    except Exception as e:
        print(f"❌ Error en creación manual: {e}")

if __name__ == "__main__":
    print("🚀 Iniciando pruebas de FreeCAD macros...")
    test_macros()
    test_manual_creation()
    print("🏁 Pruebas completadas")