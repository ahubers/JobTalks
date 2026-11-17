
import math 

# Sales tax function
def salesTax(n):
    print("salesTax called!")
    return n * 1.07

# floor function
def floor(n):
    print("floor called!")
    return math.floor(n)

# map, as a list comprehension
def map(f, xs):
    return [f(x) for x in xs]

# composition
def compose(f, g, x):
    return f(g(x))
    
# Map fusion examples
# --------------------

items = [20.0 , 35.0 , 50.0]

# Option 1:
#   map (floor (map salesTax items))
opt1 = map(floor, map(salesTax, items))
print("Option 1: ")
print(opt1)


# Option 2:
#   map (floor . salesTax) items
def floor_salesTax(x):
    return floor(salesTax(x))

opt2 = map(floor_salesTax, items)
print("Option 2: ")
print(opt2)