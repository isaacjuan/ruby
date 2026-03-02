#!/usr/bin/env python3
"""
Interfaz interactiva para FreeCAD
Permite enviar comandos en tiempo real a FreeCAD
"""

import subprocess
import threading
import time
import os

class FreeCADInteractive:
    def __init__(self):
        self.process = None
        self.is_running = False

    def start(self):
        """Inicia FreeCAD en modo interactivo"""
        print("🚀 Iniciando FreeCAD interactivo...")

        # Script que mantiene FreeCAD vivo y receptivo
        interactive_script = '''
import sys
import time

print("FreeCAD Interactive Mode Ready")
print("Esperando comandos...")

# Mantener vivo
while True:
    try:
        time.sleep(0.1)
    except KeyboardInterrupt:
        print("Saliendo...")
        break
'''

        with open('/tmp/freecad_interactive.py', 'w') as f:
            f.write(interactive_script)

        # Iniciar FreeCAD
        self.process = subprocess.Popen(
            ['freecad', '/tmp/freecad_interactive.py'],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE
        )

        self.is_running = True
        time.sleep(3)  # Esperar que inicie

        print("✅ FreeCAD interactivo iniciado")

    def execute(self, python_code):
        """Ejecuta código Python en FreeCAD"""
        if not self.is_running:
            return "ERROR: FreeCAD no está ejecutándose"

        # Template con placeholder para el código
        template = '''import sys
try:
    {code}
    print("__SUCCESS__")
except Exception as e:
    print(f"__ERROR__: {{e}}")
'''

        # Indentar correctamente el código que se va a insertar
        indented_code = '\\n    '.join(python_code.split('\\n'))

        # Reemplazar el placeholder
        script_content = template.format(code=indented_code)

        script_path = f'/tmp/freecad_cmd_{int(time.time())}.py'
        with open(script_path, 'w') as f:
            f.write(script_content)

        # Ejecutar en nueva instancia de FreeCAD
        result = subprocess.run(
            ['freecad', script_path],
            capture_output=True,
            text=True,
            timeout=30
        )

        # Limpiar
        os.remove(script_path)

        # Procesar resultado
        if result.returncode == 0:
            output = result.stdout.strip()
            if "__SUCCESS__" in output:
                return "SUCCESS"
            elif "__ERROR__" in output:
                return output.split("__ERROR__: ")[-1]
            else:
                return output
        else:
            return f"ERROR: {result.stderr}"

    def create_cube(self, size=10, position=(0,0,0)):
        """Crea un cubo"""
        code = '''import FreeCAD
import Part

doc = FreeCAD.activeDocument()
if not doc:
    doc = FreeCAD.newDocument("Interactive")

box = Part.makeBox(''' + str(size) + ''', ''' + str(size) + ''', ''' + str(size) + ''')
box.translate(FreeCAD.Vector''' + str(position) + ''')
obj = doc.addObject("Part::Feature", "Cube_''' + str(size) + '''")
obj.Shape = box
doc.recompute()'''
        return self.execute(code)

    def create_sphere(self, radius=5, position=(0,0,0)):
        """Crea una esfera"""
        code = '''import FreeCAD
import Part

doc = FreeCAD.activeDocument()
if not doc:
    doc = FreeCAD.newDocument("Interactive")

sphere = Part.makeSphere(''' + str(radius) + ''')
sphere.translate(FreeCAD.Vector''' + str(position) + ''')
obj = doc.addObject("Part::Feature", "Sphere_''' + str(radius) + '''")
obj.Shape = sphere
doc.recompute()'''
        return self.execute(code)

    def save_document(self, filename=None):
        """Guarda el documento actual"""
        if not filename:
            filename = f"/tmp/interactive_{int(time.time())}.FCStd"

        code = '''import FreeCAD

doc = FreeCAD.activeDocument()
if doc:
    doc.saveAs("''' + filename + '''")
    print("Guardado: ''' + filename + '''")
else:
    print("No hay documento activo")'''
        result = self.execute(code)
        return filename if "Guardado" in str(result) else None

    def stop(self):
        """Detiene FreeCAD"""
        if self.process:
            self.process.terminate()
            self.process.wait()
            self.is_running = False

        if os.path.exists('/tmp/freecad_interactive.py'):
            os.remove('/tmp/freecad_interactive.py')

        print("🛑 FreeCAD detenido")

def interactive_session():
    """Sesión interactiva"""
    fc = FreeCADInteractive()

    try:
        fc.start()

        print("\\n" + "="*50)
        print("🛠️  FreeCAD Interactive Session")
        print("="*50)
        print("Comandos disponibles:")
        print("  cube <size> <x> <y> <z>    - Crear cubo")
        print("  sphere <radius> <x> <y> <z> - Crear esfera")
        print("  save [filename]             - Guardar documento")
        print("  help                        - Mostrar ayuda")
        print("  quit                        - Salir")
        print("="*50)

        while True:
            try:
                cmd = input("\\nFreeCAD> ").strip()

                if not cmd:
                    continue

                parts = cmd.split()

                if cmd == "quit":
                    break
                elif cmd == "help":
                    print("Comandos disponibles:")
                    print("  cube <size> <x> <y> <z>")
                    print("  sphere <radius> <x> <y> <z>")
                    print("  save [filename]")
                    print("  help, quit")
                elif parts[0] == "cube" and len(parts) >= 5:
                    size = float(parts[1])
                    pos = (float(parts[2]), float(parts[3]), float(parts[4]))
                    result = fc.create_cube(size, pos)
                    print(f"Resultado: {result}")
                elif parts[0] == "sphere" and len(parts) >= 5:
                    radius = float(parts[1])
                    pos = (float(parts[2]), float(parts[3]), float(parts[4]))
                    result = fc.create_sphere(radius, pos)
                    print(f"Resultado: {result}")
                elif parts[0] == "save":
                    filename = parts[1] if len(parts) > 1 else None
                    result = fc.save_document(filename)
                    print(f"Documento guardado: {result}")
                else:
                    print("❌ Comando desconocido. Usa 'help' para ver comandos disponibles.")

            except KeyboardInterrupt:
                print("\\n🛑 Interrumpido por usuario")
                break
            except Exception as e:
                print(f"❌ Error: {e}")

    finally:
        fc.stop()

if __name__ == "__main__":
    interactive_session()