# Abstract Classes

*Java › Object-Oriented Programming (OOP)*

Source: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/abstract-classes

A Shape on its own is not a real, concrete thing, only a Circle, a Square, or some other specific shape ever actually exists. Java lets you encode that reality directly into the type system with an **abstract class**: a class deliberately left incomplete, that no one is allowed to instantiate directly, existing purely so concrete subclasses can finish what it started.

This topic covers what the abstract keyword means on a class and on a method, how an abstract class freely mixes abstract and fully implemented methods, why it can never be instantiated directly, and a complete real example built around an Employee payroll hierarchy, finishing with a clear decision table for choosing between an abstract class and an interface.

---

## 1. What Is an Abstract Class

An **abstract class** is declared with the abstract keyword and represents an incomplete blueprint: some of its methods may have no implementation yet, and Java refuses to let anyone create an object directly from a class marked abstract. Only a concrete subclass that finishes the missing pieces can ever actually be instantiated.

Marking Shape abstract is a direct statement of intent: a shape only ever exists as some specific kind of shape, never as a bare, generic Shape floating on its own, and the type system now enforces that rule automatically instead of relying on a comment or a convention.

| Rule | Detail |
|---|---|
| Declared with | The abstract keyword written before class |
| Can be instantiated directly | No, never, not even with no abstract methods at all |
| Abstract methods required | Zero or more are allowed in the same class |
| Constructors allowed | Yes, though they only ever run through a subclass |

```java
abstract class Shape {
    abstract double area();
}
```

![Shape is declared abstract while Circle and Square extend it as concrete subclasses](images/abstract-classes/1784274886931-133610888.png)

*Shape stays incomplete on purpose, only its concrete subclasses can ever be built.*

---

## 2. Abstract Methods: A Signature Without a Body

An **abstract method** has no body at all, just a signature ending directly in a semicolon, and it can only ever exist inside an abstract class or an interface. Any concrete subclass that extends an abstract class must override every abstract method it inherits, or that subclass itself must also be declared abstract.

Unlike an interface method, which is always implicitly public, an abstract method on an abstract class can use the full range of non private access modifiers, including protected and default (package-private) visibility, giving finer control over exactly who is allowed to override it.

```java
class Circle extends Shape {
    double radius;

    Circle(double radius) {
        this.radius = radius;
    }

    @Override
    double area() {
        return Math.PI * radius * radius;
    }
}
```

![Shape declares area as abstract with no body, and describe as a concrete method with real logic](images/abstract-classes/1784274888641-4237411.png)

*An abstract class can hold abstract methods and fully implemented methods side by side.*

> **Abstract methods can never be private**
>
> A private method can never be overridden by a subclass in the first place, since subclasses cannot even see it. Marking a method both private and abstract makes no logical sense, so Java rejects it as a compile error.

---

## 3. Mixing Abstract and Concrete Methods

The defining difference from a traditional interface is that an abstract class is free to mix any number of abstract methods with any number of fully implemented, **concrete methods** in the same class. A concrete method written once on the abstract class is inherited and reused by every subclass exactly as written, with no need for each subclass to reimplement shared logic on its own.

Below, describe() is written once on Shape and never touched again by Circle, Square, or any future subclass, yet it still produces correct output for each one, because the area() call inside it dispatches polymorphically to whichever subclass is actually running, exactly the mechanism covered in the Polymorphism topic.

```java
abstract class Shape {
    abstract double area();

    String describe() {
        return "This shape has an area of " + area();
    }
}
```

![An interface is traditionally fully abstract, while an abstract class freely mixes abstract and concrete methods together](images/abstract-classes/1784274889979-34705302.png)

*This one difference is usually the first thing to check when choosing between the two.*

> **Abstract classes can also hold instance fields and constructors**
>
> Unlike an interface, whose fields are always implicitly constants, an abstract class can declare ordinary instance fields and a real constructor, exactly like any other class. Every subclass constructor runs that shared constructor first, through an implicit or explicit call to super().

---

## 4. Abstract Classes Cannot Be Instantiated Directly

Java flatly refuses new Shape() when Shape is abstract, failing at compile time, precisely because Shape is deliberately incomplete, area() has no real logic behind it yet. Only a concrete subclass that has supplied a body for every inherited abstract method can actually be built with new.

This restriction never stops an abstract class from having a constructor of its own. That constructor still runs every single time, just always as one step inside constructing some concrete subclass instance, triggered through super() from the subclass constructor.

```java
abstract class Shape {
    String name;

    Shape(String name) {
        this.name = name;
    }

    abstract double area();
}

class Circle extends Shape {
    double radius;

    Circle(String name, double radius) {
        super(name); // runs Shape's constructor, even though Shape itself can't be instantiated
        this.radius = radius;
    }

    @Override
    double area() {
        return Math.PI * radius * radius;
    }
}

// Shape shape = new Shape("generic"); // compile error, Shape is abstract
Circle circle = new Circle("my circle", 5); // allowed, Circle is fully concrete
```

![new Shape fails to compile because Shape is abstract, while new Circle is allowed because Circle is fully concrete](images/abstract-classes/1784274891351-814919215.png)

*The compiler blocks direct instantiation of any abstract class, with no exceptions.*

> **The compiler error is specific and easy to spot**
>
> Writing new Shape() produces the message Shape is abstract, and cannot be instantiated. The fix is always the same: instantiate a concrete subclass instead of the abstract class itself.

---

## 5. A Real Example: An Employee Payroll Hierarchy

Consider a payroll system where every employee shares a name and an id, naturally suited to a concrete field on a shared base class, but where salary calculation differs completely between a salaried FullTimeEmployee and an hourly ContractEmployee. This is exactly the situation an abstract class is built for: real shared state and logic alongside one piece of behavior that absolutely must differ per subclass.

```java
abstract class Employee {
    String name;
    String id;

    Employee(String name, String id) {
        this.name = name;
        this.id = id;
    }

    abstract double calculateSalary();

    String payslipSummary() {
        return name + " (" + id + "): " + calculateSalary();
    }
}

class FullTimeEmployee extends Employee {
    double annualSalary;

    FullTimeEmployee(String name, String id, double annualSalary) {
        super(name, id);
        this.annualSalary = annualSalary;
    }

    @Override
    double calculateSalary() {
        return annualSalary / 12;
    }
}

class ContractEmployee extends Employee {
    double hourlyRate;
    int hoursWorked;

    ContractEmployee(String name, String id, double hourlyRate, int hoursWorked) {
        super(name, id);
        this.hourlyRate = hourlyRate;
        this.hoursWorked = hoursWorked;
    }

    @Override
    double calculateSalary() {
        return hourlyRate * hoursWorked;
    }
}
```

payslipSummary() is written exactly once, on Employee, yet calling it on either subclass automatically uses that subclass's own calculateSalary(). Adding a third employee type later, an InternEmployee say, needs no changes to payslipSummary() at all.

![FullTimeEmployee and ContractEmployee both extend the abstract Employee class and override calculateSalary with their own logic](images/abstract-classes/1784274892737-265082551.png)

*Shared state and shared logic live once on Employee, while only the salary rule differs per subclass.*

---

## 6. Abstract Class vs Interface: Choosing the Right Tool

Both an abstract class and an interface let you declare a contract of methods without full implementation, so the real question when designing a hierarchy is what kind of relationship is actually being modeled between the classes involved.

| Question | Favors an Interface | Favors an Abstract Class |
|---|---|---|
| Do implementers share real state, fields? | No, interfaces cannot hold instance fields | Yes, shared fields can live on the abstract class |
| Does a class need several of these at once? | Yes, a class can implement many interfaces | No, a class extends only one abstract class |
| Is there real, reusable logic to share? | Only through default methods, added in Java 8 | Yes, ordinary concrete methods work naturally |
| Are the implementers genuinely related? | Not necessarily, e.g. Car and Smartphone can both be Chargeable | Yes, they share one real is-a hierarchy, e.g. Circle and Square are both Shapes |

> **These two tools are not mutually exclusive**
>
> A single class can extend one abstract class and implement several interfaces at the same time. Employee could extend nothing while still implementing Payable and Reportable, mixing a shared base class with several unrelated capabilities in one design.

---

## 7. Key Takeaways

- An **abstract class**, declared with the abstract keyword, is a deliberately incomplete blueprint that Java never allows to be instantiated directly.
- An **abstract method** has no body at all, and every concrete subclass must override it, or that subclass must also be declared abstract itself.
- Unlike a traditional interface, an abstract class freely mixes **abstract and concrete methods**, and can also hold real instance fields and constructors.
- Attempting new on an abstract class always fails at compile time, since only a fully concrete subclass can ever be built with new.
- An Employee hierarchy shows the pattern clearly: shared state and shared logic live once on the abstract class, while calculateSalary() is forced to differ per subclass.
- Choose an abstract class when implementers share real state or reusable logic and belong to one true hierarchy, and choose an interface when you need multiple, otherwise unrelated capabilities mixed into one class.
