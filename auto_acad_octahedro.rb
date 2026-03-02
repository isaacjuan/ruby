# ============================================
# Octaedro Regular Sólido
# ============================================
# Run this file: ruby auto_acad_octahedro.rb
require_relative 'acad_helpers'

# Octaedro regular sólido — 6 vértices, 8 caras triangulares
# Vértices: extremos de los tres ejes cartesianos (±1,0,0), (0,±1,0), (0,0,±1)
# Arista base = √2 → escalar por edge/√2
def draw_octahedron(model_space, utility, edge: 5)
  pt_raw = utility.GetPoint(DISP_E_PARAMNOTFOUND, "Centro del octaedro: ")
  cx = pt_raw[0]; cy = pt_raw[1]; cz = pt_raw[2]

  k = edge / Math.sqrt(2)

  raw = [
    [ 1,  0,  0],   # v0  +x
    [-1,  0,  0],   # v1  -x
    [ 0,  1,  0],   # v2  +y
    [ 0, -1,  0],   # v3  -y
    [ 0,  0,  1],   # v4  +z  polo norte
    [ 0,  0, -1]    # v5  -z  polo sur
  ]
  v = raw.map { |p| [cx + p[0]*k, cy + p[1]*k, cz + p[2]*k] }

  # 8 caras triangulares (4 capa +z, 4 capa -z)
  faces = [
    [4, 0, 2], [4, 2, 1], [4, 1, 3], [4, 3, 0],   # polo norte
    [5, 2, 0], [5, 1, 2], [5, 3, 1], [5, 0, 3]    # polo sur
  ]

  face_data = []
  faces.each { |f| face_data += [f[0]+1, f[1]+1, f[2]+1, 0] }

  add_polyface_mesh(model_space, v, face_data)
  puts "Octaedro regular (arista #{edge}) en (#{cx}, #{cy}, #{cz})"
  puts "  1 PolyfaceMesh — 6 vértices, 8 caras triangulares"
end

if __FILE__ == $0
  model_space, utility = acad_connect
  draw_octahedron(model_space, utility)
end
