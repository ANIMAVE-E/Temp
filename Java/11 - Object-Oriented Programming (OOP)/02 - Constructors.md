# Constructors

*Java › Object-Oriented Programming (OOP)*

Source: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/constructors

Creating an object with **new** only looks instantaneous. Behind that single line, code always runs to set the object up before it is ready to use, and that code lives inside a special class member called a **constructor**.

This topic covers what a constructor actually is, the default constructor Java supplies for free, writing parameterized constructors that accept initial values, overloading constructors for different creation scenarios, chaining constructors together with **this(...)**, and the strict rule that a constructor never declares a return type.

---

## 1. What Is a Constructor

A **constructor** is a block of code that runs automatically every time an object is created with **new**. Its job is to set the new object up: assigning initial values to fields, running any setup logic the object needs before the rest of the program touches it.

A constructor looks like a method, but it is not one. It shares the exact same name as the class it belongs to, and, as later sections cover, it never declares a return type at all.

```java
class Rectangle {
    int width;
    int height;

    Rectangle() {
        System.out.println("A new Rectangle object is being created");
    }
}

public class ConstructorDemo {
    public static void main(String[] args) {
        Rectangle r = new Rectangle();
    }
}
```

![new Rectangle triggers memory allocation, then the constructor body runs and initializes fields, then a reference is returned](images/constructors/1784273608053-653042426.png)

*The constructor is the setup step that always runs between allocation and use.*

---

## 2. The Default Constructor

If a class defines no constructor at all, Java silently supplies one for free: a **default constructor** that takes no arguments and does nothing beyond letting the object be created. Every field is left at its default value, 0 for numeric types, false for boolean, null for any reference type.

This default constructor is not written anywhere in the source code. It exists only because no other constructor was written, and it disappears the moment even one explicit constructor is added to the class.

```java
class Point {
    int x;
    int y;
    // No constructor is written here, so Java supplies a default,
    // no-argument constructor automatically.
}

public class DefaultConstructorDemo {
    public static void main(String[] args) {
        Point p = new Point();
        System.out.println(p.x); // 0, the default value for int
        System.out.println(p.y); // 0
    }
}
```

![When a class has no explicit constructor, Java supplies a default no-arg constructor and every field is left at its default value](images/constructors/1784273609798-576389378.png)

*The default constructor exists only in the absence of any explicit one.*

> **Writing any constructor removes the free default one**
>
> The instant a class defines even a single explicit constructor, Java stops supplying the default no-arg one. Code elsewhere that relied on new Point() with no arguments will fail to compile if the only constructor now written on Point requires arguments.

---

## 3. Parameterized Constructors

A **parameterized constructor** accepts one or more arguments and uses them to set a new object's fields to specific values at the moment of creation, rather than leaving everything at a default value that gets adjusted later.

This is by far the most common kind of constructor in real Java code, since most objects are meaningless without at least some initial state. A Rectangle without a width and height is not useful until those values are known.

```java
class Rectangle {
    int width;
    int height;

    Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }
}

public class ParameterizedConstructorDemo {
    public static void main(String[] args) {
        Rectangle r = new Rectangle(4, 5);
        System.out.println(r.width + " x " + r.height);
    }
}
```

![new Rectangle called with 4 and 5 sets width to 4 and height to 5 through the parameterized constructor](images/constructors/1784273611264-762739297.png)

*Arguments passed at creation time become the object's initial field values.*

| Aspect | Default Constructor | Parameterized Constructor |
|---|---|---|
| Who writes it | Supplied automatically by Java when no constructor is written | Written explicitly by the programmer |
| Parameters | None | One or more, used to set initial field values |
| Typical use | Fields left at their default values | Fields set to specific values at creation time |

---

## 4. Constructor Overloading

A class is free to define more than one constructor, as long as each one has a different parameter list. This is **constructor overloading**, and it follows the exact same rule as overloading any regular method: the compiler tells constructors apart by the number and types of their parameters, never by name, since every constructor in a class already shares the class's own name.

Overloaded constructors let a single class support several natural ways of being created. A Rectangle might be built with no arguments for a default unit shape, with one argument for a square, or with two arguments for an arbitrary width and height.

```java
class Rectangle {
    int width;
    int height;

    Rectangle() {
        width = 1;
        height = 1;
    }

    Rectangle(int side) {
        width = side;
        height = side;
    }

    Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }
}

public class ConstructorOverloadingDemo {
    public static void main(String[] args) {
        Rectangle unit = new Rectangle();
        Rectangle square = new Rectangle(5);
        Rectangle rect = new Rectangle(4, 6);

        System.out.println(unit.width + " x " + unit.height);
        System.out.println(square.width + " x " + square.height);
        System.out.println(rect.width + " x " + rect.height);
    }
}
```

![new Rectangle with no arguments, one argument, or two arguments each resolve to a different overloaded constructor](images/constructors/1784273612677-989585004.png)

*The compiler chooses which constructor runs based on the arguments supplied.*

> **Overload resolution looks only at the parameter list**
>
> The compiler picks among overloaded constructors purely by matching the number and types of the arguments in the new call against each constructor's parameter list. Field names, variable names used by the caller, and any comments have no bearing on which constructor is chosen.

---

## 5. Constructor Chaining with this(...)

When several overloaded constructors share overlapping setup logic, repeating that logic in every one of them invites bugs whenever the logic later changes in only one place. Java solves this with **this(...)**: a call, written as the very first statement inside a constructor, that hands off to another constructor in the same class.

This is called **constructor chaining**. The no-argument Rectangle constructor can chain to the single-argument one, which itself chains to the two-argument constructor that holds the actual field assignments, so the real setup logic exists in exactly one place.

```java
class Rectangle {
    int width;
    int height;

    Rectangle() {
        this(1, 1);
    }

    Rectangle(int side) {
        this(side, side);
    }

    Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
        System.out.println("Rectangle created: " + width + " x " + height);
    }
}
```

![Rectangle() chains to this(1, 1) and Rectangle(side) chains to this(side, side), both eventually reaching the two-argument constructor that does the real work](images/constructors/1784273614078-688992209.png)

*Every path funnels through one constructor that holds the actual setup logic.*

> **this(...) must be the first statement in the constructor**
>
> Java requires a this(...) call to appear before any other statement in the constructor body. Placing any code, even a simple println, above it is a compile error, since the chained constructor is expected to run before anything else in the current one.

---

## 6. Why Constructors Have No Return Type

A constructor never declares a return type, not even **void**. This is what actually distinguishes it from a regular method in the compiler's eyes, together with its name matching the class exactly. A method that happens to share the class's name but also declares a return type is not a constructor at all, it is an ordinary method that must be called explicitly, and it never runs automatically from new.

This distinction matters because it is easy to type a stray return type by habit and accidentally turn what was meant to be a constructor into a method that quietly never gets called.

| Aspect | Constructor | Method |
|---|---|---|
| Name | Must exactly match the class name | Any valid identifier |
| Return type | None, not even void | Required, even if it is void |
| Called by | new ClassName(...) | instance.methodName(...) |
| Runs automatically | Yes, once per object creation | No, only when explicitly called |

```java
class Rectangle {
    int width;
    int height;

    Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }

    // This is a plain method, not a constructor, purely because it
    // declares a return type. It happens to share the class's name,
    // but new Rectangle(...) will never invoke it automatically.
    void Rectangle(int width, int height) {
        System.out.println("This never runs automatically from new");
    }
}

public class NoReturnTypeDemo {
    public static void main(String[] args) {
        Rectangle r = new Rectangle(4, 5); // calls the constructor
        r.Rectangle(9, 9);                 // calls the plain method explicitly
    }
}
```

![A member with no return type and the class's exact name is a constructor, while a member with a return type is a plain method even if it shares the class's name](images/constructors/1784273615531-5228317.png)

*Absence of a return type is the rule that actually makes something a constructor.*

---

## 7. A Complete Example: The Rectangle Class

Bringing every idea together, a single Rectangle class can offer a default shape, a square shortcut, and a fully general width and height constructor, all chained through this(...) so the real assignment logic lives in exactly one place.

Three objects, built through three different constructors, each end up with the correct field values and can immediately compute their own area.

```java
class Rectangle {
    int width;
    int height;

    Rectangle() {
        this(1, 1);
    }

    Rectangle(int side) {
        this(side, side);
    }

    Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }

    int area() {
        return width * height;
    }
}

public class RectangleDemo {
    public static void main(String[] args) {
        Rectangle unit = new Rectangle();
        Rectangle square = new Rectangle(5);
        Rectangle rect = new Rectangle(4, 6);

        System.out.println("unit area: " + unit.area());
        System.out.println("square area: " + square.area());
        System.out.println("rect area: " + rect.area());
    }
}
```

![Three Rectangle objects built through three different constructors end up with different dimensions and areas](images/constructors/1784273617109-943158656.png)

*Every constructor path leads to a correctly initialized object.*

---

## 8. Key Takeaways

- A **constructor** is a block of code that runs automatically every time an object is created with new, setting up its initial field values.
- Java supplies a free **default constructor** only when a class defines no constructor of its own, and that free one disappears the moment any explicit constructor is written.
- A **parameterized constructor** accepts arguments and uses them to set a new object's fields at the moment of creation.
- **Constructor overloading** lets a class offer several constructors, distinguished only by their parameter lists, for different natural ways of creating an object.
- **this(...)**, written as the first statement in a constructor, chains to another constructor in the same class so shared setup logic lives in one place.
- A constructor never declares a return type, not even void, and a member that shares the class's name but declares one is an ordinary method, not a constructor.
