require 'win32ole'
require 'fiddle'
require 'fiddle/import'

module OleAut
  extend Fiddle::Importer
  dlload 'oleaut32'
  extern 'int LoadTypeLibEx(void*, int, void*)'
  extern 'int RegisterTypeLib(void*, void*, void*)'
end

TLB_PATH = 'C:\SST\cornerstone\IntelliCAD\Source\Build\VC.v143\Pro.Debug64\Icad.tlb'
wpath = (TLB_PATH.encode('UTF-16LE').b + "\x00\x00")

# Cargar la typelib
ptl = Fiddle::Pointer.malloc(8)
hr = OleAut.LoadTypeLibEx(wpath, 2, ptl)   # REGKIND_NONE = 2
printf("LoadTypeLibEx : 0x%08X %s\n", hr, hr == 0 ? 'OK' : 'FAIL')
exit 1 unless hr == 0

# Registrar en el sistema
itl = Fiddle::Pointer.new(ptl[0, 8].unpack1('Q'))
hr2 = OleAut.RegisterTypeLib(itl, wpath, nil)
printf("RegisterTypeLib: 0x%08X %s\n", hr2, hr2 == 0 ? 'OK' : 'FAIL')

# Verificar que ahora resuelve métodos
if hr2 == 0
  puts "\nProbando metodos en Cornerstone.Application..."
  app = WIN32OLE.connect('Cornerstone.Application')
  %w[Name Version ActiveDocument].each do |m|
    begin
      puts "  #{m}: #{app.send(m)}"
    rescue => e
      puts "  #{m}: no (#{e.message.split("'").first.strip})"
    end
  end
end
