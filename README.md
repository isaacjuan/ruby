# Ruby AutoCAD / IntelliCAD Automation

Ruby scripts for COM automation of AutoCAD and Cornerstone (IntelliCAD) using WIN32OLE.

## Contents

### Learning exercises
Basic Ruby scripts (01–10) covering syntax, OOP, blocks, error handling, file I/O.

### AutoCAD COM automation (`auto_acad_*.rb`)
| File | Description |
|------|-------------|
| `acad_helpers.rb` | Shared helpers: `acad_connect`, `make_point`, `add_polyface_mesh`, `WinFocus` |
| `auto_acad.rb` | Basic line drawing |
| `auto_acad_connect.rb` | Connection POC |
| `auto_acad_tetrahedro.rb` | Tetrahedron (4 faces) |
| `auto_acad_octahedro.rb` | Octahedron (8 faces) |
| `auto_acad_icosahedro.rb` | Icosahedron (20 faces) |
| `auto_acad_cubooctahedro.rb` | Cuboctahedron wireframe |
| `auto_acad_cubooctahedro_solido.rb` | Cuboctahedron solid (polyface mesh) |
| `auto_acad_columna_dorica.rb` | Doric column with fluting (revolution mesh) |
| `auto_acad_interactivo.rb` | Interactive drawing with GetPoint |
| `auto_acad_trama.rb` | Grid pattern drawing |
| `menu.rb` | CLI menu (AutoCAD) |
| `menu_cli.rb` | CLI menu variant |
| `menu_gui.rb` | GUI menu with glimmer-dsl-libui (AutoCAD) |

### Cornerstone / IntelliCAD adapter (`icad_*.rb`)
| File | Description |
|------|-------------|
| `icad_helpers.rb` | IntelliCAD adapter layer — redefines `make_point` (→ `IIcadPoint`), `add_polyface_mesh` (→ `Add3DFace` batch), adds `icad_connect`, `IcadUtilityAdapter`, `focus_icad` |
| `icad_menu_gui.rb` | GUI menu with glimmer-dsl-libui (Cornerstone) |

### POC / utilities
| File | Description |
|------|-------------|
| `poc_intellicad.rb` | Cornerstone COM connection POC |
| `poc_icad_methods.rb` | COM method enumeration |
| `poc_icad_typelib.rb` | TypeLib inspection |
| `inspect_tlb.rb` | TypeLib dump utility |
| `register_cornerstone_tlb.rb` | Register Cornerstone TypeLib (Ruby) |
| `register_cornerstone_debug_tlb.reg` | Register Cornerstone TypeLib (Registry file) |
| `test_getpoint.rb` | Test IIcadUtility.GetPoint variants |
| `test_icad_solidos.rb` | Test all solids against Cornerstone |
| `test_polyface.rb` | Test AddPolyfaceMesh approaches |

## Requirements

- Ruby 3.4 x64 (mingw)
- `win32ole` (stdlib)
- `fiddle` (stdlib)
- `glimmer-dsl-libui` gem (`gem install glimmer-dsl-libui`)
- AutoCAD or Cornerstone (IntelliCAD-based CAD) installed and running

## Key API differences (AutoCAD vs IntelliCAD)

| Feature | AutoCAD | IntelliCAD/Cornerstone |
|---------|---------|------------------------|
| Connection | `WIN32OLE.connect('AutoCAD.Application')` | `WIN32OLE.connect('Cornerstone.Application')` |
| Point creation | `VARIANT double[3]` | `lib.CreatePoint(x,y,z)` → `IIcadPoint` |
| App HWND | `app.HWND` | `doc.HWND` |
| GetPoint nil arg | `VT_ERROR` (omitted) | `VT_DISPATCH null` |
| Polyface mesh | `AddPolyfaceMesh` (single call) | `Add3DFace` per face (E_NOTIMPL) |

## Usage

```ruby
# AutoCAD
require_relative 'acad_helpers'
require_relative 'auto_acad_tetrahedro'
ms, ut = acad_connect
focus_autocad
draw_tetrahedron(ms, ut, edge: 10)

# Cornerstone / IntelliCAD
require_relative 'icad_helpers'
require_relative 'auto_acad_tetrahedro'
ms, ut = icad_connect
draw_tetrahedron(ms, ut, edge: 10)
```

Run the GUI menu:
```
ruby menu_gui.rb        # AutoCAD
ruby icad_menu_gui.rb   # Cornerstone
```
