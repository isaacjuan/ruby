# ============================================
# Lesson 5: Arrays & Hashes
# ============================================
# Run this file: ruby 05_arrays_and_hashes.rb

# ==================
# ARRAYS
# ==================
puts "=== ARRAYS ==="

# Creating arrays
numbers = [1, 2, 3, 4, 5]
words = ["hello", "world"]
mixed = [1, "two", 3.0, true, nil]
empty = []

# Shorthand for string arrays
colors = %w[red green blue yellow]
puts colors.inspect  # => ["red", "green", "blue", "yellow"]

# Accessing elements
puts "\n--- Access ---"
puts numbers[0]      # => 1 (first)
puts numbers[-1]     # => 5 (last)
puts numbers[1..3].inspect  # => [2, 3, 4] (slice)
puts numbers.first   # => 1
puts numbers.last    # => 5

# Modifying arrays
puts "\n--- Modify ---"
arr = [1, 2, 3]
arr.push(4)          # add to end (also: arr << 4)
arr << 5             # shovel operator
arr.unshift(0)       # add to beginning
puts arr.inspect     # => [0, 1, 2, 3, 4, 5]

arr.pop              # remove from end
arr.shift            # remove from beginning
puts arr.inspect     # => [1, 2, 3, 4]

# Useful array methods
puts "\n--- Array methods ---"
nums = [3, 1, 4, 1, 5, 9, 2, 6]
puts "Sort: #{nums.sort.inspect}"
puts "Reverse: #{nums.reverse.inspect}"
puts "Unique: #{nums.uniq.inspect}"
puts "Length: #{nums.length}"
puts "Include 5? #{nums.include?(5)}"
puts "Sum: #{nums.sum}"
puts "Min: #{nums.min}"
puts "Max: #{nums.max}"
puts "Flatten: #{[[1,2],[3,[4,5]]].flatten.inspect}"
puts "Compact: #{[1, nil, 2, nil, 3].compact.inspect}"

# Powerful iteration methods
puts "\n--- Iteration methods ---"
numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]

# map - transform each element
doubled = numbers.map { |n| n * 2 }
puts "Doubled: #{doubled.inspect}"

# select - filter elements
evens = numbers.select { |n| n.even? }
puts "Evens: #{evens.inspect}"

# reject - opposite of select
odds = numbers.reject { |n| n.even? }
puts "Odds: #{odds.inspect}"

# reduce - accumulate into single value
sum = numbers.reduce(0) { |total, n| total + n }
puts "Sum: #{sum}"

# find - first matching element
first_even = numbers.find { |n| n.even? }
puts "First even: #{first_even}"

# any? / all? / none?
puts "Any > 5? #{numbers.any? { |n| n > 5 }}"
puts "All > 0? #{numbers.all? { |n| n > 0 }}"
puts "None negative? #{numbers.none? { |n| n < 0 }}"

# ==================
# HASHES (like dictionaries/maps)
# ==================
puts "\n=== HASHES ==="

# Creating hashes
person = { "name" => "Alice", "age" => 30, "city" => "Tokyo" }
puts person["name"]

# Symbol keys (preferred in Ruby!)
person = { name: "Alice", age: 30, city: "Tokyo" }
puts person[:name]    # => "Alice"
puts person[:age]     # => 30

# Adding & modifying
person[:email] = "alice@example.com"
person[:age] = 31
puts person.inspect

# Useful hash methods
puts "\n--- Hash methods ---"
puts "Keys: #{person.keys.inspect}"
puts "Values: #{person.values.inspect}"
puts "Has key? #{person.key?(:name)}"
puts "Has value? #{person.value?("Alice")}"
puts "Size: #{person.size}"

# Iterating hashes
puts "\n--- Iterate ---"
person.each do |key, value|
  puts "#{key}: #{value}"
end

# Default values
counter = Hash.new(0)  # default value is 0
"hello world".each_char { |c| counter[c] += 1 }
puts "\nCharacter counts:"
counter.sort_by { |_k, v| -v }.each { |k, v| puts "  '#{k}': #{v}" }

# ============================================
# EXERCISE:
# ============================================
# 1. Create an array of 5 numbers, then use map to square each one
# 2. Use select to filter only numbers greater than 10 from [5, 12, 3, 18, 7, 25]
# 3. Create a hash representing a book (title, author, pages, genre)
#    and print each key-value pair

nums = [3, 6, 9, 12, 15]
# But honestly, if you don't need a separate squared array,
# just use .each directly:
nums.each { |n| puts "#{n} simple squared is #{n ** 2}" }
squared = nums.map { |n| n ** 2 }  
squared.each_with_index do |sq, idx|
  puts "#{nums[idx]} squared is #{sq}"
end 
pairs = nums.zip(squared).each do |original, sq|
  puts "#{original} zip squared is #{sq}"
end
puts "the map pairs::: #{pairs.inspect}"
puts "Squared: #{squared.inspect}"
hsquares = Hash[nums.zip(squared)]
puts "Hash squares: #{hsquares.inspect}"
hsq2 = pairs.to_h
puts "Hash squares 2: #{hsq2.inspect}"

# This WORKS — zip with the pre-computed squared array:
nums.zip(nums.map { |n| n ** 2 }).each do |original, sq|
  puts "#{original} zip 2 squared is #{sq}"
end

pairs.each do |original, sq|
  puts "pair squared is #{sq}"
end


