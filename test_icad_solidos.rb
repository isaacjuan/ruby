# test_icad_solidos.rb
# Prueba todos los sólidos en Cornerstone usando icad_helpers.rb
# Requiere Cornerstone abierto con un documento activo.
#
# Uso: ruby test_icad_solidos.rb

require_relative 'icad_helpers'
require_relative 'auto_acad_tetrahedro'
require_relative 'auto_acad_octahedro'
require_relative 'auto_acad_icosahedro'
require_relative 'auto_acad_cubooctahedro_solido'
require_relative 'auto_acad_columna_dorica'

puts "Conectando a Cornerstone..."
ms, ut = icad_connect
puts "  OK — #{$icad_app.Name} #{$icad_app.Version}"
puts ""

# Prueba con punto fijo (sin interacción) para verificar que la API funciona
# Usa un método helper local que simula GetPoint devolviendo un punto fijo
module TestMode
  def self.fixed_point(x, y, z)
    [x.to_f, y.to_f, z.to_f]
  end
end

# Sobrescribir temporalmente la utility con un simulador de punto fijo
class FixedPointUtility
  def initialize(x, y, z); @x = x; @y = y; @z = z; end
  def GetPoint(*_); [@x, @y, @z]; end
end

puts "=== Tetraedro en (0, 0, 0) con arista 5 ==="
begin
  draw_tetrahedron(ms, FixedPointUtility.new(0, 0, 0), edge: 5)
  puts "  OK"
rescue => e
  puts "  ERROR: #{e.message}"
end

puts "=== Octaedro en (20, 0, 0) con arista 5 ==="
begin
  draw_octahedron(ms, FixedPointUtility.new(20, 0, 0), edge: 5)
  puts "  OK"
rescue => e
  puts "  ERROR: #{e.message}"
end

puts "=== Icosaedro en (40, 0, 0) con arista 5 ==="
begin
  draw_icosahedron(ms, FixedPointUtility.new(40, 0, 0), edge: 5)
  puts "  OK"
rescue => e
  puts "  ERROR: #{e.message}"
end

puts "=== Cubo-octaedro en (60, 0, 0) con arista 5 ==="
begin
  draw_cuboctahedron(ms, FixedPointUtility.new(60, 0, 0), edge: 5)
  puts "  OK"
rescue => e
  puts "  ERROR: #{e.message}"
end

puts "=== Columna dorica en (80, 0, 0) scale=1 ==="
begin
  draw_doric_column(ms, FixedPointUtility.new(80, 0, 0), scale: 1.0, segments: 36)
  puts "  OK"
rescue => e
  puts "  ERROR: #{e.message}"
end

puts ""
puts "=== Todos los sólidos dibujados ==="
puts "Usa ZOOM EXTENTS en Cornerstone para verlos todos."
