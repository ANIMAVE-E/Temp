# Classes

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/classes

Look around the room you are sitting in right now. A chair, a phone, a cup of coffee, even you, the reader. Every single one of these things has **properties** (a phone has a color, a brand, a battery percentage) and **behavior** (a phone can ring, vibrate, take a photo).

The moment you start writing software that needs to represent real things like this, cars, users, bank accounts, game characters, you run into a question: how do you turn a real-world "thing" into code? That exact question is what **Classes and Objects** answer, and it is the single most foundational idea in all of object-oriented design.

---

## 1. Introduction & Why It Matters

A **class** is a template or blueprint that describes what a group of similar things looks like and what they can do. An **object** is one real, concrete thing built from that template. Think of it this way: **"Car" is a class** (a general idea: every car has a brand, a model, fuel), while **"my neighbor's red Honda Civic"** is an object (one specific, real car sitting in a driveway).

Imagine writing a video game with 200 enemy characters, and you had no concept of a "class." You would have to write 200 separate blocks of code, each redeclaring health, position, attack power, and the exact same movement logic, one variable and one function at a time. Without classes, there is **no reusable structure**, bugs would multiply because fixing "how an enemy takes damage" would mean fixing it in 200 different places instead of one. Classes solve this by letting you define the shape and behavior **once**, and then stamp out as many objects from it as you need.

---

## 2. Real-Life Analogy

![Real world entities like Car, Dog and Person abstracted into a single reusable Class concept](../images/classes/1784847616896-591064582.png)

Picture three completely different real-world things: a car, a dog, and a person. They seem unrelated, but each one has a name, a set of properties, and a set of things it can "do." Your brain automatically groups "things that share a shape" into a category, that mental grouping is exactly what a class does in code.

![One blueprint used to construct three separate houses](../images/classes/1784847618836-677267901.png)

The classic analogy, and it is classic because it is genuinely the best one, is a **construction blueprint**. An architect draws ONE blueprint for a house design, that blueprint is not a house you can live in, it is just a plan on paper. A construction company can use that same blueprint to build House 1, House 2, and House 3. All three houses share the same layout, but each is a physically separate building, you can paint House 1 blue without affecting the others. **The blueprint is the class. Each house is an object.**

---

## 3. Problem It Solves & Definition

Classes solve the problem of **modeling real-world entities in a reusable, maintainable way**. Before object-oriented programming, developers used procedural code, plain functions operating on loose, disconnected data, which made large systems hard to reason about as they grew. Classes bundle **data (state)** and the **functions that operate on that data (behavior)** into one unit, called **encapsulation**.

> **Definition**
> 
> A class is a user-defined data type that groups related fields (state) and methods (behavior) into a single reusable unit, serving as the template from which individual objects are instantiated at runtime. In simple terms: a class is a blueprint for creating objects, and an object is a specific instance created from that blueprint, with its own copy of the data described by the class.

---

## 4. Key Terminology

- **Class:** the blueprint or template that defines fields and methods.
- **Object:** a concrete instance created from a class, living in memory.
- **Instance:** another word for object, "instance of a class" and "object of a class" mean the same thing.
- **Field (also called attribute or member variable):** a piece of data that belongs to every object of the class, e.g. brand, fuelLevel.
- **Method:** a function defined inside a class that describes behavior, e.g. drive(), refuel().
- **Constructor:** a special method that runs exactly once, at the moment an object is created with the new keyword, to set up its initial state.
- **this keyword:** inside a method or constructor, this refers to the specific object the method was called on.
- **Instantiation:** the act of creating an object from a class, done with the new keyword.
- **Reference variable:** a variable that holds the memory address pointing to where the object lives, not the object itself.

---

## 5. Visual Diagram

![Anatomy of a Car class showing fields, constructor and methods as three parts of one blueprint](../images/classes/1784847620709-196119193.png)

Every class you will ever write, no matter how complex, is really made of the same three ingredients shown above: **fields** that hold state, a **constructor** that sets up a new object’s starting state, and **methods** that define what the object can do. Once you can spot these three parts, reading any unfamiliar class becomes much easier.

---

## 6. Syntax & Code Example

A Java class always follows the same skeleton, a constructor always shares the exact name of the class and has no return type, not even void:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Point p = new Point(5);
        System.out.println(p.doubled());
    }
}

class Point {
    // FIELD: holds state
    int x;

    // CONSTRUCTOR: runs once, when an object is created with 'new'
    Point(int x) {
        this.x = x;
    }

    // METHOD: defines behavior objects of this class can perform
    int doubled() {
        return x * 2;
    }
}
```

**python**

```python
class Point:
    def __init__(self, x):
        self.x = x  # FIELD: holds state

    def doubled(self):  # METHOD: defines behavior objects of this class can perform
        return self.x * 2


if __name__ == "__main__":
    p = Point(5)
    print(p.doubled())
```

**cpp**

```cpp
#include <iostream>
using namespace std;

class Point {
public:
    int x; // FIELD: holds state

    Point(int x) { // CONSTRUCTOR: runs once, when an object is created with 'new'
        this->x = x;
    }

    int doubled() { // METHOD: defines behavior objects of this class can perform
        return x * 2;
    }
};

int main() {
    Point p(5);
    cout << p.doubled() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Point
{
    public int x;

    public Point(int x)
    {
        this.x = x;
    }

    public int Doubled()
    {
        return x * 2;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Point p = new Point(5);
        Console.WriteLine(p.Doubled());
    }
}
```

**go**

```go
package main

import "fmt"

type Point struct {
	x int
}

func NewPoint(x int) *Point {
	return &Point{x: x}
}

func (p *Point) Doubled() int {
	return p.x * 2
}

func main() {
	p := NewPoint(5)
	fmt.Println(p.Doubled())
}
```

- **class** is the keyword that starts a class definition, by convention ClassName starts with a capital letter.
- **fields** declare the state, no value assigned yet, just the shape.
- **this.fieldName** explicitly refers to the object’s own field, disambiguating it from a same-named constructor parameter.

Let us write one small, complete, runnable example: a Car class, plus a Main class that actually creates and uses two Car objects.

**java**

```java
public class Main {
    public static void main(String[] args) {

        // Two separate objects, built from the SAME Car class
        Car car1 = new Car("Honda", "Civic");
        Car car2 = new Car("Tesla", "Model 3");

        car1.drive(250);
        car2.drive(80);

        car1.refuel();

        System.out.println("car1 fuel: " + car1.getFuelLevel());
        System.out.println("car2 fuel: " + car2.getFuelLevel());
    }
}

// The Car class: the blueprint every Car object below is built from
class Car {
    // Fields: the STATE every Car object carries around
    private String brand;
    private String model;
    private int fuelLevel;

    // Constructor: runs once when 'new Car(...)' is called
    public Car(String brand, String model) {
        this.brand = brand;
        this.model = model;
        this.fuelLevel = 100; // every new car starts with a full tank
    }

    // Method: BEHAVIOR - driving consumes fuel
    public void drive(int distanceKm) {
        int fuelUsed = distanceKm / 10; // simple rule: 10km costs 1% fuel
        fuelLevel = Math.max(0, fuelLevel - fuelUsed); // never let fuel go negative
        System.out.println(brand + " " + model + " drove " + distanceKm
            + "km. Fuel left: " + fuelLevel + "%");
    }

    // Method: BEHAVIOR - refueling resets the tank
    public void refuel() {
        fuelLevel = 100;
        System.out.println(brand + " " + model + " refueled to 100%");
    }

    // Method: exposes the private fuelLevel field in a controlled, read-only way
    public int getFuelLevel() {
        return fuelLevel;
    }
}
```

**python**

```python
# The Car class: the blueprint every Car object below is built from
class Car:

    def __init__(self, brand, model):
        # Fields: the STATE every Car object carries around
        self.brand = brand
        self.model = model
        self.fuel_level = 100  # every new car starts with a full tank

    def drive(self, distance_km):
        # BEHAVIOR - driving consumes fuel
        fuel_used = distance_km // 10  # simple rule: 10km costs 1% fuel
        self.fuel_level = max(0, self.fuel_level - fuel_used)  # never let fuel go negative
        print(f"{self.brand} {self.model} drove {distance_km}km. Fuel left: {self.fuel_level}%")

    def refuel(self):
        # BEHAVIOR - refueling resets the tank
        self.fuel_level = 100
        print(f"{self.brand} {self.model} refueled to 100%")

    def get_fuel_level(self):
        # exposes the fuel_level field in a controlled, read-only way
        return self.fuel_level


if __name__ == "__main__":
    # Two separate objects, built from the SAME Car class
    car1 = Car("Honda", "Civic")
    car2 = Car("Tesla", "Model 3")

    car1.drive(250)
    car2.drive(80)

    car1.refuel()

    print("car1 fuel:", car1.get_fuel_level())
    print("car2 fuel:", car2.get_fuel_level())
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <algorithm>
using namespace std;

// The Car class: the blueprint every Car object below is built from
class Car {
private:
    // Fields: the STATE every Car object carries around
    string brand;
    string model;
    int fuelLevel;

public:
    // Constructor: runs once when a new Car is created
    Car(string brand, string model) {
        this->brand = brand;
        this->model = model;
        this->fuelLevel = 100; // every new car starts with a full tank
    }

    // Method: BEHAVIOR - driving consumes fuel
    void drive(int distanceKm) {
        int fuelUsed = distanceKm / 10; // simple rule: 10km costs 1% fuel
        fuelLevel = max(0, fuelLevel - fuelUsed); // never let fuel go negative
        cout << brand << " " << model << " drove " << distanceKm
             << "km. Fuel left: " << fuelLevel << "%" << endl;
    }

    // Method: BEHAVIOR - refueling resets the tank
    void refuel() {
        fuelLevel = 100;
        cout << brand << " " << model << " refueled to 100%" << endl;
    }

    // Method: exposes the private fuelLevel field in a controlled, read-only way
    int getFuelLevel() {
        return fuelLevel;
    }
};

int main() {
    // Two separate objects, built from the SAME Car class
    Car car1("Honda", "Civic");
    Car car2("Tesla", "Model 3");

    car1.drive(250);
    car2.drive(80);

    car1.refuel();

    cout << "car1 fuel: " << car1.getFuelLevel() << endl;
    cout << "car2 fuel: " << car2.getFuelLevel() << endl;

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
        Car car1 = new Car("Honda", "Civic");
        Car car2 = new Car("Tesla", "Model 3");

        car1.Drive(250);
        car2.Drive(80);

        car1.Refuel();

        Console.WriteLine("car1 fuel: " + car1.GetFuelLevel());
        Console.WriteLine("car2 fuel: " + car2.GetFuelLevel());
    }
}

class Car
{
    private string brand;
    private string model;
    private int fuelLevel;

    public Car(string brand, string model)
    {
        this.brand = brand;
        this.model = model;
        this.fuelLevel = 100;
    }

    public void Drive(int distanceKm)
    {
        int fuelUsed = distanceKm / 10;
        fuelLevel = Math.Max(0, fuelLevel - fuelUsed);
        Console.WriteLine(brand + " " + model + " drove " + distanceKm
            + "km. Fuel left: " + fuelLevel + "%");
    }

    public void Refuel()
    {
        fuelLevel = 100;
        Console.WriteLine(brand + " " + model + " refueled to 100%");
    }

    public int GetFuelLevel()
    {
        return fuelLevel;
    }
}
```

**go**

```go
package main

import "fmt"

type Car struct {
	brand     string
	model     string
	fuelLevel int
}

func NewCar(brand, model string) *Car {
	return &Car{brand: brand, model: model, fuelLevel: 100}
}

func maxInt(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func (c *Car) Drive(distanceKm int) {
	fuelUsed := distanceKm / 10
	c.fuelLevel = maxInt(0, c.fuelLevel-fuelUsed)
	fmt.Printf("%s %s drove %dkm. Fuel left: %d%%\n", c.brand, c.model, distanceKm, c.fuelLevel)
}

func (c *Car) Refuel() {
	c.fuelLevel = 100
	fmt.Printf("%s %s refueled to 100%%\n", c.brand, c.model)
}

func (c *Car) GetFuelLevel() int {
	return c.fuelLevel
}

func main() {
	car1 := NewCar("Honda", "Civic")
	car2 := NewCar("Tesla", "Model 3")

	car1.Drive(250)
	car2.Drive(80)

	car1.Refuel()

	fmt.Println("car1 fuel:", car1.GetFuelLevel())
	fmt.Println("car2 fuel:", car2.GetFuelLevel())
}
```

---

## 7. Code Breakdown

- **private String brand, model; private int fuelLevel;** these fields are private so no code outside the Car class can reach in and change them directly, this is encapsulation in action.
- **public Car(String brand, String model)** the constructor accepts only brand and model, and always initializes fuelLevel to 100 itself, so every Car is guaranteed to start full.
- **this.brand = brand;** this.brand means "the field on this specific object," while the bare brand on the right means "the parameter that was passed in."
- **drive(int distanceKm)** reads and updates the object’s own fuelLevel field, two different Car objects calling drive() never affect each other’s fuel.
- **Car car1 = new Car("Honda", "Civic");** the new keyword is what actually triggers object creation.

---

## 8. Dry Run & Memory Visualization

![Step by step timeline showing car1 and car2 as two independent objects sharing one class definition](../images/classes/1784847626008-705855106.png)

Here is exactly what happens to each object at every step:

| Step | Statement | car1 state | car2 state |
|---|---|---|---|
| 1 | car1 = new Car("Honda","Civic") | brand=Honda, model=Civic, fuel=100 | does not exist yet |
| 2 | car2 = new Car("Tesla","Model 3") | fuel=100 | brand=Tesla, model=Model 3, fuel=100 |
| 3 | car1.drive(250) | fuelUsed=25, fuel=100 minus 25=75 | fuel=100 |
| 4 | car2.drive(80) | fuel=75 | fuelUsed=8, fuel=100 minus 8=92 |
| 5 | car1.refuel() | fuel resets to 100 | fuel=92 |
| 6 | print both fuel levels | prints 100 | prints 92 |

Now let’s see exactly where all of this actually lives in memory:

![Stack holding references, Heap holding the actual objects, Method Area holding shared class metadata, String Pool holding shared literals](../images/classes/1784847622544-382098316.png)

---

### 8.1 Stack, Heap and Method Area

The local variables car1 and car2 are pushed onto the **stack**, but they only hold a **reference** pointing to where the real object lives. The two actual Car objects, with their real field values, are created on the **heap**, this is why they are independent, each new Car() call carves out a fresh block of heap memory.

---

### 8.2 Shared Class Metadata

The Car **class** itself, its method bytecode and structural metadata, is loaded into the **method area** exactly once, no matter how many Car objects you create. Both car1 and car2 share this one copy; only their field data is duplicated on the heap. String literals like "Honda" are stored in a special part of the heap called the **string pool**, and reused if the same literal appears again.

---

## 9. Behind the Scenes (JVM Internals)

![Compilation and class loading pipeline from source file to a live object on the heap](../images/classes/1784847624152-111858405.png)

The javac compiler turns your human-readable Car.java into Car.class, a file of JVM bytecode, this happens once, before the program ever runs. The first time your running program actually needs the Car class, the JVM’s **ClassLoader** reads Car.class and stores its structure in the method area, this loading step happens **only once per class**, ever. Every subsequent new Car(...) call skips the loading step and goes straight to allocating a fresh block on the heap, running the constructor, and handing back a reference to it.

---

## 10. Real-World Use Cases & Industry Examples

![Classes concept applied across e-commerce, banking, social media and gaming domains](../images/classes/1784847627804-926300677.png)

- **E-commerce:** a Product class has thousands of objects, one per item in the catalog.
- **Banking:** an Account class describes balance and owner, every customer’s account is a separate object.
- **Social Media:** a Post class or Comment class is instantiated once per post or comment a user creates.
- **Gaming:** a Player or Enemy class is instantiated once per character on screen, each tracking its own health independently.

![A plain class scanned by the Spring container and turned into a managed bean object](../images/classes/1784847629190-668226713.png)

In **Spring Boot**, you write a plain class and Spring’s container scans it, then creates and manages the actual object (called a "bean") on your behalf. In **Hibernate**, an @Entity-annotated class like Car maps directly to a database table, where each row corresponds to one Car object. The **Java Collections** framework is built the same way: an ArrayList is a class, and every list you create is a separate object of that one class.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| Reusability: write the Car class once, create as many Car objects as needed without duplicating logic. | Overhead for trivial data: wrapping a single number in a full class can be unnecessary ceremony. |
| Encapsulation: private fields protect each object’s state from being changed carelessly from outside code. | Overuse leads to God Classes: cramming too many unrelated fields and methods into one class makes it hard to change safely. |
| Maintainability: fixing a bug in drive() fixes it for every current and future Car object. | Not always the right tool: some problems are better expressed with simple functions than a full class hierarchy. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Making every field public "just to make it easier," which throws away encapsulation and lets outside code corrupt an object’s state.
- Forgetting that this.fieldName and the constructor parameter are different things when they share a name, leading to fields silently never getting set.
- Assuming two objects created from the same class somehow share their field values, they do not, each has its own independent copy on the heap.
- Cramming unrelated responsibilities into a single class instead of splitting them into focused classes.

### 12.2 Best Practices

- Keep fields private and expose controlled access through methods, ideally behavior methods like drive() instead of raw setters.
- Give a class exactly **one clear responsibility** (the Single Responsibility Principle), a Car class should describe a car, not also handle payment.
- Always validate incoming data inside the constructor when it matters, so an object can never exist in an invalid state.
- Name classes as nouns (Car, Account) and methods as verbs (drive, refuel), this alone makes code dramatically more readable.

---

## 13. Key Takeaways & Cheat Sheet

- A class is a reusable blueprint; an object is one concrete instance built from that blueprint.
- Fields hold state, methods define behavior, and the constructor sets up a new object’s starting state.
- Every object gets its own independent copy of the fields on the heap, while the class definition is loaded into the method area only once and shared by all objects.
- this refers to the current object, letting you tell a field apart from a same-named parameter.
- Encapsulation, keeping fields private and controlling access through methods, is what makes classes safe to build large systems on top of.

| Term | One-line meaning |
|---|---|
| Class | Blueprint/template describing fields and methods |
| Object | A concrete instance created from a class |
| Field | A piece of state every object of the class carries |
| Method | A function defining behavior |
| Constructor | Special method that runs once, on creation, to set initial state |
| this | Refers to the current object inside a method or constructor |
| Heap | Where the actual object and its field values live |
| Method Area | Where the class definition itself is loaded, once per class |

> **Interview tip**
> 
> If asked "what is a class vs an object," the fastest correct answer is: a class is the blueprint, an object is one instance built from it, each object has its own state but shares the same behavior defined in the class.
