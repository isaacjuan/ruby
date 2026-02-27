# ============================================
# Icosaedro Regular Sólido
# ============================================
# Run this file: ruby auto_acad_icosahedro.rb
require_relative 'acad_helpers'

# Icosaedro regular sólido — 12 vértices, 20 caras triangulares
# Vértices: permutaciones cíclicas de (0, ±1, ±φ), escalados a la arista deseada
def draw_icosahedron(model_space, utility, edge: 5)
  pt_raw = utility.GetPoint(DISP_E_PARAMNOTFOUND, "Centro del icosaedro: ")
  cx = pt_raw[0]; cy = pt_raw[1]; cz = pt_raw[2]

  phi = (1.0 + Math.sqrt(5)) / 2.0   # razón áurea ≈ 1.618
  k   = edge / 2.0                    # arista base = 2 → escalar por edge/2

  raw = [
    [ 0,  1,  phi], [ 0, -1,  phi],   # v0, v1
    [ 0,  1, -phi], [ 0, -1, -phi],   # v2, v3
    [ 1,  phi,  0], [-1,  phi,  0],   # v4, v5
    [ 1, -phi,  0], [-1, -phi,  0],   # v6, v7
    [ phi,  0,  1], [ phi,  0, -1],   # v8, v9
    [-phi,  0,  1], [-phi,  0, -1]    # v10, v11
  ]
  v = raw.map { |p| [cx + p[0]*k, cy + p[1]*k, cz + p[2]*k] }

  # 20 caras triangulares (índices 1-based, 4º = 0 para triángulos)
  faces = [
    [0,1,8],  [0,8,4],  [0,4,5],  [0,5,10], [0,10,1],   # polo norte
    [1,6,8],  [8,6,9],  [8,9,4],  [4,9,2],  [4,2,5],    # banda superior
    [5,2,11], [5,11,10],[10,11,7],[10,7,1],  [1,7,6],    # banda inferior
    [3,9,6],  [3,6,7],  [3,7,11], [3,11,2], [3,2,9]     # polo sur
  ]

  face_data = []
  faces.each { |f| face_data += [f[0]+1, f[1]+1, f[2]+1, 0] }

  add_polyface_mesh(model_space, v, face_data)
  puts "Icosaedro sólido (arista #{edge}) en (#{cx}, #{cy}, #{cz})"
  puts "  1 PolyfaceMesh — 12 vértices, 20 caras triangulares"
end

if __FILE__ == $0
  model_space, utility = acad_connect
  draw_icosahedron(model_space, utility)
end
