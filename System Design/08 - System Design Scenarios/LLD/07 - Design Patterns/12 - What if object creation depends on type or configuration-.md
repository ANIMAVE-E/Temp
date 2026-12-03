# What if object creation depends on type or configuration?

*LLD › Design Patterns*

Difficulty: **Easy** · Read: 10 min · Tags: factory, creation, designpattern

> Centralizing conditional object creation with the factory pattern so callers depend only on an interface.

Source: https://algorithmxlr8.io/system-design-scenario/lld-factory-object-creation

#### **Interviewer:**

What if the object you create depends on a type or some configuration?

#### **Himanshu:**

Often the exact class to create is decided at runtime, like building a different payment handler depending on whether the user chose card, wallet, or bank transfer. If every caller writes its own conditional to pick and construct the right class, that creation logic gets duplicated everywhere and is painful to change. The factory pattern centralizes this decision in one place.

Scattering creation logic causes problems:

- the same selection conditional is copied in many callers
- adding a new type means editing every place that creates one
- callers become tied to the concrete classes instead of an interface

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Think of a coffee machine with buttons. You press espresso or latte, and the machine produces the right drink. You do not assemble the drink yourself, you just state what you want and a single machine handles making the correct one.

The machine is the factory. You ask for a type, and it returns the right product without you knowing how it is built.

#### **Interviewer:**

How does the factory pattern work?

#### **Himanshu:**

It moves the creation decision into one component that returns objects through a shared interface.

- define a common interface that all the created types implement
- create a factory with a method that takes the type or configuration
- inside the factory, the conditional chooses and constructs the right concrete class
- the factory returns the object as the interface, so callers stay decoupled from concrete classes

#### **Interviewer:**

Why does this help?

#### **Himanshu:**

Because the selection logic now lives in exactly one place. Callers just ask the factory for the right object by type and use it through the interface, never naming the concrete class. When a new type is added, you change only the factory, not every caller. This keeps the rest of the code stable and dependent only on the interface, which makes the system easier to extend and test.

#### **Interviewer:**

Are there variations to be aware of?

#### **Himanshu:**

- a simple factory is just one method that switches on a type
- a factory method lets subclasses decide which object to create
- an abstract factory creates whole families of related objects
- pick the simplest one that solves your actual need

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

When the class to build depends on a type or config, scattering that choice everywhere is fragile, and the factory pattern centralizes it.

My approach is to:

- define a common interface for the created types
- put the selection and construction logic in one factory
- return objects as the interface so callers stay decoupled
- add new types by changing only the factory

The key idea is to hide the decision of which class to build behind one factory, so callers depend on an interface, not concrete classes.
