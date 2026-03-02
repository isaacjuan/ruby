#!/bin/bash
# ============================================
# Ejecutar tetraedro en FreeCAD de forma confiable
# ============================================

echo "🚀 Creando tetraedro en FreeCAD..."

# Verificar FreeCAD
if ! command -v freecad &> /dev/null; then
    echo "❌ FreeCAD no instalado. Ejecuta: sudo pacman -S freecad"
    exit 1
fi

# Ejecutar código Python directamente en FreeCAD
freecad -c "
import FreeCAD
import Part
import math

print('Creando tetraedro...')

# Crear documento
doc = FreeCAD.newDocument('Tetrahedron')

# Calcular vértices del tetraedro
k = 5 / (2.0 * math.sqrt(2))
vertices = [
    (10 + 1*k, 10 + 1*k, 0 + 1*k),
    (10 + 1*k, 10 - 1*k, 0 - 1*k),
    (10 - 1*k, 10 + 1*k, 0 - 1*k),
    (10 - 1*k, 10 - 1*k, 0 + 1*k)
]

# Crear caras triangulares
faces = [
    [vertices[0], vertices[1], vertices[2]],
    [vertices[0], vertices[3], vertices[1]],
    [vertices[0], vertices[2], vertices[3]],
    [vertices[1], vertices[3], vertices[2]]
]

# Crear sólido
triangles = []
for face in faces:
    triangles.append(Part.Face(Part.makePolygon(face + [face[0]])))

shell = Part.Shell(triangles)
solid = Part.Solid(shell)

# Crear objeto
obj = doc.addObject('Part::Feature', 'Tetrahedron')
obj.Shape = solid
doc.recompute()

# Guardar
doc.saveAs('/tmp/tetrahedron.FCStd')
print('✅ Tetraedro guardado en /tmp/tetrahedron.FCStd')
"

echo ""
echo "✅ Tetraedro creado exitosamente!"
echo "📂 Archivo: /tmp/tetrahedron.FCStd"
echo "👀 Ver con: freecad /tmp/tetrahedron.FCStd"