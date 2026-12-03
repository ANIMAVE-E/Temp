# Composing Objects Principle

*Master Low Level Design › Design Principles*

Source: https://algorithmxlr8.io/lld/composing-objects-principle

Object-oriented programming provides two ways to reuse code: **Inheritance** and **Composition**.

---

## 1. What Inheritance and Composition Mean

- Inheritance represents an **"is-a"** relationship. For example, a `Dog` is an `Animal`.
- Composition represents a **"has-a"** relationship. For example, a `Car` has an `Engine`.

Inheritance is often the first approach developers learn because it looks simple and reduces code duplication. However, as applications grow, large inheritance hierarchies can become difficult to maintain and tightly coupled.

Composition takes a different approach. Instead of extending existing classes, a class is built by combining smaller, focused objects that each handle a specific responsibility.

Because composition creates more flexible, reusable, and loosely coupled designs, modern software development generally follows the principle:

> **Favor Composition Over Inheritance**

In this lesson, we'll understand why inheritance can become problematic, how composition solves those problems, and why many design patterns, such as the Strategy Pattern, are built around composition.

---

## 2. What Inheritance Actually Commits You To

At first glance, inheritance looks like a simple way to reuse code.

When class **B** extends class **A**, the obvious benefit is that **B automatically gets all the functionality of A** without rewriting it.

**javascript**

```javascript
class Animal {
    void eat() {
        System.out.println("Eating");
    }
}

class Dog extends Animal {
    // Inherits eat() from Animal
}

public class Main {
    public static void main(String[] args) {
        Dog dog = new Dog();
        dog.eat(); // Calls inherited method
    }
}
```

**python**

```python
class Animal:
    def eat(self):
        print("Eating")


class Dog(Animal):
    # Inherits eat() from Animal
    pass


if __name__ == "__main__":
    dog = Dog()
    dog.eat()  # Calls inherited method
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Dog dog = new Dog();
        dog.eat(); // Calls inherited method
    }
}

class Animal {
    void eat() {
        System.out.println("Eating");
    }
}

class Dog extends Animal {
    // Inherits eat() from Animal
}

```

**cpp**

```cpp
#include <iostream>
using namespace std;

class Animal {
public:
    void eat() {
        cout << "Eating" << endl;
    }
};

class Dog : public Animal {
    // Inherits eat() from Animal
};

int main() {
    Dog dog;
    dog.eat(); // Calls inherited method
    return 0;
}
```

**csharp**

```csharp
using System;

class Animal
{
    public void Eat()
    {
        Console.WriteLine("Eating");
    }
}

class Dog : Animal
{
}

public class Program
{
    public static void Main(string[] args)
    {
        Dog dog = new Dog();
        dog.Eat();
    }
}

```

**go**

```go
package main

import "fmt"

type Animal struct{}

func (a Animal) Eat() {
	fmt.Println("Eating")
}

type Dog struct {
	Animal
}

func main() {
	dog := Dog{}
	dog.Eat()
}

```

Here, `Dog` can use the `eat()` method without implementing it again. This is the main advantage of inheritance: code reuse**. However, inheritance comes with a hidden cost.

When `Dog` extends `Animal`, it becomes tightly coupled to `Animal`. The child class now depends on the parent's structure, behavior, and future changes.

If the parent class changes, the child class may also need to change.

**javascript**

```javascript
class Animal {
    void eat() {
        System.out.println("Eating");
    }

    void sleep() {
        System.out.println("Sleeping");
    }
}

class Dog extends Animal {
    // Inherits eat() and sleep()
}

public class Main {
    public static void main(String[] args) {
        Dog dog = new Dog();

        dog.eat();
        dog.sleep();
    }
}
```

**python**

```python
class Animal:
    def eat(self):
        print("Eating")

    def sleep(self):
        print("Sleeping")


class Dog(Animal):
    # Inherits eat() and sleep()
    pass


if __name__ == "__main__":
    dog = Dog()

    dog.eat()
    dog.sleep()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Dog dog = new Dog();

        dog.eat();
        dog.sleep();
    }
}

class Animal {
    void eat() {
        System.out.println("Eating");
    }

    void sleep() {
        System.out.println("Sleeping");
    }
}

class Dog extends Animal {
    // Inherits eat() and sleep()
}

```

**cpp**

```cpp
#include <iostream>
using namespace std;

class Animal {
public:
    void eat() {
        cout << "Eating" << endl;
    }

    void sleep() {
        cout << "Sleeping" << endl;
    }
};

class Dog : public Animal {
    // Inherits eat() and sleep()
};

int main() {
    Dog dog;

    dog.eat();
    dog.sleep();
    return 0;
}
```

**csharp**

```csharp
using System;

class Animal
{
    public void Eat()
    {
        Console.WriteLine("Eating");
    }

    public void Sleep()
    {
        Console.WriteLine("Sleeping");
    }
}

class Dog : Animal
{
}

public class Program
{
    public static void Main(string[] args)
    {
        Dog dog = new Dog();

        dog.Eat();
        dog.Sleep();
    }
}

```

**go**

```go
package main

import "fmt"

type Animal struct{}

func (a Animal) Eat() {
	fmt.Println("Eating")
}

func (a Animal) Sleep() {
	fmt.Println("Sleeping")
}

type Dog struct {
	Animal
}

func main() {
	dog := Dog{}

	dog.Eat()
	dog.Sleep()
}

```

Now every subclass automatically inherits `sleep()` whether it needs it or not. As more methods and behaviors are added to the parent, subclasses become increasingly dependent on the parent class. This creates tight coupling through inheritance**.

Unlike normal coupling where one class simply calls another, inheritance creates a much stronger dependency because the child becomes part of the parent's design.

A simple way to think about it is:

> With inheritance, you don't just reuse a parent's code you inherit its future changes too.

This is why inheritance can become difficult to maintain in large systems. A change in the parent class can unexpectedly impact many subclasses, making the entire hierarchy harder to understand, test, and evolve.

---

## 3. The four ways inheritance breaks down as a system grows

1. Forced Overrides: **A parent method works for most child classes, but some children need different behavior. They are forced to override the method, sometimes with empty code or an error.
2. Fragile Base Class: **A small change in the parent class can unexpectedly affect all child classes, causing bugs in places you didn't expect.
3. Single Inheritance Limitation: **A class can usually extend only one parent class. If it needs features from multiple parents, inheritance becomes difficult.
4. Deep Hierarchies Are Hard to Understand: **When inheritance chains become long, you must check multiple parent classes to understand how a method actually works.

**In short:** Inheritance can lead to forced changes, unexpected bugs, design limitations, and code that's harder to understand.

---

## 4. What Composition Does Differently

Composition takes a different approach to code reuse.

Instead of creating an **"is-a"** relationship through inheritance, composition creates a **"has-a"** relationship. Rather than inheriting behavior from a parent class, a class contains other objects and delegates work to them.

For example, instead of making a `Penguin` a special type of `Bird` that inherits a `fly()` method it cannot use, we can separate the movement behavior into its own class.

**javascript**

```javascript
interface Movement {
    void move();
}

class Fly implements Movement {
    public void move() {
        System.out.println("Flying");
    }
}

class Swim implements Movement {
    public void move() {
        System.out.println("Swimming");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Movement(ABC):
    @abstractmethod
    def move(self):
        pass


class Fly(Movement):
    def move(self):
        print("Flying")


class Swim(Movement):
    def move(self):
        print("Swimming")


if __name__ == "__main__":
    fly = Fly()
    swim = Swim()

    fly.move()
    swim.move()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Movement fly = new Fly();
        Movement swim = new Swim();

        fly.move();
        swim.move();
    }
}

interface Movement {
    void move();
}

class Fly implements Movement {
    public void move() {
        System.out.println("Flying");
    }
}

class Swim implements Movement {
    public void move() {
        System.out.println("Swimming");
    }
}

```

**cpp**

```cpp
#include <iostream>
using namespace std;

class Movement {
public:
    virtual void move() = 0;
    virtual ~Movement() = default;
};

class Fly : public Movement {
public:
    void move() override {
        cout << "Flying" << endl;
    }
};

class Swim : public Movement {
public:
    void move() override {
        cout << "Swimming" << endl;
    }
};

int main() {
    Fly fly;
    Swim swim;

    fly.move();
    swim.move();
    return 0;
}
```

**csharp**

```csharp
using System;

interface Movement
{
    void Move();
}

class Fly : Movement
{
    public void Move()
    {
        Console.WriteLine("Flying");
    }
}

class Swim : Movement
{
    public void Move()
    {
        Console.WriteLine("Swimming");
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Movement fly = new Fly();
        Movement swim = new Swim();

        fly.Move();
        swim.Move();
    }
}

```

**go**

```go
package main

import "fmt"

type Movement interface {
	Move()
}

type Fly struct{}

func (f Fly) Move() {
	fmt.Println("Flying")
}

type Swim struct{}

func (s Swim) Move() {
	fmt.Println("Swimming")
}

func main() {
	var fly Movement = Fly{}
	var swim Movement = Swim{}

	fly.Move()
	swim.Move()
}

```

Now a bird simply has a movement behavior**.

**javascript**

```javascript
class Bird {
    private Movement movement;

    Bird(Movement movement) {
        this.movement = movement;
    }

    void move() {
        movement.move();
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Movement(ABC):
    @abstractmethod
    def move(self):
        pass


class Fly(Movement):
    def move(self):
        print("Flying")


class Swim(Movement):
    def move(self):
        print("Swimming")


class Bird:
    def __init__(self, movement: Movement):
        self.movement = movement

    def move(self):
        self.movement.move()


if __name__ == "__main__":
    bird = Bird(Fly())
    bird.move()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Bird bird = new Bird(new Fly());
        bird.move();
    }
}

interface Movement {
    void move();
}

class Fly implements Movement {
    public void move() {
        System.out.println("Flying");
    }
}

class Swim implements Movement {
    public void move() {
        System.out.println("Swimming");
    }
}

class Bird {
    private Movement movement;

    Bird(Movement movement) {
        this.movement = movement;
    }

    void move() {
        movement.move();
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
using namespace std;

class Movement {
public:
    virtual void move() = 0;
    virtual ~Movement() = default;
};

class Fly : public Movement {
public:
    void move() override {
        cout << "Flying" << endl;
    }
};

class Swim : public Movement {
public:
    void move() override {
        cout << "Swimming" << endl;
    }
};

class Bird {
private:
    shared_ptr<Movement> movement;
public:
    Bird(shared_ptr<Movement> movement) : movement(movement) {}

    void move() {
        movement->move();
    }
};

int main() {
    Bird bird(make_shared<Fly>());
    bird.move();
    return 0;
}
```

**csharp**

```csharp
using System;

interface Movement
{
    void Move();
}

class Fly : Movement
{
    public void Move()
    {
        Console.WriteLine("Flying");
    }
}

class Swim : Movement
{
    public void Move()
    {
        Console.WriteLine("Swimming");
    }
}

class Bird
{
    private Movement movement;

    public Bird(Movement movement)
    {
        this.movement = movement;
    }

    public void Move()
    {
        movement.Move();
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Bird bird = new Bird(new Fly());
        bird.Move();
    }
}

```

**go**

```go
package main

import "fmt"

type Movement interface {
	Move()
}

type Fly struct{}

func (f Fly) Move() {
	fmt.Println("Flying")
}

type Swim struct{}

func (s Swim) Move() {
	fmt.Println("Swimming")
}

type Bird struct {
	movement Movement
}

func NewBird(movement Movement) *Bird {
	return &Bird{movement: movement}
}

func (b *Bird) Move() {
	b.movement.Move()
}

func main() {
	bird := NewBird(Fly{})
	bird.Move()
}

```

Different birds can use different movement behaviors.

**javascript**

```javascript
Bird sparrow = new Bird(new Fly()); 

Bird penguin = new Bird(new Swim()); 

sparrow.move(); // Flying 
penguin.move(); // Swimming
```

**python**

```python
from abc import ABC, abstractmethod


class Movement(ABC):
    @abstractmethod
    def move(self):
        pass


class Fly(Movement):
    def move(self):
        print("Flying")


class Swim(Movement):
    def move(self):
        print("Swimming")


class Bird:
    def __init__(self, movement: Movement):
        self.movement = movement

    def move(self):
        self.movement.move()


if __name__ == "__main__":
    sparrow = Bird(Fly())
    penguin = Bird(Swim())

    sparrow.move()  # Flying
    penguin.move()  # Swimming
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Bird sparrow = new Bird(new Fly());
        Bird penguin = new Bird(new Swim());

        sparrow.move(); // Flying
        penguin.move(); // Swimming
    }
}

interface Movement {
    void move();
}

class Fly implements Movement {
    public void move() {
        System.out.println("Flying");
    }
}

class Swim implements Movement {
    public void move() {
        System.out.println("Swimming");
    }
}

class Bird {
    private Movement movement;

    Bird(Movement movement) {
        this.movement = movement;
    }

    void move() {
        movement.move();
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
using namespace std;

class Movement {
public:
    virtual void move() = 0;
    virtual ~Movement() = default;
};

class Fly : public Movement {
public:
    void move() override {
        cout << "Flying" << endl;
    }
};

class Swim : public Movement {
public:
    void move() override {
        cout << "Swimming" << endl;
    }
};

class Bird {
private:
    shared_ptr<Movement> movement;
public:
    Bird(shared_ptr<Movement> movement) : movement(movement) {}

    void move() {
        movement->move();
    }
};

int main() {
    Bird sparrow(make_shared<Fly>());
    Bird penguin(make_shared<Swim>());

    sparrow.move(); // Flying
    penguin.move(); // Swimming
    return 0;
}
```

**csharp**

```csharp
using System;

interface Movement
{
    void Move();
}

class Fly : Movement
{
    public void Move()
    {
        Console.WriteLine("Flying");
    }
}

class Swim : Movement
{
    public void Move()
    {
        Console.WriteLine("Swimming");
    }
}

class Bird
{
    private Movement movement;

    public Bird(Movement movement)
    {
        this.movement = movement;
    }

    public void Move()
    {
        movement.Move();
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Bird sparrow = new Bird(new Fly());
        Bird penguin = new Bird(new Swim());

        sparrow.Move();
        penguin.Move();
    }
}

```

**go**

```go
package main

import "fmt"

type Movement interface {
	Move()
}

type Fly struct{}

func (f Fly) Move() {
	fmt.Println("Flying")
}

type Swim struct{}

func (s Swim) Move() {
	fmt.Println("Swimming")
}

type Bird struct {
	movement Movement
}

func NewBird(movement Movement) *Bird {
	return &Bird{movement: movement}
}

func (b *Bird) Move() {
	b.movement.Move()
}

func main() {
	sparrow := NewBird(Fly{})
	penguin := NewBird(Swim{})

	sparrow.Move()
	penguin.Move()
}

```

Notice that no inheritance hierarchy is needed.

The `Bird` class does not know whether it is flying or swimming. It simply delegates that responsibility to the object it contains.

This is the key idea behind composition:

> Instead of inheriting behavior, a class is built by combining smaller, reusable objects.

Because these objects are independent, they can be changed, replaced, or extended without modifying the main class.

This makes composition more flexible, easier to maintain, and far less coupled than inheritance.

---

## 5. Bird Problem: Inheritance vs Composition

Watch what happens to the `Penguin` class specifically. In the inheritance version, it inherits something it has to actively reject.

In the composition version, it simply never receives a behavior it doesn't have there's nothing to override, because nothing was forced on it in the first place.

**INHERITANCE:** Penguin is forced to override a method it can't honor

**javascript**

```javascript

class Bird {

    void fly() { System.out.println("Flying through the air"); }
}

class Sparrow extends Bird { // fine — sparrows do fly }

class Penguin extends Bird {

    void fly() {
        throw new UnsupportedOperationException("Penguins can't fly");
    } // forced override — the contract every Bird promised is now broken for this one
}
```

**python**

```python
class Bird:
    def fly(self):
        print("Flying through the air")


class Sparrow(Bird):
    # fine, sparrows do fly
    pass


class Penguin(Bird):
    def fly(self):
        raise NotImplementedError("Penguins can't fly")
        # forced override, the contract every Bird promised is now broken for this one


if __name__ == "__main__":
    sparrow = Sparrow()
    sparrow.fly()  # Flying through the air

    penguin = Penguin()
    try:
        penguin.fly()
    except NotImplementedError:
        print("Penguins can't fly")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Sparrow sparrow = new Sparrow();
        sparrow.fly(); // Flying through the air

        Penguin penguin = new Penguin();
        try {
            penguin.fly();
        } catch (UnsupportedOperationException e) {
            System.out.println("Penguins can't fly");
        }
    }
}

class Bird {
    void fly() {
        System.out.println("Flying through the air");
    }
}

class Sparrow extends Bird {
    // fine, sparrows do fly
}

class Penguin extends Bird {
    void fly() {
        throw new UnsupportedOperationException("Penguins can't fly");
    } // forced override, the contract every Bird promised is now broken for this one
}

```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
using namespace std;

class Bird {
public:
    virtual void fly() {
        cout << "Flying through the air" << endl;
    }
    virtual ~Bird() = default;
};

class Sparrow : public Bird {
    // fine, sparrows do fly
};

class Penguin : public Bird {
public:
    void fly() override {
        throw runtime_error("Penguins can't fly");
    } // forced override, the contract every Bird promised is now broken for this one
};

int main() {
    Sparrow sparrow;
    sparrow.fly(); // Flying through the air

    Penguin penguin;
    try {
        penguin.fly();
    } catch (const runtime_error& e) {
        cout << "Penguins can't fly" << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;

class Bird
{
    public virtual void Fly()
    {
        Console.WriteLine("Flying through the air");
    }
}

class Sparrow : Bird
{
}

class Penguin : Bird
{
    public override void Fly()
    {
        throw new NotSupportedException("Penguins can't fly");
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Sparrow sparrow = new Sparrow();
        sparrow.Fly();

        Penguin penguin = new Penguin();
        try
        {
            penguin.Fly();
        }
        catch (NotSupportedException)
        {
            Console.WriteLine("Penguins can't fly");
        }
    }
}

```

**go**

```go
package main

import "fmt"

type Flyer interface {
	Fly()
}

type Bird struct{}

func (b Bird) Fly() {
	fmt.Println("Flying through the air")
}

type Sparrow struct {
	Bird
}

type Penguin struct {
	Bird
}

func (p Penguin) Fly() {
	panic("Penguins can't fly")
}

func tryFly(f Flyer) {
	defer func() {
		if r := recover(); r != nil {
			fmt.Println(r)
		}
	}()
	f.Fly()
}

func main() {
	sparrow := Sparrow{}
	sparrow.Fly()

	penguin := Penguin{}
	tryFly(penguin)
}

```

---

**COMPOSITION:** each class holds exactly the behavior it actually has

**javascript**

```javascript
interface MovementBehavior { void move(); }

class FlyingBehavior implements MovementBehavior {

    public void move() { System.out.println("Flying through the air"); }
}
class SwimmingBehavior implements MovementBehavior {

    public void move() { System.out.println("Swimming through water"); }
}

class Bird {

    private final MovementBehavior movement;   // composed in, not inherited
    Bird(MovementBehavior movement) { this.movement = movement; }
    void move() { movement.move(); }
}

Bird sparrow = new Bird(new FlyingBehavior());

Bird penguin = new Bird(new SwimmingBehavior());

// penguin.move() correctly swims — no override, no exception, nothing forced
```

**python**

```python
from abc import ABC, abstractmethod


class MovementBehavior(ABC):
    @abstractmethod
    def move(self):
        pass


class FlyingBehavior(MovementBehavior):
    def move(self):
        print("Flying through the air")


class SwimmingBehavior(MovementBehavior):
    def move(self):
        print("Swimming through water")


class Bird:
    def __init__(self, movement: MovementBehavior):
        self.movement = movement  # composed in, not inherited

    def move(self):
        self.movement.move()


if __name__ == "__main__":
    sparrow = Bird(FlyingBehavior())
    penguin = Bird(SwimmingBehavior())

    sparrow.move()  # Flying through the air
    penguin.move()  # Swimming through water, no override, no exception, nothing forced
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Bird sparrow = new Bird(new FlyingBehavior());
        Bird penguin = new Bird(new SwimmingBehavior());

        sparrow.move(); // Flying through the air
        penguin.move(); // Swimming through water, no override, no exception, nothing forced
    }
}

interface MovementBehavior {
    void move();
}

class FlyingBehavior implements MovementBehavior {
    public void move() {
        System.out.println("Flying through the air");
    }
}

class SwimmingBehavior implements MovementBehavior {
    public void move() {
        System.out.println("Swimming through water");
    }
}

class Bird {
    private final MovementBehavior movement; // composed in, not inherited

    Bird(MovementBehavior movement) {
        this.movement = movement;
    }

    void move() {
        movement.move();
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
using namespace std;

class MovementBehavior {
public:
    virtual void move() = 0;
    virtual ~MovementBehavior() = default;
};

class FlyingBehavior : public MovementBehavior {
public:
    void move() override {
        cout << "Flying through the air" << endl;
    }
};

class SwimmingBehavior : public MovementBehavior {
public:
    void move() override {
        cout << "Swimming through water" << endl;
    }
};

class Bird {
private:
    shared_ptr<MovementBehavior> movement; // composed in, not inherited
public:
    Bird(shared_ptr<MovementBehavior> movement) : movement(movement) {}

    void move() {
        movement->move();
    }
};

int main() {
    Bird sparrow(make_shared<FlyingBehavior>());
    Bird penguin(make_shared<SwimmingBehavior>());

    sparrow.move(); // Flying through the air
    penguin.move(); // Swimming through water, no override, no exception, nothing forced
    return 0;
}
```

**csharp**

```csharp
using System;

interface MovementBehavior
{
    void Move();
}

class FlyingBehavior : MovementBehavior
{
    public void Move()
    {
        Console.WriteLine("Flying through the air");
    }
}

class SwimmingBehavior : MovementBehavior
{
    public void Move()
    {
        Console.WriteLine("Swimming through water");
    }
}

class Bird
{
    private readonly MovementBehavior movement;

    public Bird(MovementBehavior movement)
    {
        this.movement = movement;
    }

    public void Move()
    {
        movement.Move();
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Bird sparrow = new Bird(new FlyingBehavior());
        Bird penguin = new Bird(new SwimmingBehavior());

        sparrow.Move();
        penguin.Move();
    }
}

```

**go**

```go
package main

import "fmt"

type MovementBehavior interface {
	Move()
}

type FlyingBehavior struct{}

func (f FlyingBehavior) Move() {
	fmt.Println("Flying through the air")
}

type SwimmingBehavior struct{}

func (s SwimmingBehavior) Move() {
	fmt.Println("Swimming through water")
}

type Bird struct {
	movement MovementBehavior
}

func NewBird(movement MovementBehavior) *Bird {
	return &Bird{movement: movement}
}

func (b *Bird) Move() {
	b.movement.Move()
}

func main() {
	sparrow := NewBird(FlyingBehavior{})
	penguin := NewBird(SwimmingBehavior{})

	sparrow.Move()
	penguin.Move()
}

```

---

## 6. Behavior Swapping at Runtime

**Inheritance** fixes a class's *behavior* at compile time once `Penguin extends Bird` is written, that relationship is permanent for every `Penguin` object that will ever exist.

**Composition** holds the *behavior* as a regular field, which means it can be swapped out after the object already exists, while the program is running. This single property is the foundation of the strategy pattern, the most common practical use of composition.

**javascript**

```javascript
class Bird {

    private MovementBehavior movement;
    Bird(MovementBehavior m) { movement = m; }
    void move() { movement.move(); }
    void setMovement(MovementBehavior m) { movement = m; }  // swap at runtime
}

Bird injuredDuck = new Bird(new FlyingBehavior());

injuredDuck.move();                                // "Flying through the air"

injuredDuck.setMovement(new SwimmingBehavior());   // wing heals differently — swap behavior

injuredDuck.move();                                // "Swimming through water" — same 
object, new behavior
```

**python**

```python
from abc import ABC, abstractmethod


class MovementBehavior(ABC):
    @abstractmethod
    def move(self):
        pass


class FlyingBehavior(MovementBehavior):
    def move(self):
        print("Flying through the air")


class SwimmingBehavior(MovementBehavior):
    def move(self):
        print("Swimming through water")


class Bird:
    def __init__(self, movement: MovementBehavior):
        self.movement = movement

    def move(self):
        self.movement.move()

    def set_movement(self, movement: MovementBehavior):
        self.movement = movement  # swap at runtime


if __name__ == "__main__":
    injured_duck = Bird(FlyingBehavior())

    injured_duck.move()  # "Flying through the air"

    injured_duck.set_movement(SwimmingBehavior())  # wing heals differently, swap behavior

    injured_duck.move()  # "Swimming through water", same object, new behavior
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Bird injuredDuck = new Bird(new FlyingBehavior());

        injuredDuck.move(); // "Flying through the air"

        injuredDuck.setMovement(new SwimmingBehavior()); // wing heals differently, swap behavior

        injuredDuck.move(); // "Swimming through water", same object, new behavior
    }
}

interface MovementBehavior {
    void move();
}

class FlyingBehavior implements MovementBehavior {
    public void move() {
        System.out.println("Flying through the air");
    }
}

class SwimmingBehavior implements MovementBehavior {
    public void move() {
        System.out.println("Swimming through water");
    }
}

class Bird {
    private MovementBehavior movement;

    Bird(MovementBehavior m) {
        movement = m;
    }

    void move() {
        movement.move();
    }

    void setMovement(MovementBehavior m) {
        movement = m; // swap at runtime
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
using namespace std;

class MovementBehavior {
public:
    virtual void move() = 0;
    virtual ~MovementBehavior() = default;
};

class FlyingBehavior : public MovementBehavior {
public:
    void move() override {
        cout << "Flying through the air" << endl;
    }
};

class SwimmingBehavior : public MovementBehavior {
public:
    void move() override {
        cout << "Swimming through water" << endl;
    }
};

class Bird {
private:
    shared_ptr<MovementBehavior> movement;
public:
    Bird(shared_ptr<MovementBehavior> m) : movement(m) {}

    void move() {
        movement->move();
    }

    void setMovement(shared_ptr<MovementBehavior> m) {
        movement = m; // swap at runtime
    }
};

int main() {
    Bird injuredDuck(make_shared<FlyingBehavior>());

    injuredDuck.move(); // "Flying through the air"

    injuredDuck.setMovement(make_shared<SwimmingBehavior>()); // wing heals differently, swap behavior

    injuredDuck.move(); // "Swimming through water", same object, new behavior
    return 0;
}
```

**csharp**

```csharp
using System;

interface MovementBehavior
{
    void Move();
}

class FlyingBehavior : MovementBehavior
{
    public void Move()
    {
        Console.WriteLine("Flying through the air");
    }
}

class SwimmingBehavior : MovementBehavior
{
    public void Move()
    {
        Console.WriteLine("Swimming through water");
    }
}

class Bird
{
    private MovementBehavior movement;

    public Bird(MovementBehavior m)
    {
        movement = m;
    }

    public void Move()
    {
        movement.Move();
    }

    public void SetMovement(MovementBehavior m)
    {
        movement = m;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Bird injuredDuck = new Bird(new FlyingBehavior());

        injuredDuck.Move();

        injuredDuck.SetMovement(new SwimmingBehavior());

        injuredDuck.Move();
    }
}

```

**go**

```go
package main

import "fmt"

type MovementBehavior interface {
	Move()
}

type FlyingBehavior struct{}

func (f FlyingBehavior) Move() {
	fmt.Println("Flying through the air")
}

type SwimmingBehavior struct{}

func (s SwimmingBehavior) Move() {
	fmt.Println("Swimming through water")
}

type Bird struct {
	movement MovementBehavior
}

func NewBird(m MovementBehavior) *Bird {
	return &Bird{movement: m}
}

func (b *Bird) Move() {
	b.movement.Move()
}

func (b *Bird) SetMovement(m MovementBehavior) {
	b.movement = m
}

func main() {
	injuredDuck := NewBird(FlyingBehavior{})

	injuredDuck.Move()

	injuredDuck.SetMovement(SwimmingBehavior{})

	injuredDuck.Move()
}

```

This pattern define a family of interchangeable behaviors behind one interface, hold one of them as a composed field, and allow swapping which one is held is formally known as the strategy pattern.

**It's the textbook demonstration of why composition is more flexible: **inheritance can never do this, because which class you extend is decided once, at compile time, and cannot change for the lifetime of an object.

---

## 7. When Inheritance Is Still the Right

The principle **"Favor Composition Over Inheritance"** does not mean inheritance is bad or should never be used.

Instead, it means that composition should be your default choice, and inheritance should be used only when there is a true and stable **is-a** relationship.

A good inheritance relationship exists when the subclass is genuinely a more specific version of the parent in every meaningful way, and that relationship is unlikely to change in the future.

For example**, a Savings Account is a type of Bank Account. Every Savings Account shares the core characteristics of a Bank Account while adding some specialized behavior. The relationship is natural, easy to understand, and remains valid throughout the lifetime of the system.

Inheritance works well when:

- The relationship is truly **is-a**, not just a way to reuse code.
- All subclasses can honor the behavior and contract of the parent class.
- The hierarchy is stable and unlikely to change frequently.
- The parent provides behavior that is genuinely shared by all subclasses.

The mistake many developers make is using inheritance simply because they want to reuse a few methods. Code reuse alone is usually not a strong enough reason to create an inheritance hierarchy.

A useful rule of thumb is:

> Use inheritance when the relationship is naturally and permanently "is-a." Use composition when you simply want to reuse behavior.

In modern software design, inheritance is still valuable, but it should be used carefully and intentionally. When there is any doubt about whether the relationship is truly an "is-a" relationship, composition is usually the safer and more flexible choice.

---

## 8. When to Use Inheritance vs Composition

There is no rule that says inheritance is always wrong or composition is always right. The key is understanding the problem you are trying to solve.

### 1. Inheritance Is a Good Fit When

Inheritance works best when there is a genuine and permanent **is-a** relationship between the parent and child classes.

Use inheritance when:

- Every subclass is truly a more specific version of the parent.
- All subclasses should share the same interface and behavior contract.
- The hierarchy is simple and shallow, usually one or two levels deep.
- The behavior is fixed and does not need to change after the object is created.

In these situations, inheritance provides a natural and clean way to model the relationship.

---

### 2. Composition Is a Good Fit When

Composition works best when behavior should be assembled from independent pieces rather than inherited from a parent.

Use composition when:

- Different objects need different combinations of behavior.
- Behavior may need to change after an object has been created.
- Multiple capabilities need to be combined without forcing them into a single inheritance hierarchy.
- Individual behaviors should be tested independently and reused across multiple classes.

Composition focuses on flexibility by building objects from smaller reusable components.

---

### Note

Rule of Thumb

A simple rule to remember is:

- If the relationship is truly and permanently "is-a", use inheritance.

- If you are mainly trying to reuse, combine, or swap behavior, use composition.

In modern software design, composition is usually the safer default because it creates more flexible, maintainable, and loosely coupled systems.

---

## 9. Common Mistakes

- Mistake 1: Using inheritance only for code reuse: **Don't use inheritance just because the parent class has useful code. If the child is not really a type of the parent, use composition instead.
- Mistake 2: Creating too many subclasses: **Making a new subclass for every behavior combination quickly becomes difficult to manage. Composition lets you combine behaviors without creating many classes.
- Mistake 3: Overriding methods to do nothing: **If a subclass overrides a method with an empty body or throws an exception, the inheritance relationship is probably wrong.
- Mistake 4: Never using inheritance: **Composition is usually preferred, but inheritance is still useful when there is a clear and permanent is-a** relationship.

---

## 10. Quick Reference

**Inheritance: **Inheritance represents an is-a** relationship where a child class extends a parent class.

**Composition: **Composition represents a has-a** relationship where a class uses other objects to get behavior.

**Fragile Base Class Problem: **A change in the parent class can unexpectedly affect all subclasses.

**Runtime Flexibility: **Composition allows behavior to be changed while the application is running.

**Strategy Pattern: **The Strategy Pattern uses composition to switch between different behaviors easily.

**General Rule: **Favor composition by default and use inheritance only for a true is-a** relationship.
