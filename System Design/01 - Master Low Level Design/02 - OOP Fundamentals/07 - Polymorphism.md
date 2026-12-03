# Polymorphism

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/polymorphism

In **Inheritance**, you saw Dog override Animal’s makeSound(). **Polymorphism** is the payoff of that setup: the ability for the exact same method call to produce genuinely different behavior, depending on what object is actually behind it.

The word literally means "many forms," one call, many possible behaviors, and it comes in two distinct flavors that are easy to mix up.

---

## 1. Introduction & Why It Matters

**Polymorphism** means the same method call can behave differently depending on either the actual object it runs on (**runtime polymorphism**, via overriding) or the types of arguments passed to it (**compile-time polymorphism**, via overloading).

Without polymorphism, code that needs to handle many related types ends up as a long chain of "if this type, do X, else if that type, do Y" checks. Every time a new type is added, that chain has to be found and updated everywhere it appears. Polymorphism replaces that chain with one call that automatically does the right thing.

---

## 2. Real-Life Analogy

![Pressing the same power button on a TV, an AC, and a speaker, each responding completely differently](../images/polymorphism/1784884646813-259371536.png)

Press "power" on a TV, an AC, and a speaker, the exact same action, three completely different responses: a screen lighting up, cool air starting to flow, audio powering on. The instruction is identical, the behavior depends entirely on the device receiving it.

![The same play instruction producing completely different physical actions on a guitar, piano and drum](../images/polymorphism/1784884648587-826515122.png)

Tell a guitarist, a pianist, and a drummer to "play," and each does something entirely different with their instrument. One instruction, three different realizations, exactly the shape of polymorphism.

---

## 3. Problem It Solves & Definition

![A long if-else type-checking chain replaced by one polymorphic method call](../images/polymorphism/1784884649986-545083416.png)

Polymorphism solves the problem of **type-checking chains**. Without it, calculating area for a list of mixed shapes would need something like "if shape is a Circle, do this math, else if shape is a Square, do that math," repeated everywhere shapes are processed. With polymorphism, that entire chain collapses into one line: shape.area().

> **Definition**
> 
> Polymorphism is the ability of a single method call to exhibit different behavior depending on the actual type of the object it is invoked on (runtime polymorphism, via method overriding) or the types of the arguments passed to it (compile-time polymorphism, via method overloading).

---

## 4. Key Terminology

- **Polymorphism:** one call, many possible behaviors, literally "many forms."
- **Runtime polymorphism:** achieved through method overriding, resolved based on the object’s actual class at runtime.
- **Compile-time polymorphism:** achieved through method overloading, resolved by the compiler based on argument types.
- **Method overloading:** multiple methods with the same name but different parameter lists in the same class.
- **Upcasting:** treating a subclass object through a superclass or interface reference, which is what enables runtime polymorphism.

---

## 5. Visual Diagram

![A Shape array holding a Circle and a Square, the same loop calling area on each with different results](../images/polymorphism/1784884651469-42099753.png)

The loop below has exactly one line calling shape.area(). It never checks what kind of shape it is, yet Circle’s area formula and Square’s area formula both run correctly, each object simply knows how to compute its own area.

---

## 6. Syntax & Code Example

Overriding (runtime polymorphism) reuses the same method name and signature in a subclass. Overloading (compile-time polymorphism) reuses the same method name in the SAME class with a different parameter list:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Calculator calc = new Calculator();
        System.out.println(calc.add(2, 3));
        System.out.println(calc.add(2.5, 3.5));
    }
}

class Calculator {
    int add(int a, int b) { return a + b; } // one overload

    double add(double a, double b) { return a + b; } // a second overload, same name
}
```

**python**

```python
class Calculator:
    # Python has no true method overloading, one add() naturally handles any numeric type
    def add(self, a, b):
        return a + b


if __name__ == "__main__":
    calc = Calculator()
    print(calc.add(2, 3))
    print(calc.add(2.5, 3.5))
```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <iomanip>
#include <string>
using namespace std;

class Calculator {
public:
    int add(int a, int b) { return a + b; } // one overload

    double add(double a, double b) { return a + b; } // a second overload, same name
};

string javaDouble(double v) {
    for (int precision = 1; precision <= 17; precision++) {
        ostringstream out;
        out << setprecision(precision) << v;
        if (stod(out.str()) == v) {
            string s = out.str();
            if (s.find('.') == string::npos && s.find('e') == string::npos) {
                s += ".0";
            }
            return s;
        }
    }
    return to_string(v);
}

int main() {
    Calculator calc;
    cout << calc.add(2, 3) << endl;
    cout << javaDouble(calc.add(2.5, 3.5)) << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Calculator
{
    public int Add(int a, int b) { return a + b; }

    public double Add(double a, double b) { return a + b; }
}

public class Program
{
    static string JavaDouble(double v)
    {
        string s = v.ToString("R", CultureInfo.InvariantCulture);
        if (s.IndexOf('.') < 0 && s.IndexOf('E') < 0)
        {
            s += ".0";
        }
        return s;
    }

    static void Main(string[] args)
    {
        Calculator calc = new Calculator();
        Console.WriteLine(calc.Add(2, 3));
        Console.WriteLine(JavaDouble(calc.Add(2.5, 3.5)));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

type Calculator struct{}

func (c Calculator) AddInt(a, b int) int {
	return a + b
}

func (c Calculator) AddDouble(a, b float64) float64 {
	return a + b
}

func javaDouble(v float64) string {
	s := strconv.FormatFloat(v, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

func main() {
	calc := Calculator{}
	fmt.Println(calc.AddInt(2, 3))
	fmt.Println(javaDouble(calc.AddDouble(2.5, 3.5)))
}

```

This example demonstrates both kinds of polymorphism together, a Shape hierarchy for runtime polymorphism, and an overloaded Calculator.add() for compile-time polymorphism:

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Runtime polymorphism: the SAME call, shape.area(), behaves differently per object
        Shape[] shapes = { new Circle(5), new Square(4) };
        for (Shape shape : shapes) {
            System.out.println("Area: " + shape.area());
        }

        // Compile-time polymorphism: the compiler picks which add() to call by argument type
        Calculator calc = new Calculator();
        System.out.println("Int sum: " + calc.add(2, 3));
        System.out.println("Double sum: " + calc.add(2.5, 3.5));
    }
}

abstract class Shape {
    abstract double area(); // to be implemented differently by each shape
}

class Circle extends Shape {
    private double radius;
    Circle(double radius) { this.radius = radius; }

    @Override
    double area() {
        return Math.PI * radius * radius;
    }
}

class Square extends Shape {
    private double side;
    Square(double side) { this.side = side; }

    @Override
    double area() {
        return side * side;
    }
}

class Calculator {
    // Overloading: same name "add", different parameter types (compile-time polymorphism)
    int add(int a, int b) {
        return a + b;
    }

    double add(double a, double b) {
        return a + b;
    }
}
```

**python**

```python
from abc import ABC, abstractmethod
import math


class Shape(ABC):
    @abstractmethod
    def area(self):
        pass  # to be implemented differently by each shape


class Circle(Shape):
    def __init__(self, radius):
        self.radius = float(radius)

    def area(self):
        return math.pi * self.radius * self.radius


class Square(Shape):
    def __init__(self, side):
        self.side = float(side)

    def area(self):
        return self.side * self.side


class Calculator:
    # Python has no true method overloading, one add() naturally handles any numeric type
    def add(self, a, b):
        return a + b


if __name__ == "__main__":
    # Runtime polymorphism: the SAME call, shape.area(), behaves differently per object
    shapes = [Circle(5), Square(4)]
    for shape in shapes:
        print("Area:", shape.area())

    # Python's dynamic typing means one add() already works for both ints and floats
    calc = Calculator()
    print("Int sum:", calc.add(2, 3))
    print("Double sum:", calc.add(2.5, 3.5))
```

**cpp**

```cpp
#include <iostream>
#include <cmath>
#include <sstream>
#include <iomanip>
#include <string>
using namespace std;

class Shape {
public:
    virtual double area() = 0; // to be implemented differently by each shape
    virtual ~Shape() {}
};

class Circle : public Shape {
private:
    double radius;
public:
    Circle(double radius) : radius(radius) {}
    double area() override {
        return M_PI * radius * radius;
    }
};

class Square : public Shape {
private:
    double side;
public:
    Square(double side) : side(side) {}
    double area() override {
        return side * side;
    }
};

class Calculator {
public:
    // Overloading: same name "add", different parameter types (compile-time polymorphism)
    int add(int a, int b) {
        return a + b;
    }
    double add(double a, double b) {
        return a + b;
    }
};

string javaDouble(double v) {
    for (int precision = 1; precision <= 17; precision++) {
        ostringstream out;
        out << setprecision(precision) << v;
        if (stod(out.str()) == v) {
            string s = out.str();
            if (s.find('.') == string::npos && s.find('e') == string::npos) {
                s += ".0";
            }
            return s;
        }
    }
    return to_string(v);
}

int main() {
    // Runtime polymorphism: the SAME call, shape->area(), behaves differently per object
    Shape* shapes[] = { new Circle(5), new Square(4) };
    for (Shape* shape : shapes) {
        cout << "Area: " << javaDouble(shape->area()) << endl;
    }

    // Compile-time polymorphism: the compiler picks which add() to call by argument type
    Calculator calc;
    cout << "Int sum: " << calc.add(2, 3) << endl;
    cout << "Double sum: " << javaDouble(calc.add(2.5, 3.5)) << endl;

    delete shapes[0];
    delete shapes[1];
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

abstract class Shape
{
    public abstract double Area();
}

class Circle : Shape
{
    private double radius;

    public Circle(double radius)
    {
        this.radius = radius;
    }

    public override double Area()
    {
        return Math.PI * radius * radius;
    }
}

class Square : Shape
{
    private double side;

    public Square(double side)
    {
        this.side = side;
    }

    public override double Area()
    {
        return side * side;
    }
}

class Calculator
{
    public int Add(int a, int b)
    {
        return a + b;
    }

    public double Add(double a, double b)
    {
        return a + b;
    }
}

public class Program
{
    static string JavaDouble(double v)
    {
        string s = v.ToString("R", CultureInfo.InvariantCulture);
        if (s.IndexOf('.') < 0 && s.IndexOf('E') < 0)
        {
            s += ".0";
        }
        return s;
    }

    static void Main(string[] args)
    {
        Shape[] shapes = { new Circle(5), new Square(4) };
        foreach (Shape shape in shapes)
        {
            Console.WriteLine("Area: " + JavaDouble(shape.Area()));
        }

        Calculator calc = new Calculator();
        Console.WriteLine("Int sum: " + calc.Add(2, 3));
        Console.WriteLine("Double sum: " + JavaDouble(calc.Add(2.5, 3.5)));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

type Shape interface {
	Area() float64
}

type Circle struct {
	radius float64
}

func NewCircle(radius float64) *Circle {
	return &Circle{radius: radius}
}

func (c *Circle) Area() float64 {
	return math.Pi * c.radius * c.radius
}

type Square struct {
	side float64
}

func NewSquare(side float64) *Square {
	return &Square{side: side}
}

func (s *Square) Area() float64 {
	return s.side * s.side
}

type Calculator struct{}

func (c Calculator) AddInt(a, b int) int {
	return a + b
}

func (c Calculator) AddDouble(a, b float64) float64 {
	return a + b
}

func javaDouble(v float64) string {
	s := strconv.FormatFloat(v, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

func main() {
	shapes := []Shape{NewCircle(5), NewSquare(4)}
	for _, shape := range shapes {
		fmt.Println("Area: " + javaDouble(shape.Area()))
	}

	calc := Calculator{}
	fmt.Println("Int sum: " + strconv.Itoa(calc.AddInt(2, 3)))
	fmt.Println("Double sum: " + javaDouble(calc.AddDouble(2.5, 3.5)))
}

```

---

## 7. Code Breakdown

- **Shape[] shapes = { new Circle(5), new Square(4) };** the array is declared as Shape, but each element is really a more specific subclass.
- **for (Shape shape : shapes) { shape.area(); }** this single line correctly computes a circle’s area and a square’s area, because each object’s own overridden area() runs.
- **calc.add(2, 3)** the compiler sees two int arguments and picks the int-int add() overload, at compile time, before the program ever runs.
- **calc.add(2.5, 3.5)** the compiler sees two double arguments and picks the double-double add() overload instead, a completely separate decision from the first call.

---

## 8. Dry Run & Resolution

![Each shape in the array producing its own correct area through the same method call](../images/polymorphism/1784884652884-956690962.png)

Here is exactly what each call resolves to:

| Step | Call | Resolution |
|---|---|---|
| 1 | shapes[0].area() | shapes[0] is really a Circle, so Circle’s area() runs: pi times 5 squared, about 78.54 |
| 2 | shapes[1].area() | shapes[1] is really a Square, so Square’s area() runs: 4 times 4, which is 16 |
| 3 | calc.add(2, 3) | both arguments are int, the int-int overload runs, returning 5 |
| 4 | calc.add(2.5, 3.5) | both arguments are double, the double-double overload runs, returning 6.0 |

---

## 9. Behind the Scenes (Two Different Mechanisms)

![Overloading resolved by the compiler using argument types, overriding resolved by the runtime using the actual object](../images/polymorphism/1784884654531-603100704.png)

These two kinds of polymorphism are resolved by completely different parts of the toolchain, which is exactly why they are so often confused.

---

### 9.1 Overloading Is Resolved at Compile Time

When the compiler sees calc.add(2, 3), it looks at the argument types (int, int) and picks the matching add() overload right then, before the program ever runs. This is why overloading is called compile-time (or static) polymorphism.

---

### 9.2 Overriding Is Resolved at Runtime

When the JVM executes shape.area(), it cannot know in advance which area() to run just by looking at the declared Shape type. It checks the object’s actual class the moment the line executes, this is why overriding is called runtime (or dynamic) polymorphism.

---

## 10. Real-World Use Cases & Industry Examples

![One polymorphic method call behaving differently across e-commerce, banking, social and gaming domains](../images/polymorphism/1784884656051-901552502.png)

- **E-commerce:** every Discount type (PercentageDiscount, FlatDiscount) applies itself differently through one shared apply() call.
- **Banking:** every AccountType calculates interest differently through one shared calculateInterest() call.
- **Social Media:** every Notification type (LikeNotification, CommentNotification) renders differently through one shared render() call.
- **Gaming:** every Character subclass attacks differently through one shared attack() call.

One of the most common examples of runtime polymorphism is something you have already used constantly without necessarily naming it:

![System.out.println calling toString on any object, with each class producing its own different text](../images/polymorphism/1784884657552-691602564.png)

Every Java class inherits a toString() method from Object, and can **override** it. System.out.println(someObject) always calls the exact same line internally, someObject.toString(), yet it prints completely different text depending on which class actually overrode toString(), pure runtime polymorphism, everywhere in the language.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| New types can be added without touching any existing type-checking logic. | Runtime polymorphism has a small performance cost compared to a direct, non-virtual method call. |
| Client code stays simple: one call site instead of a growing chain of type checks. | Overuse of overloading with very similar signatures can make it genuinely unclear which overload will run. |
| Overriding and overloading together give flexibility for both "different objects" and "different argument shapes." | Runtime polymorphism requires a real IS-A relationship (inheritance or an interface) to exist first. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Confusing overloading and overriding, remember: overloading is same class, different parameters, resolved at compile time; overriding is subclass, same signature, resolved at runtime.
- Writing overloaded methods with subtly ambiguous signatures (like add(int, long) and add(long, int)) that confuse callers about which one actually runs.
- Forgetting that fields are NOT polymorphic in Java, only methods are, accessing a field through a superclass reference always uses the superclass’s field.
- Re-implementing a type-checking if-else chain out of habit, when the types involved already share a common supertype that could just be overridden instead.

### 12.2 Best Practices

- Reach for runtime polymorphism (overriding) whenever a growing type-checking chain starts to appear in your code.
- Keep overloaded signatures clearly distinct in purpose, not just technically different, to avoid confusing call sites.
- Always mark intentionally overridden methods with @Override so the compiler catches signature mistakes.
- Design new types to fit an existing supertype’s contract whenever possible, so they automatically work with existing polymorphic call sites.

---

## 13. Key Takeaways & Cheat Sheet

- Polymorphism lets one method call behave differently, either based on the actual object (runtime) or the argument types (compile-time).
- Runtime polymorphism comes from overriding, and is resolved by checking the object’s real class when the line actually executes.
- Compile-time polymorphism comes from overloading, and is resolved by the compiler before the program ever runs.
- Polymorphism replaces growing if-else type-checking chains with a single, stable call site.
- toString(), called through println(), is a runtime polymorphism example you have likely already used constantly.

| Term | Resolved when | Achieved via |
|---|---|---|
| Runtime polymorphism | When the program actually runs | Method overriding |
| Compile-time polymorphism | Before the program runs | Method overloading |

> **Interview tip**
> 
> If asked "what is the difference between overloading and overriding," the fastest correct answer is: overloading is same method name, different parameters, in the same class, resolved at compile time, overriding is same method name and parameters, in a subclass, resolved at runtime based on the actual object.
