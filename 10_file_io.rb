# ============================================
# Lesson 10: File I/O
# ============================================
# Run this file: ruby 10_file_io.rb
require 'win32ole'

# --- Writing to a file ---
puts "--- Writing ---"
File.write("sample.txt", "Hello, Ruby!\nThis is line 2.\nLine 3 here.\n")
puts "File written!"

# --- Reading a file ---
puts "\n--- Reading (entire file) ---"
content = File.read("sample.txt")
puts content

# --- Reading line by line ---
puts "--- Reading (line by line) ---"
File.readlines("sample.txt").each_with_index do |line, i|
  puts "#{i + 1}: #{line.chomp}"  # chomp removes trailing newline
end

# --- Appending to a file ---
puts "\n--- Appending ---"
File.open("sample.txt", "a") do |file|
  file.puts "This line was appended!"
end
puts File.read("sample.txt")

# --- Using blocks (auto-closes file) ---
puts "--- Block style (preferred) ---"
File.open("sample.txt", "r") do |file|
  file.each_line do |line|
    puts line.upcase
  end
end
# File is automatically closed here

# --- File info ---
puts "\n--- File info ---"
puts "Exists? #{File.exist?("sample.txt")}"
puts "Size: #{File.size("sample.txt")} bytes"
puts "Directory? #{File.directory?("sample.txt")}"
puts "Extension: #{File.extname("sample.txt")}"
puts "Basename: #{File.basename("sample.txt", ".txt")}"
puts "Dirname: #{File.dirname("/path/to/sample.txt")}"

# --- Working with directories ---
puts "\n--- Directories ---"
puts "Current dir: #{Dir.pwd}"
puts "Files here: #{Dir.glob("*.rb").first(5).inspect}"

# --- Cleanup ---
File.delete("sample.txt") if File.exist?("sample.txt")
puts "\nCleaned up sample.txt"

# ============================================
# EXERCISE:
# ============================================
# 1. Write a program that creates a file with 10 lines of text,
#    then reads it back and prints only lines containing a specific word
# 2. Write a simple CSV parser that reads comma-separated values
# 3. Create a program that counts the number of words in a text file

# Conectar con IntelliCAD vía COM
acad = WIN32OLE.new('AutoCAD.Application')  # En IntelliCAD puede variar el ProgID
acad.Visible = true

# Crear un nuevo documento
doc = acad.Documents.Add

# Acceder al espacio de modelo
model_space = doc.ModelSpace

# Dibujar una línea de (0,0,0) a (100,100,0)
# AutoCAD COM requires points as SAFEARRAY of VT_R8 (doubles)
def make_point(x, y, z)
  pt = WIN32OLE::Variant.array([3], WIN32OLE::VARIANT::VT_R8)
  pt[0] = x.to_f
  pt[1] = y.to_f
  pt[2] = z.to_f
  pt
end

start_point = make_point(0, 0, 0)
end_point   = make_point(100, 100, 0)
line = model_space.AddLine(start_point, end_point)
puts "Línea dibujada desde #{start_point} hasta #{end_point}"