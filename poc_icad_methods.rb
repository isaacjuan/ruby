require 'win32ole'
[
  'Cornerstone.Application',
  'Cornerstone.Application.14.0.x64',
  'ICAD.Application'
].each do |pid|
  begin
    app = WIN32OLE.connect(pid)
    puts "Conectado con: #{pid}"
    puts "Clase: #{app.class}"
    %w[Name Version FullName HWND Visible ActiveDocument Documents Caption Path].each do |m|
      begin
        val = app.send(m)
        puts "  #{m.ljust(16)}: #{val}"
      rescue => e
        puts "  #{m.ljust(16)}: no"
      end
    end
    break
  rescue => e
    puts "No: #{pid} -> #{e.message}"
  end
end
