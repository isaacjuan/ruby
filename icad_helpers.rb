# ==========================================================
# icad_helpers.rb  —  Capa de abstraccion para Cornerstone/IntelliCAD COM
# ==========================================================
# Carga acad_helpers.rb primero (define DISP_E_PARAMNOTFOUND, WinFocus, etc.)
# y luego REDEFINE las funciones que difieren entre AutoCAD e IntelliCAD.
#
# Diferencias clave AutoCAD vs IntelliCAD:
#   make_point(x,y,z)     → lib.CreatePoint(x,y,z)  → IIcadPoint (no VARIANT array)
#   add_polyface_mesh(...)→ IIcadPoints collection + VARIANT flist
#   utility.GetPoint(...)  retorna IIcadPoint (.X/.Y/.Z), no array subscriptable
#   focus_*               → HWND esta en Document, no en Application
#
# Uso:
#   require_relative 'icad_helpers'
#   require_relative 'auto_acad_tetrahedro'   # queda sin ejecutar (guard __FILE__)
#   ms, ut = icad_connect
#   draw_tetrahedron(ms, ut, edge: 10)
# ==========================================================

require_relative 'acad_helpers'  # carga acad_helpers UNA vez (define WinFocus, etc.)
                                  # Cuando los solidos hagan require_relative 'acad_helpers'
                                  # Ruby lo ignorará (ya está en $LOADED_FEATURES).

# Agregar LockWindowUpdate al modulo WinFocus (ya tiene extend/dlload en acad_helpers)
module WinFocus
  extern 'int LockWindowUpdate(void*)'
end

# ----------------------------------------------------------
# Globals IntelliCAD
# ----------------------------------------------------------
$icad_app = nil
$icad_doc = nil
$icad_lib = nil   # IIcadLibrary — factory de puntos, vectores, etc.

# ----------------------------------------------------------
# Conexion
# ----------------------------------------------------------
def icad_connect
  app = begin
    WIN32OLE.connect('Cornerstone.Application')
  rescue => e
    raise "Cornerstone no está abierto: #{e.message}"
  end
  $icad_app = app

  doc = begin
    app.ActiveDocument
  rescue => e
    puts "  No hay documento activo, creando..."
    app.Documents.Add
  end
  $icad_doc = doc
  $icad_lib = app.Library

  [doc.ModelSpace, IcadUtilityAdapter.new(doc.Utility)]
end

# ----------------------------------------------------------
# make_point  (redefine la versión AutoCAD de acad_helpers.rb)
# IntelliCAD requiere IIcadPoint, no VARIANT array de doubles
# ----------------------------------------------------------
def make_point(x, y, z)
  $icad_lib.CreatePoint(x.to_f, y.to_f, z.to_f)
end

# ----------------------------------------------------------
# add_polyface_mesh  (redefine la versión AutoCAD)
# IIcadPolyfaceMesh.PutFaces es E_NOTIMPL en IntelliCAD,
# por lo que dibujamos cada cara con Add3DFace individual.
# vertices  : [[x,y,z], ...]  Ruby array
# face_data : [v1, v2, v3, 0,  v4, v5, v6, v7, ...]  1-based, 0 = tri
# ----------------------------------------------------------
def add_polyface_mesh(ms, vertices, face_data)
  # Pre-crear todos los IIcadPoint
  pts = vertices.map { |p| $icad_lib.CreatePoint(p[0].to_f, p[1].to_f, p[2].to_f) }

  # Congelar redraws durante el batch de Add3DFace (cross-process COM)
  hwnd = Fiddle::Pointer.new($icad_doc.HWND) rescue nil
  WinFocus.LockWindowUpdate(hwnd) if hwnd
  $icad_doc.StartUndoMark rescue nil

  begin
    i = 0
    while i < face_data.size
      a, b, c, d = face_data[i], face_data[i+1], face_data[i+2], face_data[i+3]
      p4 = (d == 0) ? pts[c-1] : pts[d-1]   # triangulo: repite p3; cuad: usa p4
      ms.Add3DFace(pts[a-1], pts[b-1], pts[c-1], p4)
      i += 4
    end
  ensure
    WinFocus.LockWindowUpdate(Fiddle::Pointer.new(0)) rescue nil  # desbloquear
    $icad_doc.EndUndoMark rescue nil
  end
end

# ----------------------------------------------------------
# focus_icad  (en IntelliCAD HWND está en Document, no en Application)
# ----------------------------------------------------------
def focus_icad
  return unless $icad_doc
  begin
    hwnd = Fiddle::Pointer.new($icad_doc.HWND)
    WinFocus.ShowWindow(hwnd, 9)
    WinFocus.SetForegroundWindow(hwnd)
  rescue => e
    puts "focus_icad: #{e.message}"
  end
end

# ----------------------------------------------------------
# IcadUtilityAdapter
# Normaliza IIcadUtility.GetPoint para devolver [x, y, z] (igual que AutoCAD),
# porque los sólidos hacen pt_raw[0], pt_raw[1], pt_raw[2].
# ----------------------------------------------------------
class IcadUtilityAdapter
  def initialize(ut)
    @ut = ut
  end

  # GetPoint(base_or_opt, prompt)
  #   base_or_opt: DISP_E_PARAMNOTFOUND  → VT_DISPATCH null
  #                IIcadPoint (de make_point) → pasar como base
  #   prompt     : String
  #   return     : [x, y, z]  — compatible con el código de sólidos existente
  def GetPoint(base_or_opt, prompt)
    base = if base_or_opt.is_a?(WIN32OLE::Variant) &&
               base_or_opt.vartype == WIN32OLE::VARIANT::VT_ERROR
             # IntelliCAD espera IIcadPoint* o null dispatch, no VT_ERROR
             WIN32OLE::Variant.new(nil, WIN32OLE::VARIANT::VT_DISPATCH)
           else
             base_or_opt
           end
    pt = @ut.GetPoint(base, prompt.to_s)
    [pt.X.to_f, pt.Y.to_f, pt.Z.to_f]
  end

  # Delega cualquier otro método directamente al objeto COM
  def method_missing(name, *args, &block)
    @ut.send(name, *args, &block)
  end

  def respond_to_missing?(name, include_private = false)
    @ut.ole_respond_to?(name.to_s) || super
  end
end
