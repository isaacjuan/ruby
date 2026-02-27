# ============================================
# Columna Dórica Vitruviana
# ============================================
# Run this file: ruby auto_acad_columna_dorica.rb
require_relative 'acad_helpers'

# ─────────────────────────────────────────────────────────────────
# Helper: revolución de un perfil 2D [[r, z], ...] alrededor del eje Z
# ─────────────────────────────────────────────────────────────────
def add_revolution_mesh(model_space, cx, cy, cz, profile, segments: 36)
  n     = profile.size
  verts = []
  profile.each do |r, z|
    segments.times do |i|
      angle = 2.0 * Math::PI * i / segments
      verts << [cx + r * Math.cos(angle), cy + r * Math.sin(angle), cz + z]
    end
  end

  face_data = []
  (n - 1).times do |ring|
    segments.times do |i|
      i2 = (i + 1) % segments
      v0 = ring * segments + i;  v1 = ring * segments + i2
      v2 = (ring+1)*segments + i2; v3 = (ring+1)*segments + i
      face_data += [v0+1, v1+1, v2+1, v3+1]
    end
  end

  add_polyface_mesh(model_space, verts, face_data)
end

# ─────────────────────────────────────────────────────────────────
# Helper: revolución con estrías sinusoidales
#   flutes      : número de canales (20 en columna dórica)
#   flute_depth : profundidad como fracción del radio (0.06 ≈ dórico)
#   segments    : múltiplo de flutes para aristas limpias
# ─────────────────────────────────────────────────────────────────
def add_fluted_revolution_mesh(model_space, cx, cy, cz, profile,
                               segments: 360, flutes: 20, flute_depth: 0.06)
  n     = profile.size
  verts = []
  profile.each do |r_base, z|
    segments.times do |i|
      angle   = 2.0 * Math::PI * i / segments
      flute_r = flute_depth * r_base * (1.0 - Math.cos(flutes * angle)) / 2.0
      r       = r_base - flute_r
      verts << [cx + r * Math.cos(angle), cy + r * Math.sin(angle), cz + z]
    end
  end

  face_data = []
  (n - 1).times do |ring|
    segments.times do |i|
      i2 = (i + 1) % segments
      v0 = ring * segments + i;  v1 = ring * segments + i2
      v2 = (ring+1)*segments + i2; v3 = (ring+1)*segments + i
      face_data += [v0+1, v1+1, v2+1, v3+1]
    end
  end

  add_polyface_mesh(model_space, verts, face_data)
end

# ─────────────────────────────────────────────────────────────────
# Columna dórica según proporciones vitruvianas clásicas
#   scale   = módulo = radio inferior (en unidades de dibujo)
#   Fuste   : 14 módulos, éntasis sinusoidal, adelgazamiento 5/6, 20 estrías
#   Equino  : ovolo (cuarto de elipse) r_top → 1.15r, altura 0.5r
#   Ábaco   : losa cuadrada 2.4r × 2.4r × 0.5r
# ─────────────────────────────────────────────────────────────────
def draw_doric_column(model_space, utility, scale: 1.0, segments: 360)
  pt_raw  = utility.GetPoint(DISP_E_PARAMNOTFOUND, "Base de la columna dórica (centro): ")
  cx = pt_raw[0]; cy = pt_raw[1]; cz = pt_raw[2]

  r_bot   = 1.0       * scale
  r_top   = (5.0/6.0) * scale
  h_fuste = 14.0      * scale

  # Fuste con éntasis y 20 estrías
  shaft_profile = 24.times.map do |i|
    t = i / 23.0
    r = r_bot + (r_top - r_bot) * t + 0.02 * scale * Math.sin(Math::PI * t)
    [r, t * h_fuste]
  end
  add_fluted_revolution_mesh(model_space, cx, cy, cz, shaft_profile,
                             segments: segments, flutes: 20, flute_depth: 0.06)

  # Equino — ovolo: cuarto de elipse (tangente vertical abajo, horizontal arriba)
  h_ech    = 0.5  * scale
  r_echo   = 1.15 * scale
  ech_profile = 24.times.map do |i|
    t = i / 23.0
    r = r_top + (r_echo - r_top) * Math.sin(Math::PI * t / 2.0)
    [r, h_fuste + t * h_ech]
  end
  add_revolution_mesh(model_space, cx, cy, cz, ech_profile, segments: segments)

  # Ábaco — losa cuadrada (semilado 1.2r → lado total 2.4r)
  h_ab        = 0.5 * scale
  semilado_ab = 1.2 * scale
  ab_cz       = cz + h_fuste + h_ech + h_ab / 2.0
  model_space.AddBox(make_point(cx, cy, ab_cz), semilado_ab * 2, semilado_ab * 2, h_ab)

  total = h_fuste + h_ech + h_ab
  puts "Columna dórica vitruviana (módulo #{scale})"
  puts "  Radio inf/sup  : #{"%.2f"%r_bot} / #{"%.2f"%r_top}"
  puts "  Fuste          : #{"%.2f"%h_fuste} (14 módulos, 20 estrías)"
  puts "  Equino + Ábaco : #{"%.2f"%(h_ech+h_ab)} (1 módulo)"
  puts "  Altura total   : #{"%.2f"%total}"
end

if __FILE__ == $0
  model_space, utility = acad_connect
  draw_doric_column(model_space, utility, scale: 100)
end

