# ============================================
# Lesson 2: Variables & Data Types
# ============================================
# Run this file: ruby 02_variables_and_types.rb

# --- Numbers ---
integer = 42
float = 3.14
negative = -7

puts "Integer: #{integer}"
puts "Float: #{float}"
puts "Negative: #{negative}"

# Arithmetic
puts "\n--- Arithmetic ---"
puts "10 + 3 = #{10 + 3}"
puts "10 - 3 = #{10 - 3}"
puts "10 * 3 = #{10 * 3}"
puts "10 / 3 = #{10 / 3}"      # integer division!
puts "10.0 / 3 = #{10.0 / 3}"  # float division
puts "10 % 3 = #{10 % 3}"      # modulo (remainder)
puts "2 ** 8 = #{2 ** 8}"      # exponentiation

# --- Strings ---
puts "\n--- Strings ---"
greeting = "Hello"
puts greeting.length        # => 5
puts greeting.upcase        # => "HELLO"
puts greeting.downcase      # => "hello"
puts greeting.reverse       # => "olleH"
puts greeting.include?("ell")  # => true
puts greeting * 3           # => "HelloHelloHello"
puts greeting + " World"    # => "Hello World"

# --- Booleans ---
puts "\n--- Booleans ---"
is_ruby_fun = true
is_hard = false
puts "Ruby is fun: #{is_ruby_fun}"
puts "Ruby is hard: #{is_hard}"

# --- Nil (Ruby's "nothing" value) ---
puts "\n--- Nil ---"
nothing = nil
puts "Value is nil: #{nothing.nil?}"  # => true
puts "Value: #{nothing.inspect}"      # => nil

# --- Type checking ---
puts "\n--- Type checking ---"
puts 42.class          # => Integer
puts 3.14.class        # => Float
puts "hello".class     # => String
puts true.class        # => TrueClass
puts nil.class         # => NilClass
puts [1,2,3].class     # => Array

# --- Type conversion ---
puts "\n--- Type conversion ---"
puts "42".to_i      # String to Integer => 42
puts "3.14".to_f    # String to Float => 3.14
puts 42.to_s        # Integer to String => "42"
puts 42.to_f        # Integer to Float => 42.0

# ============================================
# EXERCISE:
# ============================================
# 1. Create variables for your name, age, and height
# 2. Print a sentence using all three with interpolation
# 3. What happens when you divide 7 by 2? How about 7.0 by 2?
