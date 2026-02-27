require 'win32ole'
tlb = 'C:\\SST\\Simpson_Update\\IntelliCAD\\Source\\Build\\VC.v143\\Pro.Debug64\\Icad.tlb'

# Firma de AddLine
t = WIN32OLE_TYPE.new(tlb, 'IIcadModelSpace')
m = WIN32OLE_METHOD.new(t, 'AddLine')
puts "AddLine return: #{m.return_type}"
m.params.each_with_index do |p, i|
  puts "  [#{i}] #{p.name}: #{p.ole_type}  detail=#{p.ole_type_detail.inspect}"
end

# Ver todos los metodos de IIcadModelSpace
puts "\n--- Todos los metodos de IIcadModelSpace ---"
t.ole_methods.each { |m| puts "  #{m.name}" }
