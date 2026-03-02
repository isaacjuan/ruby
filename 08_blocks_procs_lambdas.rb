# ============================================
# Lesson 8: Blocks, Procs & Lambdas
# ============================================
# Run this file: ruby 08_blocks_procs_lambdas.rb

# --- Blocks ---
# A block is a chunk of code you pass to a method
# Two syntaxes: { } for single-line, do...end for multi-line

puts "--- Blocks ---"
[1, 2, 3].each { |n| puts n * 2 }

[1, 2, 3].each do |n|
  squared = n ** 2
  puts "#{n} squared is #{squared}"
end

# --- yield ---
# Methods can accept blocks using yield
def with_logging
  puts "[LOG] Starting..."
  result = yield
  puts "[LOG] Done! Result: #{result}"
end

with_logging { 2 + 2 }
with_logging { "Hello".upcase }

# Check if block given
def maybe_yield
  if block_given?
    yield
  else
    puts "No block given"
  end
end

maybe_yield { puts "Block!" }
maybe_yield

# --- Procs ---
# A Proc is a saved block (an object you can store and reuse)
puts "\n--- Procs ---"

square = Proc.new { |n| n ** 2 }
# or
double = proc { |n| n * 2 }

puts square.call(5)   # => 25
puts double.call(5)   # => 10

# Pass to methods
puts [1, 2, 3, 4].map(&square).inspect   # => [1, 4, 9, 16]
puts [1, 2, 3, 4].map(&double).inspect   # => [2, 4, 6, 8]

# --- Lambdas ---
# Like Procs, but stricter about arguments and return behavior
puts "\n--- Lambdas ---"

multiply = lambda { |a, b| a * b }
# or (stabby lambda syntax, preferred)
divide = ->(a, b) { a.to_f / b }

puts multiply.call(3, 4)   # => 12
puts divide.call(10, 3)    # => 3.333...

# Lambda vs Proc: argument checking
flexible_proc = proc { |a, b| "a=#{a}, b=#{b}" }
strict_lambda = ->(a, b) { "a=#{a}, b=#{b}" }

puts flexible_proc.call(1)        # => "a=1, b="  (no error)
# puts strict_lambda.call(1)      # => ArgumentError!
puts strict_lambda.call(1, 2)     # => "a=1, b=2"

# --- Symbol to Proc shortcut ---
puts "\n--- Symbol to Proc ---"
# &:method_name converts a symbol to a block
words = ["hello", "WORLD", "Ruby"]
puts words.map(&:upcase).inspect     # => ["HELLO", "WORLD", "RUBY"]
puts words.map(&:length).inspect     # => [5, 5, 4]
puts [1, 2, 3, 4].select(&:even?).inspect  # => [2, 4]

# --- Closures ---
puts "\n--- Closures ---"
def make_counter
  count = 0
  incrementer = -> { count += 1; count }
  decrementer = -> { count -= 1; count }
  [incrementer, decrementer]
end

inc, dec = make_counter
puts inc.call  # => 1
puts inc.call  # => 2
puts inc.call  # => 3
puts dec.call  # => 2

# ============================================
# EXERCISE:
# ============================================
# 1. Create a method `apply_twice` that takes a value and a block,
#    applies the block twice, and returns the result
# 2. Create a lambda that checks if a number is prime
# 3. Use map with a Proc to convert an array of temperatures
#    from Celsius to Fahrenheit
