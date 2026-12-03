# Liskov Substitution Principle (LSP)

*Master Low Level Design › SOLID Principles*

Source: https://algorithmxlr8.io/lld/lsp

Have you ever created a subclass… only to find yourself writing methods that do nothing, return garbage values, or exist purely to throw an error?

Or built a class hierarchy that looked perfect on paper… but caused mysterious failures the moment a subclass was swapped in?

If yes, your code has likely broken one of the most overlooked guarantees in object-oriented programming: **The Liskov Substitution Principle (LSP).**

LSP asks one deceptively simple question:

> **Can every subclass stand in for its parent without the rest of the system noticing the difference?**

If something crashes, behaves differently, or needs special handling when a subclass is used the answer is no.

This chapter breaks down what LSP actually means, why inheritance without discipline is a silent system killer, how to build class relationships that hold up under real conditions, and the traps that catch even experienced developers off guard.

---

## 1. The Problem: A Shape System Gone Wrong

Imagine you are building a system to calculate areas for different shapes. You start with a simple base `class`.

**javascript**

```javascript
class Rectangle {
    protected int width;
    protected int height;

    public Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }

    public void setWidth(int width) {
        this.width = width;
    }

    public void setHeight(int height) {
        this.height = height;
    }

    public int calculateArea() {
        return width * height;
    }
}
```

**python**

```python
class Rectangle:
    def __init__(self, width, height):
        self.width = width
        self.height = height

    def set_width(self, width):
        self.width = width

    def set_height(self, height):
        self.height = height

    def calculate_area(self):
        return self.width * self.height


if __name__ == "__main__":
    rect = Rectangle(2, 3)
    print(rect.calculate_area())
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Rectangle rect = new Rectangle(2, 3);
        System.out.println(rect.calculateArea());
    }
}

class Rectangle {
    protected int width;
    protected int height;

    public Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }

    public void setWidth(int width) {
        this.width = width;
    }

    public void setHeight(int height) {
        this.height = height;
    }

    public int calculateArea() {
        return width * height;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Rectangle {
protected:
    int width;
    int height;
public:
    Rectangle(int width, int height) : width(width), height(height) {}

    virtual void setWidth(int width) { this->width = width; }
    virtual void setHeight(int height) { this->height = height; }
    virtual int calculateArea() { return width * height; }
};

int main() {
    Rectangle rect(2, 3);
    cout << rect.calculateArea() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Rectangle rect = new Rectangle(2, 3);
        Console.WriteLine(rect.CalculateArea());
    }
}

class Rectangle
{
    protected int width;
    protected int height;

    public Rectangle(int width, int height)
    {
        this.width = width;
        this.height = height;
    }

    public virtual void SetWidth(int width)
    {
        this.width = width;
    }

    public virtual void SetHeight(int height)
    {
        this.height = height;
    }

    public int CalculateArea()
    {
        return width * height;
    }
}
```

**go**

```go
package main

import "fmt"

type Rectangle struct {
	width  int
	height int
}

func NewRectangle(width, height int) *Rectangle {
	return &Rectangle{width: width, height: height}
}

func (r *Rectangle) SetWidth(width int) {
	r.width = width
}

func (r *Rectangle) SetHeight(height int) {
	r.height = height
}

func (r *Rectangle) CalculateArea() int {
	return r.width * r.height
}

func main() {
	rect := NewRectangle(2, 3)
	fmt.Println(rect.CalculateArea())
}

```

Now a new requirement arrives: *"We need to support squares too."*

You think: a `Square` is mathematically a special kind of `Rectangle` both sides are always equal. Inheritance feels natural. You extend `Rectangle` and override the setters to keep both sides in sync.

**javascript**

```javascript
class Square extends Rectangle {
    public Square(int side) {
        super(side, side);
    }

    @Override
    public void setWidth(int width) {
        this.width = width;
        this.height = width; // Keep both sides equal
    }

    @Override
    public void setHeight(int height) {
        this.width = height;
        this.height = height; // Keep both sides equal
    }
}
```

**python**

```python
class Rectangle:
    def __init__(self, width, height):
        self.width = width
        self.height = height

    def set_width(self, width):
        self.width = width

    def set_height(self, height):
        self.height = height

    def calculate_area(self):
        return self.width * self.height


class Square(Rectangle):
    def __init__(self, side):
        super().__init__(side, side)

    def set_width(self, width):
        self.width = width
        self.height = width  # Keep both sides equal

    def set_height(self, height):
        self.width = height
        self.height = height  # Keep both sides equal


if __name__ == "__main__":
    square = Square(4)
    square.set_width(6)
    print(square.calculate_area())
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Square square = new Square(4);
        square.setWidth(6);
        System.out.println(square.calculateArea());
    }
}

class Rectangle {
    protected int width;
    protected int height;

    public Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }

    public void setWidth(int width) {
        this.width = width;
    }

    public void setHeight(int height) {
        this.height = height;
    }

    public int calculateArea() {
        return width * height;
    }
}

class Square extends Rectangle {
    public Square(int side) {
        super(side, side);
    }

    @Override
    public void setWidth(int width) {
        this.width = width;
        this.height = width; // Keep both sides equal
    }

    @Override
    public void setHeight(int height) {
        this.width = height;
        this.height = height; // Keep both sides equal
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Rectangle {
protected:
    int width;
    int height;
public:
    Rectangle(int width, int height) : width(width), height(height) {}

    virtual void setWidth(int width) { this->width = width; }
    virtual void setHeight(int height) { this->height = height; }
    virtual int calculateArea() { return width * height; }
};

class Square : public Rectangle {
public:
    Square(int side) : Rectangle(side, side) {}

    void setWidth(int width) override {
        this->width = width;
        this->height = width; // Keep both sides equal
    }

    void setHeight(int height) override {
        this->width = height;
        this->height = height; // Keep both sides equal
    }
};

int main() {
    Square square(4);
    square.setWidth(6);
    cout << square.calculateArea() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Square square = new Square(4);
        square.SetWidth(6);
        Console.WriteLine(square.CalculateArea());
    }
}

class Rectangle
{
    protected int width;
    protected int height;

    public Rectangle(int width, int height)
    {
        this.width = width;
        this.height = height;
    }

    public virtual void SetWidth(int width)
    {
        this.width = width;
    }

    public virtual void SetHeight(int height)
    {
        this.height = height;
    }

    public int CalculateArea()
    {
        return width * height;
    }
}

class Square : Rectangle
{
    public Square(int side) : base(side, side)
    {
    }

    public override void SetWidth(int width)
    {
        this.width = width;
        this.height = width; // Keep both sides equal
    }

    public override void SetHeight(int height)
    {
        this.width = height;
        this.height = height; // Keep both sides equal
    }
}
```

**go**

```go
package main

import "fmt"

type Rectangle struct {
	width  int
	height int
}

func NewRectangle(width, height int) *Rectangle {
	return &Rectangle{width: width, height: height}
}

func (r *Rectangle) SetWidth(width int) {
	r.width = width
}

func (r *Rectangle) SetHeight(height int) {
	r.height = height
}

func (r *Rectangle) CalculateArea() int {
	return r.width * r.height
}

type Square struct {
	Rectangle
}

func NewSquare(side int) *Square {
	return &Square{Rectangle{width: side, height: side}}
}

func (s *Square) SetWidth(width int) {
	s.width = width
	s.height = width // Keep both sides equal
}

func (s *Square) SetHeight(height int) {
	s.width = height
	s.height = height // Keep both sides equal
}

func main() {
	square := NewSquare(4)
	square.SetWidth(6)
	fmt.Println(square.CalculateArea())
}

```

Looks reasonable, right?

**But Then Reality Hits…**

A `AreaCalculator` class takes any `Rectangle` and computes its expected area after resizing.

**javascript**

```javascript
class AreaCalculator {
    public void resizeAndCalculate(Rectangle rect) {
        rect.setWidth(5);
        rect.setHeight(10);

        int expectedArea = 50; // 5 x 10 = 50
        int actualArea = rect.calculateArea();

        System.out.println("Expected Area: " + expectedArea);
        System.out.println("Actual Area:   " + actualArea);

        if (actualArea == expectedArea) {
            System.out.println("Area check passed.");
        } else {
            System.out.println("Area check FAILED.");
        }
    }

    
}
```

**python**

```python
class Rectangle:
    def __init__(self, width, height):
        self.width = width
        self.height = height

    def set_width(self, width):
        self.width = width

    def set_height(self, height):
        self.height = height

    def calculate_area(self):
        return self.width * self.height


class AreaCalculator:
    def resize_and_calculate(self, rect):
        rect.set_width(5)
        rect.set_height(10)

        expected_area = 50  # 5 x 10 = 50
        actual_area = rect.calculate_area()

        print(f"Expected Area: {expected_area}")
        print(f"Actual Area:   {actual_area}")

        if actual_area == expected_area:
            print("Area check passed.")
        else:
            print("Area check FAILED.")


if __name__ == "__main__":
    AreaCalculator().resize_and_calculate(Rectangle(2, 3))
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        new AreaCalculator().resizeAndCalculate(new Rectangle(2, 3));
    }
}

class Rectangle {
    protected int width;
    protected int height;

    public Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }

    public void setWidth(int width) {
        this.width = width;
    }

    public void setHeight(int height) {
        this.height = height;
    }

    public int calculateArea() {
        return width * height;
    }
}

class AreaCalculator {
    public void resizeAndCalculate(Rectangle rect) {
        rect.setWidth(5);
        rect.setHeight(10);

        int expectedArea = 50; // 5 x 10 = 50
        int actualArea = rect.calculateArea();

        System.out.println("Expected Area: " + expectedArea);
        System.out.println("Actual Area:   " + actualArea);

        if (actualArea == expectedArea) {
            System.out.println("Area check passed.");
        } else {
            System.out.println("Area check FAILED.");
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Rectangle {
protected:
    int width;
    int height;
public:
    Rectangle(int width, int height) : width(width), height(height) {}

    virtual void setWidth(int width) { this->width = width; }
    virtual void setHeight(int height) { this->height = height; }
    virtual int calculateArea() { return width * height; }
};

class AreaCalculator {
public:
    void resizeAndCalculate(Rectangle& rect) {
        rect.setWidth(5);
        rect.setHeight(10);

        int expectedArea = 50; // 5 x 10 = 50
        int actualArea = rect.calculateArea();

        cout << "Expected Area: " << expectedArea << endl;
        cout << "Actual Area:   " << actualArea << endl;

        if (actualArea == expectedArea) {
            cout << "Area check passed." << endl;
        } else {
            cout << "Area check FAILED." << endl;
        }
    }
};

int main() {
    Rectangle rect(2, 3);
    AreaCalculator().resizeAndCalculate(rect);
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        new AreaCalculator().ResizeAndCalculate(new Rectangle(2, 3));
    }
}

class Rectangle
{
    protected int width;
    protected int height;

    public Rectangle(int width, int height)
    {
        this.width = width;
        this.height = height;
    }

    public virtual void SetWidth(int width)
    {
        this.width = width;
    }

    public virtual void SetHeight(int height)
    {
        this.height = height;
    }

    public int CalculateArea()
    {
        return width * height;
    }
}

class AreaCalculator
{
    public void ResizeAndCalculate(Rectangle rect)
    {
        rect.SetWidth(5);
        rect.SetHeight(10);

        int expectedArea = 50; // 5 x 10 = 50
        int actualArea = rect.CalculateArea();

        Console.WriteLine("Expected Area: " + expectedArea);
        Console.WriteLine("Actual Area:   " + actualArea);

        if (actualArea == expectedArea)
        {
            Console.WriteLine("Area check passed.");
        }
        else
        {
            Console.WriteLine("Area check FAILED.");
        }
    }
}
```

**go**

```go
package main

import "fmt"

type Rectangle struct {
	width  int
	height int
}

func NewRectangle(width, height int) *Rectangle {
	return &Rectangle{width: width, height: height}
}

func (r *Rectangle) SetWidth(width int) {
	r.width = width
}

func (r *Rectangle) SetHeight(height int) {
	r.height = height
}

func (r *Rectangle) CalculateArea() int {
	return r.width * r.height
}

type AreaCalculator struct{}

func (a AreaCalculator) ResizeAndCalculate(rect *Rectangle) {
	rect.SetWidth(5)
	rect.SetHeight(10)

	expectedArea := 50 // 5 x 10 = 50
	actualArea := rect.CalculateArea()

	fmt.Println("Expected Area:", expectedArea)
	fmt.Println("Actual Area:  ", actualArea)

	if actualArea == expectedArea {
		fmt.Println("Area check passed.")
	} else {
		fmt.Println("Area check FAILED.")
	}
}

func main() {
	AreaCalculator{}.ResizeAndCalculate(NewRectangle(2, 3))
}

```

Execute

**javascript**

```javascript
class AreaCalculator {

    public static void main(String[] args) {
        Rectangle rectangle = new Rectangle(2, 3);
        Square square = new Square(4);

        AreaCalculator calculator = new AreaCalculator();

        System.out.println("--- Processing Rectangle ---");
        calculator.resizeAndCalculate(rectangle);

        System.out.println("\n--- Processing Square ---");
        calculator.resizeAndCalculate(square);
    }
}
```

**python**

```python
class Rectangle:
    def __init__(self, width, height):
        self.width = width
        self.height = height

    def set_width(self, width):
        self.width = width

    def set_height(self, height):
        self.height = height

    def calculate_area(self):
        return self.width * self.height


class Square(Rectangle):
    def __init__(self, side):
        super().__init__(side, side)

    def set_width(self, width):
        self.width = width
        self.height = width

    def set_height(self, height):
        self.width = height
        self.height = height


class AreaCalculator:
    def resize_and_calculate(self, rect):
        rect.set_width(5)
        rect.set_height(10)

        expected_area = 50
        actual_area = rect.calculate_area()

        print(f"Expected Area: {expected_area}")
        print(f"Actual Area:   {actual_area}")

        if actual_area == expected_area:
            print("Area check passed.")
        else:
            print("Area check FAILED.")


if __name__ == "__main__":
    rectangle = Rectangle(2, 3)
    square = Square(4)

    calculator = AreaCalculator()

    print("--- Processing Rectangle ---")
    calculator.resize_and_calculate(rectangle)

    print("\n--- Processing Square ---")
    calculator.resize_and_calculate(square)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Rectangle rectangle = new Rectangle(2, 3);
        Square square = new Square(4);

        AreaCalculator calculator = new AreaCalculator();

        System.out.println("--- Processing Rectangle ---");
        calculator.resizeAndCalculate(rectangle);

        System.out.println("\n--- Processing Square ---");
        calculator.resizeAndCalculate(square);
    }
}

class Rectangle {
    protected int width;
    protected int height;

    public Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }

    public void setWidth(int width) {
        this.width = width;
    }

    public void setHeight(int height) {
        this.height = height;
    }

    public int calculateArea() {
        return width * height;
    }
}

class Square extends Rectangle {
    public Square(int side) {
        super(side, side);
    }

    @Override
    public void setWidth(int width) {
        this.width = width;
        this.height = width;
    }

    @Override
    public void setHeight(int height) {
        this.width = height;
        this.height = height;
    }
}

class AreaCalculator {
    public void resizeAndCalculate(Rectangle rect) {
        rect.setWidth(5);
        rect.setHeight(10);

        int expectedArea = 50;
        int actualArea = rect.calculateArea();

        System.out.println("Expected Area: " + expectedArea);
        System.out.println("Actual Area:   " + actualArea);

        if (actualArea == expectedArea) {
            System.out.println("Area check passed.");
        } else {
            System.out.println("Area check FAILED.");
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Rectangle {
protected:
    int width;
    int height;
public:
    Rectangle(int width, int height) : width(width), height(height) {}

    virtual void setWidth(int width) { this->width = width; }
    virtual void setHeight(int height) { this->height = height; }
    virtual int calculateArea() { return width * height; }
    virtual ~Rectangle() = default;
};

class Square : public Rectangle {
public:
    Square(int side) : Rectangle(side, side) {}

    void setWidth(int width) override {
        this->width = width;
        this->height = width;
    }

    void setHeight(int height) override {
        this->width = height;
        this->height = height;
    }
};

class AreaCalculator {
public:
    void resizeAndCalculate(Rectangle& rect) {
        rect.setWidth(5);
        rect.setHeight(10);

        int expectedArea = 50;
        int actualArea = rect.calculateArea();

        cout << "Expected Area: " << expectedArea << endl;
        cout << "Actual Area:   " << actualArea << endl;

        if (actualArea == expectedArea) {
            cout << "Area check passed." << endl;
        } else {
            cout << "Area check FAILED." << endl;
        }
    }
};

int main() {
    Rectangle rectangle(2, 3);
    Square square(4);

    AreaCalculator calculator;

    cout << "--- Processing Rectangle ---" << endl;
    calculator.resizeAndCalculate(rectangle);

    cout << "\n--- Processing Square ---" << endl;
    calculator.resizeAndCalculate(square);
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Rectangle rectangle = new Rectangle(2, 3);
        Square square = new Square(4);

        AreaCalculator calculator = new AreaCalculator();

        Console.WriteLine("--- Processing Rectangle ---");
        calculator.ResizeAndCalculate(rectangle);

        Console.WriteLine("\n--- Processing Square ---");
        calculator.ResizeAndCalculate(square);
    }
}

class Rectangle
{
    protected int width;
    protected int height;

    public Rectangle(int width, int height)
    {
        this.width = width;
        this.height = height;
    }

    public virtual void SetWidth(int width)
    {
        this.width = width;
    }

    public virtual void SetHeight(int height)
    {
        this.height = height;
    }

    public int CalculateArea()
    {
        return width * height;
    }
}

class Square : Rectangle
{
    public Square(int side) : base(side, side)
    {
    }

    public override void SetWidth(int width)
    {
        this.width = width;
        this.height = width;
    }

    public override void SetHeight(int height)
    {
        this.width = height;
        this.height = height;
    }
}

class AreaCalculator
{
    public void ResizeAndCalculate(Rectangle rect)
    {
        rect.SetWidth(5);
        rect.SetHeight(10);

        int expectedArea = 50;
        int actualArea = rect.CalculateArea();

        Console.WriteLine("Expected Area: " + expectedArea);
        Console.WriteLine("Actual Area:   " + actualArea);

        if (actualArea == expectedArea)
        {
            Console.WriteLine("Area check passed.");
        }
        else
        {
            Console.WriteLine("Area check FAILED.");
        }
    }
}
```

**go**

```go
package main

import "fmt"

type RectangleShape interface {
	SetWidth(width int)
	SetHeight(height int)
	CalculateArea() int
}

type Rectangle struct {
	width  int
	height int
}

func NewRectangle(width, height int) *Rectangle {
	return &Rectangle{width: width, height: height}
}

func (r *Rectangle) SetWidth(width int) {
	r.width = width
}

func (r *Rectangle) SetHeight(height int) {
	r.height = height
}

func (r *Rectangle) CalculateArea() int {
	return r.width * r.height
}

type Square struct {
	Rectangle
}

func NewSquare(side int) *Square {
	return &Square{Rectangle{width: side, height: side}}
}

func (s *Square) SetWidth(width int) {
	s.width = width
	s.height = width
}

func (s *Square) SetHeight(height int) {
	s.width = height
	s.height = height
}

type AreaCalculator struct{}

func (a AreaCalculator) ResizeAndCalculate(rect RectangleShape) {
	rect.SetWidth(5)
	rect.SetHeight(10)

	expectedArea := 50
	actualArea := rect.CalculateArea()

	fmt.Println("Expected Area:", expectedArea)
	fmt.Println("Actual Area:  ", actualArea)

	if actualArea == expectedArea {
		fmt.Println("Area check passed.")
	} else {
		fmt.Println("Area check FAILED.")
	}
}

func main() {
	rectangle := NewRectangle(2, 3)
	square := NewSquare(4)

	calculator := AreaCalculator{}

	fmt.Println("--- Processing Rectangle ---")
	calculator.ResizeAndCalculate(rectangle)

	fmt.Println("\n--- Processing Square ---")
	calculator.ResizeAndCalculate(square)
}

```

Output:

**java**

```java
--- Processing Rectangle ---
Expected Area: 50
Actual Area:   50
Area check passed.

--- Processing Square ---
Expected Area: 50
Actual Area:   100
Area check FAILED.

```

The`AreaCalculator`expected any`Rectangle`to behave predictably when its width and height were modified independently.

However, when a`Square`was passed instead, that assumption no longer held `true`. Because a square ties width and height together, the independent updates behaved differently than expected, leading to an incorrect result.

No exception was thrown and no warning was raised the system simply returned wrong data without any indication that something had gone wrong.

#### What Went Wrong?

- This is a textbook violation of the Liskov Substitution Principle (LSP).
- The subtype (`Square`) cannot be substituted for its base type (`Rectangle`) without altering the program’s outcome.
- `Rectangle` makes an implicit behavioral promise: width and height can be changed independently.
- `Square` silently breaks this promise because changing one dimension automatically changes the other.
- Client code that relies on the base class contract receives incorrect results without any indication of failure.
- No exception was thrown.
- No error message appeared.
- The system continued running but produced incorrect data.
- If a subclass changes the fundamental behavior guaranteed by its parent even without throwing exceptions it violates LSP.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245771707-788819b2.png

`Square`inherits`setWidth`and`setHeight`from`Rectangle`but changes both dimensions simultaneously  silently breaking the contract that width and height can be set independently.

---

## 2. Introducing the Liskov Substitution Principle (LSP)

> "If S is a subtype of T, objects of type T may be replaced with objects of type S without altering any desirable properties of the program."

In plain English: anywhere your code expects a `Rectangle`, you should be able to pass a `Square` and everything should still work correctly. Same behavior. Same guarantees. Zero surprises.

Subtypes don't just inherit code. They inherit **contracts.** And those contracts must be honored not weakened, not silently changed, not quietly ignored.

## 3. Why Does LSP Matter?

**1. Predictable Behavior**

When LSP is respected, substituting a subtype never produces unexpected results. Client code makes assumptions about the base type and those assumptions hold no matter which subtype shows up.

**2. Fewer Hidden Bugs**

LSP violations don't always throw exceptions. Sometimes they just silently return wrong values like our `Square` producing an area of 100 when 50 was expected. These are the hardest bugs to find because nothing looks broken on the surface.

**3. No Leaking Abstractions**

The moment your client code starts writing `if (shape instanceof Square)` to handle subtypes differently, polymorphism has failed. Client code should never need to know which subtype it's dealing with. If it does, your hierarchy is broken.

**4. Safer to Extend**

A hierarchy that respects LSP can grow freely. New subtypes can be added without touching existing client code because every subtype already plays by the same rules.

**5. Trustworthy Tests**

Tests written against the base type should pass for every subtype. If a test breaks when you swap `Rectangle` for `Square`, that's not a test problem that's an LSP violation in disguise.

---

## 4. Implementing LSP

Let's fix our broken shape hierarchy so that every subtype can be used safely and predictably.

The root problem was that `Rectangle` assumed width and height are always independent but `Square` silently broke that assumption. To fix this, we need to:

- Stop forcing `Square` into a `Rectangle` hierarchy it doesn't truly fit
- Model shapes through behavior contracts, not inheritance assumptions

##### Step 1: Define Behavior Interfaces

Instead of one base class with assumptions baked in, let's define capabilities explicitly:

**javascript**

```javascript
interface Shape {
    int calculateArea();
    String describe();
}

interface Resizable extends Shape {
    void setWidth(int width);
    void setHeight(int height);
}
```

**python**

```python
from abc import ABC, abstractmethod


class Shape(ABC):
    @abstractmethod
    def calculate_area(self):
        pass

    @abstractmethod
    def describe(self):
        pass


class Resizable(Shape):
    @abstractmethod
    def set_width(self, width):
        pass

    @abstractmethod
    def set_height(self, height):
        pass


class Rectangle(Resizable):
    def __init__(self, width, height):
        self.width = width
        self.height = height

    def set_width(self, width):
        self.width = width

    def set_height(self, height):
        self.height = height

    def calculate_area(self):
        return self.width * self.height

    def describe(self):
        return f"Rectangle [{self.width}x{self.height}]"


if __name__ == "__main__":
    shape = Rectangle(2, 3)
    print(shape.describe())
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Resizable shape = new Rectangle(2, 3);
        System.out.println(shape.describe());
    }
}

interface Shape {
    int calculateArea();
    String describe();
}

interface Resizable extends Shape {
    void setWidth(int width);
    void setHeight(int height);
}

class Rectangle implements Resizable {
    private int width;
    private int height;

    public Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }

    public void setWidth(int width) { this.width = width; }
    public void setHeight(int height) { this.height = height; }
    public int calculateArea() { return width * height; }
    public String describe() { return "Rectangle [" + width + "x" + height + "]"; }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Shape {
public:
    virtual int calculateArea() = 0;
    virtual string describe() = 0;
    virtual ~Shape() = default;
};

class Resizable : public Shape {
public:
    virtual void setWidth(int width) = 0;
    virtual void setHeight(int height) = 0;
};

class Rectangle : public Resizable {
    int width;
    int height;
public:
    Rectangle(int width, int height) : width(width), height(height) {}

    void setWidth(int width) override { this->width = width; }
    void setHeight(int height) override { this->height = height; }
    int calculateArea() override { return width * height; }
    string describe() override { return "Rectangle [" + to_string(width) + "x" + to_string(height) + "]"; }
};

int main() {
    Rectangle shape(2, 3);
    cout << shape.describe() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Resizable shape = new Rectangle(2, 3);
        Console.WriteLine(shape.Describe());
    }
}

interface Shape
{
    int CalculateArea();
    string Describe();
}

interface Resizable : Shape
{
    void SetWidth(int width);
    void SetHeight(int height);
}

class Rectangle : Resizable
{
    private int width;
    private int height;

    public Rectangle(int width, int height)
    {
        this.width = width;
        this.height = height;
    }

    public void SetWidth(int width) { this.width = width; }
    public void SetHeight(int height) { this.height = height; }
    public int CalculateArea() { return width * height; }
    public string Describe() { return "Rectangle [" + width + "x" + height + "]"; }
}
```

**go**

```go
package main

import "fmt"

type Shape interface {
	CalculateArea() int
	Describe() string
}

type Resizable interface {
	Shape
	SetWidth(width int)
	SetHeight(height int)
}

type Rectangle struct {
	width  int
	height int
}

func NewRectangle(width, height int) *Rectangle {
	return &Rectangle{width: width, height: height}
}

func (r *Rectangle) SetWidth(width int)   { r.width = width }
func (r *Rectangle) SetHeight(height int) { r.height = height }
func (r *Rectangle) CalculateArea() int   { return r.width * r.height }
func (r *Rectangle) Describe() string {
	return fmt.Sprintf("Rectangle [%dx%d]", r.width, r.height)
}

func main() {
	var shape Resizable = NewRectangle(2, 3)
	fmt.Println(shape.Describe())
}

```

`Shape`represents any shape that can report its area and describe itself.`Resizable`extends`Shape`, adding independent width and height control. Not every`Shape`is`Resizable` and that's exactly the point. We no longer make promises we can't keep.

#### Step 2: Implement Rectangle and Square Separately

Each shape now implements only what it can genuinely honor.

**Rectangle**

**

**javascript**

```javascript
class Rectangle implements Resizable {
    private int width;
    private int height;

    public Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }

    @Override
    public void setWidth(int width) {
        this.width = width;
    }

    @Override
    public void setHeight(int height) {
        this.height = height;
    }

    @Override
    public int calculateArea() {
        return width * height;
    }

    @Override
    public String describe() {
        return "Rectangle [" + width + "x" + height + "]";
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Shape(ABC):
    @abstractmethod
    def calculate_area(self):
        pass

    @abstractmethod
    def describe(self):
        pass


class Resizable(Shape):
    @abstractmethod
    def set_width(self, width):
        pass

    @abstractmethod
    def set_height(self, height):
        pass


class Rectangle(Resizable):
    def __init__(self, width, height):
        self.width = width
        self.height = height

    def set_width(self, width):
        self.width = width

    def set_height(self, height):
        self.height = height

    def calculate_area(self):
        return self.width * self.height

    def describe(self):
        return f"Rectangle [{self.width}x{self.height}]"


if __name__ == "__main__":
    rect = Rectangle(4, 5)
    print(rect.describe())
    print(rect.calculate_area())
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Rectangle rect = new Rectangle(4, 5);
        System.out.println(rect.describe());
        System.out.println(rect.calculateArea());
    }
}

interface Shape {
    int calculateArea();
    String describe();
}

interface Resizable extends Shape {
    void setWidth(int width);
    void setHeight(int height);
}

class Rectangle implements Resizable {
    private int width;
    private int height;

    public Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }

    @Override
    public void setWidth(int width) {
        this.width = width;
    }

    @Override
    public void setHeight(int height) {
        this.height = height;
    }

    @Override
    public int calculateArea() {
        return width * height;
    }

    @Override
    public String describe() {
        return "Rectangle [" + width + "x" + height + "]";
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Shape {
public:
    virtual int calculateArea() = 0;
    virtual string describe() = 0;
    virtual ~Shape() = default;
};

class Resizable : public Shape {
public:
    virtual void setWidth(int width) = 0;
    virtual void setHeight(int height) = 0;
};

class Rectangle : public Resizable {
    int width;
    int height;
public:
    Rectangle(int width, int height) : width(width), height(height) {}

    void setWidth(int width) override { this->width = width; }
    void setHeight(int height) override { this->height = height; }
    int calculateArea() override { return width * height; }
    string describe() override { return "Rectangle [" + to_string(width) + "x" + to_string(height) + "]"; }
};

int main() {
    Rectangle rect(4, 5);
    cout << rect.describe() << endl;
    cout << rect.calculateArea() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Rectangle rect = new Rectangle(4, 5);
        Console.WriteLine(rect.Describe());
        Console.WriteLine(rect.CalculateArea());
    }
}

interface Shape
{
    int CalculateArea();
    string Describe();
}

interface Resizable : Shape
{
    void SetWidth(int width);
    void SetHeight(int height);
}

class Rectangle : Resizable
{
    private int width;
    private int height;

    public Rectangle(int width, int height)
    {
        this.width = width;
        this.height = height;
    }

    public void SetWidth(int width)
    {
        this.width = width;
    }

    public void SetHeight(int height)
    {
        this.height = height;
    }

    public int CalculateArea()
    {
        return width * height;
    }

    public string Describe()
    {
        return "Rectangle [" + width + "x" + height + "]";
    }
}
```

**go**

```go
package main

import "fmt"

type Shape interface {
	CalculateArea() int
	Describe() string
}

type Resizable interface {
	Shape
	SetWidth(width int)
	SetHeight(height int)
}

type Rectangle struct {
	width  int
	height int
}

func NewRectangle(width, height int) *Rectangle {
	return &Rectangle{width: width, height: height}
}

func (r *Rectangle) SetWidth(width int)   { r.width = width }
func (r *Rectangle) SetHeight(height int) { r.height = height }
func (r *Rectangle) CalculateArea() int   { return r.width * r.height }
func (r *Rectangle) Describe() string {
	return fmt.Sprintf("Rectangle [%dx%d]", r.width, r.height)
}

func main() {
	rect := NewRectangle(4, 5)
	fmt.Println(rect.Describe())
	fmt.Println(rect.CalculateArea())
}

```

Square**

**

**javascript**

```javascript
class Square implements Shape {
    private int side;

    public Square(int side) {
        this.side = side;
    }

    public void setSide(int side) {
        this.side = side;
    }

    @Override
    public int calculateArea() {
        return side * side;
    }

    @Override
    public String describe() {
        return "Square [" + side + "x" + side + "]";
    }
}

```

**python**

```python
from abc import ABC, abstractmethod


class Shape(ABC):
    @abstractmethod
    def calculate_area(self):
        pass

    @abstractmethod
    def describe(self):
        pass


class Square(Shape):
    def __init__(self, side):
        self.side = side

    def set_side(self, side):
        self.side = side

    def calculate_area(self):
        return self.side * self.side

    def describe(self):
        return f"Square [{self.side}x{self.side}]"


if __name__ == "__main__":
    square = Square(4)
    print(square.describe())
    print(square.calculate_area())
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Square square = new Square(4);
        System.out.println(square.describe());
        System.out.println(square.calculateArea());
    }
}

interface Shape {
    int calculateArea();
    String describe();
}

class Square implements Shape {
    private int side;

    public Square(int side) {
        this.side = side;
    }

    public void setSide(int side) {
        this.side = side;
    }

    @Override
    public int calculateArea() {
        return side * side;
    }

    @Override
    public String describe() {
        return "Square [" + side + "x" + side + "]";
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Shape {
public:
    virtual int calculateArea() = 0;
    virtual string describe() = 0;
    virtual ~Shape() = default;
};

class Square : public Shape {
    int side;
public:
    Square(int side) : side(side) {}

    void setSide(int side) { this->side = side; }
    int calculateArea() override { return side * side; }
    string describe() override { return "Square [" + to_string(side) + "x" + to_string(side) + "]"; }
};

int main() {
    Square square(4);
    cout << square.describe() << endl;
    cout << square.calculateArea() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Square square = new Square(4);
        Console.WriteLine(square.Describe());
        Console.WriteLine(square.CalculateArea());
    }
}

interface Shape
{
    int CalculateArea();
    string Describe();
}

class Square : Shape
{
    private int side;

    public Square(int side)
    {
        this.side = side;
    }

    public void SetSide(int side)
    {
        this.side = side;
    }

    public int CalculateArea()
    {
        return side * side;
    }

    public string Describe()
    {
        return "Square [" + side + "x" + side + "]";
    }
}
```

**go**

```go
package main

import "fmt"

type Shape interface {
	CalculateArea() int
	Describe() string
}

type Square struct {
	side int
}

func NewSquare(side int) *Square {
	return &Square{side: side}
}

func (s *Square) SetSide(side int) {
	s.side = side
}

func (s *Square) CalculateArea() int {
	return s.side * s.side
}

func (s *Square) Describe() string {
	return fmt.Sprintf("Square [%dx%d]", s.side, s.side)
}

func main() {
	square := NewSquare(4)
	fmt.Println(square.Describe())
	fmt.Println(square.CalculateArea())
}

```

`Square`no longer claims to be a`Resizable`. Instead, it implements only`Shape` the abstraction it can genuinely fulfill.

Since it never promises independent width and height modification, there is no risk of misuse.

The possibility of manipulating width and height separately simply does not exist, because that behavior was never part of its contract in the first place.

`Square` and `Rectangle` are now siblings, not parent and child. Both are valid `Shape` objects. Neither breaks the other's contract.

##### Step 3: Refactor the Client Code

`AreaCalculator` now works with proper types. `calculate()` accepts any `Shape` for area reporting, and `resizeAndCalculate()` accepts only `Resizable`, guaranteeing safe independent resizing.

**javascript**

```javascript
class AreaCalculator {
    public void calculate(Shape shape) {
        System.out.println(shape.describe());
        System.out.println("Area: " + shape.calculateArea());
    }

    public void resizeAndCalculate(Resizable shape) {
        shape.setWidth(5);
        shape.setHeight(10);
        System.out.println(shape.describe());
        System.out.println("Area after resize: " + shape.calculateArea());
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Shape(ABC):
    @abstractmethod
    def calculate_area(self):
        pass

    @abstractmethod
    def describe(self):
        pass


class Resizable(Shape):
    @abstractmethod
    def set_width(self, width):
        pass

    @abstractmethod
    def set_height(self, height):
        pass


class Rectangle(Resizable):
    def __init__(self, width, height):
        self.width = width
        self.height = height

    def set_width(self, width):
        self.width = width

    def set_height(self, height):
        self.height = height

    def calculate_area(self):
        return self.width * self.height

    def describe(self):
        return f"Rectangle [{self.width}x{self.height}]"


class AreaCalculator:
    def calculate(self, shape):
        print(shape.describe())
        print(f"Area: {shape.calculate_area()}")

    def resize_and_calculate(self, shape):
        shape.set_width(5)
        shape.set_height(10)
        print(shape.describe())
        print(f"Area after resize: {shape.calculate_area()}")


if __name__ == "__main__":
    calculator = AreaCalculator()
    rect = Rectangle(2, 3)

    calculator.calculate(rect)
    calculator.resize_and_calculate(rect)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        AreaCalculator calculator = new AreaCalculator();
        Rectangle rect = new Rectangle(2, 3);

        calculator.calculate(rect);
        calculator.resizeAndCalculate(rect);
    }
}

interface Shape {
    int calculateArea();
    String describe();
}

interface Resizable extends Shape {
    void setWidth(int width);
    void setHeight(int height);
}

class Rectangle implements Resizable {
    private int width;
    private int height;

    public Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }

    public void setWidth(int width) { this.width = width; }
    public void setHeight(int height) { this.height = height; }
    public int calculateArea() { return width * height; }
    public String describe() { return "Rectangle [" + width + "x" + height + "]"; }
}

class AreaCalculator {
    public void calculate(Shape shape) {
        System.out.println(shape.describe());
        System.out.println("Area: " + shape.calculateArea());
    }

    public void resizeAndCalculate(Resizable shape) {
        shape.setWidth(5);
        shape.setHeight(10);
        System.out.println(shape.describe());
        System.out.println("Area after resize: " + shape.calculateArea());
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Shape {
public:
    virtual int calculateArea() = 0;
    virtual string describe() = 0;
    virtual ~Shape() = default;
};

class Resizable : public Shape {
public:
    virtual void setWidth(int width) = 0;
    virtual void setHeight(int height) = 0;
};

class Rectangle : public Resizable {
    int width;
    int height;
public:
    Rectangle(int width, int height) : width(width), height(height) {}

    void setWidth(int width) override { this->width = width; }
    void setHeight(int height) override { this->height = height; }
    int calculateArea() override { return width * height; }
    string describe() override { return "Rectangle [" + to_string(width) + "x" + to_string(height) + "]"; }
};

class AreaCalculator {
public:
    void calculate(Shape& shape) {
        cout << shape.describe() << endl;
        cout << "Area: " << shape.calculateArea() << endl;
    }

    void resizeAndCalculate(Resizable& shape) {
        shape.setWidth(5);
        shape.setHeight(10);
        cout << shape.describe() << endl;
        cout << "Area after resize: " << shape.calculateArea() << endl;
    }
};

int main() {
    AreaCalculator calculator;
    Rectangle rect(2, 3);

    calculator.calculate(rect);
    calculator.resizeAndCalculate(rect);
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        AreaCalculator calculator = new AreaCalculator();
        Rectangle rect = new Rectangle(2, 3);

        calculator.Calculate(rect);
        calculator.ResizeAndCalculate(rect);
    }
}

interface Shape
{
    int CalculateArea();
    string Describe();
}

interface Resizable : Shape
{
    void SetWidth(int width);
    void SetHeight(int height);
}

class Rectangle : Resizable
{
    private int width;
    private int height;

    public Rectangle(int width, int height)
    {
        this.width = width;
        this.height = height;
    }

    public void SetWidth(int width) { this.width = width; }
    public void SetHeight(int height) { this.height = height; }
    public int CalculateArea() { return width * height; }
    public string Describe() { return "Rectangle [" + width + "x" + height + "]"; }
}

class AreaCalculator
{
    public void Calculate(Shape shape)
    {
        Console.WriteLine(shape.Describe());
        Console.WriteLine("Area: " + shape.CalculateArea());
    }

    public void ResizeAndCalculate(Resizable shape)
    {
        shape.SetWidth(5);
        shape.SetHeight(10);
        Console.WriteLine(shape.Describe());
        Console.WriteLine("Area after resize: " + shape.CalculateArea());
    }
}
```

**go**

```go
package main

import "fmt"

type Shape interface {
	CalculateArea() int
	Describe() string
}

type Resizable interface {
	Shape
	SetWidth(width int)
	SetHeight(height int)
}

type Rectangle struct {
	width  int
	height int
}

func NewRectangle(width, height int) *Rectangle {
	return &Rectangle{width: width, height: height}
}

func (r *Rectangle) SetWidth(width int)   { r.width = width }
func (r *Rectangle) SetHeight(height int) { r.height = height }
func (r *Rectangle) CalculateArea() int   { return r.width * r.height }
func (r *Rectangle) Describe() string {
	return fmt.Sprintf("Rectangle [%dx%d]", r.width, r.height)
}

type AreaCalculator struct{}

func (a AreaCalculator) Calculate(shape Shape) {
	fmt.Println(shape.Describe())
	fmt.Println("Area:", shape.CalculateArea())
}

func (a AreaCalculator) ResizeAndCalculate(shape Resizable) {
	shape.SetWidth(5)
	shape.SetHeight(10)
	fmt.Println(shape.Describe())
	fmt.Println("Area after resize:", shape.CalculateArea())
}

func main() {
	calculator := AreaCalculator{}
	rect := NewRectangle(2, 3)

	calculator.Calculate(rect)
	calculator.ResizeAndCalculate(rect)
}

```

No`instanceof`checks. No runtime exceptions. No silent wrong values. The type system itself enforces correctness.

**javascript**

```javascript
class Main {
    public static void main(String[] args) {
        Rectangle rectangle = new Rectangle(2, 3);
        Square square = new Square(4);

        AreaCalculator calculator = new AreaCalculator();

        System.out.println("--- Resizing Rectangle ---");
        calculator.resizeAndCalculate(rectangle); // Works perfectly

        System.out.println("\n--- Calculating Square Area ---");
        calculator.calculate(square); // Works perfectly

        // calculator.resizeAndCalculate(square);
        // Won't compile! Square doesn't implement Resizable.
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Shape(ABC):
    @abstractmethod
    def calculate_area(self):
        pass

    @abstractmethod
    def describe(self):
        pass


class Resizable(Shape):
    @abstractmethod
    def set_width(self, width):
        pass

    @abstractmethod
    def set_height(self, height):
        pass


class Rectangle(Resizable):
    def __init__(self, width, height):
        self.width = width
        self.height = height

    def set_width(self, width):
        self.width = width

    def set_height(self, height):
        self.height = height

    def calculate_area(self):
        return self.width * self.height

    def describe(self):
        return f"Rectangle [{self.width}x{self.height}]"


class Square(Shape):
    def __init__(self, side):
        self.side = side

    def calculate_area(self):
        return self.side * self.side

    def describe(self):
        return f"Square [{self.side}x{self.side}]"


class AreaCalculator:
    def calculate(self, shape):
        print(shape.describe())
        print(f"Area: {shape.calculate_area()}")

    def resize_and_calculate(self, shape):
        shape.set_width(5)
        shape.set_height(10)
        print(shape.describe())
        print(f"Area after resize: {shape.calculate_area()}")


if __name__ == "__main__":
    rectangle = Rectangle(2, 3)
    square = Square(4)

    calculator = AreaCalculator()

    print("--- Resizing Rectangle ---")
    calculator.resize_and_calculate(rectangle)  # Works perfectly

    print("\n--- Calculating Square Area ---")
    calculator.calculate(square)  # Works perfectly

    # calculator.resize_and_calculate(square)
    # Would be a type error: Square is not Resizable
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Rectangle rectangle = new Rectangle(2, 3);
        Square square = new Square(4);

        AreaCalculator calculator = new AreaCalculator();

        System.out.println("--- Resizing Rectangle ---");
        calculator.resizeAndCalculate(rectangle); // Works perfectly

        System.out.println("\n--- Calculating Square Area ---");
        calculator.calculate(square); // Works perfectly

        // calculator.resizeAndCalculate(square);
        // Won't compile! Square doesn't implement Resizable.
    }
}

interface Shape {
    int calculateArea();
    String describe();
}

interface Resizable extends Shape {
    void setWidth(int width);
    void setHeight(int height);
}

class Rectangle implements Resizable {
    private int width;
    private int height;

    public Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }

    public void setWidth(int width) { this.width = width; }
    public void setHeight(int height) { this.height = height; }
    public int calculateArea() { return width * height; }
    public String describe() { return "Rectangle [" + width + "x" + height + "]"; }
}

class Square implements Shape {
    private int side;

    public Square(int side) {
        this.side = side;
    }

    public int calculateArea() { return side * side; }
    public String describe() { return "Square [" + side + "x" + side + "]"; }
}

class AreaCalculator {
    public void calculate(Shape shape) {
        System.out.println(shape.describe());
        System.out.println("Area: " + shape.calculateArea());
    }

    public void resizeAndCalculate(Resizable shape) {
        shape.setWidth(5);
        shape.setHeight(10);
        System.out.println(shape.describe());
        System.out.println("Area after resize: " + shape.calculateArea());
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Shape {
public:
    virtual int calculateArea() = 0;
    virtual string describe() = 0;
    virtual ~Shape() = default;
};

class Resizable : public Shape {
public:
    virtual void setWidth(int width) = 0;
    virtual void setHeight(int height) = 0;
};

class Rectangle : public Resizable {
    int width;
    int height;
public:
    Rectangle(int width, int height) : width(width), height(height) {}

    void setWidth(int width) override { this->width = width; }
    void setHeight(int height) override { this->height = height; }
    int calculateArea() override { return width * height; }
    string describe() override { return "Rectangle [" + to_string(width) + "x" + to_string(height) + "]"; }
};

class Square : public Shape {
    int side;
public:
    Square(int side) : side(side) {}

    int calculateArea() override { return side * side; }
    string describe() override { return "Square [" + to_string(side) + "x" + to_string(side) + "]"; }
};

class AreaCalculator {
public:
    void calculate(Shape& shape) {
        cout << shape.describe() << endl;
        cout << "Area: " << shape.calculateArea() << endl;
    }

    void resizeAndCalculate(Resizable& shape) {
        shape.setWidth(5);
        shape.setHeight(10);
        cout << shape.describe() << endl;
        cout << "Area after resize: " << shape.calculateArea() << endl;
    }
};

int main() {
    Rectangle rectangle(2, 3);
    Square square(4);

    AreaCalculator calculator;

    cout << "--- Resizing Rectangle ---" << endl;
    calculator.resizeAndCalculate(rectangle); // Works perfectly

    cout << "\n--- Calculating Square Area ---" << endl;
    calculator.calculate(square); // Works perfectly

    // calculator.resizeAndCalculate(square);
    // Won't compile! Square is not a Resizable.
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Rectangle rectangle = new Rectangle(2, 3);
        Square square = new Square(4);

        AreaCalculator calculator = new AreaCalculator();

        Console.WriteLine("--- Resizing Rectangle ---");
        calculator.ResizeAndCalculate(rectangle); // Works perfectly

        Console.WriteLine("\n--- Calculating Square Area ---");
        calculator.Calculate(square); // Works perfectly

        // calculator.ResizeAndCalculate(square);
        // Won't compile! Square doesn't implement Resizable.
    }
}

interface Shape
{
    int CalculateArea();
    string Describe();
}

interface Resizable : Shape
{
    void SetWidth(int width);
    void SetHeight(int height);
}

class Rectangle : Resizable
{
    private int width;
    private int height;

    public Rectangle(int width, int height)
    {
        this.width = width;
        this.height = height;
    }

    public void SetWidth(int width) { this.width = width; }
    public void SetHeight(int height) { this.height = height; }
    public int CalculateArea() { return width * height; }
    public string Describe() { return "Rectangle [" + width + "x" + height + "]"; }
}

class Square : Shape
{
    private int side;

    public Square(int side)
    {
        this.side = side;
    }

    public int CalculateArea() { return side * side; }
    public string Describe() { return "Square [" + side + "x" + side + "]"; }
}

class AreaCalculator
{
    public void Calculate(Shape shape)
    {
        Console.WriteLine(shape.Describe());
        Console.WriteLine("Area: " + shape.CalculateArea());
    }

    public void ResizeAndCalculate(Resizable shape)
    {
        shape.SetWidth(5);
        shape.SetHeight(10);
        Console.WriteLine(shape.Describe());
        Console.WriteLine("Area after resize: " + shape.CalculateArea());
    }
}
```

**go**

```go
package main

import "fmt"

type Shape interface {
	CalculateArea() int
	Describe() string
}

type Resizable interface {
	Shape
	SetWidth(width int)
	SetHeight(height int)
}

type Rectangle struct {
	width  int
	height int
}

func NewRectangle(width, height int) *Rectangle {
	return &Rectangle{width: width, height: height}
}

func (r *Rectangle) SetWidth(width int)   { r.width = width }
func (r *Rectangle) SetHeight(height int) { r.height = height }
func (r *Rectangle) CalculateArea() int   { return r.width * r.height }
func (r *Rectangle) Describe() string {
	return fmt.Sprintf("Rectangle [%dx%d]", r.width, r.height)
}

type Square struct {
	side int
}

func NewSquare(side int) *Square {
	return &Square{side: side}
}

func (s *Square) CalculateArea() int { return s.side * s.side }
func (s *Square) Describe() string {
	return fmt.Sprintf("Square [%dx%d]", s.side, s.side)
}

type AreaCalculator struct{}

func (a AreaCalculator) Calculate(shape Shape) {
	fmt.Println(shape.Describe())
	fmt.Println("Area:", shape.CalculateArea())
}

func (a AreaCalculator) ResizeAndCalculate(shape Resizable) {
	shape.SetWidth(5)
	shape.SetHeight(10)
	fmt.Println(shape.Describe())
	fmt.Println("Area after resize:", shape.CalculateArea())
}

func main() {
	rectangle := NewRectangle(2, 3)
	square := NewSquare(4)

	calculator := AreaCalculator{}

	fmt.Println("--- Resizing Rectangle ---")
	calculator.ResizeAndCalculate(rectangle) // Works perfectly

	fmt.Println("\n--- Calculating Square Area ---")
	calculator.Calculate(square) // Works perfectly

	// calculator.ResizeAndCalculate(square)
	// Won't compile! Square doesn't implement Resizable.
}

```

**Output:**

**java**

```java
--- Resizing Rectangle ---
Rectangle [5x10]
Area after resize: 50

--- Calculating Square Area ---
Square [4x4]
Area: 16
```

Every number is correct. Every substitution is safe. And the compiler catches mistakes before they ever reach production.

---

## 5. Common Pitfalls While Applying LSP

**1. Trusting Real-World Relationships**

Just because two things are related in the real world doesn't mean one should extend the other in code. Base subtyping on **behavior**, not biology or common sense.

**2. Overriding Methods Just to Break Them**

****

**javascript**

```javascript
@Override
public void setHeight(int height) {
    throw new UnsupportedOperationException("Not allowed for Square.");
}
```

**python**

```python
class Rectangle:
    def __init__(self):
        self.width = 0
        self.height = 0

    def set_width(self, width):
        self.width = width

    # Anti-pattern: silently breaking the parent contract instead of honoring it
    def set_height(self, height):
        raise NotImplementedError("Not allowed for Square.")


if __name__ == "__main__":
    broken = Rectangle()
    try:
        broken.set_height(5)
    except NotImplementedError as e:
        print(f"Caught: {e}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Rectangle broken = new Rectangle();
        try {
            broken.setHeight(5);
        } catch (UnsupportedOperationException e) {
            System.out.println("Caught: " + e.getMessage());
        }
    }
}

class Rectangle {
    protected int width;
    protected int height;

    public void setWidth(int width) { this.width = width; }

    // Anti-pattern: silently breaking the parent contract instead of honoring it
    public void setHeight(int height) {
        throw new UnsupportedOperationException("Not allowed for Square.");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
using namespace std;

class Rectangle {
protected:
    int width = 0;
    int height = 0;
public:
    void setWidth(int width) { this->width = width; }

    // Anti-pattern: silently breaking the parent contract instead of honoring it
    void setHeight(int height) {
        throw runtime_error("Not allowed for Square.");
    }
};

int main() {
    Rectangle broken;
    try {
        broken.setHeight(5);
    } catch (const runtime_error& e) {
        cout << "Caught: " << e.what() << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Rectangle broken = new Rectangle();
        try
        {
            broken.SetHeight(5);
        }
        catch (NotSupportedException e)
        {
            Console.WriteLine("Caught: " + e.Message);
        }
    }
}

class Rectangle
{
    protected int width;
    protected int height;

    public void SetWidth(int width) { this.width = width; }

    // Anti-pattern: silently breaking the parent contract instead of honoring it
    public void SetHeight(int height)
    {
        throw new NotSupportedException("Not allowed for Square.");
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type Rectangle struct {
	width  int
	height int
}

func (r *Rectangle) SetWidth(width int) { r.width = width }

// Anti-pattern: silently breaking the parent contract instead of honoring it
func (r *Rectangle) SetHeight(height int) error {
	return errors.New("Not allowed for Square.")
}

func main() {
	broken := &Rectangle{}
	if err := broken.SetHeight(5); err != nil {
		fmt.Println("Caught: " + err.Error())
	}
}

```

If your override throws an exception or does nothing that's not a subtype, that's a broken promise. If a subclass can't honor a method, it shouldn't inherit it.

**3. Changing the Contract Silently**

Subclasses must deliver at least what the base class promised. Accepting fewer inputs or returning weaker results breaks client trust — even if no exception is thrown.

**4. Using instanceof in Client Code**

**java**

```java
public class Main {
    public static void main(String[] args) {
        AreaCalculator calculator = new AreaCalculator();
        calculator.resizeAndCalculate(new Rectangle(2, 3));
        calculator.resizeAndCalculate(new Square(4));
    }
}

class Rectangle {
    protected int width;
    protected int height;

    public Rectangle(int width, int height) {
        this.width = width;
        this.height = height;
    }

    public void setWidth(int width) { this.width = width; }
    public void setHeight(int height) { this.height = height; }
    public int calculateArea() { return width * height; }
}

class Square extends Rectangle {
    public Square(int side) {
        super(side, side);
    }

    @Override
    public void setWidth(int width) {
        this.width = width;
        this.height = width;
    }

    @Override
    public void setHeight(int height) {
        this.width = height;
        this.height = height;
    }
}

class AreaCalculator {
    public void resizeAndCalculate(Rectangle shape) {
        if (shape instanceof Square) {
            // Handle differently
            System.out.println("Square found, skipping the resize");
            System.out.println("Area: " + shape.calculateArea());
            return;
        }
        shape.setWidth(5);
        shape.setHeight(10);
        System.out.println("Area: " + shape.calculateArea());
    }
}
```

**python**

```python
class Rectangle:
    def __init__(self, width, height):
        self.width = width
        self.height = height

    def set_width(self, width):
        self.width = width

    def set_height(self, height):
        self.height = height

    def calculate_area(self):
        return self.width * self.height


class Square(Rectangle):
    def __init__(self, side):
        super().__init__(side, side)

    def set_width(self, width):
        self.width = width
        self.height = width

    def set_height(self, height):
        self.width = height
        self.height = height


class AreaCalculator:
    def resize_and_calculate(self, shape):
        if isinstance(shape, Square):
            # Handle differently
            print("Square found, skipping the resize")
            print(f"Area: {shape.calculate_area()}")
            return
        shape.set_width(5)
        shape.set_height(10)
        print(f"Area: {shape.calculate_area()}")


if __name__ == "__main__":
    calculator = AreaCalculator()
    calculator.resize_and_calculate(Rectangle(2, 3))
    calculator.resize_and_calculate(Square(4))

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Rectangle {
protected:
    int width;
    int height;
public:
    Rectangle(int width, int height) : width(width), height(height) {}

    virtual void setWidth(int width) { this->width = width; }
    virtual void setHeight(int height) { this->height = height; }
    virtual int calculateArea() { return width * height; }
    virtual ~Rectangle() = default;
};

class Square : public Rectangle {
public:
    Square(int side) : Rectangle(side, side) {}

    void setWidth(int width) override {
        this->width = width;
        this->height = width;
    }

    void setHeight(int height) override {
        this->width = height;
        this->height = height;
    }
};

class AreaCalculator {
public:
    void resizeAndCalculate(Rectangle& shape) {
        if (dynamic_cast<Square*>(&shape) != nullptr) {
            // Handle differently
            cout << "Square found, skipping the resize" << endl;
            cout << "Area: " << shape.calculateArea() << endl;
            return;
        }
        shape.setWidth(5);
        shape.setHeight(10);
        cout << "Area: " << shape.calculateArea() << endl;
    }
};

int main() {
    AreaCalculator calculator;
    Rectangle rectangle(2, 3);
    Square square(4);
    calculator.resizeAndCalculate(rectangle);
    calculator.resizeAndCalculate(square);
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        AreaCalculator calculator = new AreaCalculator();
        calculator.ResizeAndCalculate(new Rectangle(2, 3));
        calculator.ResizeAndCalculate(new Square(4));
    }
}

class Rectangle
{
    protected int width;
    protected int height;

    public Rectangle(int width, int height)
    {
        this.width = width;
        this.height = height;
    }

    public virtual void SetWidth(int width)
    {
        this.width = width;
    }

    public virtual void SetHeight(int height)
    {
        this.height = height;
    }

    public int CalculateArea()
    {
        return width * height;
    }
}

class Square : Rectangle
{
    public Square(int side) : base(side, side)
    {
    }

    public override void SetWidth(int width)
    {
        this.width = width;
        this.height = width;
    }

    public override void SetHeight(int height)
    {
        this.width = height;
        this.height = height;
    }
}

class AreaCalculator
{
    public void ResizeAndCalculate(Rectangle shape)
    {
        if (shape is Square)
        {
            // Handle differently
            Console.WriteLine("Square found, skipping the resize");
            Console.WriteLine("Area: " + shape.CalculateArea());
            return;
        }
        shape.SetWidth(5);
        shape.SetHeight(10);
        Console.WriteLine("Area: " + shape.CalculateArea());
    }
}
```

**go**

```go
package main

import "fmt"

type RectangleShape interface {
	SetWidth(width int)
	SetHeight(height int)
	CalculateArea() int
}

type Rectangle struct {
	width  int
	height int
}

func NewRectangle(width, height int) *Rectangle {
	return &Rectangle{width: width, height: height}
}

func (r *Rectangle) SetWidth(width int) {
	r.width = width
}

func (r *Rectangle) SetHeight(height int) {
	r.height = height
}

func (r *Rectangle) CalculateArea() int {
	return r.width * r.height
}

type Square struct {
	Rectangle
}

func NewSquare(side int) *Square {
	return &Square{Rectangle{width: side, height: side}}
}

func (s *Square) SetWidth(width int) {
	s.width = width
	s.height = width
}

func (s *Square) SetHeight(height int) {
	s.width = height
	s.height = height
}

type AreaCalculator struct{}

func (a AreaCalculator) ResizeAndCalculate(shape RectangleShape) {
	if _, ok := shape.(*Square); ok {
		// Handle differently
		fmt.Println("Square found, skipping the resize")
		fmt.Println("Area:", shape.CalculateArea())
		return
	}
	shape.SetWidth(5)
	shape.SetHeight(10)
	fmt.Println("Area:", shape.CalculateArea())
}

func main() {
	calculator := AreaCalculator{}
	calculator.ResizeAndCalculate(NewRectangle(2, 3))
	calculator.ResizeAndCalculate(NewSquare(4))
}

```

This is a symptom, not a solution. Client code should never need to identify subtypes. If it does, the hierarchy is broken.

**5. Silent Behavioral Changes**

No crash. No warning. Just wrong results. A subclass that quietly skips validation, changes mutability, or returns different values is the hardest LSP violation to catch and the most dangerous.

---

## 6. Common Questions About LSP

**"Isn't LSP just good inheritance?"**

Yes, but more specific. LSP defines what *correct* inheritance looks like not just reusing code, but making sure every subtype can be fully trusted in place of its parent.

**"What if my subclass can't do what the base class does?"**

Rethink the hierarchy. Either it shouldn't be a subtype at all, or split it into smaller interfaces so each type only promises what it can deliver.

**"Can I never use instanceof?"**

You can but if you're using it to handle subtypes differently in business logic, that's a sign your design is broken. Fix the hierarchy. Don't patch it.
