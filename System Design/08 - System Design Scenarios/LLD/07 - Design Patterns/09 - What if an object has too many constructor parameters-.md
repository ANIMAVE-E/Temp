# What if an object has too many constructor parameters?

*LLD › Design Patterns*

Difficulty: **Easy** · Read: 10 min · Tags: builder, construction, designpattern

> Replacing long, error prone constructors with the builder pattern for readable, flexible object creation.

Source: https://algorithmxlr8.io/system-design-scenario/lld-builder-many-params

#### **Interviewer:**

What if an object needs many parameters to construct, some required and some optional?

#### **Himanshu:**

When a class has a constructor with many parameters, especially several optional ones, calling it becomes confusing and error prone. You end up with long argument lists where it is easy to swap two values of the same type, and you may need many overloaded constructors for the different combinations. The builder pattern makes construction readable and safe.

The long constructor approach has real problems:

- callers cannot tell which argument is which in a long list
- two parameters of the same type are easy to swap by accident
- many optional fields force many constructor variations

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Think of ordering a custom sandwich. You do not shout every ingredient in one fixed sentence in a strict order. You build it step by step: add cheese, add tomato, skip onion. At the end you say done, and you get exactly the sandwich you described.

Building the sandwich step by step is the builder pattern. Each choice is named and clear, and you finish by asking for the final object.

#### **Interviewer:**

How does the builder pattern work?

#### **Himanshu:**

It separates the step by step construction from the final object.

- create a builder object that holds the fields you want to set
- expose a clear method for each field, each returning the builder so calls can chain
- set only the fields you care about, leaving the rest at sensible defaults
- call a build method at the end that validates and returns the finished object

#### **Interviewer:**

Why is this better than a long constructor?

#### **Himanshu:**

Because each value is set through a named method, so the code reads like a description of what you want, and you cannot accidentally swap two same typed arguments. Optional fields just get skipped instead of needing extra constructors. The build step can also validate that required fields are present and the combination makes sense before handing back the object, so you fail early with a clear message instead of creating something half formed.

#### **Interviewer:**

When should you not use a builder?

#### **Himanshu:**

- for an object with just one or two parameters, a plain constructor is simpler
- the builder adds a little extra code, which only pays off with several fields
- use it when there are many fields, several optional, or when readability really matters

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

A constructor with many parameters is confusing and easy to misuse, and the builder pattern makes creation clear and safe.

My approach is to:

- use a builder with one named method per field, chained together
- set only the fields needed and rely on defaults for the rest
- validate in the build step so problems are caught early
- keep a plain constructor for objects with very few parameters

The key idea is to construct an object step by step with named choices instead of one long, fragile argument list.
