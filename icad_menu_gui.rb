# ============================================
# Menu grafico -- Solidos en Cornerstone/IntelliCAD (glimmer-dsl-libui)
# ============================================
# Requiere: Cornerstone abierto + gem install glimmer-dsl-libui
# Run: ruby icad_menu_gui.rb
require 'glimmer-dsl-libui'
require_relative 'icad_helpers'
require_relative 'auto_acad_tetrahedro'
require_relative 'auto_acad_octahedro'
require_relative 'auto_acad_icosahedro'
require_relative 'auto_acad_cubooctahedro_solido'
require_relative 'auto_acad_columna_dorica'

include Glimmer

ICAD_SOLIDOS = [
  { label: 'Tetraedro',                   action: ->(ms,ut){ draw_tetrahedron(ms,ut) } },
  { label: 'Octaedro',                    action: ->(ms,ut){ draw_octahedron(ms,ut) } },
  { label: 'Icosaedro',                   action: ->(ms,ut){ draw_icosahedron(ms,ut) } },
  { label: 'Cubo-Octaedro (individual)',  action: ->(ms,ut){ draw_cuboctahedron(ms,ut) } },
  { label: 'Cubo-Octaedro (composicion)', action: ->(ms,ut){ draw_cuboctahedron_composition(ms,ut) } },
  { label: 'Columna Dorica',              action: ->(ms,ut){ draw_doric_column(ms,ut, scale: 100, segments: 36) } },
].freeze

IcadStatus = Struct.new(:text)
@vm = IcadStatus.new('Listo.')

puts "Conectando a Cornerstone..."
begin
  model_space, utility = icad_connect
  ver = $icad_app.Name rescue 'Cornerstone'
  puts "  Conectado: #{ver}"
rescue => e
  puts "ERROR: #{e.message}"
  puts "Asegurate de que Cornerstone este abierto."
  exit 1
end

window("Solidos en #{$icad_app.Name rescue 'Cornerstone'}", 320, 370) {
  margined true

  vertical_box {

    label(':: Solidos en Cornerstone/IntelliCAD ::') { stretchy false }

    horizontal_separator { stretchy false }

    ICAD_SOLIDOS.each do |solid|
      button(solid[:label]) {
        stretchy false
        on_clicked {
          @vm.text = "Haz clic en Cornerstone e indica el punto..."
          begin
            solid[:action].call(model_space, utility)
            @vm.text = "OK: #{solid[:label]} creado."
          rescue => e
            @vm.text = "Error: #{e.message.lines.first.strip}"
          end
        }
      }
    end

    horizontal_separator { stretchy false }

    label {
      stretchy false
      text <= [@vm, :text]
    }

  }
}.show
