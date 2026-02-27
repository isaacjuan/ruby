# ============================================
# Lesson 1: Hello World & Basic Output
# ============================================
# Run this file: ruby 01_hello_world.rb

# puts prints a line with a newline at the end
puts "Hello, World!"
puts "Welcome to Ruby!"

# print does NOT add a newline
print "Hello "
print "World"
puts  # just prints a newline

# p prints the "inspect" version (useful for debugging)
p "Hello"       # => "Hello"  (shows the quotes)
p 42            # => 42
p [1, 2, 3]     # => [1, 2, 3]

# String interpolation (use double quotes!)
name = "Rubyist"
puts "Hello, #{name}!"

# Single quotes do NOT interpolate
puts 'Hello, #{name}!'  # prints literally: Hello, #{name}!

# Multi-line string with heredoc
message = <<-TEXT
  Welcome to Ruby!
  Ruby is a beautiful language
  designed for programmer happiness.
TEXT
puts message

# ============================================
# EXERCISE: Try these yourself!
# ============================================
# 1. Print your name using puts
# 2. Create a variable with your age and interpolate it into a string
# 3. Use p to inspect different values
