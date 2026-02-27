# ============================================
# AutoCAD Interactivo - entrada de puntos
# ============================================
# Run this file: ruby auto_acad_interactivo.rb
require 'win32ole'
require 'json'

POINT_STORE = File.expand_path("~/.acad_last_point.json")

# Valor COM para parámetro opcional omitido (DISP_E_PARAMNOTFOUND = 0x80020004)
DISP_E_PARAMNOTFOUND = WIN32OLE::Variant.new(-2147352572, WIN32OLE::VARIANT::VT_ERROR)

# Conectar a una instancia de AutoCAD ya en ejecución
# WIN32OLE.connect busca en la tabla de objetos activos (ROT)
# Si no hay ninguna abierta, lanza una nueva instancia como fallback
begin
  acad = WIN32OLE.connect('AutoCAD.Application')
  puts "Conectado a AutoCAD en ejecución."
rescue
  acad = WIN32OLE.new('AutoCAD.Application')
  acad.Visible = true
  puts "No se encontró instancia activa. Se lanzó una nueva."
end

# Usar el documento activo (o crear uno si no hay ninguno)
doc = acad.ActiveDocument rescue acad.Documents.Add

# Acceder al espacio de modelo
model_space = doc.ModelSpace
utility = doc.Utility

def make_point(x, y, z)
  pt = WIN32OLE::Variant.array([3], WIN32OLE::VARIANT::VT_R8)
  pt[0] = x.to_f; pt[1] = y.to_f; pt[2] = z.to_f
  pt
end

def draw_line(model_space, utility)
  pt1_raw = utility.GetPoint(DISP_E_PARAMNOTFOUND, "Primer punto: ")
  sp = make_point(pt1_raw[0], pt1_raw[1], pt1_raw[2])
  pt2_raw = utility.GetPoint(sp, "Segundo punto: ")
  ep = make_point(pt2_raw[0], pt2_raw[1], pt2_raw[2])
  model_space.AddLine(sp, ep)
  puts "Línea dibujada: (#{pt1_raw[0]}, #{pt1_raw[1]}) → (#{pt2_raw[0]}, #{pt2_raw[1]})"
end

def draw_box(model_space, utility, length: 5, width: 5, height: 5)
  # Cargar punto anterior si existe
  prev = nil
  if File.exist?(POINT_STORE)
    data = JSON.parse(File.read(POINT_STORE))
    prev = [data["x"], data["y"], data["z"]]
    puts "Punto anterior encontrado: (#{prev[0]}, #{prev[1]}, #{prev[2]})"
  end

  pt_raw = utility.GetPoint(DISP_E_PARAMNOTFOUND, "Punto de inserción del box (= centroide): ")
  cx = pt_raw[0]
  cy = pt_raw[1]
  cz = pt_raw[2]

  origin = make_point(cx, cy, cz)
  box = model_space.AddBox(origin, length.to_f, width.to_f, height.to_f)
  puts "Box #{length}x#{width}x#{height} creado."
  puts "Centroide: (#{cx}, #{cy}, #{cz})"

  # Si había punto anterior, trazar línea desde ese centroide al nuevo
  if prev
    sp = make_point(prev[0], prev[1], prev[2])
    ep = make_point(cx, cy, cz)
    model_space.AddLine(sp, ep)
    puts "Línea trazada desde box anterior (#{prev[0]}, #{prev[1]}, #{prev[2]}) → (#{cx}, #{cy}, #{cz})"
  end

  # Persistir nuevo punto
  File.write(POINT_STORE, JSON.generate({ x: cx, y: cy, z: cz, length: length, width: width, height: height }))
  puts "Punto guardado en #{POINT_STORE}"

  box
end

draw_line(model_space, utility)
draw_box(model_space, utility)

def draw_cuboctahedron(model_space, utility, edge: 5)
  pt_raw = utility.GetPoint(DISP_E_PARAMNOTFOUND, "Centro del cubo-octaedro: ")
  cx = pt_raw[0]; cy = pt_raw[1]; cz = pt_raw[2]

  s = edge / Math.sqrt(2)

  # 12 vértices
  raw = [
    [ s,  s,  0], [ s, -s,  0], [-s,  s,  0], [-s, -s,  0],
    [ s,  0,  s], [ s,  0, -s], [-s,  0,  s], [-s,  0, -s],
    [ 0,  s,  s], [ 0,  s, -s], [ 0, -s,  s], [ 0, -s, -s]
  ]
  v = raw.map { |p| [cx + p[0], cy + p[1], cz + p[2]] }

  # VertexList: array plano de 36 doubles (12 vértices × 3)
  vlist = WIN32OLE::Variant.array([v.size * 3], WIN32OLE::VARIANT::VT_R8)
  v.each_with_index do |pt, i|
    vlist[i * 3]     = pt[0]
    vlist[i * 3 + 1] = pt[1]
    vlist[i * 3 + 2] = pt[2]
  end

  # 8 caras triangulares + 6 cuadradas (índices 1-based, triángulos rellenos con 0)
  tri_faces = [
    [0,4,8], [0,9,5], [1,10,4], [1,5,11],
    [2,8,6], [2,7,9], [3,6,10], [3,11,7]
  ]
  sq_faces = [
    [0,4,1,5], [2,6,3,7],
    [0,8,2,9], [1,10,3,11],
    [4,8,6,10],[5,9,7,11]
  ]

  face_data = []
  tri_faces.each { |f| face_data += [f[0]+1, f[1]+1, f[2]+1, 0] }
  sq_faces.each  { |f| face_data += [f[0]+1, f[1]+1, f[2]+1, f[3]+1] }

  # FaceList: array plano de shorts (VT_I2)
  flist = WIN32OLE::Variant.array([face_data.size], WIN32OLE::VARIANT::VT_I2)
  face_data.each_with_index { |val, i| flist[i] = val }

  model_space.AddPolyfaceMesh(vlist, flist)
  puts "Cubo-octaedro sólido (arista #{edge}) creado en (#{cx}, #{cy}, #{cz})"
  puts "  1 objeto PolyfaceMesh — 12 vértices, 14 caras"
end

draw_cuboctahedron(model_space, utility)

