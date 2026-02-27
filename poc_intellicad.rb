# ============================================
# POC: Conexion a Cornerstone/IntelliCAD via COM (WIN32OLE)
# ============================================
# Prerequisito: ejecutar register_cornerstone_tlb.rb como Administrador UNA VEZ
#   para registrar el TypeLib version 1.1 en el registro de Windows.
#
# Run: ruby poc_intellicad.rb
#
# API IntelliCAD = AutoCAD con diferencia:
#   doc.HWND  (en Document, no en Application)

require 'win32ole'

PROG_ID = 'Cornerstone.Application'

def try_get(label, width = 16)
  puts "  #{label.ljust(width)}: #{yield}"
rescue => e
  puts "  #{label.ljust(width)}: (no: #{e.message.split("'").first.strip})"
end

puts "=== Cornerstone COM POC ==="
puts "Conectando a #{PROG_ID}..."

begin
  app = WIN32OLE.connect(PROG_ID)
  puts "  Conectado OK"
rescue => e
  puts "  Error: #{e.message}"
  puts "  Asegurate de que Cornerstone este abierto."
  exit 1
end

puts "\n=== Propiedades de Application ==="
try_get('Name')     { app.Name }
try_get('Version')  { app.Version }
try_get('FullName') { app.FullName }
try_get('Path')     { app.Path }
try_get('Visible')  { app.Visible }

begin
  name_test = app.Name
rescue => e
  name_test = nil
end
if name_test.nil?
  puts ""
  puts "DIAGNOSTICO: GetIDsOfNames falla - TypeLib no registrado."
  puts "  Ejecuta como ADMINISTRADOR:"
  puts "    ruby C:\\Users\\jissi\\ruby\\register_cornerstone_tlb.rb"
  puts "  O importa (doble clic como admin):"
  puts "    register_cornerstone_debug_tlb.reg"
  exit 1
end

puts "\n=== Documento activo ==="
begin
  doc = begin
    app.ActiveDocument
  rescue => e
    puts "  No hay documento activo, creando..."
    app.Documents.Add
  end

  try_get('Doc Name') { doc.Name }
  try_get('Doc Path') { doc.Path }
  # En IntelliCAD/Cornerstone HWND esta en Document (no en Application)
  try_get('HWND')     { doc.HWND }

  ms = doc.ModelSpace
  puts "  #{'ModelSpace'.ljust(16)}: OK (#{ms.Count} objetos)"
  puts "  #{'Utility'.ljust(16)}: #{doc.Utility ? 'OK' : 'nil'}"
rescue => e
  puts "  Error: #{e.message}"
end

puts "\n=== Inspeccion typelib: firma de AddLine ==="
begin
  tlb_path = 'C:\SST\Simpson_Update\IntelliCAD\Source\Build\VC.v143\Pro.Debug64\Icad.tlb'
  t = WIN32OLE_TYPE.new(tlb_path, 'IIcadModelSpace')
  m = WIN32OLE_METHOD.new(t, 'AddLine')
  puts "  AddLine return: #{m.return_type}"
  m.params.each_with_index do |p, i|
    puts "  [#{i}] #{p.name}: #{p.ole_type}  detail=#{p.ole_type_detail.inspect}"
  end
rescue => e
  puts "  Error: #{e.message}"
end
begin
  doc = begin; app.ActiveDocument; rescue => e; app.Documents.Add; end
  ms  = doc.ModelSpace
  lib = app.Library

  # IntelliCAD usa IIcadPoint (objetos COM), NO arrays VARIANT como AutoCAD
  # lib.CreatePoint(x, y, z) -> IIcadPoint
  pt0 = lib.CreatePoint(0.0,   0.0,   0.0)
  pt1 = lib.CreatePoint(100.0, 100.0, 0.0)

  line = ms.AddLine(pt0, pt1)
  puts "  Linea creada: #{line.ObjectName}"
  puts "  Length: #{line.Length}"
rescue => e
  puts "  Error: #{e.message}"
end

puts "\n=== POC completado ==="

