# Polymorphism

*Java › Object-Oriented Programming (OOP)*

Source: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/polymorphism

A single line of code, shape.area(), can behave completely differently depending on what object shape actually refers to at the moment it runs. This ability for the same method call to produce different behavior based on an object's real type is called **polymorphism**, and this topic focuses on its most important form in Java: runtime polymorphism, achieved through method overriding.

This topic covers what polymorphism means, how method overriding lets a subclass redefine inherited behavior, upcasting a subclass reference to its superclass type, how Java's dynamic dispatch decides which overridden method actually runs, a complete real example built around a Shape hierarchy, and why this combination is what makes object oriented code genuinely extensible.

---

## 1. What Is Polymorphism

**Polymorphism** literally means many forms. In Java, it describes the ability for the exact same method call, written once, to run different actual code depending on which specific object it is called on. Calling area() on a Shape reference runs completely different logic depending on whether that reference actually points to a Circle, a Square, or any other shape.

This form of polymorphism is called **runtime polymorphism**, since Java decides which specific version of the method to run while the program is actually executing, not while it is being compiled. It is built entirely on top of inheritance and method overriding, both covered earlier in this module.

![A single shape.area() call can run Circle's area, Square's area, or Triangle's area, depending on the real object behind the shape reference](images/polymorphism/1784274242752-177537399.png)

*One method call, many possible behaviors, chosen by the object's real type.*

---

## 2. Method Overriding: Redefining Inherited Behavior

**Method overriding** lets a subclass provide its own implementation of a method it inherited from its superclass, using the exact same method name and parameter list. Marking an overriding method with the **@Override** annotation is not required by the compiler, but it is strongly recommended, since it asks the compiler to confirm a matching method genuinely exists on the superclass, catching typos that would otherwise silently create an unrelated new method instead of overriding anything.

Below, Shape defines a default area() that simply returns 0, and Circle overrides it with a real calculation. Any Circle object now runs Circle's version whenever area() is called on it, regardless of what type of reference is used to call it.

| Aspect | Overriding | Overloading |
|---|---|---|
| Relationship | Between a superclass and a subclass | Within the same class |
| Method signature | Same name, same parameters, redefines behavior | Same name, different parameters |
| When it is chosen | Decided at runtime, based on the actual object | Decided at compile time, based on the arguments |

```java
class Shape {
    double area() {
        return 0;
    }
}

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

![Shape's area returns 0, while Circle overrides area to return pi times radius squared](images/polymorphism/1784274244501-473077514.png)

*Overriding replaces an inherited method's behavior for a specific subclass.*

> **Always add @Override when overriding a method**
>
> Without it, a small mistake, a mismatched parameter type or a misspelled method name, silently creates a brand new, unrelated method on the subclass instead of overriding anything. With @Override present, the compiler checks that a matching method genuinely exists on the superclass and reports an error immediately if it does not.

---

## 3. Upcasting: Treating a Subclass as Its Superclass

Since a Circle genuinely is a Shape, the is-a relationship covered in the Inheritance topic, a Circle object can always be referred to through a variable of type Shape. This is called **upcasting**: assigning a subclass object to a reference of its superclass type. Java performs this conversion implicitly, no explicit cast is ever needed to upcast, because it can never fail, every Circle is guaranteed to be a valid Shape.

Once upcast, the Shape reference only exposes the members declared on Shape itself, even though the actual object underneath is still a full Circle with everything Circle adds. The object itself never changes, only what the reference is allowed to see through its declared type.

```java
Circle circle = new Circle(5);
Shape shape = circle; // upcasting: a Circle reference treated as a Shape reference

// Equivalent, and more common in practice:
Shape shape2 = new Circle(5);
```

![A Circle object assigned to a Shape reference: the reference type is Shape, but the actual object underneath remains a Circle](images/polymorphism/1784274245900-317964318.png)

*Upcasting changes what a reference is declared as, never what the object actually is.*

| Determined By | What It Controls |
|---|---|
| Declared, reference type | Which methods are visible to call in code, checked at compile time |
| Runtime, actual object type | Which overridden version of a method actually executes, decided at run time |

> **Going the other direction needs an explicit cast**
>
> Converting a Shape reference back to a Circle reference, called downcasting, is not automatic and requires an explicit cast, since the compiler cannot guarantee at compile time that a given Shape reference genuinely points to a Circle. Downcasting safely is a topic of its own.

---

## 4. Dynamic Dispatch: How Java Decides Which Method Runs

When an overridden method is called through a superclass reference, Java looks at the **actual, runtime type** of the object the reference points to, not the declared type of the reference itself, to decide which version of the method actually executes. This mechanism is called **dynamic dispatch**, and it is what makes runtime polymorphism work at all.

Both shape1 and shape2 below are declared with the exact same type, Shape, yet calling area() on each one runs entirely different code, because Java dispatches based on what each reference actually points to underneath, a Circle in one case and a Square in the other.

```java
class Square extends Shape {
    double side;

    Square(double side) {
        this.side = side;
    }

    @Override
    double area() {
        return side * side;
    }
}

public class DynamicDispatchDemo {
    public static void main(String[] args) {
        Shape shape1 = new Circle(3);
        Shape shape2 = new Square(4);

        System.out.println(shape1.area()); // runs Circle's area()
        System.out.println(shape2.area()); // runs Square's area()
    }
}
```

![shape1.area() and shape2.area() are the same call syntax through the same declared type Shape, but dispatch to Circle's and Square's own area() based on the real object](images/polymorphism/1784274247286-29835366.png)

*The declared type never decides which override runs, only the real object does.*

---

## 5. A Real Example: Shape, Circle, and Square

Putting every piece together, a small hierarchy of Circle and Square, both extending Shape, can be stored together in a single array of Shape references. Looping over that array and calling describe() on each element runs each shape's own overridden area() automatically, with no need to check or branch on what kind of shape each element actually is.

Shape's own describe() method calls area() internally, and that internal call is polymorphic too, it dispatches to whichever subclass's area() the real object provides, even though describe() itself is only ever written once, on Shape.

```java
class Shape {
    double area() {
        return 0;
    }

    String describe() {
        return "A shape with area " + area();
    }
}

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

class Square extends Shape {
    double side;

    Square(double side) {
        this.side = side;
    }

    @Override
    double area() {
        return side * side;
    }
}

public class ShapeDemo {
    public static void main(String[] args) {
        Shape[] shapes = { new Circle(3), new Square(4), new Circle(1) };

        for (Shape shape : shapes) {
            System.out.println(shape.describe());
        }
    }
}
```

![A single Shape array holding Circle and Square objects is looped over once, and describe() dispatches correctly to each real type](images/polymorphism/1784274248687-239673307.png)

*One loop, written against Shape alone, correctly handles every subclass mixed together.*

---

## 6. Why This Makes Code Extensible

The real payoff of runtime polymorphism shows up when a new subclass is added later. Code written once against the Shape type, like the loop in the previous section, keeps working correctly for a brand new Triangle subclass added months later, with absolutely no changes needed to that loop, as long as Triangle also extends Shape and overrides area().

The alternative, checking an object's specific type explicitly with a chain of instanceof checks and casts, has to be edited every single time a new subclass is introduced, and it is easy to forget to update every such chain scattered across a codebase. Polymorphism removes that maintenance burden entirely.

```java
// Brittle alternative: checking types explicitly
void printAreaBrittle(Object shape) {
    if (shape instanceof Circle) {
        Circle c = (Circle) shape;
        System.out.println(Math.PI * c.radius * c.radius);
    } else if (shape instanceof Square) {
        Square sq = (Square) shape;
        System.out.println(sq.side * sq.side);
    }
    // Adding a Triangle later means editing this method again.
}

// Polymorphic alternative: never needs to change
void printArea(Shape shape) {
    System.out.println(shape.area());
    // Adding a Triangle later requires zero changes here.
}
```

![printArea, written once against Shape, keeps working unchanged for Circle, Square, and any future Triangle subclass](images/polymorphism/1784274250063-32744074.png)

*Code written against a superclass stays correct as new subclasses are added.*

> **This is a small taste of the open, closed principle**
>
> Code that stays correct without modification whenever a new subclass is added, while still remaining open to that new subclass being introduced, is a core idea in writing maintainable, extensible object oriented systems, and runtime polymorphism is the exact mechanism that makes it possible in Java.

---

## 7. Key Takeaways

- **Polymorphism** is the ability for the same method call to run different actual code depending on the real type of the object behind it.
- **Method overriding** lets a subclass redefine an inherited method's behavior, using the same name and parameters, marked safely with @Override.
- **Upcasting**, assigning a subclass object to a superclass reference, happens implicitly in Java because every subclass object genuinely is an instance of its superclass.
- **Dynamic dispatch** means Java chooses which overridden method runs based on the object's actual runtime type, never based on the declared type of the reference used to call it.
- A Shape array holding Circle and Square objects can be looped over once, with each element correctly dispatching to its own overridden area(), no type checking required.
- Code written once against a superclass type stays correct when new subclasses are added later, making runtime polymorphism a key tool for building genuinely extensible code.
