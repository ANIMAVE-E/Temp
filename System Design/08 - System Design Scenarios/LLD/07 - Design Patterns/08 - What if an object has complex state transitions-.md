# What if an object has complex state transitions?

*LLD › Design Patterns*

Difficulty: **Medium** · Read: 10 min · Tags: statepattern, statemachine, designpattern

> Modeling complex object lifecycles with the state pattern instead of sprawling conditional logic.

Source: https://algorithmxlr8.io/system-design-scenario/lld-state-machine-design

#### **Interviewer:**

What if an object has many states and complex transitions between them?

#### **Himanshu:**

Some objects move through a lifecycle, like an order that goes from created to paid to shipped to delivered, with rules about which moves are allowed. If you handle this with big conditional blocks scattered everywhere, the code becomes tangled and fragile, because every method has to check the current state and every new state means editing many places. The state pattern organizes this cleanly.

The messy approach has clear symptoms:

- long conditional chains checking the current state in many methods
- easy to allow an invalid transition by mistake
- adding a new state means touching code all over the class

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Think of a traffic light. It is red, then green, then yellow, then red again, and each colour decides what comes next. The light does not reason about all colours at once, each colour simply knows its own behaviour and what follows it.

Each colour is a state that owns its own rules, which is exactly how the state pattern models an object lifecycle.

#### **Interviewer:**

How does the state pattern solve this?

#### **Himanshu:**

It turns each state into its own object that knows its own behaviour and valid transitions.

- define a state interface with the actions the object supports
- create one class per state, each implementing only what that state allows
- the main object holds a reference to its current state object and delegates actions to it
- each state decides what happens and which state to move to next

#### **Interviewer:**

Can you give a concrete picture of the flow?

#### **Himanshu:**

Take an order. It starts holding a Created state object. When you call pay, the order delegates to that state, which performs the payment logic and switches the order to a Paid state. If you call ship while still in Created, that state simply rejects it, because shipping is not a valid move yet. The order itself does not contain the rules, each state does, so invalid transitions are blocked naturally.

#### **Interviewer:**

What are the trade offs?

#### **Himanshu:**

- you get more classes, one per state, which is more files but far clearer logic
- transitions are explicit and invalid ones are easy to prevent
- adding a new state is localized: add a class and wire its transitions
- for an object with only two or three simple states, plain conditionals may be enough

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

When an object has many states and rules, scattered conditionals become unmanageable, and the state pattern fixes that.

My approach is to:

- model each state as its own object behind a common interface
- let the main object delegate actions to its current state
- have each state define its behaviour and its valid next states
- keep plain conditionals only for trivially simple lifecycles

The key idea is to give each state its own object so the lifecycle rules live in one clear place per state.
