# ============================================
# Cubo-Octaedro Regular y Composicion
# ============================================
# Run this file: ruby auto_acad_cubooctahedro_solido.rb
require_relative 'acad_helpers'

# Cubo-octaedro: 12 vertices, 8 caras triangulares + 6 cuadradas
def build_cuboctahedron(model_space, cx, cy, cz, edge)
  s = edge / Math.sqrt(2)

  raw = [
    [ s,  s,  0], [ s, -s,  0], [-s,  s,  0], [-s, -s,  0],
    [ s,  0,  s], [ s,  0, -s], [-s,  0,  s], [-s,  0, -s],
    [ 0,  s,  s], [ 0,  s, -s], [ 0, -s,  s], [ 0, -s, -s]
  ]
  v = raw.map { |p| [cx + p[0], cy + p[1], cz + p[2]] }

  tri_faces = [[0,4,8],[0,9,5],[1,10,4],[1,5,11],[2,8,6],[2,7,9],[3,6,10],[3,11,7]]
  sq_faces  = [[0,4,1,5],[2,6,3,7],[0,8,2,9],[1,10,3,11],[4,8,6,10],[5,9,7,11]]

  face_data = []
  tri_faces.each { |f| face_data += [f[0]+1, f[1]+1, f[2]+1, 0] }
  sq_faces.each  { |f| face_data += [f[0]+1, f[1]+1, f[2]+1, f[3]+1] }

  add_polyface_mesh(model_space, v, face_data)
end

def draw_cuboctahedron(model_space, utility, edge: 5)
  pt_raw = utility.GetPoint(DISP_E_PARAMNOTFOUND, "Centro del cubo-octaedro: ")
  build_cuboctahedron(model_space, pt_raw[0], pt_raw[1], pt_raw[2], edge)
  puts "Cubo-octaedro (arista #{edge}) en (#{pt_raw[0]}, #{pt_raw[1]}, #{pt_raw[2]})"
end

# Composicion: 1 central + 8 satelites conectados por caras triangulares
# overlap: 0.0 = tocandose, > 0.0 = interseccion proporcional
def draw_cuboctahedron_composition(model_space, utility, edge: 5, overlap: 0.2)
  pt_raw = utility.GetPoint(DISP_E_PARAMNOTFOUND, "Centro de la composicion: ")
  cx = pt_raw[0]; cy = pt_raw[1]; cz = pt_raw[2]

  s       = edge / Math.sqrt(2)
  spacing = (4.0 * s / Math.sqrt(3)) * (1.0 - overlap)

  n = 1.0 / Math.sqrt(3)
  normals = [
    [ n,  n,  n], [ n,  n, -n], [ n, -n,  n], [ n, -n, -n],
    [-n,  n,  n], [-n,  n, -n], [-n, -n,  n], [-n, -n, -n]
  ]

  puts "Composicion cubo-octaedro x 9 (arista #{edge}, overlap #{(overlap*100).round}%)"
  build_cuboctahedron(model_space, cx, cy, cz, edge)
  puts "  Central en (#{cx}, #{cy}, #{cz})"

  normals.each_with_index do |(nx, ny, nz), i|
    sx = cx + nx * spacing
    sy = cy + ny * spacing
    sz = cz + nz * spacing
    build_cuboctahedron(model_space, sx, sy, sz, edge)
    puts "  Satelite #{i+1} en (#{"%.2f"%sx}, #{"%.2f"%sy}, #{"%.2f"%sz})"
  end

  puts "  9 cubo-octaedros creados."
end

if __FILE__ == $0
  model_space, utility = acad_connect
  draw_cuboctahedron_composition(model_space, utility, edge: 5, overlap: 0.5)
end
