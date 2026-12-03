# What if many objects must react to one change?

*LLD › Design Patterns*

Difficulty: **Medium** · Read: 10 min · Tags: observer, events, designpattern

> Letting many objects react to a change through the observer pattern without tight coupling.

Source: https://algorithmxlr8.io/system-design-scenario/lld-observer-notify-many

#### **Interviewer:**

What if many objects need to react whenever one object changes?

#### **Himanshu:**

Sometimes one object changes and several others must respond, like a stock price update that should refresh a chart, a table, and an alert. If the changing object calls each of them directly, it becomes tightly coupled to all of them, and you must edit it every time a new reactor is added. The observer pattern decouples this so the source does not need to know who is listening.

The directly coupled approach hurts because:

- the source must know about every object that reacts
- adding a new reactor means changing the source code
- the source and the reactors cannot be reused independently

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Think of a newsletter. The publisher does not personally track every reader. Readers subscribe, and whenever a new issue comes out, everyone subscribed receives it. The publisher only sends to a list, without knowing each reader individually, and readers can join or leave freely.

The publisher is the subject and the readers are observers. Publishing to the list is exactly how the observer pattern broadcasts a change.

#### **Interviewer:**

How does the observer pattern work?

#### **Himanshu:**

It puts a subscription list between the source and the reactors.

- the subject keeps a list of observers and offers subscribe and unsubscribe methods
- observers implement a common interface with an update method
- when the subject changes, it loops through its observers and calls update on each
- the subject only knows the interface, not the concrete observers

#### **Interviewer:**

How does this remove the coupling?

#### **Himanshu:**

Because the subject only holds a list of things that implement the observer interface. It does not know or care what they actually are. You can add a new observer by subscribing it, with no change to the subject. The observers, in turn, do not need to know about each other. They each just react to the update they receive. The two sides communicate only through the simple interface and the subscription, which keeps them independent.

#### **Interviewer:**

What should you watch out for?

#### **Himanshu:**

- remember to unsubscribe observers that are no longer needed, or they can linger in memory
- be careful about the order of notifications if observers depend on each other
- decide whether notifications run synchronously or are dispatched asynchronously
- avoid loops where an observer update triggers another change that notifies again endlessly

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

When many objects must react to one change, calling them directly creates tight coupling, and the observer pattern avoids it.

My approach is to:

- let the subject keep a list of observers behind a common interface
- allow observers to subscribe and unsubscribe freely
- notify all observers by calling their update method on a change
- manage unsubscription and notification order to avoid leaks and loops

The key idea is to broadcast changes through a subscription list so the source never needs to know who is listening.
