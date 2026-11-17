
counter = 0 

def inc(x):
    global counter
    counter += 1
    return x + counter 

# Weird: I have inc(10) = 11, but inc(10) = 12.
# But inc(10) should equal inc(10)
# I mean, inc(10) = inc(10)
# so does 11 == 12?

# Why purity? Tell a junior developer to write this application:
# > A web page with two buttons that control a light bulb.
