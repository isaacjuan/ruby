# ============================================
# 
# ============================================
# Run this file: ruby 10_file_io.rb
require 'win32ole'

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

# Dibujar una línea de (0,0,0) a (100,100,0)
# AutoCAD COM requires points as SAFEARRAY of VT_R8 (doubles)
def make_point(x, y, z)
  pt = WIN32OLE::Variant.array([3], WIN32OLE::VARIANT::VT_R8)
  pt[0] = x.to_f
  pt[1] = y.to_f
  pt[2] = z.to_f
  pt
end

# Dibujar líneas: X de 10 a 0, Y de 0 a 10
# Cada línea conecta el punto anterior con el siguiente en la diagonal
lines_count = 50
(0...lines_count).each do |i|
  x1 = 0
  y1 = i
  x2 = lines_count 
  y2 = i

  sp = make_point(x1, y1, 0)
  ep = make_point(x2, y2, 0)
  model_space.AddLine(sp, ep)
  puts "Línea #{i + 1}: (#{x1}, #{y1}, 0) → (#{x2}, #{y2}, 0)"
end
(0...lines_count).each do |i|
  x1 = i
  y1 = 0
  x2 = i
  y2 = lines_count

  sp = make_point(x1, y1, 0)
  ep = make_point(x2, y2, 0)
  model_space.AddLine(sp, ep)
  puts "Línea #{i + 1}: (#{x1}, #{y1}, 0) → (#{x2}, #{y2}, 0)"
end
(0...lines_count).each do |i|
  x1 = 0
  y1 = i
  x2 = i
  y2 = 0

  sp = make_point(x1, y1, 0)
  ep = make_point(x2, y2, 0)
  model_space.AddLine(sp, ep)
  puts "Línea #{i + 1}: (#{x1}, #{y1}, 0) → (#{x2}, #{y2}, 0)"
end
(0...lines_count).each do |i|
  x1 = i
  y1 = lines_count
  x2 = lines_count
  y2 = i

  sp = make_point(x1, y1, 0)
  ep = make_point(x2, y2, 0)
  model_space.AddLine(sp, ep)
  puts "Línea #{i + 1}: (#{x1}, #{y1}, 0) → (#{x2}, #{y2}, 0)"
end