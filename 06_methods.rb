# ============================================
# Lesson 6: Methods (Functions)
# ============================================
# Run this file: ruby 06_methods.rb

# --- Basic method ---
def greet
  puts "Hello!"
end

greet  # call it

# --- Method with parameters ---
def greet_person(name)
  puts "Hello, #{name}!"
end

greet_person("Alice")

# --- Return values ---
# Ruby returns the LAST expression automatically (implicit return)
def add(a, b)
  a + b  # no need for "return"
end

result = add(3, 4)
puts "3 + 4 = #{result}"

# Explicit return (useful for early exit)
def divide(a, b)
  return "Cannot divide by zero!" if b == 0
  a.to_f / b
end

puts divide(10, 3)
puts divide(10, 0)

# --- Default parameters ---
def greet_with_default(name = "World")
  "Hello, #{name}!"
end

puts greet_with_default          # => "Hello, World!"
puts greet_with_default("Ruby")  # => "Hello, Ruby!"

# --- Variable number of arguments (splat) ---
def sum(*numbers)
  numbers.reduce(0, :+)
end

puts "Sum: #{sum(1, 2, 3, 4, 5)}"  # => 15

# --- Keyword arguments ---
def create_user(name:, age:, email: "none")
  puts "Name: #{name}, Age: #{age}, Email: #{email}"
end

create_user(name: "Bob", age: 25)
create_user(name: "Alice", age: 30, email: "alice@example.com")

# --- Methods with blocks ---
def repeat(times)
  times.times { yield }  # yield calls the block
end

repeat(3) { puts "Ruby!" }

# With block parameter
def transform(value)
  yield(value)
end

result = transform(5) { |n| n * n }
puts "5 squared = #{result}"

# --- Predicate methods (end with ?) ---
def even?(number)
  number % 2 == 0
end

puts "4 even? #{even?(4)}"  # => true
puts "7 even? #{even?(7)}"  # => false

# --- Bang methods (end with !) ---
# Convention: ! means the method modifies the object in place
name = "hello"
puts name.upcase   # returns "HELLO", name is still "hello"
puts name          # => "hello"
name.upcase!       # modifies name in place
puts name          # => "HELLO"

# ============================================
# EXERCISE:
# ============================================
# 1. Write a method that takes a string and returns it reversed and uppercased
# 2. Write a method called `factorial` that calculates n! (e.g., factorial(5) = 120)
# 3. Write a method that accepts keyword arguments for a rectangle
#    (width:, height:) and returns the area
