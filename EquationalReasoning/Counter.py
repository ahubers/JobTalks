
counter = 0 

def f(x):
    global counter
    counter += 1
    return x + counter 

# ------------------
# Inputs | Outputs | 
# ------------------
# f(0) | ?        |
# f(1) | ?         |
# f(0) | 3         |
# f(1) | 5         |
# ------------------

# Problem:
# f(0) = 1 
# f(0) = 3 
# Does 1 = 3?
# So f(0) != f(0)

