# ============================================
# Menú principal — Sólidos en AutoCAD
# ============================================
# Run this file: ruby menu.rb
require_relative 'acad_helpers'
require_relative 'auto_acad_tetrahedro'
require_relative 'auto_acad_octahedro'
require_relative 'auto_acad_icosahedro'
require_relative 'auto_acad_cubooctahedro_solido'
require_relative 'auto_acad_columna_dorica'

OPCIONES = [
  { label: "Tetraedro",                   action: ->(ms, ut) { draw_tetrahedron(ms, ut) } },
  { label: "Octaedro",                    action: ->(ms, ut) { draw_octahedron(ms, ut) } },
  { label: "Icosaedro",                   action: ->(ms, ut) { draw_icosahedron(ms, ut) } },
  { label: "Cubo-Octaedro (individual)",  action: ->(ms, ut) { draw_cuboctahedron(ms, ut) } },
  { label: "Cubo-Octaedro (composición)", action: ->(ms, ut) { draw_cuboctahedron_composition(ms, ut) } },
  { label: "Columna Dórica",              action: ->(ms, ut) { draw_doric_column(ms, ut, scale: 100) } },
].freeze

def mostrar_menu
  puts ""
  puts "╔══════════════════════════════════════╗"
  puts "║     SÓLIDOS EN AUTOCAD — MENÚ        ║"
  puts "╠══════════════════════════════════════╣"
  OPCIONES.each_with_index do |op, i|
    puts "║  #{(i+1).to_s.rjust(2)}.  #{op[:label].ljust(32)}║"
  end
  puts "╠══════════════════════════════════════╣"
  puts "║   0.  Salir                          ║"
  puts "╚══════════════════════════════════════╝"
  print "  Opción: "
end

model_space, utility = acad_connect

loop do
  mostrar_menu
  input = gets.chomp.strip
  opcion = input.to_i

  if opcion == 0
    puts "Saliendo."
    break
  elsif opcion >= 1 && opcion <= OPCIONES.size
    begin
      OPCIONES[opcion - 1][:action].call(model_space, utility)
    rescue => e
      puts "Error al ejecutar: #{e.message}"
    end
  else
    puts "Opción no válida (1-#{OPCIONES.size} o 0 para salir)."
  end
end
