#!/usr/bin/env python3
"""
Macros de FreeCAD para sólidos platónicos
Guarda este archivo en: ~/.local/share/FreeCAD/Macro/
O en: ~/snap/freecad/current/.local/share/FreeCAD/Macro/

Para cargarlo automáticamente al iniciar FreeCAD, agrégalo al startup.
"""

import FreeCAD as App
import FreeCADGui as Gui
import Part
import math

def create_solid(vertices, faces_indices, name="Solid", position=(0,0,0)):
    """
    Crea cualquier sólido platónico a partir de vértices y caras.

    Args:
        vertices: lista de App.Vector con coordenadas
        faces_indices: lista de tuplas (a,b,c) con índices de vértices
        name: nombre del objeto
        position: desplazamiento del sólido
    """
    # Crear documento si no existe
    doc = App.ActiveDocument
    if not doc:
        doc = App.newDocument(name)

    # Aplicar desplazamiento si se especifica
    if position != (0,0,0):
        offset = App.Vector(position[0], position[1], position[2])
        vertices = [v + offset for v in vertices]

    # Crear las caras
    faces = []
    for face_indices in faces_indices:
        # Crear wire (polígono cerrado) - funciona con cualquier número de vértices
        face_vertices = [vertices[i] for i in face_indices]
        # Cerrar el polígono volviendo al primer vértice
        face_vertices.append(face_vertices[0])
        wire = Part.makePolygon(face_vertices)
        # Crear cara a partir del wire
        face = Part.Face(wire)
        faces.append(face)

    # Crear shell (conjunto de caras)
    shell = Part.Shell(faces)

    # Crear sólido a partir del shell
    solid = Part.Solid(shell)

    # Crear objeto en el documento
    obj = doc.addObject("Part::Feature", name)
    obj.Shape = solid

    # Recomputar
    doc.recompute()

    # Ajustar vista (solo si hay una vista activa)
    try:
        if hasattr(Gui, 'activeDocument') and Gui.activeDocument():
            Gui.activeDocument().activeView().fitAll()
    except:
        pass  # Ignorar errores de vista

    print(f"✅ {name} creado con {len(vertices)} vértices y {len(faces_indices)} caras")
    return obj

def create_tetrahedron(edge=10, position=(0,0,0)):
    """Crea tetraedro regular"""
    k = edge / (2.0 * math.sqrt(2))

    vertices = [
        App.Vector(1*k, 1*k, 1*k),   # v0
        App.Vector(1*k, -1*k, -1*k), # v1
        App.Vector(-1*k, 1*k, -1*k), # v2
        App.Vector(-1*k, -1*k, 1*k)  # v3
    ]

    faces_indices = [
        (0, 1, 2), (0, 3, 1), (0, 2, 3), (1, 3, 2)
    ]

    return create_solid(vertices, faces_indices, "Tetrahedron", position)

def create_octahedron(edge=10, position=(0,0,0)):
    """Crea octaedro regular"""
    vertices = [
        App.Vector(edge/2, 0, 0),    # +X
        App.Vector(-edge/2, 0, 0),   # -X
        App.Vector(0, edge/2, 0),    # +Y
        App.Vector(0, -edge/2, 0),   # -Y
        App.Vector(0, 0, edge/2),    # +Z
        App.Vector(0, 0, -edge/2)    # -Z
    ]

    faces_indices = [
        (0, 2, 4), (0, 4, 3), (0, 3, 5), (0, 5, 2),
        (1, 2, 4), (1, 4, 3), (1, 3, 5), (1, 5, 2)
    ]

    return create_solid(vertices, faces_indices, "Octahedron", position)

def create_cube(edge=10, position=(0,0,0)):
    """Crea cubo (hexaedro)"""
    h = edge / 2
    vertices = [
        App.Vector(-h, -h, -h), App.Vector( h, -h, -h), App.Vector( h,  h, -h), App.Vector(-h,  h, -h),  # bottom
        App.Vector(-h, -h,  h), App.Vector( h, -h,  h), App.Vector( h,  h,  h), App.Vector(-h,  h,  h)   # top
    ]

    faces_indices = [
        (0, 1, 2, 3), (4, 5, 6, 7),  # bottom, top
        (0, 1, 5, 4), (1, 2, 6, 5),  # front, right
        (2, 3, 7, 6), (3, 0, 4, 7)   # back, left
    ]

    return create_solid(vertices, faces_indices, "Cube", position)

def clear_document():
    """Limpia todos los objetos del documento"""
    doc = App.ActiveDocument
    if doc:
        for obj in doc.Objects:
            doc.removeObject(obj.Name)
        doc.recompute()
        print("🧹 Documento limpiado")

# Función de prueba
def demo_solidos():
    """Demostración de todos los sólidos"""
    clear_document()

    create_tetrahedron(edge=15, position=(30, 0, 0))
    create_octahedron(edge=12, position=(0, 0, 0))
    create_cube(edge=10, position=(-30, 0, 0))

    print("🎯 Demo completada - 3 sólidos creados")

# Ejecutar demo si se corre directamente
if __name__ == "__main__":
    demo_solidos()