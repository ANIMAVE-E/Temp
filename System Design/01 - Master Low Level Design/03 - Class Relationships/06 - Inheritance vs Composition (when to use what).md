# Inheritance vs Composition (when to use what)

*Master Low Level Design › Class Relationships*

Source: https://algorithmxlr8.io/lld/inheritance-vs-composition

Two ways to reuse code. One question: *which one to pick?* The answer depends on a single test and getting it wrong leads to brittle, unmaintainable code.

---

## 1. The Core Idea

One Question Decides Everything

![image.png](../images/inheritance-vs-composition/1781423484184-56561067.png)

**Inheritance ("IS-A" Relationship)**

- Use when one class is a specialized version of another.
- Example: **Dog is an Animal** → Dog inherits Animal's properties and behavior.

**Composition ("HAS-A" Relationship)**

- Use when one class contains or uses another class.
- Example: **Car has an Engine** → Car uses Engine to perform engine-related work.

> **Note**
> 
> **THE LISKOV TEST: USE THIS EVERY TIME**
> 
> **"Can I replace every use of the parent with the child and have everything still work correctly?"**  
>   
> If YES → inheritance is safe.  
> If NO → use composition.

---

![Image.png](../images/inheritance-vs-composition/1781423484568-26628815.png)

1. Inheritance (IS-A):** Dog is an Animal, so Dog automatically gets Animal's properties and behaviors.
2. Composition (HAS-A):** Car has an Engine, so Car uses an Engine object to perform engine-related tasks.

---

## 2. When To Use Inheritance

Use Inheritance When ALL Three Are True

Think of these as three gates all must be open before you choose inheritance.

- Genuine IS-A Relationship:** Use inheritance only when the child is truly a specialized form of the parent. Example: Dog is an Animal**.
- Liskov Substitution Principle (LSP):** The child object should be usable anywhere the parent object is expected without causing incorrect behavior. Example: A Dog **should work wherever an Animal **is expected.
- Shared Implementation: **Use inheritance when multiple child classes can reuse common code from the parent, instead of duplicating the same logic in each class. Example: All shapes share a common`describe()`implementation.

---

**java**

```java
// ✓ Correct inheritance — all 3 gates pass

public class Main {
    public static void main(String[] args) {
        // Works perfectly — Circle substitutes for Shape anywhere
        Shape s = new Circle("Red", 5.0);
        System.out.println(s.describe());  // calls shared describe() + Circle.area()

        Shape r = new Rectangle("Blue", 4.0, 6.0);
        System.out.println(r.describe());
    }
}

abstract class Shape {

    protected String colour;

    Shape(String colour) { this.colour = colour; }

    public abstract double area();
    public String describe() {         // shared code all shapes use
        return colour + " shape, area=" + String.format("%.2f", area());
    }
}

class Circle extends Shape {
    private double r;
    Circle(String colour, double r) { super(colour); this.r = r; }
    public double area() { return Math.PI*r*r; }
}

class Rectangle extends Shape {
    private double w, h;
    Rectangle(String colour, double w, double h) { super(colour); this.w = w; this.h = h; }
    public double area() { return w*h; }
}
```

**python**

```python
import math
from abc import ABC, abstractmethod


class Shape(ABC):
    def __init__(self, colour):
        self.colour = colour

    @abstractmethod
    def area(self):
        pass

    def describe(self):
        return self.colour + " shape, area=" + "%.2f" % self.area()


class Circle(Shape):
    def __init__(self, colour, r):
        super().__init__(colour)
        self.r = r

    def area(self):
        return math.pi * self.r * self.r


class Rectangle(Shape):
    def __init__(self, colour, w, h):
        super().__init__(colour)
        self.w = w
        self.h = h

    def area(self):
        return self.w * self.h


def main():
    s = Circle("Red", 5.0)
    print(s.describe())

    r = Rectangle("Blue", 4.0, 6.0)
    print(r.describe())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cmath>
#include <cstdio>
#include <iostream>
#include <string>
using namespace std;

class Shape {
protected:
    string colour;
public:
    Shape(const string& colour) : colour(colour) {}
    virtual ~Shape() {}
    virtual double area() = 0;
    string describe() {
        char buf[64];
        snprintf(buf, sizeof(buf), "%.2f", area());
        return colour + " shape, area=" + buf;
    }
};

class Circle : public Shape {
    double r;
public:
    Circle(const string& colour, double r) : Shape(colour), r(r) {}
    double area() override { return M_PI * r * r; }
};

class Rectangle : public Shape {
    double w, h;
public:
    Rectangle(const string& colour, double w, double h) : Shape(colour), w(w), h(h) {}
    double area() override { return w * h; }
};

int main() {
    Shape* s = new Circle("Red", 5.0);
    cout << s->describe() << endl;

    Shape* r = new Rectangle("Blue", 4.0, 6.0);
    cout << r->describe() << endl;

    delete s;
    delete r;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

public abstract class Shape
{
    protected string colour;

    protected Shape(string colour)
    {
        this.colour = colour;
    }

    public abstract double Area();

    public string Describe()
    {
        return colour + " shape, area=" + Area().ToString("F2", CultureInfo.InvariantCulture);
    }
}

public class Circle : Shape
{
    private double r;

    public Circle(string colour, double r) : base(colour)
    {
        this.r = r;
    }

    public override double Area()
    {
        return Math.PI * r * r;
    }
}

public class Rectangle : Shape
{
    private double w;
    private double h;

    public Rectangle(string colour, double w, double h) : base(colour)
    {
        this.w = w;
        this.h = h;
    }

    public override double Area()
    {
        return w * h;
    }
}

public class Program
{
    static void Main(string[] args)
    {
        Shape s = new Circle("Red", 5.0);
        Console.WriteLine(s.Describe());

        Shape r = new Rectangle("Blue", 4.0, 6.0);
        Console.WriteLine(r.Describe());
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

type Shape interface {
	Area() float64
	Describe() string
}

type BaseShape struct {
	colour string
	self   Shape
}

func (b *BaseShape) Describe() string {
	return b.colour + " shape, area=" + fmt.Sprintf("%.2f", b.self.Area())
}

type Circle struct {
	BaseShape
	r float64
}

func NewCircle(colour string, r float64) *Circle {
	c := &Circle{r: r}
	c.BaseShape = BaseShape{colour: colour, self: c}
	return c
}

func (c *Circle) Area() float64 {
	return math.Pi * c.r * c.r
}

type Rectangle struct {
	BaseShape
	w, h float64
}

func NewRectangle(colour string, w, h float64) *Rectangle {
	rect := &Rectangle{w: w, h: h}
	rect.BaseShape = BaseShape{colour: colour, self: rect}
	return rect
}

func (rect *Rectangle) Area() float64 {
	return rect.w * rect.h
}

func main() {
	var s Shape = NewCircle("Red", 5.0)
	fmt.Println(s.Describe())

	var r Shape = NewRectangle("Blue", 4.0, 6.0)
	fmt.Println(r.Describe())
}
```

****

**The `Shape` class is a parent (base) class that contains functionality common to all shapes. It stores the `colour` property and provides a `describe()` method that every shape can use. **

**Since every shape calculates its area differently, the `area()` method is declared as `abstract`, forcing each child class to provide its own implementation.**

**`Circle` and `Rectangle` inherit from `Shape`. A circle calculates its area using the circle formula, while a rectangle calculates its area using the rectangle formula. **

**Both classes automatically inherit the `colour` field and the `describe()` method, so they only need to implement the part that is unique to them: the area calculation.**

**This is a good example of inheritance because all three inheritance checks pass. First, a Circle and Rectangle genuinely **are Shapes**. **

**Second, a Circle can be used anywhere a Shape is expected, satisfying the **Liskov Substitution Principle**. Third, the child classes reuse the shared `describe()` implementation from the parent instead of duplicating the same code.**

**When we write `Shape s = new Circle(5.0);`, the variable type is `Shape` but the actual object is a `Circle`. **

**Calling `s.describe()` executes the shared `describe()` method from `Shape`, which internally calls `area()`. **

**Due to polymorphism, the `Circle` version of `area()` is executed, producing the correct result for a circle. This demonstrates inheritance, code reuse, and runtime polymorphism working together.**

---

**ANALOGY: INHERITING A HOUSE**

You inherit a house and get everything the furniture you love AND the leaky roof you don't. **You didn't choose**. Inheritance works the same: you get the full package useful methods, irrelevant fields, hidden dependencies. Only use it when you genuinely want the whole package.

---

## 3. When To Use Composition

- Use Composition in All Other Cases

If any of the three inheritance gates fails or if you need runtime flexibility, multiple behaviours, or easy testing composition is the answer.

- Case 1: Multiple behaviours needed**

Java has no multiple inheritance. A Duck that needs to fly AND swim can't extend two classes but it can hold both behaviours as fields.

- Case 2: Behaviour must change at runtime**

Inheritance is fixed at compile time. Composition lets you swap the injected object at any point while the program runs.

- Case 3: No real "is-a" relationship**

"LoggingService is-a OrderService" makes no domain sense. A logger should *wrap* a service, not inherit from it.

- Case 4: Easy testability needed**

With composition, inject a fake object in tests. With inheritance, you're stuck testing the whole chain together.

**java**

```java
// ✓ Composition — Duck needs to fly AND swim

public class Main {
    public static void main(String[] args) {
        // Different ducks, different behaviours — no hierarchy
        Duck mallard    = new Duck(new FlapWings(), new NaturalSwim());
        Duck rubberDuck = new Duck(new NoFly(),    new NaturalSwim());

        System.out.println("Mallard:");
        mallard.fly();
        mallard.swim();

        System.out.println("Rubber duck:");
        rubberDuck.fly();
        rubberDuck.swim();

        // Mallard gets injured — swap at runtime
        mallard.setFly(new NoFly());
        System.out.println("Injured mallard:");
        mallard.fly();
    }
}

interface FlyBehaviour  { void fly(); }
interface SwimBehaviour { void swim(); }

class FlapWings implements FlyBehaviour {
    public void fly() { System.out.println("Flapping wings"); }
}

class NoFly implements FlyBehaviour {
    public void fly() { System.out.println("Can't fly"); }
}

class NaturalSwim implements SwimBehaviour {
    public void swim() { System.out.println("Swimming"); }
}

class Duck {
    private FlyBehaviour  fly;
    private SwimBehaviour swim;

    public Duck(FlyBehaviour fly, SwimBehaviour swim) {
        this.fly  = fly;
        this.swim = swim;
    }

    public void fly()  { fly.fly(); }
    public void swim() { swim.swim(); }

    // Behaviour can change at runtime — duck gets injured
    public void setFly(FlyBehaviour fb) { this.fly = fb; }
}
```

**python**

```python
from abc import ABC, abstractmethod


class FlyBehaviour(ABC):
    @abstractmethod
    def fly(self):
        pass


class SwimBehaviour(ABC):
    @abstractmethod
    def swim(self):
        pass


class FlapWings(FlyBehaviour):
    def fly(self):
        print("Flapping wings")


class NoFly(FlyBehaviour):
    def fly(self):
        print("Can't fly")


class NaturalSwim(SwimBehaviour):
    def swim(self):
        print("Swimming")


class Duck:
    def __init__(self, fly, swim):
        self._fly = fly
        self._swim = swim

    def fly(self):
        self._fly.fly()

    def swim(self):
        self._swim.swim()

    def set_fly(self, fb):
        self._fly = fb


def main():
    mallard = Duck(FlapWings(), NaturalSwim())
    rubber_duck = Duck(NoFly(), NaturalSwim())

    print("Mallard:")
    mallard.fly()
    mallard.swim()

    print("Rubber duck:")
    rubber_duck.fly()
    rubber_duck.swim()

    mallard.set_fly(NoFly())
    print("Injured mallard:")
    mallard.fly()


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <memory>
using namespace std;

class FlyBehaviour {
public:
    virtual void fly() = 0;
    virtual ~FlyBehaviour() {}
};

class SwimBehaviour {
public:
    virtual void swim() = 0;
    virtual ~SwimBehaviour() {}
};

class FlapWings : public FlyBehaviour {
public:
    void fly() override { cout << "Flapping wings" << endl; }
};

class NoFly : public FlyBehaviour {
public:
    void fly() override { cout << "Can't fly" << endl; }
};

class NaturalSwim : public SwimBehaviour {
public:
    void swim() override { cout << "Swimming" << endl; }
};

class Duck {
    shared_ptr<FlyBehaviour>  flyBehaviour;
    shared_ptr<SwimBehaviour> swimBehaviour;
public:
    Duck(shared_ptr<FlyBehaviour> fly, shared_ptr<SwimBehaviour> swim)
        : flyBehaviour(fly), swimBehaviour(swim) {}

    void fly()  { flyBehaviour->fly(); }
    void swim() { swimBehaviour->swim(); }

    void setFly(shared_ptr<FlyBehaviour> fb) { flyBehaviour = fb; }
};

int main() {
    Duck mallard(make_shared<FlapWings>(), make_shared<NaturalSwim>());
    Duck rubberDuck(make_shared<NoFly>(), make_shared<NaturalSwim>());

    cout << "Mallard:" << endl;
    mallard.fly();
    mallard.swim();

    cout << "Rubber duck:" << endl;
    rubberDuck.fly();
    rubberDuck.swim();

    mallard.setFly(make_shared<NoFly>());
    cout << "Injured mallard:" << endl;
    mallard.fly();
    return 0;
}
```

**csharp**

```csharp
using System;

public interface FlyBehaviour
{
    void Fly();
}

public interface SwimBehaviour
{
    void Swim();
}

public class FlapWings : FlyBehaviour
{
    public void Fly()
    {
        Console.WriteLine("Flapping wings");
    }
}

public class NoFly : FlyBehaviour
{
    public void Fly()
    {
        Console.WriteLine("Can't fly");
    }
}

public class NaturalSwim : SwimBehaviour
{
    public void Swim()
    {
        Console.WriteLine("Swimming");
    }
}

public class Duck
{
    private FlyBehaviour fly;
    private SwimBehaviour swim;

    public Duck(FlyBehaviour fly, SwimBehaviour swim)
    {
        this.fly = fly;
        this.swim = swim;
    }

    public void Fly()
    {
        fly.Fly();
    }

    public void Swim()
    {
        swim.Swim();
    }

    public void SetFly(FlyBehaviour fb)
    {
        this.fly = fb;
    }
}

public class Program
{
    static void Main(string[] args)
    {
        Duck mallard = new Duck(new FlapWings(), new NaturalSwim());
        Duck rubberDuck = new Duck(new NoFly(), new NaturalSwim());

        Console.WriteLine("Mallard:");
        mallard.Fly();
        mallard.Swim();

        Console.WriteLine("Rubber duck:");
        rubberDuck.Fly();
        rubberDuck.Swim();

        mallard.SetFly(new NoFly());
        Console.WriteLine("Injured mallard:");
        mallard.Fly();
    }
}
```

**go**

```go
package main

import "fmt"

type FlyBehaviour interface {
	Fly()
}

type SwimBehaviour interface {
	Swim()
}

type FlapWings struct{}

func (FlapWings) Fly() {
	fmt.Println("Flapping wings")
}

type NoFly struct{}

func (NoFly) Fly() {
	fmt.Println("Can't fly")
}

type NaturalSwim struct{}

func (NaturalSwim) Swim() {
	fmt.Println("Swimming")
}

type Duck struct {
	fly  FlyBehaviour
	swim SwimBehaviour
}

func NewDuck(fly FlyBehaviour, swim SwimBehaviour) *Duck {
	return &Duck{fly: fly, swim: swim}
}

func (d *Duck) Fly() {
	d.fly.Fly()
}

func (d *Duck) Swim() {
	d.swim.Swim()
}

func (d *Duck) SetFly(fb FlyBehaviour) {
	d.fly = fb
}

func main() {
	mallard := NewDuck(FlapWings{}, NaturalSwim{})
	rubberDuck := NewDuck(NoFly{}, NaturalSwim{})

	fmt.Println("Mallard:")
	mallard.Fly()
	mallard.Swim()

	fmt.Println("Rubber duck:")
	rubberDuck.Fly()
	rubberDuck.Swim()

	mallard.SetFly(NoFly{})
	fmt.Println("Injured mallard:")
	mallard.Fly()
}
```

**composition** is used instead of inheritance. A `Duck` does not inherit flying or swimming behavior. Instead, it **has a**`FlyBehaviour` object and a `SwimBehaviour` object.

Whenever the duck needs to fly or swim, it delegates that work to these behavior objects.

This design allows different ducks to have different behaviors without creating a large inheritance hierarchy.

For example, a `MallardDuck` can use `FlapWings` for flying, while a `RubberDuck` can use `NoFly`. Both are still ducks, but their behaviors are composed from separate objects rather than being hardcoded through inheritance.

A major advantage of composition is flexibility. The behavior can be changed at runtime.

In the example, the mallard duck initially flies using `FlapWings`, but after getting injured, its flying behavior is replaced with `NoFly` using `setFly()`. No new subclass is needed; only the behavior object is swapped.

This is a good use of composition because a duck is **not a FlyBehaviour** and **not a SwimBehaviour**.

Instead, a duck **has**flying and swimming capabilities. Composition keeps behaviors independent, reusable, and easy to change, making the design more flexible than inheritance.

---

**ANALOGY: BUILDING A PC**

You assemble a PC by picking exactly the parts you want CPU, GPU, RAM. You can upgrade the GPU without touching the CPU. None of the parts inherit from each other. That's composition: independent, swappable pieces assembled into something capable.

---

## 4. The Classic Mistake

This is the most famous example of inheritance going wrong. Geometrically, a square is a rectangle. But in code, it breaks the contract.

### 1. Why `Square extends Rectangle` Fails

**java**

```java
public class Main {
    // This works for Rectangle but BREAKS for Square:
    static void testArea(String name, Rectangle r) {
        r.setWidth(5);
        r.setHeight(10);
        int area = r.getWidth() * r.getHeight();
        System.out.println(name + ": expected 50, got " + area + (area == 50 ? " -> OK" : " -> FAILS"));
    }

    public static void main(String[] args) {
        testArea("Rectangle", new Rectangle());
        testArea("Square", new Square());
    }
}

class Rectangle {
    protected int width;
    protected int height;

    void setWidth(int w)  { this.width  = w; }
    void setHeight(int h) { this.height = h; }
    int getWidth()  { return width; }
    int getHeight() { return height; }
}

class Square extends Rectangle {
    // Must keep width == height — overrides both setters
    void setWidth(int w)  { width = height = w; }
    void setHeight(int h) { width = height = h; }
}
```

**python**

```python
class Rectangle:
    def __init__(self):
        self.width = 0
        self.height = 0

    def set_width(self, w):
        self.width = w

    def set_height(self, h):
        self.height = h

    def get_width(self):
        return self.width

    def get_height(self):
        return self.height


class Square(Rectangle):
    def set_width(self, w):
        self.width = self.height = w

    def set_height(self, h):
        self.width = self.height = h


def test_area(name, r):
    r.set_width(5)
    r.set_height(10)
    area = r.get_width() * r.get_height()
    print(name + ": expected 50, got " + str(area) + (" -> OK" if area == 50 else " -> FAILS"))


def main():
    test_area("Rectangle", Rectangle())
    test_area("Square", Square())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Rectangle {
protected:
    int width = 0;
    int height = 0;
public:
    virtual ~Rectangle() {}
    virtual void setWidth(int w)  { width  = w; }
    virtual void setHeight(int h) { height = h; }
    int getWidth()  { return width; }
    int getHeight() { return height; }
};

class Square : public Rectangle {
public:
    void setWidth(int w) override  { width = height = w; }
    void setHeight(int h) override { width = height = h; }
};

void testArea(const string& name, Rectangle& r) {
    r.setWidth(5);
    r.setHeight(10);
    int area = r.getWidth() * r.getHeight();
    cout << name << ": expected 50, got " << area << (area == 50 ? " -> OK" : " -> FAILS") << endl;
}

int main() {
    Rectangle rect;
    testArea("Rectangle", rect);

    Square sq;
    testArea("Square", sq);
    return 0;
}
```

**csharp**

```csharp
using System;

public class Rectangle
{
    protected int width;
    protected int height;

    public virtual void SetWidth(int w)
    {
        this.width = w;
    }

    public virtual void SetHeight(int h)
    {
        this.height = h;
    }

    public int GetWidth()
    {
        return width;
    }

    public int GetHeight()
    {
        return height;
    }
}

public class Square : Rectangle
{
    public override void SetWidth(int w)
    {
        width = height = w;
    }

    public override void SetHeight(int h)
    {
        width = height = h;
    }
}

public class Program
{
    static void TestArea(string name, Rectangle r)
    {
        r.SetWidth(5);
        r.SetHeight(10);
        int area = r.GetWidth() * r.GetHeight();
        Console.WriteLine(name + ": expected 50, got " + area + (area == 50 ? " -> OK" : " -> FAILS"));
    }

    static void Main(string[] args)
    {
        TestArea("Rectangle", new Rectangle());
        TestArea("Square", new Square());
    }
}
```

**go**

```go
package main

import "fmt"

type Resizable interface {
	SetWidth(w int)
	SetHeight(h int)
	GetWidth() int
	GetHeight() int
}

type Rectangle struct {
	width  int
	height int
}

func (r *Rectangle) SetWidth(w int) {
	r.width = w
}

func (r *Rectangle) SetHeight(h int) {
	r.height = h
}

func (r *Rectangle) GetWidth() int {
	return r.width
}

func (r *Rectangle) GetHeight() int {
	return r.height
}

type Square struct {
	Rectangle
}

func (s *Square) SetWidth(w int) {
	s.width = w
	s.height = w
}

func (s *Square) SetHeight(h int) {
	s.width = h
	s.height = h
}

func testArea(name string, r Resizable) {
	r.SetWidth(5)
	r.SetHeight(10)
	area := r.GetWidth() * r.GetHeight()
	result := " -> FAILS"
	if area == 50 {
		result = " -> OK"
	}
	fmt.Println(name + ": expected 50, got " + fmt.Sprint(area) + result)
}

func main() {
	testArea("Rectangle", &Rectangle{})
	testArea("Square", &Square{})
}
```

A `Square` changes the behavior of `setWidth()` and `setHeight()` because its width and height must always remain equal.

Code written for a `Rectangle` expects width and height to change independently. When a `Square` is used in place of a `Rectangle`, that expectation breaks, violating the **Liskov Substitution Principle (LSP)**.

---

### 2. Why the Interface Solution Works

**java**

```java
public class Main {
    public static void main(String[] args) {
        Shape rect = new Rectangle(5, 10);
        Shape square = new Square(4);
        System.out.println("Rectangle area = " + rect.area());
        System.out.println("Square area = " + square.area());
    }
}

interface Shape { double area(); }

class Rectangle implements Shape {
    private double width, height;
    Rectangle(double width, double height) { this.width = width; this.height = height; }
    public double area() { return width * height; }
}

class Square implements Shape {
    private double side;
    Square(double side) { this.side = side; }
    public double area() { return side * side; }
}
// Each is its own thing — no broken contract
```

**python**

```python
from abc import ABC, abstractmethod


class Shape(ABC):
    @abstractmethod
    def area(self):
        pass


class Rectangle(Shape):
    def __init__(self, width, height):
        self.width = width
        self.height = height

    def area(self):
        return float(self.width * self.height)


class Square(Shape):
    def __init__(self, side):
        self.side = side

    def area(self):
        return float(self.side * self.side)


def main():
    rect = Rectangle(5, 10)
    square = Square(4)
    print("Rectangle area = " + str(rect.area()))
    print("Square area = " + str(square.area()))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iomanip>
#include <iostream>
using namespace std;

class Shape {
public:
    virtual ~Shape() {}
    virtual double area() = 0;
};

class Rectangle : public Shape {
    double width, height;
public:
    Rectangle(double width, double height) : width(width), height(height) {}
    double area() override { return width * height; }
};

class Square : public Shape {
    double side;
public:
    Square(double side) : side(side) {}
    double area() override { return side * side; }
};

int main() {
    Rectangle r(5, 10);
    Square s(4);
    Shape& rect = r;
    Shape& square = s;
    cout << fixed << setprecision(1);
    cout << "Rectangle area = " << rect.area() << endl;
    cout << "Square area = " << square.area() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

public interface Shape
{
    double Area();
}

public class Rectangle : Shape
{
    private double width;
    private double height;

    public Rectangle(double width, double height)
    {
        this.width = width;
        this.height = height;
    }

    public double Area()
    {
        return width * height;
    }
}

public class Square : Shape
{
    private double side;

    public Square(double side)
    {
        this.side = side;
    }

    public double Area()
    {
        return side * side;
    }
}

public class Program
{
    static void Main(string[] args)
    {
        Shape rect = new Rectangle(5, 10);
        Shape square = new Square(4);
        Console.WriteLine("Rectangle area = " + rect.Area().ToString("F1", CultureInfo.InvariantCulture));
        Console.WriteLine("Square area = " + square.Area().ToString("F1", CultureInfo.InvariantCulture));
    }
}
```

**go**

```go
package main

import "fmt"

type Shape interface {
	Area() float64
}

type Rectangle struct {
	width, height float64
}

func NewRectangle(width, height float64) *Rectangle {
	return &Rectangle{width: width, height: height}
}

func (r *Rectangle) Area() float64 {
	return r.width * r.height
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

func main() {
	var rect Shape = NewRectangle(5, 10)
	var square Shape = NewSquare(4)
	fmt.Printf("Rectangle area = %.1f\n", rect.Area())
	fmt.Printf("Square area = %.1f\n", square.Area())
}
```

**Instead** of inheritance, both`Rectangle`and`Square`independently implement the same`Shape`interface.

Each class calculates its area in its own way without pretending to be the other. This avoids broken behavior and keeps the design correct and flexible.

---

## 5. The Decision Table

![image.png](../images/inheritance-vs-composition/1781423484803-810035679.png)

> **When in doubt use composition.** It's always easier to add delegation than to untangle an inheritance hierarchy later. Inheritance is a permanent commitment; composition can be changed anytime.

---

## 6. The Three Rules

- **Use **inheritance** only when: it's genuinely is-a, Liskov substitution holds, and subclasses share real implementation code.
- **Use **composition** when: you need multiple behaviours, runtime flexibility, adding features without changing existing classes, or when there's no true is-a.
- ****The Liskov test** is your single most reliable signal if substituting the child for the parent breaks anything, don't use inheritance.
