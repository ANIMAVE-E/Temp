# What if new features keep breaking old code?

*LLD › Design Patterns*

Difficulty: **Hard** · Read: 9 min · Tags: open-closed, solid, regression

> Open/Closed Principle, strangler fig pattern, feature flags, and contract-based versioning.

Source: https://algorithmxlr8.io/system-design-scenario/lld-new-features-break-old-code

#### **Interviewer:**

What if new features keep breaking old code?

#### **Himanshu:**

If new features continuously break old code, then it usually means the system has become tightly coupled and difficult to maintain.

In such systems, one small change affects many unrelated parts of the application.

Over time, development becomes slower, bugs increase, and deployments become risky.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce checkout module where payment logic, coupon handling, invoice generation, and notifications are all written inside the same large codebase without proper separation.

Now suppose developers add a new payment feature.

Even though they only wanted to modify payment functionality, invoice generation or coupon logic may accidentally break because everything is interconnected.

As the application grows, adding even small features becomes stressful because developers fear breaking existing functionality.

#### **Interviewer:**

Why does this happen?

#### **Himanshu:**

Usually because the system keeps growing without proper design improvements.

Responsibilities are not separated properly, modules become tightly dependent on each other, and code complexity increases over time.

Eventually the system becomes hard to understand and difficult to modify safely.

#### **Interviewer:**

Why is this dangerous for long-term development?

#### **Himanshu:**

Because teams start spending more time fixing regressions and debugging side effects instead of building new features.

Development speed decreases significantly, and releases become unstable.

Over time, even simple changes may require huge testing effort.

#### **Interviewer:**

So how do companies solve this problem?

#### **Himanshu:**

The main solution is improving software design.

Companies focus on modular architecture, separation of concerns, clean interfaces, and proper testing.

The goal is making changes isolated so one feature does not accidentally affect unrelated functionality.

#### **Interviewer:**

Can design principles help here?

#### **Himanshu:**

Yes.

Principles like low coupling and SOLID help systems stay maintainable as they grow.

Good design allows developers to extend functionality without constantly modifying stable existing code.

#### **Interviewer:**

Why are automated tests important here?

#### **Himanshu:**

Because tests quickly detect whether new changes break old functionality.

Without strong testing, regression bugs become very common in large systems.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I saw systems where small feature additions frequently caused unexpected issues in unrelated modules because too much logic was tightly connected.

We improved the architecture by separating responsibilities more clearly and adding better automated testing.

After that, releases became much safer and development became much smoother.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Good software design is not only about building features quickly.

It is also about making future changes safe, scalable, and maintainable.

If every new feature keeps breaking old functionality, the system eventually becomes very difficult to evolve.
