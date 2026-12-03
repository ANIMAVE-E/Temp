# What if one module becomes impossible to extend?

*LLD › Design Patterns*

Difficulty: **Hard** · Read: 9 min · Tags: open-closed, extension-points, plugin

> Open/Closed principle, Strategy pattern, extension points via interfaces, and plugin architecture.

Source: https://algorithmxlr8.io/system-design-scenario/lld-module-not-extensible

#### **Interviewer:**

What if one module becomes impossible to extend?

#### **Himanshu:**

If one module becomes very difficult or impossible to extend, then adding new features starts becoming slow, risky, and expensive.

Usually this happens when the module is tightly coupled, poorly designed, or violates basic design principles like separation of concerns.

Over time, developers become afraid to modify the module because even a small change may break existing functionality.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application where one huge `PaymentService` handles:

- card payments
- UPI
- wallet payments
- refunds
- invoices
- notifications

Initially it may work fine.

But after some time, the company wants to add a new payment provider.

Now developers must modify a large amount of existing code.

Because everything is tightly connected, even a small change may accidentally affect refunds or invoice generation.

At this point, the module becomes very hard to extend safely.

#### **Interviewer:**

Why does this happen in real projects?

#### **Himanshu:**

Usually because the system keeps growing without proper design refactoring.

Developers may continuously add new logic into the same module instead of separating responsibilities properly.

Over time:

- dependencies increase
- complexity grows
- testing becomes harder
- code readability decreases

And eventually the module becomes difficult to maintain or extend.

#### **Interviewer:**

So how do you solve this problem?

#### **Himanshu:**

The main solution is improving modular design.

For example:

- separating responsibilities properly
- reducing tight coupling
- using interfaces and abstractions
- following SOLID principles

One important principle here is the Open/Closed Principle.

A module should be open for extension but closed for modification.

That means we should be able to add new behavior without constantly changing existing stable code.

#### **Interviewer:**

Can design patterns help here?

#### **Himanshu:**

Yes.

Patterns like:

- Strategy Pattern
- Factory Pattern
- Plugin-based architecture

help make systems more extensible.

For example, instead of putting all payment logic in one class, each payment provider can have its own implementation.

Now adding a new provider becomes much easier and safer.

#### **Interviewer:**

How do companies avoid this problem at scale?

#### **Himanshu:**

Large systems usually focus heavily on:

- modular architecture
- clean interfaces
- low coupling
- proper code reviews
- continuous refactoring

Because systems constantly evolve, extensibility becomes very important for long-term maintainability.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I once worked on a module where too many responsibilities were mixed together.

Initially, every new feature required modifying existing logic in multiple places, which increased risk and slowed development.

Later we refactored the system into smaller independent components with clearer interfaces.

After that, adding new functionality became much easier and safer.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Good software design is not only about making code work today.

It is also about making future changes easier and safer.

If a module becomes impossible to extend, development speed slows down and maintenance cost increases.

So systems should always be designed with modularity, flexibility, and long-term scalability in mind.
