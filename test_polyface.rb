require 'win32ole'
require_relative 'icad_helpers'

ms, ut = icad_connect

# Tetraedro minimo via add_polyface_mesh (que ahora usa Add3DFace)
v = [[1,1,1],[1,-1,-1],[-1,1,-1],[-1,-1,1]]
faces = [[0,1,2],[0,3,1],[0,2,3],[1,3,2]]
face_data = []
faces.each { |f| face_data += [f[0]+1, f[1]+1, f[2]+1, 0] }

puts "Dibujando tetraedro con Add3DFace..."
begin
  add_polyface_mesh(ms, v, face_data)
  puts "OK — #{faces.size} caras dibujadas"
rescue => e
  puts "ERROR: #{e.message}"
end
