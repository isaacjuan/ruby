require 'win32ole'
app = WIN32OLE.connect('Cornerstone.Application')
doc = app.ActiveDocument
ut  = doc.Utility

# Variantes a probar para el primer parametro de GetPoint
tests = [
  ['VT_DISPATCH null',  WIN32OLE::Variant.new(nil, WIN32OLE::VARIANT::VT_DISPATCH)],
  ['VT_EMPTY',          WIN32OLE::Variant.new(nil, WIN32OLE::VARIANT::VT_EMPTY)],
  ['String vacio',      ''],
]

tests.each do |name, val|
  begin
    puts "Probando #{name}..."
    pt = ut.GetPoint(val, 'Test: ')
    puts "  OK -> #{pt.X}, #{pt.Y}, #{pt.Z}"
    break
  rescue => e
    msg = "#{name}: #{e.message}"
    puts "  ERROR: #{msg}"
  end
end
