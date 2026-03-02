# ============================================
# Menu grafico -- Solidos en AutoCAD (glimmer-dsl-libui)
# ============================================
# Requiere: gem install glimmer-dsl-libui  (ya instalado)
# Run: ruby menu_gui.rb
require 'glimmer-dsl-libui'
require_relative 'acad_helpers'
require_relative 'auto_acad_tetrahedro'
require_relative 'auto_acad_octahedro'
require_relative 'auto_acad_icosahedro'
require_relative 'auto_acad_cubooctahedro_solido'
require_relative 'auto_acad_columna_dorica'

include Glimmer

SOLIDOS = [
  { label: 'Tetraedro',                   action: ->(ms,ut){ draw_tetrahedron(ms,ut) } },
  { label: 'Octaedro',                    action: ->(ms,ut){ draw_octahedron(ms,ut) } },
  { label: 'Icosaedro',                   action: ->(ms,ut){ draw_icosahedron(ms,ut) } },
  { label: 'Cubo-Octaedro (individual)',  action: ->(ms,ut){ draw_cuboctahedron(ms,ut) } },
  { label: 'Cubo-Octaedro (composicion)', action: ->(ms,ut){ draw_cuboctahedron_composition(ms,ut) } },
  { label: 'Columna Dorica',              action: ->(ms,ut){ draw_doric_column(ms,ut, scale: 100) } },
].freeze

# Modelo de estado observable para el label reactivo
Status = Struct.new(:text)
@vm = Status.new('Listo.')

# Conectar a AutoCAD una sola vez al iniciar
model_space, utility = acad_connect

window('Solidos en AutoCAD', 300, 360) {
  margined true

  vertical_box {

    label(':: Solidos en AutoCAD ::') { stretchy false }

    horizontal_separator { stretchy false }

    SOLIDOS.each do |solid|
      button(solid[:label]) {
        stretchy false
        on_clicked {
          @vm.text = "Dibujando #{solid[:label]}... indica punto en AutoCAD"
          focus_autocad   # lleva AutoCAD al frente automaticamente
          begin
            solid[:action].call(model_space, utility)
            @vm.text = "OK: #{solid[:label]} creado."
          rescue => e
            @vm.text = "Error: #{e.message}"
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
