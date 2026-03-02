# ============================================
# Lesson 4: Loops & Iteration
# ============================================
# Run this file: ruby 04_loops.rb

# --- times ---
puts "--- times ---"
5.times { |i| puts "Iteration #{i}" }

# With a block (multi-line)
3.times do |i|
  puts "Round #{i + 1}"
end

# --- each (the Ruby way!) ---
puts "\n--- each ---"
fruits = ["apple", "banana", "cherry"]
fruits.each { |fruit| puts fruit }

# each with index
fruits.each_with_index do |fruit, index|
  puts "#{index}:-> #{fruit}"
end

# --- while ---
puts "\n--- while ---"
counter = 0
while counter < 5
  puts "Counter: #{counter}"
  counter += 1
end

# --- until (opposite of while) ---
puts "\n--- until ---"
n = 10
until n <= 0
  puts "Countdown: #{n}"
  n -= 2
end

# --- for (rarely used in Ruby) ---
puts "\n--- for ---"
for i in 1..5
  puts "Number: #{i}"
end

# --- Ranges ---
puts "\n--- Ranges ---"
(1..5).each { |n| puts n }   # 1 to 5 (inclusive)
(1...5).each { |n| puts n }  # 1 to 4 (exclusive of 5)

# --- upto and downto ---
puts "\n--- upto/downto ---"
1.upto(5) { |n| print "#{n}, " }
puts
5.downto(1) { |n| print "#{n}, " }
puts

# --- loop with break ---
puts "\n--- loop with break ---"
i = 0
loop do
  break if i >= 5
  puts "i = #{i}"
  i += 1
end

# --- next (skip iteration) ---
puts "\n--- next (skip) ---"
(1..10).each do |n|
  next if n.even?
  puts "Odd: #{n}"
end

# ============================================
# EXERCISE:
# ============================================
# 1. Print the first 10 Fibonacci numbers using a loop
# 2. Use .each to iterate over an array of your favorite foods
# 3. Print all numbers from 1 to 20, but skip multiples of 3
#fibonacci
puts "\n--- Fibonacci ---"
a, b = 0, 1
100.times do
  puts a
  a, b = b, a + b
end
