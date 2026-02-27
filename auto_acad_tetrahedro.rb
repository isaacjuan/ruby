# ============================================
# Tetraedro Regular Sólido
# ============================================
# Run this file: ruby auto_acad_tetrahedro.rb
require_relative 'acad_helpers'

# Tetraedro regular sólido — 4 vértices, 4 caras triangulares
# Vértices: alternos del cubo unitario con número par de negativos
# Arista base = 2√2 → escalar por edge/(2√2)
def draw_tetrahedron(model_space, utility, edge: 5)
  pt_raw = utility.GetPoint(DISP_E_PARAMNOTFOUND, "Centro del tetraedro: ")
  cx = pt_raw[0]; cy = pt_raw[1]; cz = pt_raw[2]

  k = edge / (2.0 * Math.sqrt(2))

  raw = [
    [ 1,  1,  1],   # v0
    [ 1, -1, -1],   # v1
    [-1,  1, -1],   # v2
    [-1, -1,  1]    # v3
  ]
  v = raw.map { |p| [cx + p[0]*k, cy + p[1]*k, cz + p[2]*k] }

  # 4 caras triangulares (índices 1-based, 4º = 0 para triángulos)
  faces = [
    [0, 1, 2],   # base opuesta a v3
    [0, 3, 1],   # lateral
    [0, 2, 3],   # lateral
    [1, 3, 2]    # base opuesta a v0
  ]

  face_data = []
  faces.each { |f| face_data += [f[0]+1, f[1]+1, f[2]+1, 0] }

  add_polyface_mesh(model_space, v, face_data)
  puts "Tetraedro regular (arista #{edge}) en (#{cx}, #{cy}, #{cz})"
  puts "  1 PolyfaceMesh — 4 vértices, 4 caras triangulares"
end

if __FILE__ == $0
  model_space, utility = acad_connect
  draw_tetrahedron(model_space, utility)
end
