
import math 

counter = 10

def reset_counter():
    global counter
    counter = 10

# Sales tax function
def salesTax(n):
    global counter
    counter = counter * 1.07
    print("salesTax called!")
    return n * 1.07

# floor function
def floor(n):
    global counter
    counter = math.floor(counter)
    print("floor called!")
    return math.floor(n)

# map, as a list comprehension
def map(f, xs):
    return [f(x) for x in xs]

# Map fusion examples
# --------------------

items = [20.0 , 35.0 , 50.0]

# Option 1:
#   map (floor (map salesTax items))
print("Running Option 1:\n")
opt1 = map(floor, map(salesTax, items))
print("Counter is:")
print(counter)


# Option 2:
#   map (floor . salesTax) items
def floor_salesTax(x):
    return floor(salesTax(x))

reset_counter()
print("\nRunning Option 2:\n")
opt2 = map(floor_salesTax, items)
print("Counter is:")
print(counter)

# Explanation
# --------------------

# In option 1:
# map salesTax items 
#   counter = 1.07 ^ 3 * 10 = 12.25043...
# map (floor (map salesTax items))
#   counter = floor (12.25043...) = 12

# In Option 2:
# map (floor . salesTax) items
#       counter = floor (10 * 1.07) = 10.7 = 10 
# then: counter = floor (10 * 1.07) 
# So counter = 10
