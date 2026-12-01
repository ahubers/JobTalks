
import math 

# ------------------------------------------------------------------------------
# Let's first talk about these ideas but in "real world", modern programming.
# That is:
# 1. What is Higher-order programming like in Python?
# 2. When can we do equational reasoning in Python?

# ------------------------------------------------------------------------------
# We'll illustrate higher-order programming in Python using **Decorators**, 
# which are actually higher-order functions/classes.

# Define a Function() class
class Function: 
    def __init__(self, f):
        self.f = f 

    # if f = Function(g), then
    # f(x) = g(x)
    def __call__(self, *args, **kwargs):
        return self.f(*args, **kwargs)

    # if f = Function(f0) and g = Function(g0), then
    # (f * g)(x) = f0(g0(x))
    def __mul__(self, g):
        def h(x):
            return self(g(x))
        return h

# Define a "tax" function as expected.
def tax(n):
    return n * 1.07

# We can apply the Function() class in two ways:
# 1.    Directly, which returns an object of type Function()
salesTax = Function(tax)

# or 2. As a decorator, which is syntactic sugar for the above:
@Function
def floor(n):
    return math.floor(n)

# What has happened? when we write
#   salesTax = Function(tax)
# then:
# 1. the "tax" function is passed to the __init__ of Function()
# 2. An object is created with methods for __call__ and __mul__,
#    and with attribute "f" equal to "tax".
# 3. That object is returned and assigned to name "salesTax"

# We overrode __call__ so that calling
# - salesTax(1) = salesTax.f(1) = 1 * 1.07
# - floor(3.25) = floor.f(3.25) = math.floor(3.25)

# print(salesTax(1))
# print(floor(3.25))

# We overrode __Mult__ so that multiplication of functions is composition:
#   (floor * salesTax)(100.25)
# = floor.f(salesTax.f(100.25))
# = floor.f(100.25 * 1.07)
# = math.floor(100.25 * 1.07)

# print((floor * salesTax)(100.25))

# Here is map as a higher-order function.
# (Higher-order functions exist in Python, too!)
def map(f, xs):
    return [f(x) for x in xs]

# Items, from before
items = [20.0 , 35.0 , 50.0]

# Option 1:
#   map(floor, map(salesTax, items))

# print("map(floor, map(salesTax, items)) = {0}".
#      format(map(floor, map(salesTax, items))))

# Option 2:
#   map(floor * salesTax, items)

# print("map(floor * salesTax, items) = {0}".
#      format(map(floor * salesTax, items)))

# ------------------------------------------------------------------------------
# Next, let's muddy the waters by adding state + printing to salesTax and floor

# Init global state variable "counter" to 10
COUNTER_INIT = 10
counter = COUNTER_INIT

# Reset counter variable to 10
def reset_counter():
    global counter
    counter = COUNTER_INIT

# Sales tax function
@Function
def salesTax(n):
    global counter
    counter = counter * 1.07
    print("salesTax called!")
    return n * 1.07

# floor function
@Function
def floor(n):
    global counter
    counter = math.floor(counter)
    print("floor called!")
    return math.floor(n)

# ------------------------------------------------------------------------------
# Map fusion examples
# --------------------

# option 1:
# ----------------------------------
#   map(floor, map(salesTax, items))

# print("Running Option 1:\n")
# opt1 = map(floor, map(salesTax, items))
# print("Counter is:")
# print(counter)

# option 2:
# ------------------------------
#   map(floor . salesTax, items)

# reset_counter()
# print("\nRunning Option 2:\n")
# opt2 = map(floor * salesTax, items)
# print("Counter is:")
# print(counter)

# ------------------------------------------------------------------------------
# Explanation
# -----------

# In option 1:
# After 
#   map(salesTax, items)
# We have:
#   counter = 1.07 ^ 3 * 10 = 12.25043...
# And after
#   map(floor, map(salesTax, items))
# We have:
#   counter = floor (12.25043...) = 12

# In Option 2:
# After 
#   map(floor . salesTax, items)
# We have:
#   counter = floor (10 * 1.07) = 10.7 = 10 
# then it triggers again: 
#   counter = floor (10 * 1.07) = 10
# So counter = 10





# ------------------------------------------------------------------------------
# Conclusion
# ----------
# The answer is: no, it would not be safe in general to replace 
#   map(floor, map(salesTax, items))
# with
#   map(floor . salesTax, items)
