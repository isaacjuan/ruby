# FreeCAD Python Module

Módulo Python para automatización de FreeCAD con funciones reutilizables para crear sólidos platónicos.

## Archivos

| Archivo | Descripción |
|---------|-------------|
| `freecad_macros.py` | Funciones principales para crear sólidos platónicos |
| `freecad_init.py` | Script de inicialización automática |
| `freecad_test.py` | Script de pruebas completo |
| `freecad_interactive.py` | Funciones interactivas para consola |
| `create_tetrahedron.sh` | Wrapper bash para ejecución directa |
| `openscad_tetrahedron.py` | Alternativa usando OpenSCAD + solidpython |
| `linux_cad_gui.py` | GUI PyQt5 en desarrollo |

## Funciones Disponibles

```python
# Cargar macros
exec(open('freecad_macros.py').read())

# Crear sólidos
tetra = create_tetrahedron(edge=10, position=(0,0,0))
octa = create_octahedron(edge=10, position=(0,0,0))
cube = create_cube(edge=10, position=(0,0,0))

# Creación manual
vertices = [App.Vector(1,0,0), App.Vector(0,1,0), App.Vector(0,0,1)]
faces = [[0,1,2]]
solid = create_solid(vertices, faces, "MiSolido", (0,0,0))

# Utilidades
clear_document()  # Limpiar documento
demo_solidos()    # Demostración de todos los sólidos
```

## Instalación

### FreeCAD
```bash
# Ubuntu/Debian
sudo apt install freecad

# O descargar desde https://www.freecadweb.org/
```

### Uso Básico

1. **Desde consola de FreeCAD:**
   ```python
   exec(open('freecad_macros.py').read())
   create_tetrahedron(edge=15)
   ```

2. **Ejecución directa:**
   ```bash
   freecad -c "exec(open('freecad_test.py').read())"
   ```

3. **Carga automática:**
   ```python
   exec(open('freecad_init.py').read())
   ```

## Requisitos

- FreeCAD 0.19+
- Python 3.6+

## Compatibilidad

- ✅ Linux (Ubuntu, Debian, etc.)
- ✅ Windows (FreeCAD para Windows)
- ✅ macOS (FreeCAD para macOS)

## Desarrollo

Para agregar nuevos sólidos platónicos:

1. Definir vértices usando `App.Vector(x,y,z)`
2. Definir caras como listas de índices de vértices
3. Usar `create_solid(vertices, faces, nombre, posicion)`

Ejemplo para icosaedro:
```python
def create_icosahedron(edge=10, position=(0,0,0)):
    # Calcular coordenadas de los 12 vértices
    t = (1.0 + math.sqrt(5.0)) / 2.0  # golden ratio
    vertices = [
        App.Vector(-1, t, 0), App.Vector(1, t, 0),
        App.Vector(-1, -t, 0), App.Vector(1, -t, 0),
        # ... más vértices
    ]
    faces = [
        [0, 1, 2], [0, 2, 3],  # etc.
    ]
    return create_solid(vertices, faces, "Icosahedron", position)
```

## Licencia

Este módulo es parte del proyecto Ruby AutoCAD automation.