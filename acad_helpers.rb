# ============================================
# Helpers compartidos para AutoCAD COM (WIN32OLE)
# require_relative 'acad_helpers'
# ============================================
require 'win32ole'
require 'fiddle'
require 'fiddle/import'

DISP_E_PARAMNOTFOUND = WIN32OLE::Variant.new(-2147352572, WIN32OLE::VARIANT::VT_ERROR) unless defined?(DISP_E_PARAMNOTFOUND)

# Win32: llevar ventana al frente
module WinFocus
  extend Fiddle::Importer
  dlload 'user32'
  extern 'int SetForegroundWindow(void*)'
  extern 'int ShowWindow(void*, int)'
end

$acad_app = nil  # referencia global para focus_autocad

# Conecta a AutoCAD en ejecución (o lanza una instancia nueva).
# Devuelve [model_space, utility]
def acad_connect
  acad = begin
    app = WIN32OLE.connect('AutoCAD.Application')
    puts "Conectado a AutoCAD en ejecución."
    app
  rescue
    app = WIN32OLE.new('AutoCAD.Application')
    app.Visible = true
    puts "No se encontró instancia activa. Se lanzó una nueva."
    app
  end
  $acad_app  = acad
  doc         = acad.ActiveDocument rescue acad.Documents.Add
  model_space = doc.ModelSpace
  utility     = doc.Utility
  [model_space, utility]
end

# Trae la ventana de AutoCAD al frente para que el usuario pueda
# indicar un punto sin tener que hacer clic manualmente en ella.
def focus_autocad
  return unless $acad_app
  hwnd = Fiddle::Pointer.new($acad_app.HWND)
  WinFocus.ShowWindow(hwnd, 9)        # SW_RESTORE (restaura si está minimizado)
  WinFocus.SetForegroundWindow(hwnd)
rescue => e
  puts "focus_autocad: #{e.message}"
end

# Crea un punto COM (SAFEARRAY VT_R8) para AutoCAD
def make_point(x, y, z)
  pt = WIN32OLE::Variant.array([3], WIN32OLE::VARIANT::VT_R8)
  pt[0] = x.to_f; pt[1] = y.to_f; pt[2] = z.to_f
  pt
end

# Construye y dibuja un PolyfaceMesh en AutoCAD.
# vertices  : [[x,y,z], [x,y,z], ...]  — Ruby array de coordenadas
# face_data : [v1, v2, v3, 0,  v4, v5, v6, v7, ...]  — 1-based + 0 = fin de tri
def add_polyface_mesh(ms, vertices, face_data)
  vlist = WIN32OLE::Variant.array([vertices.size * 3], WIN32OLE::VARIANT::VT_R8)
  vertices.each_with_index { |pt, i| vlist[i*3] = pt[0].to_f; vlist[i*3+1] = pt[1].to_f; vlist[i*3+2] = pt[2].to_f }

  flist = WIN32OLE::Variant.array([face_data.size], WIN32OLE::VARIANT::VT_I2)
  face_data.each_with_index { |val, i| flist[i] = val }

  ms.AddPolyfaceMesh(vlist, flist)
end
