# Final Keyword

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/final-keyword

Every topic so far has been about what you CAN do: extend a class, override a method, reassign a field. The **final keyword** is about the opposite, explicitly telling the compiler "this is not allowed to change, ever again," and having that guarantee actually enforced.

---

## 1. Introduction & Why It Matters

**final** is a keyword with three distinct uses in Java: a **final variable** can only be assigned once, a **final method** cannot be overridden by any subclass, and a **final class** cannot be extended at all.

Without final, absolutely everything remains changeable and overridable by default, which is sometimes exactly what you want (flexibility), but sometimes genuinely dangerous. A cryptographic key that could accidentally be reassigned somewhere deep in a codebase, or a security check method that a subclass could silently override and bypass, are real problems final exists specifically to prevent.

---

## 2. Real-Life Analogy

![A document moving from an editable draft to a signed, sealed, permanently locked state](../images/final-keyword/1784884722299-178993155.png)

A signed and sealed legal document cannot be edited afterward, whatever it said at the moment of signing is now permanent. That is exactly what a final variable feels like, one assignment, then permanently locked.

![A configuration setting locked by an administrator so nothing downstream can change it](../images/final-keyword/1784884723879-551819946.png)

A configuration setting locked by an administrator works the same way for methods and classes, once locked, nothing downstream is allowed to override or change the behavior, no matter who tries.

---

## 3. Problem It Solves & Definition

![A mutable field that could accidentally be reassigned, fixed by marking it final](../images/final-keyword/1784884725253-380161614.png)

final solves the problem of **accidental or unwanted change**. Without it, any field could be reassigned somewhere unexpected, any method could be silently overridden with different (possibly incorrect) behavior, and any class could be extended in ways its author never intended or tested for.

> **Definition**
> 
> The final keyword marks a variable as assignable only once, a method as unable to be overridden by any subclass, or a class as unable to be extended at all, with all three enforced by the compiler at compile time.

---

## 4. Key Terminology

- **final variable:** can be assigned exactly once, afterward, any reassignment is a compile error.
- **final method:** cannot be overridden by any subclass, even if the subclass tries.
- **final class:** cannot be extended by any other class at all.
- **Blank final:** a final field declared without an initial value, which must then be assigned exactly once, typically in every constructor.

---

## 5. Visual Diagram

![The three distinct uses of the final keyword: variables, methods, and classes](../images/final-keyword/1784884726796-650189554.png)

All three uses share the same underlying idea, "this cannot change further", just applied to three different things: a value, a method’s behavior, or a class’s ability to be extended.

---

## 6. Syntax & Code Example

final appears before whatever it is locking down: a variable’s type, a method’s return type, or a class declaration:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Circle c = new Circle(4);
        System.out.println(c.area());
    }
}

final class Circle { // cannot be extended
    final double radius; // assignable exactly once

    Circle(double radius) {
        this.radius = radius;
    }

    final double area() { // cannot be overridden
        return 3.14159 * radius * radius;
    }
}
```

**python**

```python
from typing import Final


class Circle:  # Python has no real "final class" enforcement
    def __init__(self, radius):
        self.radius: Final[float] = radius  # a type-checker hint only, not enforced at runtime

    def area(self):
        return 3.14159 * self.radius * self.radius


if __name__ == "__main__":
    c = Circle(4)
    print(c.area())
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

class Circle final { // cannot be extended
public:
    const double radius; // assignable exactly once

    Circle(double radius) : radius(radius) {}

    double area() const {
        return 3.14159 * radius * radius;
    }
};

int main() {
    cout << setprecision(16);
    Circle c(4);
    cout << c.area() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        Circle c = new Circle(4);
        Console.WriteLine(c.Area().ToString("R", CultureInfo.InvariantCulture));
    }
}

sealed class Circle
{
    public readonly double radius;

    public Circle(double radius)
    {
        this.radius = radius;
    }

    public double Area()
    {
        return 3.14159 * radius * radius;
    }
}

```

**go**

```go
package main

import "fmt"

type Circle struct {
	radius float64
}

func NewCircle(radius float64) *Circle {
	return &Circle{radius: radius}
}

func (c *Circle) Area() float64 {
	return 3.14159 * c.radius * c.radius
}

func main() {
	c := NewCircle(4)
	fmt.Println(c.Area())
}

```

This example locks down a Circle’s radius, its area() method, and the Circle class itself:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Circle circle = new Circle(5);
        System.out.println("Area: " + circle.area());

        // circle.radius = 10;                 // would NOT compile: radius is final, already set
        // class BigCircle extends Circle {}   // would NOT compile: Circle is a final class
    }
}

final class Circle { // final class: cannot be extended by anyone
    private final double radius; // final field: can only be assigned once, in the constructor

    Circle(double radius) {
        this.radius = radius; // this is the ONE and ONLY assignment ever allowed
    }

    public final double area() { // final method: no subclass could ever override this
        return Math.PI * radius * radius;
    }
}
```

**python**

```python
import math
from typing import Final


# Python has no real enforcement for "final class" or "final field" built into the language
class Circle:
    def __init__(self, radius):
        self.radius: Final[float] = radius  # a type-checker hint only, NOT enforced at runtime

    def area(self):
        return math.pi * self.radius * self.radius


if __name__ == "__main__":
    circle = Circle(5)
    print("Area:", circle.area())

    # circle.radius = 10  # this actually WORKS at runtime in Python, Final is a static-analysis hint only
```

**cpp**

```cpp
#include <iostream>
#include <cmath>
#include <iomanip>
using namespace std;

class Circle final { // final class: cannot be inherited from
private:
    const double radius; // const member: can only be set once, via the initializer list

public:
    Circle(double radius) : radius(radius) {} // the ONE and ONLY assignment ever allowed

    double area() const {
        return M_PI * radius * radius;
    }
};

int main() {
    cout << setprecision(16);
    Circle circle(5);
    cout << "Area: " << circle.area() << endl;

    // circle.radius = 10;                  // would NOT compile: radius is const
    // class BigCircle : public Circle {};  // would NOT compile: Circle is final

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        Circle circle = new Circle(5);
        Console.WriteLine("Area: " + circle.Area().ToString("R", CultureInfo.InvariantCulture));
    }
}

sealed class Circle
{
    private readonly double radius;

    public Circle(double radius)
    {
        this.radius = radius;
    }

    public double Area()
    {
        return Math.PI * radius * radius;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
)

type Circle struct {
	radius float64
}

func NewCircle(radius float64) *Circle {
	return &Circle{radius: radius}
}

func (c *Circle) Area() float64 {
	return math.Pi * c.radius * c.radius
}

func main() {
	circle := NewCircle(5)
	fmt.Println("Area:", circle.Area())
}

```

---

## 7. Code Breakdown

- **final class Circle** means no other class can ever write "extends Circle", the class hierarchy stops here, permanently.
- **private final double radius;** can be assigned exactly once, inside the constructor, any later attempt to reassign it fails to compile.
- **public final double area()** means even if Circle could be extended, no subclass could ever override area() with different behavior.
- The two commented-out lines at the bottom of Main show exactly what the compiler would reject, left in deliberately to illustrate the enforcement, not to actually run.

---

## 8. Dry Run & Enforcement

![Circle constructed once, radius locked in immediately, and area computed from that permanent value](../images/final-keyword/1784884728294-447796787.png)

Here is exactly what happens:

| Step | Event | Result |
|---|---|---|
| 1 | new Circle(5) | radius is assigned exactly once, permanently, to 5 |
| 2 | circle.area() | returns pi times 5 squared, approximately 78.54 |
| 3 | circle.radius = 10 (if attempted) | compile error: radius is final and already assigned |

---

## 9. Behind the Scenes (Compile-Time, Not Runtime)

![The compiler catching a final violation before the program is even allowed to build](../images/final-keyword/1784884729797-853122956.png)

It is important to understand that final is enforced entirely at **compile time**. There is no runtime check happening, no exception being thrown, the program simply refuses to compile in the first place if you attempt to reassign a final variable, override a final method, or extend a final class. This is stronger than a runtime check, the invalid code cannot exist as a running program at all.

---

## 10. Real-World Use Cases & Industry Examples

![final protecting identifiers and constants that must never change, across several domains](../images/final-keyword/1784884731302-9149035.png)

- **E-commerce:** a final orderId, assigned once when an order is created, and guaranteed to never change afterward.
- **Banking:** a final accountNumber, permanently fixed the moment an account is opened.
- **Social Media:** a final MAX_UPLOAD_SIZE constant, the exact same limit everywhere it is referenced.
- **Gaming:** a final GRAVITY constant, shared and guaranteed identical across the entire physics engine.

One of the most famous examples of final in the entire Java language is a class you use constantly:

![java.lang.String declared as a final class, so nobody can ever extend it](../images/final-keyword/1784884732745-959745548.png)

**java.lang.String** is declared final specifically so that no one can create a subclass that changes String’s behavior in a way that would break the countless assumptions the rest of the language and every library makes about how strings behave.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| Guarantees a value, method, or class cannot be changed or extended, caught at compile time. | A final class cannot be extended at all, even for legitimate reasons discovered later. |
| Makes code easier to reason about, a final field’s value is guaranteed stable after construction. | Overusing final on fields that genuinely need to change later requires a real refactor, not just removing a keyword. |
| Protects security-sensitive or foundational classes (like String) from being silently subclassed and altered. | Python and other dynamically typed languages cannot offer the same compile-time guarantee at all. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Assuming final on an object reference means the object itself is immutable, it only means the reference cannot be reassigned, the object’s own fields can still change if they are not also final.
- Marking every field final by habit, even ones that genuinely need to change after construction, forcing awkward workarounds.
- Believing Python’s Final type hint is enforced at runtime the way Java’s final keyword is, it is purely a static-analysis hint for tools like mypy.
- Forgetting a blank final field in one constructor path, which is a compile error, every constructor must assign it exactly once.

### 12.2 Best Practices

- Mark fields final whenever they are genuinely set once and never meant to change, this documents intent as much as it enforces it.
- Use final classes for foundational types (like value objects) where allowing subclassing could break assumptions the rest of the code relies on.
- Reach for final methods specifically when a subclass overriding that particular method would be dangerous or incorrect, not as a blanket default.
- Remember final on a reference protects the reference, not necessarily the referenced object’s internal state, pair it with encapsulation for full protection.

---

## 13. Key Takeaways & Cheat Sheet

- final has three uses: a variable assignable only once, a method that cannot be overridden, a class that cannot be extended.
- All three are enforced at compile time, invalid code simply refuses to build.
- final on a reference locks the reference, not necessarily the referenced object’s own internal mutable state.
- Python has no true runtime enforcement equivalent, Final there is a static-analysis hint only.
- java.lang.String is a well-known real-world example of a final class.

| Use | Meaning |
|---|---|
| final variable | Assignable exactly once |
| final method | Cannot be overridden by any subclass |
| final class | Cannot be extended at all |

> **Interview tip**
> 
> If asked "does final make an object immutable," the fastest correct answer is: no, final only prevents the reference itself from being reassigned, the object it points to can still have its own mutable fields changed, unless those fields are also protected, for example by being final and never exposing a setter.
