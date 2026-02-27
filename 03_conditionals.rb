# ============================================
# Lesson 3: Conditionals & Control Flow
# ============================================
# Run this file: ruby 03_conditionals.rb

# --- if / elsif / else ---
age = 20

if age >= 18
  puts "You are an adult"
elsif age >= 13
  puts "You are a teenager"
else
  puts "You are a child"
end

# --- One-liner if (postfix style) ---
puts "Can vote!" if age >= 18

# --- unless (opposite of if) ---
temperature = 35
unless temperature > 30
  puts "It's not too hot"
else
  puts "It's hot outside!"
end

# --- Comparison operators ---
puts "\n--- Comparisons ---"
puts "5 == 5: #{5 == 5}"     # equal
puts "5 != 3: #{5 != 3}"     # not equal
puts "5 > 3:  #{5 > 3}"      # greater than
puts "5 < 3:  #{5 < 3}"      # less than
puts "5 >= 5: #{5 >= 5}"     # greater or equal
puts "5 <= 3: #{5 <= 3}"     # less or equal

# --- Logical operators ---
puts "\n--- Logical operators ---"
a = true
b = false
puts "a && b: #{a && b}"     # AND
puts "a || b: #{a || b}"     # OR
puts "!a: #{!a}"             # NOT

# --- Ternary operator ---
status = age >= 18 ? "adult" : "minor"
puts "\nStatus: #{status}"

# --- Case / when (like switch) ---
puts "\n--- Case statement ---"
day = "Monday"

case day
when "Monday"
  puts "Start of work week"
when "Friday"
  puts "Almost weekend!"
when "Saturday", "Sunday"
  puts "Weekend!"
else
  puts "Midweek day"
end

# Case with ranges
score = 85
grade = case score
        when 90..100 then "A"
        when 80..89  then "B"
        when 70..79  then "C"
        when 60..69  then "D"
        else              "F"
        end
puts "Score #{score} = Grade #{grade}"

# --- Truthy and Falsy ---
# In Ruby, ONLY nil and false are falsy
# Everything else is truthy (including 0 and "")
puts "\n--- Truthy/Falsy ---"
puts "0 is truthy!" if 0
puts "Empty string is truthy!" if ""
puts "nil is falsy" unless nil
puts "false is falsy" unless false

# ============================================
# EXERCISE:
# ============================================
# 1. Write a program that checks if a number is positive, negative, or zero
# 2. Use a case statement to print the season based on a month number (1-12)
# 3. What's truthy and falsy in Ruby? (Hint: only 2 things are falsy!)
