# What if an algorithm must be swappable at runtime?

*LLD › Design Patterns*

Difficulty: **Easy** · Read: 10 min · Tags: strategy, polymorphism, designpattern

> Swapping algorithms at runtime with the strategy pattern instead of hard coded conditional branches.

Source: https://algorithmxlr8.io/system-design-scenario/lld-strategy-swap-behavior

#### **Interviewer:**

What if you need to swap an algorithm at runtime, like different ways to do the same task?

#### **Himanshu:**

Sometimes the same operation can be done in several ways, like sorting by different rules, or calculating shipping cost by different methods. If you put all the variants inside one method with conditional branches, that method grows messy and you must edit it every time a new variant appears. The strategy pattern lets you pick the algorithm at runtime by treating each one as an interchangeable object.

The conditional approach has clear downsides:

- one method swells with branches for every variant
- adding a new variant means editing that shared method
- the variants cannot be tested or reused on their own

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Think of a navigation app. The same request, get me from A to B, can be solved by different strategies: fastest route, shortest route, or avoid tolls. You pick one, and the app uses that method. You can switch the choice anytime without changing what you are asking for.

Each routing method is a strategy. The request stays the same, but the algorithm behind it is swappable.

#### **Interviewer:**

How does the strategy pattern work?

#### **Himanshu:**

It defines a family of algorithms behind one interface and lets the caller choose which to use.

- define a strategy interface with the method that does the work
- implement each algorithm as its own class behind that interface
- the main object holds a reference to a strategy and delegates the work to it
- you can set or change the strategy at runtime

#### **Interviewer:**

How is this better than conditionals?

#### **Himanshu:**

Because the choice of algorithm is now an object you can pass in, rather than a branch buried in a method. Adding a new algorithm means writing a new class that implements the interface, with no change to the existing ones or to the caller. Each strategy is isolated, so it is easy to test by itself, and the main object simply delegates without knowing the details. This follows the principle of being open to extension but closed to modification.

#### **Interviewer:**

When might you not need it?

#### **Himanshu:**

- if there is only one algorithm and no real chance of variants, it is overkill
- for two tiny fixed options that will never grow, a simple conditional is fine
- use strategy when variants are likely to grow or must be chosen at runtime

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

When the same task has several interchangeable algorithms, packing them into conditionals is rigid, and the strategy pattern makes them swappable.

My approach is to:

- define a strategy interface for the operation
- implement each algorithm as its own class behind that interface
- let the main object hold and delegate to a chosen strategy
- swap the strategy at runtime and add new ones without touching the rest

The key idea is to turn each algorithm into an interchangeable object so behaviour can be chosen and extended freely.
