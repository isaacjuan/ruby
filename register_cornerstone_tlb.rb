# register_cornerstone_tlb.rb
# Registra el TypeLib de Cornerstone Debug en el registro de Windows.
# REQUIERE ejecutar como Administrador.
#
# Uso: ruby register_cornerstone_tlb.rb
# O doble-clic en register_cornerstone_debug_tlb.reg (como admin)

require 'win32ole'
require 'fiddle'
require 'fiddle/import'

TLB_PATH = 'C:\\SST\\Simpson_Update\\IntelliCAD\\Source\\Build\\VC.v143\\Pro.Debug64\\Icad.tlb'
TLB_HELPDIR = 'C:\\SST\\Simpson_Update\\IntelliCAD\\Source\\Build\\VC.v143\\Pro.Debug64'

module OleAut32
  extend Fiddle::Importer
  dlload 'oleaut32'
  # HRESULT LoadTypeLibEx(LPCOLESTR szFile, REGKIND regkind, ITypeLib** pptlib)
  extern 'long LoadTypeLibEx(void*, int, void*)'
  # HRESULT RegisterTypeLib(ITypeLib*, LPCOLESTR, LPCOLESTR)
  extern 'long RegisterTypeLib(void*, void*, void*)'
  REGKIND_REGISTER = 1   # registra en HKCR (necesita admin)
  REGKIND_NONE     = 2   # solo carga, no registra
end

# Codifica la ruta como UTF-16LE (OLESTR / LPCWSTR)
def wide_str(s)
  (s.encode('UTF-16LE') + "\x00\x00".b).to_ptr
rescue => e
  # Ruby < 2 fallback
  Fiddle::Pointer.malloc(s.length * 2 + 2).tap do |p|
    s.chars.each_with_index { |c, i| p[i*2] = c.ord; p[i*2+1] = 0 }
  end
end

puts "Cargando y registrando TypeLib..."
puts "  TLB: #{TLB_PATH}"

ptlib_buf = Fiddle::Pointer.malloc(Fiddle::SIZEOF_VOIDP)
hr = OleAut32.LoadTypeLibEx(wide_str(TLB_PATH), OleAut32::REGKIND_NONE, ptlib_buf)

if hr != 0
  puts "ERROR LoadTypeLibEx: 0x#{hr.to_i.then { |v| v < 0 ? (v + 2**32) : v }.to_s(16)}"
  puts "Verifica que la ruta al .tlb sea correcta."
  exit 1
end

puts "  TypeLib cargado OK."

ptlib = Fiddle::Pointer.new(ptlib_buf[0, Fiddle::SIZEOF_VOIDP].unpack1('Q'))
hr   = OleAut32.RegisterTypeLib(ptlib, wide_str(TLB_PATH), wide_str(TLB_HELPDIR))

if hr != 0
  code = hr.to_i.then { |v| v < 0 ? (v + 2**32) : v }
  puts "ERROR RegisterTypeLib: 0x#{code.to_s(16)}"
  if code == 0x8002801C
    puts "  -> Faltan permisos de administrador."
    puts "  -> Ejecuta PowerShell como Administrador y luego:"
    puts "       ruby C:\\Users\\jissi\\ruby\\register_cornerstone_tlb.rb"
    puts "  -> O haz doble clic en register_cornerstone_debug_tlb.reg como admin."
  end
  exit 1
end

puts "  TypeLib registrado correctamente en HKLM."
puts ""
puts "Verificando registro..."
require 'win32/registry'
guid = '{77E49E57-976B-11CF-8CCB-00A0245B09EB}'
['1.1', '1.2'].each do |ver|
  key = "SOFTWARE\\Classes\\TypeLib\\#{guid}\\#{ver}\\0\\win64"
  begin
    Win32::Registry::HKEY_LOCAL_MACHINE.open(key) do |reg|
      puts "  OK v#{ver}: #{reg['']}"
    end
  rescue => e
    puts "  FALTA v#{ver}: #{e.message}"
  end
end
