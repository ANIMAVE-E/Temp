# Low Level Design

*skill roadmap* · about 80 hours · Computer Science

> OOP, SOLID, UML and design patterns for clean code and LLD interviews

Source: https://roadmap.algorithmxlr8.io/low-level-design

Low level design is about turning requirements into clean classes, interfaces and interactions that are easy to change. It is tested in most software engineering interviews through problems like parking lots, elevators and caches.
This roadmap follows the AlgorithmXlr8 LLD course from OOP basics through SOLID and design patterns to interview practice. Every topic opens its lesson.

## 1. LLD Introduction

### Overview *(rec)*

Foundational concepts of Low Level Design covering comparisons, interview expectations, evaluation criteria, and design philosophies.

Lesson: https://algorithmxlr8.io/lld/what-is-lld

### LLD vs HLD

How low level design differs from high level system design.

Lesson: https://algorithmxlr8.io/lld/lld-vs-hld

### LLD vs Machine Coding Round

Design thinking versus turning that design into working code under time limits.

Lesson: https://algorithmxlr8.io/lld/lld-vs-machine-coding

### Types of LLD Interviews

The interview formats you will meet and what each one tests.

Lesson: https://algorithmxlr8.io/lld/types-of-lld-interviews

### How LLD is evaluated in interviews

What interviewers look for when they score a design round.

Lesson: https://algorithmxlr8.io/lld/lld-evaluation-interviews

### Functional vs object oriented design

When a functional style fits better than objects, and the reverse.

Lesson: https://algorithmxlr8.io/lld/functional-vs-oop-design

### When NOT to use OOP

Cases where classes add complexity instead of removing it.

Lesson: https://algorithmxlr8.io/lld/when-not-to-use-oop

## 2. OOP Fundamentals

### Overview *(rec)*

Core object-oriented programming concepts covering language constructs, design principles, and domain modeling fundamentals.

Lesson: https://algorithmxlr8.io/lld/classes

- *article*: [Object-oriented programming](https://en.wikipedia.org/wiki/Object-oriented_programming)

### Objects

Instances of a class with their own state.

Lesson: https://algorithmxlr8.io/lld/objects

### Access Modifiers

Public, private and protected control who can touch what.

Lesson: https://algorithmxlr8.io/lld/access-modifiers

### Encapsulation

Hide internal state and expose only safe operations.

Lesson: https://algorithmxlr8.io/lld/encapsulation

### Abstraction

Show what an object does, hide how it does it.

Lesson: https://algorithmxlr8.io/lld/abstraction

### Inheritance

Reuse behavior by building a class on top of another.

Lesson: https://algorithmxlr8.io/lld/inheritance

### Polymorphism

One interface, many implementations chosen at runtime.

Lesson: https://algorithmxlr8.io/lld/polymorphism

### Interfaces

Contracts that classes promise to fulfil.

Lesson: https://algorithmxlr8.io/lld/interfaces

### Abstract Classes

Partial implementations that subclasses must complete.

Lesson: https://algorithmxlr8.io/lld/abstract-classes

### Enums

A fixed set of named values with type safety.

Lesson: https://algorithmxlr8.io/lld/enums

### Constructors and Destructors

Set up and clean up objects correctly.

Lesson: https://algorithmxlr8.io/lld/constructors-destructors

### Static Members

Data and methods that belong to the class, not an instance.

Lesson: https://algorithmxlr8.io/lld/static-members

### Final Keyword

Prevent overriding, extending or reassigning.

Lesson: https://algorithmxlr8.io/lld/final-keyword

### Object Lifecycle

How objects are created, used and destroyed.

Lesson: https://algorithmxlr8.io/lld/object-lifecycle

### Immutability

Objects that never change after creation.

Lesson: https://algorithmxlr8.io/lld/immutability

### Value Objects vs Entities

Objects defined by their values versus by identity.

Lesson: https://algorithmxlr8.io/lld/value-objects-vs-entities

### DTOs (Data Transfer Objects)

Simple objects that carry data between layers.

Lesson: https://algorithmxlr8.io/lld/dtos

### Domain Models

Classes that capture the real business concepts.

Lesson: https://algorithmxlr8.io/lld/domain-models

### Anemic vs Rich Domain Model

Data only models versus models that own their behavior.

Lesson: https://algorithmxlr8.io/lld/anemic-vs-rich-domain-model

## 3. Class Relationships

### Overview *(rec)*

Relationships between classes in object-oriented design, their semantics, and best practices for choosing the right relationship.

Lesson: https://algorithmxlr8.io/lld/association

### Aggregation

A whole that holds parts which can live on their own.

Lesson: https://algorithmxlr8.io/lld/aggregation

### Composition

A whole that owns its parts and controls their life.

Lesson: https://algorithmxlr8.io/lld/composition

### Dependency

One class temporarily uses another.

Lesson: https://algorithmxlr8.io/lld/dependency

### Realization

A class implementing an interface.

Lesson: https://algorithmxlr8.io/lld/realization

### Inheritance vs composition

When to extend a class and when to combine objects.

Lesson: https://algorithmxlr8.io/lld/inheritance-vs-composition

## 4. Design Principles

### Overview *(rec)*

Core software design principles that improve code quality, maintainability, readability, and long-term scalability.

Lesson: https://algorithmxlr8.io/lld/dry

### KISS (Keep It Simple, Stupid)

Keep designs as simple as the problem allows.

Lesson: https://algorithmxlr8.io/lld/kiss

### YAGNI (You Aren’t Gonna Need It)

Do not build features until they are needed.

Lesson: https://algorithmxlr8.io/lld/yagni

### Separation of Concerns

Give each part of the code one clear job.

Lesson: https://algorithmxlr8.io/lld/separation-of-concerns

### Law of Demeter

Talk only to your immediate collaborators.

Lesson: https://algorithmxlr8.io/lld/law-of-demeter

### Coupling and Cohesion

Loose links between modules, strong focus inside them.

Lesson: https://algorithmxlr8.io/lld/coupling-and-cohesion

### Composing Objects Principle

Prefer building behavior from small objects.

Lesson: https://algorithmxlr8.io/lld/composing-objects-principle

### Principle of Least Astonishment

Code should behave the way readers expect.

Lesson: https://algorithmxlr8.io/lld/principle-of-least-astonishment

### Fail Fast Principle

Detect bad state early and loudly.

Lesson: https://algorithmxlr8.io/lld/fail-fast-principle

### Convention over Configuration

Sensible defaults instead of endless settings.

Lesson: https://algorithmxlr8.io/lld/convention-over-configuration

## 5. SOLID Principles

### Overview *(rec)*

Fundamental object-oriented design principles that help create scalable, maintainable, and testable software systems.

Lesson: https://algorithmxlr8.io/lld/srp

- *article*: [SOLID](https://en.wikipedia.org/wiki/SOLID)

### Open/Closed Principle (OCP)

Open for extension, closed for modification.

Lesson: https://algorithmxlr8.io/lld/ocp

### Liskov Substitution Principle (LSP)

Subtypes must work wherever the base type works.

Lesson: https://algorithmxlr8.io/lld/lsp

### Interface Segregation Principle (ISP)

Small focused interfaces instead of fat ones.

Lesson: https://algorithmxlr8.io/lld/isp

### Dependency Inversion Principle (DIP)

Depend on abstractions, not concrete classes.

Lesson: https://algorithmxlr8.io/lld/dip

### SOLID Violations (with real examples)

Real examples of breaking SOLID and how to spot them.

Lesson: https://algorithmxlr8.io/lld/solid-violations

### Refactoring to SOLID

Step by step fixes that move code toward SOLID.

Lesson: https://algorithmxlr8.io/lld/refactoring-to-solid

### Tradeoffs of SOLID

When following SOLID strictly costs more than it gives.

Lesson: https://algorithmxlr8.io/lld/solid-tradeoffs

### Overengineering vs Good Design

Find the line between clean and over built.

Lesson: https://algorithmxlr8.io/lld/overengineering-vs-good-design

## 6. UML Diagrams

### Overview *(rec)*

Unified Modeling Language (UML) diagrams used to visualize, design, and communicate software architecture and low-level designs.

Lesson: https://algorithmxlr8.io/lld/uml-overview

- *article*: [Unified Modeling Language](https://en.wikipedia.org/wiki/Unified_Modeling_Language)

### Class Diagram

Show classes, fields, methods and relationships.

Lesson: https://algorithmxlr8.io/lld/class-diagram

### Use Case Diagram

Show what users can do with a system.

Lesson: https://algorithmxlr8.io/lld/use-case-diagram

### Sequence Diagram

Show how objects talk over time.

Lesson: https://algorithmxlr8.io/lld/sequence-diagram

### Activity Diagram

Show the flow of a process step by step.

Lesson: https://algorithmxlr8.io/lld/activity-diagram

### Object Diagram

A snapshot of objects at one moment.

Lesson: https://algorithmxlr8.io/lld/object-diagram

### State Diagram

Show the states an object moves through.

Lesson: https://algorithmxlr8.io/lld/state-diagram

### Component Diagram

Show the larger building blocks of a system.

Lesson: https://algorithmxlr8.io/lld/component-diagram

### UML for Interviews (time-bound usage)

How much UML to draw in a timed interview.

Lesson: https://algorithmxlr8.io/lld/uml-for-interviews

## 7. Design Patterns Basics

### Overview *(rec)*

Introduction to software design patterns, their purpose, benefits, pitfalls, and guidelines for choosing the right pattern.

Lesson: https://algorithmxlr8.io/lld/what-are-design-patterns

- *article*: [Software design pattern](https://en.wikipedia.org/wiki/Software_design_pattern)

### Why Design Patterns?

Shared vocabulary and tested structure for common problems.

Lesson: https://algorithmxlr8.io/lld/why-design-patterns

### When NOT to use Design Patterns

When a pattern adds weight without benefit.

Lesson: https://algorithmxlr8.io/lld/when-not-to-use-design-patterns

### Anti-Patterns

Common designs that look helpful but cause pain.

Lesson: https://algorithmxlr8.io/lld/anti-patterns

### Pattern Selection Guidelines

How to pick the right pattern for a problem.

Lesson: https://algorithmxlr8.io/lld/pattern-selection-guidelines

## 8. Creational Patterns

### Overview *(rec)*

Creational design patterns focus on object creation mechanisms, improving flexibility, control, and reuse of objects in software systems.

Lesson: https://algorithmxlr8.io/lld/singleton

- *article*: [Creational pattern](https://en.wikipedia.org/wiki/Creational_pattern)

### Thread-safe Singleton

A singleton that stays correct under many threads.

Lesson: https://algorithmxlr8.io/lld/thread-safe-singleton

### Factory Method

Let subclasses decide which object to create.

Lesson: https://algorithmxlr8.io/lld/factory-method

### Abstract Factory

Create families of related objects together.

Lesson: https://algorithmxlr8.io/lld/abstract-factory

### Builder

Build complex objects step by step.

Lesson: https://algorithmxlr8.io/lld/builder

### Prototype

Create new objects by copying an existing one.

Lesson: https://algorithmxlr8.io/lld/prototype

### Object Pool

Reuse expensive objects instead of creating new ones.

Lesson: https://algorithmxlr8.io/lld/object-pool

## 9. Structural Patterns

### Overview *(rec)*

Structural design patterns deal with object composition and class relationships to form larger, flexible, and efficient structures.

Lesson: https://algorithmxlr8.io/lld/adapter

- *article*: [Structural pattern](https://en.wikipedia.org/wiki/Structural_pattern)

### Bridge

Separate an abstraction from its implementation.

Lesson: https://algorithmxlr8.io/lld/bridge

### Composite

Treat single objects and groups the same way.

Lesson: https://algorithmxlr8.io/lld/composite

### Decorator

Add behavior to objects without changing their class.

Lesson: https://algorithmxlr8.io/lld/decorator

### Facade

A simple front for a complex subsystem.

Lesson: https://algorithmxlr8.io/lld/facade

### Flyweight

Share common state to save memory across many objects.

Lesson: https://algorithmxlr8.io/lld/flyweight

### Proxy

A stand in that controls access to another object.

Lesson: https://algorithmxlr8.io/lld/proxy

## 10. Behavioral Patterns

### Overview *(rec)*

Behavioral design patterns focus on communication, responsibility, and interaction between objects to achieve flexible and maintainable behavior.

Lesson: https://algorithmxlr8.io/lld/strategy

- *article*: [Behavioral pattern](https://en.wikipedia.org/wiki/Behavioral_pattern)

### Observer

Notify many listeners when something changes.

Lesson: https://algorithmxlr8.io/lld/observer

### Command

Wrap a request as an object you can queue or undo.

Lesson: https://algorithmxlr8.io/lld/command

### Chain of Responsibility

Pass a request along a chain until someone handles it.

Lesson: https://algorithmxlr8.io/lld/chain-of-responsibility

### State

Change behavior when internal state changes.

Lesson: https://algorithmxlr8.io/lld/state

### Template Method

Fix the steps of an algorithm and let subclasses fill them in.

Lesson: https://algorithmxlr8.io/lld/template-method

### Iterator

Walk a collection without exposing its insides.

Lesson: https://algorithmxlr8.io/lld/iterator

### Mediator

Centralize how many objects communicate.

Lesson: https://algorithmxlr8.io/lld/mediator

### Visitor

Add operations to classes without changing them.

Lesson: https://algorithmxlr8.io/lld/visitor

### Memento

Capture and restore an object's state.

Lesson: https://algorithmxlr8.io/lld/memento

## 11. Architectural Patterns

### Overview *(rec)*

Common architectural and practical design patterns used in low-level design to structure applications, manage complexity, and improve maintainability.

Lesson: https://algorithmxlr8.io/lld/mvc-pattern

### MVVM Pattern

Bind views to view models for UI apps.

Lesson: https://algorithmxlr8.io/lld/mvvm-pattern

### Repository Pattern

Hide data access behind a collection like interface.

Lesson: https://algorithmxlr8.io/lld/repository-pattern

### Specification Pattern

Combine business rules as reusable objects.

Lesson: https://algorithmxlr8.io/lld/specification-pattern

### Layered Architecture

Presentation, business and data layers with clear rules.

Lesson: https://algorithmxlr8.io/lld/layered-architecture

### Middlewares

Code that runs around every request.

Lesson: https://algorithmxlr8.io/lld/middlewares

### Request context propagation

Carry request data such as ids through the call chain.

Lesson: https://algorithmxlr8.io/lld/request-context

### Controllers, Handlers and Services

Where request handling and business logic belong.

Lesson: https://algorithmxlr8.io/lld/controllers-handlers-and-services

### Business Logic Layer (BLL)

The layer that holds the rules of the domain.

Lesson: https://algorithmxlr8.io/lld/business-logic-layer

## 12. Concurrency and Thread Safety

### Overview *(rec)*

Low-level design concepts focused on concurrent programming, thread safety, synchronization mechanisms, and real-world concurrency problems.

Lesson: https://algorithmxlr8.io/lld/concurrency-vs-parallelism

### Thread Safety

Classes that stay correct when shared across threads.

Lesson: https://algorithmxlr8.io/lld/thread-safety

### Synchronization

Coordinate threads that touch shared state.

Lesson: https://algorithmxlr8.io/lld/synchronization

### Locks vs Semaphores

Exclusive access versus limited shared access.

Lesson: https://algorithmxlr8.io/lld/locks-vs-semaphores

### Deadlock, Livelock, Starvation

Three ways concurrent code stops making progress.

Lesson: https://algorithmxlr8.io/lld/deadlock-livelock-starvation

### Immutable Objects in Concurrency

Use immutability to avoid locks altogether.

Lesson: https://algorithmxlr8.io/lld/immutable-objects-concurrency

### Producer Consumer Problem

Coordinate threads through a shared buffer.

Lesson: https://algorithmxlr8.io/lld/producer-consumer-problem

### Concurrent Collections

Thread safe maps, queues and lists.

Lesson: https://algorithmxlr8.io/lld/concurrent-collections

### Rate limiter

Design a component that caps request rates.

Lesson: https://algorithmxlr8.io/lld/rate-limiter

## 13. Error Handling & Reliability

### Overview *(rec)*

Design techniques and patterns to handle failures, improve reliability, and build resilient low-level systems.

Lesson: https://algorithmxlr8.io/lld/exception-handling-design

### Checked vs Unchecked Exceptions

Which errors callers must handle and which they may not.

Lesson: https://algorithmxlr8.io/lld/checked-vs-unchecked-exceptions

### Retry Mechanisms

Retry failed work safely with backoff.

Lesson: https://algorithmxlr8.io/lld/retry-mechanisms

### Idempotency

Make repeated operations safe.

Lesson: https://algorithmxlr8.io/lld/idempotency

### Timeouts

Stop waiting forever on slow calls.

Lesson: https://algorithmxlr8.io/lld/timeouts

### Circuit Breaker

Stop calling a failing dependency for a while.

Lesson: https://algorithmxlr8.io/lld/circuit-breaker

### Logging Design

Log what helps debugging without drowning in noise.

Lesson: https://algorithmxlr8.io/lld/logging-design

### Monitoring Hooks

Expose metrics and health from inside the code.

Lesson: https://algorithmxlr8.io/lld/monitoring-hooks

## 14. Dependencies and Extensibility

### Overview *(rec)*

Concepts and patterns for managing dependencies, applying inversion of control, and designing systems that are easy to extend and maintain.

Lesson: https://algorithmxlr8.io/lld/dependency-injection

### Constructor vs Setter Injection

Two ways to inject dependencies and their trade offs.

Lesson: https://algorithmxlr8.io/lld/constructor-vs-setter-injection

### Manual DI vs Framework DI

Wire objects by hand or let a container do it.

Lesson: https://algorithmxlr8.io/lld/manual-di-vs-framework-di

### Inversion of Control (IoC)

Let a framework call your code instead of the reverse.

Lesson: https://algorithmxlr8.io/lld/inversion-of-control

### Designing for Extensibility

Leave room for new features without rewrites.

Lesson: https://algorithmxlr8.io/lld/designing-for-extensibility

### Open for extension

Add behavior through new code, not edits.

Lesson: https://algorithmxlr8.io/lld/open-closed-extensibility

## 15. Clean Code for LLD

### Overview *(rec)*

Clean code principles focused on writing readable, maintainable, and well-structured low-level designs.

Lesson: https://algorithmxlr8.io/lld/naming-conventions

### Function Design

Small functions that do one thing.

Lesson: https://algorithmxlr8.io/lld/function-design

### Class Size and Responsibilities

Keep classes focused and reasonably sized.

Lesson: https://algorithmxlr8.io/lld/class-size-responsibilities

### Avoiding God Objects

Break up classes that know and do too much.

Lesson: https://algorithmxlr8.io/lld/avoiding-god-objects

### Code Readability

Write code the next reader understands quickly.

Lesson: https://algorithmxlr8.io/lld/code-readability

### Commenting Best Practices

Comment the why, not the what.

Lesson: https://algorithmxlr8.io/lld/commenting-best-practices

### Unit Testing and Testability

Design code that is easy to test.

Lesson: https://algorithmxlr8.io/lld/unit-testing-and-testability

## 16. LLD Interview Approach

### Overview *(rec)*

A structured approach to solving low-level design problems in interviews, from requirement clarification to handling follow up questions.

Lesson: https://algorithmxlr8.io/lld/approach-lld-problems

### Requirement Clarification

Pin down scope before designing.

Lesson: https://algorithmxlr8.io/lld/requirement-clarification

### Identifying Entities

Find the nouns that become classes.

Lesson: https://algorithmxlr8.io/lld/identifying-entities

### Identifying Relationships

Decide how the classes connect.

Lesson: https://algorithmxlr8.io/lld/identifying-relationships

### Applying Design Principles

Use SOLID and friends during the interview.

Lesson: https://algorithmxlr8.io/lld/applying-design-principles

### Choosing Design Patterns

Pick patterns that fit the problem, not the other way round.

Lesson: https://algorithmxlr8.io/lld/choosing-design-patterns

### UML First vs Code First

Diagram first or code first in a timed round.

Lesson: https://algorithmxlr8.io/lld/uml-vs-code-first

### Handling Follow-up Questions

Extend your design when the interviewer adds requirements.

Lesson: https://algorithmxlr8.io/lld/handling-follow-up-questions

## 17. Practice Problems

### Overview *(rec)*

Apply everything on classic LLD interview problems in the AlgorithmXlr8 LLD Lab.

Lesson: https://algorithmxlr8.io/lld-lab

### Parking lot

Model levels, spots, vehicles and tickets.

Lesson: https://algorithmxlr8.io/lld-lab/parking-lot

### Elevator system

Schedule many elevators across many floors.

Lesson: https://algorithmxlr8.io/lld-lab/elevator-system

### Vending machine

A classic state machine with coins and products.

Lesson: https://algorithmxlr8.io/lld-lab/vending-machine

### LRU cache

Constant time get and put with eviction.

Lesson: https://algorithmxlr8.io/lld-lab/lru-cache

### Splitwise

Track shared expenses and settle balances.

Lesson: https://algorithmxlr8.io/lld-lab/splitwise

### Chess game

Pieces, moves, rules and turns.

Lesson: https://algorithmxlr8.io/lld-lab/chess-game

### Movie ticket booking

Shows, seats and concurrent bookings.

Lesson: https://algorithmxlr8.io/lld-lab/movie-ticket-booking-system

### Library management

Books, members, loans and fines.

Lesson: https://algorithmxlr8.io/lld-lab/library-management-system

### Ride sharing service

Match riders and drivers and track trips.

Lesson: https://algorithmxlr8.io/lld-lab/ride-sharing-service

### Logging framework

Levels, appenders and formatters.

Lesson: https://algorithmxlr8.io/lld-lab/logging-framework

### Pub sub system

Topics, publishers and subscribers.

Lesson: https://algorithmxlr8.io/lld-lab/pub-sub-system

### ATM

Card, PIN, cash and account states.

Lesson: https://algorithmxlr8.io/lld-lab/atm

## FAQ

**How is LLD different from system design?**

System design looks at services, databases and scale. LLD zooms into one component and asks how its classes, interfaces and objects should be built.

**Do I need to know every design pattern?**

No. Know the common ones well, such as strategy, observer, factory, builder, singleton, adapter and decorator, and understand why they exist.

**Which language should I use?**

Any object oriented language works. Java, C++, Python and TypeScript are all common in interviews.

**How should I practice?**

Solve classic problems end to end: clarify requirements, list entities, draw a class diagram, then write the core code. The LLD Lab problems are a good place to start.

## Related roadmaps

- [system-design](system-design.md)
- [java](java.md)
- [concurrency](concurrency.md)

**isNew:** true

