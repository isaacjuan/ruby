# ============================================
# Lesson 9: Error Handling
# ============================================
# Run this file: ruby 09_error_handling.rb

# --- begin/rescue/end ---
puts "--- Basic error handling ---"
begin
  result = 10 / 0
rescue ZeroDivisionError => e
  puts "Error caught: #{e.message}"
end

# --- Multiple rescue clauses ---
puts "\n--- Multiple rescues ---"
begin
  # Try changing this to trigger different errors:
  # num = Integer("abc")     # ArgumentError
  # arr = [1, 2]; arr.fetch(99)  # IndexError
  num = Integer("42")
  puts "Parsed: #{num}"
rescue ArgumentError => e
  puts "Bad argument: #{e.message}"
rescue IndexError => e
  puts "Index error: #{e.message}"
rescue => e
  puts "Some other error: #{e.class} - #{e.message}"
end

# --- ensure (always runs, like finally) ---
puts "\n--- ensure ---"
begin
  file = File.open("nonexistent.txt")
rescue Errno::ENOENT => e
  puts "File not found: #{e.message}"
ensure
  puts "This always runs (cleanup code goes here)"
end

# --- retry ---
puts "\n--- retry ---"
attempts = 0
begin
  attempts += 1
  puts "Attempt #{attempts}..."
  raise "Random failure!" if attempts < 3
  puts "Success on attempt #{attempts}!"
rescue RuntimeError
  retry if attempts < 3
  puts "Giving up after #{attempts} attempts"
end

# --- raise (throwing errors) ---
puts "\n--- raise ---"
def validate_age(age)
  raise ArgumentError, "Age must be positive" if age < 0
  raise ArgumentError, "Age must be a number" unless age.is_a?(Numeric)
  puts "Age #{age} is valid"
end

validate_age(25)
begin
  validate_age(-5)
rescue ArgumentError => e
  puts "Validation error: #{e.message}"
end

# --- Custom exceptions ---
puts "\n--- Custom exceptions ---"
class InsufficientFundsError < StandardError
  attr_reader :amount

  def initialize(amount)
    @amount = amount
    super("Insufficient funds: need $#{amount} more")
  end
end

def withdraw(balance, amount)
  if amount > balance
    raise InsufficientFundsError.new(amount - balance)
  end
  balance - amount
end

begin
  new_balance = withdraw(100, 150)
rescue InsufficientFundsError => e
  puts "#{e.message}"
  puts "Short by: $#{e.amount}"
end

# --- Inline rescue (use sparingly) ---
puts "\n--- Inline rescue ---"
value = Integer("abc") rescue 0
puts "Value: #{value}"  # => 0

# ============================================
# EXERCISE:
# ============================================
# 1. Write a method that divides two numbers and handles ZeroDivisionError
# 2. Create a custom exception `InvalidEmailError` and raise it
#    when an email doesn't contain "@"
# 3. Write a method that retries an operation up to 5 times before giving up
