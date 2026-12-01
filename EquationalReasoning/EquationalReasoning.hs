module EquationalReasoning where
import Data.Char (toUpper)
import Prelude hiding 
  (sum, concat, length, map, repeat, sqrt, filter, any, all, const, succ, reverse, unlines , negate)

{- -----------------------------------------------------------------------------
Talk for Augustana College, Weds Feb 25, 2026
Alex Hubers, University of Iowa
20 minutes? 40 minutes? Can't recall.
--------------------------------------------------------------------------------
-- (1) introduction.

SAY:
Some ground rules:
1. Please just call me Alex.
2. This talk is meant to feel like a classroom, 
   so ask questions and answer mine.

SAY:
Today I want to share a topic I love: functional programming.
This talk is in some ways an advertisement for a programming paradigm called
"Pure functional programming". 

SAY:
I'd like to begin by saying that I am taking a bit of a risk: I'm
introducing you to something I love, knowing you may not quite like it. I've
really done my best to make functional programming approachable, which is hard 
to do not because functional programming is particularly challenging, but 
because it's so different from how imperative programming is taught.  But 
I encourage you to remember that it's okay if not everything in this talk clicks
right now---you're learning a different way to think about programming.

SAY:

My love for functional programming, and more broadly, programming
languages, setms from a question that interested me a lot in undergrad. The
question pertains to two concepts I saw in two different areas, but with the
same name: functions. I saw them in both of my majors, but they weren't quite
the same thing. And I was really interested in thinking about what we could do
to make them more similar. So to start, I'll ask:

WRITE/QUESTION: 
## How are mathematical functions different from programming language functions?
Possible answers:
- A math function always takes the same input to the same output (deterministic)
  - aka, no randomness / probability
  - Must return an output!
- Other "side effects":
  - Mutable state
  - Exceptions
  - Reading input & writing output

SAY:
  Functions in Haskell behave more like mathematical functions. In particular... 
WRITE: 
  functions in Haskell...
  - 1. have no side-effects (purity)

  And also, something neat:
  - 2. can be inputs/outputs of other functions (higher-order)

WRITE:
  ## Learning Objectives
  You will learn to:
  - Write higher-order programs in Haskell
  - Reason equationally about programs
-} 

-- SAY:
--   Before we begin, I should comment that... 
-- WRITE:
--   I'm typing in the comments of a Haskell file! Here's some code:
x = 1 + 1
-- I will be evaluating Haskell code in comments like this:

-- >>> x + 2 + 3 * 4
-- 16

--------------------------------------------------------------------------------
-- (2) referential transparency

-- SAY:
--   First let's talk about why e.g. Python functions aren't quite math 
--   functions. 
--   (Open Counter.py)

-- SAY:
--   f relies on hidden mutable state, meaning it is not a mathematical function:
-- WRITE:
--   We have:
--     f(10) = 11
--     f(10) = 12
-- therefore:
--    f(10) != f(10)
-- SAY:
--   This is a problem! Math functions don't behave this way!

--------------------------------------------------------------------------------
-- SAY:
--   I next want to demonstrate in Haskell why mathematical reasoning can
--   be valuable, which I'll do in a few steps. First, 
--   Functions in Haskell are written equationally, with inputs 
--   on the LHS and outputs on the RHS. 

-- SAY:
--   For example, this function applies a 7% sales tax to its input:
salesTax(n) = 1.07 * n

-- SAY:
--   For the purpose of illustration, let's suppose 
--   we have a list of items in some purchase. 
items = [20.0 , 35.0 , 50.0]

-- WRITE:
--   Let's first talk about lists. A list can be either
--   - empty, written as []
--   - or a head and a tail, written as (x : xs) 
--   E.g. if 
--     xs = [xs_0, ... , xs_n] 
--   then 
--     (x : xs) = [x , xs_0, ... , xs_n]

-- WRITE:
--   The syntax [1, 2, 3] is syntactic sugar for 1 : 2 : 3 : [] 
--   For example:
items2 = 20.0 : 35.0 : 50.0 : [] 

-- >>> items == items2
-- True

-- SAY:
--   We define functions with list inputs by writing an equation for
--   each case. For example,
--   Let's apply the sales tax to each item. 
salesTaxAll([])       = [] 
salesTaxAll(x : xs) = salesTax x : salesTaxAll xs
--           ^   ^                  
--        head   tail             
{-
SAY:
  Now, we are using recursion. I will argue that the recursion you've seen 
  in classes is much scarier than this recursion, precisely because of
  pure functional programming. When you're introduced to recursion via,
  say, the Towers of Hanoi, you have to worry about call frames or stacks of environments---all the ways that the "environment" changes at each recursive call.

  Without that stuff, we can think about this recursion with a "copy and paste" 
  mindset.
  For example: 
WRITE:
  salesTaxAll(1 : 2 : [])
SAY:
  The key insight is we can "rewrite" by the equations above.
  We "match" on the second equation, i.e.,
  x = 1 and xs = (2 : []). Then...
WRITE:
= salesTax(1) : (salesTaxAll(2 : []))
  {Apply snd equation again}
= salesTax(1) : salesTax(2) : salesTaxAll([])
  {Apply first equation}
= salesTax(1) : salesTax(2) : []
  {syntactic sugar}
= [salesTax 1, salesTax 2]

WRITE:
  This is called *equational reasoning*. 

SAY:
  Equational reasoning makes program behavior easier to predict, 
  analyze, optimize, and verify. We can use equational reasoning to
  - prove program correctness 
  - derive and implement optimizations
  Equational reasoning is also the fundamental basis for interactive
  theorem proves such as Lean, Roq, and Agda.

SAY: 
  Moving on, let's see how this function works on `items`.

>>> salesTaxAll(items)
[21.400000000000002,37.45,53.5]
 -} 

-- SAY: 
--   Because I'm a discrete mathematician, I am uncomfortable
--   with floating point precision. 
--   Let's just suppose that we have run out all coin change at our store,
--   and so we're going to round down each item. 
-- >>> floor 1.23
-- 1

-- SAY:
--   Let's apply that to every element of the list:
floorAll([]) = [] 
floorAll(x : xs) = floor x : floorAll xs 

-- The final result of our transaction:
-- >>> floorAll(salesTaxAll(items))
-- [21,37,53]

--------------------------------------------------------------------------------
-- Higher order functions

-- SAY:
--   I next want to talk about higher order functions, which are functions that
--   accept *other* functions as inputs. These are an idea from functional 
--   programming which are now pretty common in other languages (Java, Python)
--   and called *decorators*.

-- QUESTION: 
--   To illustrate, what is the only change we've made between salesTaxAll 
--   and floorAll?
-- COPY PASTE FOR REFERENCE:
--   salesTaxAll([])      = [] 
--   salesTaxAll(x : xs)  = salesTax(x) : salesTaxAll(xs)
--   floorAll([])         = [] 
--   floorAll(x : xs)     = floor(x)    : floorAll(xs)
-- A: We replaced "salesTax" with "floor".

-- SAY:
--   I like to think that Computer Scientists deal in **abstractions**.
--   Let's abstract the structure of these two functions. 
--   We will do so by using a *higher-order* function. 
-- DO IN REAL TIME: 
-- 0. start with def'n of floorAll
-- 1. Rename floorAll to map
-- 2. add f as input 
-- 3. replace floor with f 
--   floorAll([])         = [] 
--   floorAll(x : xs)     = floor(x) : floorAll(xs)

map(f , [])     =  []                       -- (1)
map(f , x : xs) = f(x) : map(f, xs)          -- (2)

-- SAY:
--   Now we can reimplement our functions using map. 
itemsAfterTax = map(salesTax, items)

-- SAY:
--   Compare the following:
-- >>> map(salesTax, items)
-- [21.400000000000002,37.45,53.5]

-- >>> salesTaxAll(items)
-- [21.400000000000002,37.45,53.5]

floorItems = map(floor, map(salesTax, items))

-- SAY:
--   And compare:
-- >>> floorItems
-- [21,37,53]

-- >>> floorAll(salesTaxAll(items))
-- [21,37,53]

-- WRITE:
--   More interestingly, what about:
floorAndTax(n) = floor(salesTax(n))

-- Compare:
-- >>> map(floorAndTax, items)
-- [21,37,53]

-- This is interesting! These appear to be the same function.

--------------------------------------------------------------------------------
-- We next need to talk about *function composition*

-- WRITE: 
-- Function composition is written (f . g) and defined by
--   (f . g) x = f (g x)

-- SAY: 
--   For example,
-- WRITE:
--   (floor . salesTax)(x) = floor(salesTax(x))

-- SAY:
--   What we have right now is:

-- >>> floorAll(salesTaxAll(items))
-- [21,37,53]

-- SAY:
--   Which appears to behave the same as:

-- >>> map(floorAndTax, items)
-- [21,37,53]

-- SAY:
--   Which is the same as:
-- >>> map (floor . salesTax , items)
-- [21,37,53]

-- SAY:
--   And so we expect that...
-- WRITE:
--    map(floor, map(salesTax, items)) = map(floor . salesTax, items)

{- WRITE: 
  In general, this is called the "map fusion" law.
  **Map fusion law**:
    map(f . g, [x1 , ... , xn]) = map(f, map(g, [x1 , ... , xn]))

WRITE:
  To prove the map fusion law, we will use the following identity:
    map(h, [y1 , y2,  ... , yn]) = [h(y1) , h(y2), ... , h(yn)]  (equation 1)
SAY:
  Let's call this "Equation 1".
  We'll go through the proof quickly, which uses *induction* over the
  *list*. You may be more familiar with induction over natural numbers,
  but induction is actually more general!
QUESTION:
  Can anyone remind me of what mathematical induction is?
Answer:
  To prove that something is true of all numbers > 0, we prove it is true for 0,
  and prove it is true for n + 1 under the assumption that it is true of n. 
SAY:
  Here, instead, we prove something is true for the empty list, then prove it
  is true for the list [y1, y2 ,  ..., yn] assuming it is true for [y2, ..., yn].
Proof:
For the Base Case ([]):
    map(h, [])
    {by definition of map}
  = []
So this is trivially correct!
For the step case ([y1 , ... , yn , ... , yn]),
assume that 
  map(h , [y2 , ... , yn]) = [h y2 , ... , h yn]
then:
    map(h, [y1, y2, ... , yn])
    {desugar list}
  = map(h , y1 : y2 : ... : yn : []) 
    {by def'n of map for (x : xs)}
  = h(y1) : map(h,  y2 : ... : yn : [])
            ---------------------------
    {inductive hypothesis}
  = h(y1) : h(y2) : ... : h(yn) : []
           -------------------------
    {syntactic sugar}
  = [h(y1), h(y2), ... , h(yn)]

SAY:
  Now, back to our proof of map fusion.

START WITH:
    map(f . g, [x1 , ... , xn])
  = ...
  = map(f, map(g , [x1 , ... , xn]))
SAY:
  We need to fill in the middle. 
QUESTION: 
  How should we approach this proof?

Answer:
  map(f . g, [x1 , ... , xn])
  SAY: First apply equation (1)
= [ (f . g)(x1) , (f . g)(x2) , ... , (f . g)(xn) ]  
  SAY: Now expand the definition of composition. 
= [ f(g(x1)) , ... , f(g(xn)) ]
   QUESTION: Any ideas on what to do next?
   ANSWER: Use equation (1) in the right-to-left direction. 
= map(f, [g x1 , ... , g xn])
  QUESTION: What about now?
  ANSWER: Apply the same again.
= map(f, map(g, [x1 , ... , xn]))

(2) QUESTION: Which program is more efficient? 
      map(f . g, [x1 , ... , xn])
    or 
      map(f, map(g, [x1 , ... , xn]))
    ADD: Even disregarding its asymptotic complexity,
    which one "feels" like it's doing less work?

Answer: 
  The first one only iterates over the list once, and so 
  is more efficient.

(3) QUESTION: 
    (i) Describe how a compiler might optimize code using this information, 
    and  
    (ii) Argue why your proposed optimization would not interfere with the
        program's meaning.
Answer: 
  (i) A compiler could rewrite subexpressions of the form map f (map g xs)
      to map (f . g) xs. 
  (ii) This would not interfere with the program's meaning 
       because the functions f and g are pure and hence referentially 
       transparent. This optimization eliminates intermediate lists and 
       reduces runtime. 

(4) QUESTION:
    Finally, would this be true in Python?
-} 

------------------------------------------------------------------------------
{- Conclusion 

SAY: Programming with pure functions gives us:
     - clearer, more predictable code
     - correctness proofs 
     - potential optimizations 
    
    If there is time for questions I would love to answer them.
-}




