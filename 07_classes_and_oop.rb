# ============================================
# Lesson 7: Classes & Object-Oriented Programming
# ============================================
# Run this file: ruby 07_classes_and_oop.rb

# --- Basic class ---
class Dog
  # Constructor
  def initialize(name, breed)
    @name = name      # instance variable (starts with @)
    @breed = breed
  end

  # Instance method
  def bark
    puts "#{@name} says: Woof!"
  end

  def info
    "#{@name} is a #{@breed}"
  end
end

rex = Dog.new("Rex", "German Shepherd")
rex.bark
puts rex.info

# --- Getters and Setters ---
class Person
  # Manual getter and setter
  def name
    @name
  end

  def name=(new_name)
    @name = new_name
  end

  def initialize(name, age)
    @name = name
    @age = age
  end
end

# Ruby shorthand for getters/setters:
class Car
  attr_reader   :make       # getter only
  attr_writer   :color      # setter only
  attr_accessor :mileage    # both getter and setter

  def initialize(make, color, mileage)
    @make = make
    @color = color
    @mileage = mileage
  end

  def to_s
    "#{@color} #{@make} (#{@mileage} miles)"
  end
end

car = Car.new("Toyota", "Red", 50000)
puts car             # calls to_s
puts car.make        # getter
car.mileage = 51000  # setter
puts car.mileage

# --- Inheritance ---
puts "\n--- Inheritance ---"

class Animal
  attr_reader :name

  def initialize(name)
    @name = name
  end

  def speak
    "..."
  end

  def to_s
    "#{@name} the #{self.class.name}"
  end
end

class Cat < Animal  # Cat inherits from Animal
  def speak
    "Meow!"
  end

  def purr
    "Purrrr..."
  end
end

class DogV2 < Animal
  def speak
    "Woof!"
  end

  def fetch(item)
    "#{@name} fetches the #{item}!"
  end
end

cat = Cat.new("Whiskers")
dog = DogV2.new("Buddy")

puts "#{cat}: #{cat.speak}"
puts "#{dog}: #{dog.speak}"
puts dog.fetch("ball")

# Checking inheritance
puts "\ncat is a Cat? #{cat.is_a?(Cat)}"
puts "cat is an Animal? #{cat.is_a?(Animal)}"

# --- Class methods & variables ---
puts "\n--- Class methods ---"

class Counter
  @@count = 0  # class variable (shared across all instances)

  def initialize
    @@count += 1
  end

  def self.total  # class method
    @@count
  end
end

Counter.new
Counter.new
Counter.new
puts "Total counters: #{Counter.total}"  # => 3

# --- Modules (mixins) ---
puts "\n--- Modules ---"

module Swimmable
  def swim
    "#{name} is swimming!"
  end
end

module Flyable
  def fly
    "#{name} is flying!"
  end
end

class Duck < Animal
  include Swimmable
  include Flyable

  def speak
    "Quack!"
  end
end

duck = Duck.new("Donald")
puts duck.speak
puts duck.swim
puts duck.fly
puts "duck ancestors: #{Duck.ancestors.inspect}"

# --- Access control ---
class BankAccount
  def initialize(owner, balance)
    @owner = owner
    @balance = balance
  end

  def deposit(amount)
    @balance += amount
    puts "Deposited $#{amount}. Balance: $#{@balance}"
  end

  def withdraw(amount)
    if sufficient_funds?(amount)
      @balance -= amount
      puts "Withdrew $#{amount}. Balance: $#{@balance}"
    else
      puts "Insufficient funds!"
    end
  end

  def to_s
    "#{@owner}'s account: $#{@balance}"
  end

  private  # everything below is private

  def sufficient_funds?(amount)
    @balance >= amount
  end
end

account = BankAccount.new("Alice", 1000)
puts account
account.deposit(500)
account.withdraw(200)
account.withdraw(2000)
# account.sufficient_funds?(100)  # This would raise an error!

# ============================================
# EXERCISE:
# ============================================
# 1. Create a `Book` class with title, author, and pages attributes
#    Add a method `long?` that returns true if pages > 300
# 2. Create a `Library` class that stores books in an array
#    Add methods: add_book, find_by_author, list_books
# 3. Create a module `Printable` with a `print_details` method
#    and include it in your Book class
