#!/usr/bin/env python3
"""
Port de auto_acad_tetrahedro.rb a OpenSCAD usando solidpython
Requiere: pacman -S openscad python-solidpython
"""

from solid import *
from solid.utils import *
import math

def tetrahedron_solid(center=(0,0,0), edge_length=5):
    """
    Crea un tetraedro regular usando OpenSCAD/solidpython
    """
    # Calcular coordenadas de vértices
    k = edge_length / (2.0 * math.sqrt(2))

    vertices = [
        (center[0] + 1*k, center[1] + 1*k, center[2] + 1*k),   # v0
        (center[0] + 1*k, center[1] - 1*k, center[2] - 1*k),   # v1
        (center[0] - 1*k, center[1] + 1*k, center[2] - 1*k),   # v2
        (center[0] - 1*k, center[1] - 1*k, center[2] + 1*k)    # v3
    ]

    # Crear las 4 caras triangulares
    faces = [
        [0, 1, 2],  # base opuesta a v3
        [0, 3, 1],  # lateral
        [0, 2, 3],  # lateral
        [1, 3, 2]   # base opuesta a v0
    ]

    # Crear polyhedron de OpenSCAD
    return polyhedron(points=vertices, faces=faces)

# Crear tetraedro y exportar a SCAD
tetra = tetrahedron_solid(center=(10, 10, 0), edge_length=5)

# Exportar a archivo OpenSCAD
scad_render_to_file(tetra, filepath='tetrahedron.scad')

print("Archivo tetrahedron.scad generado")
print("Ejecutar: openscad tetrahedron.scad")